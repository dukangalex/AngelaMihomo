package geodata

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"testing"

	"github.com/metacubex/mihomo/component/geodata/router"
	C "github.com/metacubex/mihomo/constant"

	"google.golang.org/protobuf/proto"
)

// Regression tests for the geoip.metadb / GeoIP.dat name collision:
// Path.MMDB() used to rewrite the global GeoipName to the metadb file
// name, so the protobuf loader decoded geoip.metadb as GeoIP.dat
// ("proto: cannot parse invalid wire-format data") and self-heal
// deleted every fresh download as still invalid, forever.

func geoIPDatFixture(t *testing.T) []byte {
	t.Helper()
	data, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{
		{CountryCode: "CN", Cidr: []*router.CIDR{{Ip: []byte{1, 0, 1, 0}, Prefix: 24}}},
		{CountryCode: "ZZ", Cidr: []*router.CIDR{{Ip: []byte{8, 8, 8, 0}, Prefix: 24}}},
	}})
	if err != nil {
		t.Fatal(err)
	}
	return data
}

// minimalMMDB builds the smallest valid MaxMind DB: one search-tree
// node whose both records point at nodeCount (no data), 16-byte
// separator, empty data section, metadata. Lookups return not-found.
func minimalMMDB() []byte {
	str := func(s string) []byte {
		return append([]byte{0x40 | byte(len(s))}, s...)
	}
	u16 := func(v byte) []byte { return []byte{0xa1, v} }
	u32 := func(v byte) []byte { return []byte{0xc1, v} }
	var meta []byte
	meta = append(meta, 0xe0|9) // map, 9 entries
	meta = append(meta, str("binary_format_major_version")...)
	meta = append(meta, u16(2)...)
	meta = append(meta, str("binary_format_minor_version")...)
	meta = append(meta, u16(0)...)
	meta = append(meta, str("build_epoch")...)
	meta = append(meta, u32(1)...)
	meta = append(meta, str("database_type")...)
	meta = append(meta, str("Meta-geoip0")...)
	meta = append(meta, str("description")...)
	meta = append(meta, 0xe1) // map, 1 entry
	meta = append(meta, str("en")...)
	meta = append(meta, str("test")...)
	meta = append(meta, str("ip_version")...)
	meta = append(meta, u16(4)...)
	meta = append(meta, str("languages")...)
	meta = append(meta, 0x01, 0x04) // extended type slice, 1 entry
	meta = append(meta, str("en")...)
	meta = append(meta, str("node_count")...)
	meta = append(meta, u32(1)...)
	meta = append(meta, str("record_size")...)
	meta = append(meta, u16(24)...)

	out := []byte{0, 0, 1, 0, 0, 1}        // one 24-bit node, both records = nodeCount
	out = append(out, make([]byte, 16)...) // data section separator
	out = append(out, 0xab, 0xcd, 0xef)
	out = append(out, []byte("MaxMind.com")...)
	out = append(out, meta...)
	return out
}

func serveBytes(t *testing.T, data []byte) *httptest.Server {
	t.Helper()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(data)))
		_, _ = w.Write(data)
	}))
	t.Cleanup(server.Close)
	return server
}

// metadb present and MMDB() called mid-flight must not poison the
// GeoIP.dat loader.
func TestGeoIPLoadsWithMetadbPresent(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), minimalMMDB(), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), geoIPDatFixture(t), 0o644); err != nil {
		t.Fatal(err)
	}
	_ = C.Path.MMDB() // the historical poison
	if C.GeoipName != "GeoIP.dat" {
		t.Fatalf("GeoipName mutated to %q", C.GeoipName)
	}
	if err := Verify(C.GeoipName); err != nil {
		t.Fatalf("Verify GeoIP.dat with metadb present: %v", err)
	}
	ClearGeoIPCache()
	if _, err := LoadGeoIPMatcher("CN"); err != nil {
		t.Fatalf("LoadGeoIPMatcher with metadb present: %v", err)
	}
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP geodata mode with metadb present: %v", err)
	}
}

// Corrupt GeoIP.dat + garbage download + valid metadb: fall back to
// MMDB mode for the session instead of erroring on every sync.
func TestInitGeoIPFallsBackToMMDB(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), minimalMMDB(), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), []byte("garbage-not-protobuf"), 0o644); err != nil {
		t.Fatal(err)
	}
	SetGeoIpUrl(serveBytes(t, []byte("still garbage")).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP should fall back to MMDB: %v", err)
	}
	if GeodataMode() {
		t.Fatal("geodata mode still on after MMDB fallback")
	}
	if initGeoIP != 2 {
		t.Fatalf("initGeoIP = %d, want 2 (MMDB)", initGeoIP)
	}
}

// Same shape without a valid metadb must still surface the error.
func TestInitGeoIPNoFallbackWithoutMetadb(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), []byte("garbage-not-protobuf"), 0o644); err != nil {
		t.Fatal(err)
	}
	SetGeoIpUrl(serveBytes(t, []byte("still garbage")).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err == nil {
		t.Fatal("InitGeoIP succeeded with corrupt GeoIP.dat and no metadb")
	}
}

// Bad metadb in MMDB mode self-heals by download.
func TestInitGeoIPMMDBSelfHeals(t *testing.T) {
	dir := setupGeoHome(t)
	target := filepath.Join(dir, "geoip.metadb")
	if err := os.WriteFile(target, []byte("truncated"), 0o644); err != nil {
		t.Fatal(err)
	}
	valid := minimalMMDB()
	SetMmdbUrl(serveBytes(t, valid).URL)
	SetGeodataMode(false)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP MMDB self-heal: %v", err)
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != string(valid) {
		t.Fatal("bad metadb was not replaced by the download")
	}
}
