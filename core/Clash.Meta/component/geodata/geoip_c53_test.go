package geodata

import (
	"net/http"
	"net/http/httptest"
	"net/netip"
	"os"
	"path/filepath"
	"sync/atomic"
	"testing"

	"github.com/metacubex/mihomo/component/geodata/router"

	"google.golang.org/protobuf/proto"
)

// combined53 GeoIP residual holes after the 2026-12-29 name
// collision fix (43472b4b): the device log's invalid ->
// download -> still-invalid loop must not recur through the
// remaining paths — a structurally valid GeoIP.dat that merely
// lacks the CN list, a corrupt metadb blocking the MMDB
// fallback, or lowercase residue shadowing the canonical file.

func countingServer(t *testing.T, data []byte, hits *atomic.Int32) *httptest.Server {
	t.Helper()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		hits.Add(1)
		_, _ = w.Write(data)
	}))
	t.Cleanup(server.Close)
	return server
}

func geoIPDatNoCNFixture(t *testing.T) []byte {
	t.Helper()
	data, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{
		{CountryCode: "ZZ", Cidr: []*router.CIDR{{Ip: []byte{8, 8, 8, 0}, Prefix: 24}}},
	}})
	if err != nil {
		t.Fatal(err)
	}
	return data
}

// A valid GeoIP.dat without a CN list is not corrupt:
// downloading a replacement and deleting it as "still invalid"
// destroys a good file and replays the device loop. With a
// valid metadb on disk, fall back to MMDB for the session
// (GEOIP,CN then hits through the metadb) without touching
// the file or the network.
func TestInitGeoIPValidDatWithoutCNFallsBack(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), minimalMMDB(), 0o644); err != nil {
		t.Fatal(err)
	}
	dat := geoIPDatNoCNFixture(t)
	target := filepath.Join(dir, "GeoIP.dat")
	if err := os.WriteFile(target, dat, 0o644); err != nil {
		t.Fatal(err)
	}
	var hits atomic.Int32
	SetGeoIpUrl(countingServer(t, []byte("garbage"), &hits).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP with valid no-CN GeoIP.dat: %v", err)
	}
	if hits.Load() != 0 {
		t.Fatalf("download attempted %d times for a structurally valid file", hits.Load())
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatalf("valid GeoIP.dat was removed: %v", err)
	}
	if string(got) != string(dat) {
		t.Fatal("valid GeoIP.dat was replaced")
	}
	if GeodataMode() {
		t.Fatal("geodata mode still on; CN rule would fail to initialise instead of hitting via MMDB")
	}
}

// Corrupt GeoIP.dat + garbage GeoIP download + corrupt metadb,
// but the MMDB source serves a valid metadb: the fallback must
// still trigger (download the metadb) instead of surfacing the
// GeoIP error on every sync.
func TestInitGeoIPFallbackDownloadsMetadb(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), []byte("truncated"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), []byte("garbage-not-protobuf"), 0o644); err != nil {
		t.Fatal(err)
	}
	SetGeoIpUrl(serveBytes(t, []byte("still garbage")).URL)
	SetMmdbUrl(serveBytes(t, minimalMMDB()).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP should fall back by downloading a valid metadb: %v", err)
	}
	if GeodataMode() {
		t.Fatal("geodata mode still on after MMDB fallback")
	}
	if initGeoIP != 2 {
		t.Fatalf("initGeoIP = %d, want 2 (MMDB)", initGeoIP)
	}
}

// Lowercase-only residue is a working GeoIP.dat: geodata mode
// initialises from it, GEOIP,CN hits, no download.
func TestInitGeoIPLowercaseOnlyDat(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), minimalMMDB(), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "geoip.dat"), geoIPDatFixture(t), 0o644); err != nil {
		t.Fatal(err)
	}
	var hits atomic.Int32
	SetGeoIpUrl(countingServer(t, []byte("garbage"), &hits).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP with lowercase geoip.dat: %v", err)
	}
	if hits.Load() != 0 {
		t.Fatalf("download attempted %d times with a valid lowercase geoip.dat", hits.Load())
	}
	matcher, err := LoadGeoIPMatcher("CN")
	if err != nil {
		t.Fatalf("LoadGeoIPMatcher CN: %v", err)
	}
	if !matcher.Match(netip.MustParseAddr("1.0.1.7")) {
		t.Fatal("GEOIP,CN does not hit 1.0.1.7 from lowercase geoip.dat")
	}
}

// Canonical GeoIP.dat plus garbage lowercase residue: the
// canonical file wins, no download, GEOIP,CN hits.
func TestInitGeoIPCanonicalWinsOverLowercaseResidue(t *testing.T) {
	dir := setupGeoHome(t)
	if err := os.WriteFile(filepath.Join(dir, "geoip.metadb"), minimalMMDB(), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "GeoIP.dat"), geoIPDatFixture(t), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(filepath.Join(dir, "geoip.dat"), []byte("garbage-not-protobuf"), 0o644); err != nil {
		t.Fatal(err)
	}
	var hits atomic.Int32
	SetGeoIpUrl(countingServer(t, []byte("garbage"), &hits).URL)
	SetGeodataMode(true)
	if err := InitGeoIP(); err != nil {
		t.Fatalf("InitGeoIP with canonical + lowercase residue: %v", err)
	}
	if hits.Load() != 0 {
		t.Fatalf("download attempted %d times; lowercase residue shadowed the canonical file", hits.Load())
	}
	matcher, err := LoadGeoIPMatcher("CN")
	if err != nil {
		t.Fatalf("LoadGeoIPMatcher CN: %v", err)
	}
	if !matcher.Match(netip.MustParseAddr("1.0.1.7")) {
		t.Fatal("GEOIP,CN does not hit 1.0.1.7")
	}
}
