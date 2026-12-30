package geodata

import (
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"testing"

	"github.com/metacubex/mihomo/component/geodata/router"
	C "github.com/metacubex/mihomo/constant"

	"google.golang.org/protobuf/proto"
)

// T612: regression tests for the GeoSite.dat download-truncation defect
// (upstream MetaCubeX/mihomo#3543). See core/VENDORED_PATCHES.md.

// The production loaders self-register from the memconservative/standard
// subpackages, which import this package and so cannot be imported by an
// in-package test (import cycle). Register a minimal whole-file loader
// under the default name instead; it exercises the same code paths.
type testLoader struct{}

func (testLoader) LoadSiteByPath(filename, list string) ([]*router.Domain, error) {
	data, err := os.ReadFile(C.Path.GetAssetLocation(filename))
	if err != nil {
		return nil, err
	}
	return testLoader{}.LoadSiteByBytes(data, list)
}

func (testLoader) LoadSiteByBytes(geositeBytes []byte, list string) ([]*router.Domain, error) {
	var siteList router.GeoSiteList
	if err := proto.Unmarshal(geositeBytes, &siteList); err != nil {
		return nil, err
	}
	for _, entry := range siteList.GetEntry() {
		if strings.EqualFold(entry.GetCountryCode(), list) {
			return entry.GetDomain(), nil
		}
	}
	return nil, fmt.Errorf("%w: list %s in GeoSite.dat", ErrGeoEntryNotFound, list)
}

func (testLoader) LoadIPByPath(filename, country string) ([]*router.CIDR, error) {
	data, err := os.ReadFile(C.Path.GetAssetLocation(filename))
	if err != nil {
		return nil, err
	}
	return testLoader{}.LoadIPByBytes(data, country)
}

func (testLoader) LoadIPByBytes(geoipBytes []byte, country string) ([]*router.CIDR, error) {
	var ipList router.GeoIPList
	if err := proto.Unmarshal(geoipBytes, &ipList); err != nil {
		return nil, err
	}
	for _, entry := range ipList.GetEntry() {
		if strings.EqualFold(entry.GetCountryCode(), country) {
			return entry.GetCidr(), nil
		}
	}
	return nil, fmt.Errorf("%w: list %s in GeoIP.dat", ErrGeoEntryNotFound, country)
}

func init() {
	RegisterGeoDataLoaderImplementationCreator("memconservative", func() LoaderImplementation {
		return testLoader{}
	})
}

func geoSiteEntry(code string, domains ...string) *router.GeoSite {
	entry := &router.GeoSite{CountryCode: code}
	for _, d := range domains {
		entry.Domain = append(entry.Domain, &router.Domain{Type: router.Domain_Domain, Value: d})
	}
	return entry
}

func marshalGeoSiteList(t *testing.T, entries ...*router.GeoSite) []byte {
	t.Helper()
	data, err := proto.Marshal(&router.GeoSiteList{Entry: entries})
	if err != nil {
		t.Fatalf("marshal GeoSiteList: %v", err)
	}
	return data
}

// fullGeoSiteDat returns a complete GeoSite.dat image whose CN list sits at
// the head of the file, plus a copy truncated inside the tail entry: the CN
// section survives intact, exactly the #3543 failure shape.
func geoSiteFixtures(t *testing.T) (full []byte, truncated []byte) {
	t.Helper()
	cn := geoSiteEntry("CN", "example.cn", "example.com.cn")
	tailDomains := make([]string, 0, 256)
	for i := 0; i < 256; i++ {
		tailDomains = append(tailDomains, fmt.Sprintf("host-%03d.example-tail.com", i))
	}
	tail := geoSiteEntry("ZZTAIL", tailDomains...)
	full = marshalGeoSiteList(t, cn, tail)
	cnOnly := marshalGeoSiteList(t, cn)
	cut := len(cnOnly) + 16
	if cut >= len(full) {
		t.Fatalf("fixture too small: cn=%d full=%d", len(cnOnly), len(full))
	}
	return full, full[:cut]
}

func dirEntries(t *testing.T, dir string) []string {
	t.Helper()
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatalf("read dir: %v", err)
	}
	names := make([]string, 0, len(entries))
	for _, e := range entries {
		names = append(names, e.Name())
	}
	return names
}

func TestDownloadToPathComplete(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(full)))
		_, _ = w.Write(full)
	}))
	defer server.Close()

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err != nil {
		t.Fatalf("downloadToPath: %v", err)
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatalf("read target: %v", err)
	}
	if string(got) != string(full) {
		t.Fatalf("content mismatch: got %d bytes, want %d", len(got), len(full))
	}
	if names := dirEntries(t, dir); len(names) != 1 || names[0] != "GeoSite.dat" {
		t.Fatalf("temp residue left behind: %v", names)
	}
}

func TestDownloadToPathTruncatedLeavesNoFile(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	// Server promises the full length but the connection ends halfway:
	// the classic interrupted download.
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(full)))
		_, _ = w.Write(full[:len(full)/2])
	}))
	defer server.Close()

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err == nil {
		t.Fatal("downloadToPath succeeded on a truncated body")
	}
	if _, err := os.Stat(target); !os.IsNotExist(err) {
		t.Fatalf("truncated download left a file at the target path (stat err=%v)", err)
	}
	if names := dirEntries(t, dir); len(names) != 0 {
		t.Fatalf("temp residue left behind: %v", names)
	}
}

func TestDownloadToPathContentLengthMismatchRejected(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	// Declared length is larger than the body actually delivered.
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(full)+1000))
		_, _ = w.Write(full)
	}))
	defer server.Close()

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err == nil {
		t.Fatal("downloadToPath succeeded despite a Content-Length mismatch")
	}
	if _, err := os.Stat(target); !os.IsNotExist(err) {
		t.Fatalf("mismatched download left a file at the target path (stat err=%v)", err)
	}
	if names := dirEntries(t, dir); len(names) != 0 {
		t.Fatalf("temp residue left behind: %v", names)
	}
}

func TestDownloadToPathChunkedTruncationCaughtByStreamVerify(t *testing.T) {
	// A chunked response that ends cleanly mid-stream carries no
	// Content-Length to compare against, so the download layer cannot
	// detect it; the strengthened stream verification must.
	_, truncated := geoSiteFixtures(t)
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		flusher, ok := w.(http.Flusher)
		if !ok {
			t.Error("ResponseWriter is not a Flusher")
			return
		}
		_, _ = w.Write(truncated)
		flusher.Flush() // no Content-Length: chunked, then a clean close
	}))
	defer server.Close()

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err != nil {
		t.Fatalf("downloadToPath: %v", err)
	}
	if err := verifyGeoDataStream(target, true); err == nil {
		t.Fatal("stream verify accepted a truncated GeoSite.dat")
	}
}

// setupGeoHome points the core home directory at a scratch dir and resets
// the package-level init/caches state so Init*/Verify see a fresh process.
func setupGeoHome(t *testing.T) string {
	t.Helper()
	dir := t.TempDir()
	oldHome := C.Path.HomeDir()
	oldSiteURL := GeoSiteUrl()
	oldIPURL := GeoIpUrl()
	oldMMDBURL := MmdbUrl()
	oldMode := GeodataMode()
	C.SetHomeDir(dir)
	t.Cleanup(func() {
		C.SetHomeDir(oldHome)
		SetGeoSiteUrl(oldSiteURL)
		SetGeoIpUrl(oldIPURL)
		SetMmdbUrl(oldMMDBURL)
		SetGeodataMode(oldMode)
	})
	initGeoSite = false
	initGeoIP = 0
	SetGeodataMode(false)
	ClearGeoSiteCache()
	ClearGeoIPCache()
	t.Cleanup(func() {
		initGeoSite = false
		initGeoIP = 0
		ClearGeoSiteCache()
		ClearGeoIPCache()
	})
	return dir
}

func TestVerifyGeoSiteTruncated(t *testing.T) {
	dir := setupGeoHome(t)
	full, truncated := geoSiteFixtures(t)
	target := filepath.Join(dir, "GeoSite.dat")

	if err := os.WriteFile(target, full, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := Verify(C.GeositeName); err != nil {
		t.Fatalf("Verify rejected a complete GeoSite.dat: %v", err)
	}

	ClearGeoSiteCache()
	if err := os.WriteFile(target, truncated, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := Verify(C.GeositeName); err == nil {
		t.Fatal("Verify accepted a GeoSite.dat truncated after the CN section")
	}
}

func TestInitGeoSiteSelfHealsTruncatedFile(t *testing.T) {
	dir := setupGeoHome(t)
	full, truncated := geoSiteFixtures(t)
	target := filepath.Join(dir, "GeoSite.dat")
	if err := os.WriteFile(target, truncated, 0o644); err != nil {
		t.Fatal(err)
	}

	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(full)))
		_, _ = w.Write(full)
	}))
	defer server.Close()
	SetGeoSiteUrl(server.URL)

	if err := InitGeoSite(); err != nil {
		t.Fatalf("InitGeoSite: %v", err)
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != string(full) {
		t.Fatalf("truncated file was not replaced: got %d bytes, want %d", len(got), len(full))
	}
	if _, err := LoadGeoSiteMatcher("ZZTAIL"); err != nil {
		t.Fatalf("tail list still unusable after self-heal: %v", err)
	}
}

func TestInitGeoSiteKeepsCompleteFile(t *testing.T) {
	dir := setupGeoHome(t)
	full, _ := geoSiteFixtures(t)
	target := filepath.Join(dir, "GeoSite.dat")
	if err := os.WriteFile(target, full, 0o644); err != nil {
		t.Fatal(err)
	}

	hits := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		hits++
		_, _ = w.Write([]byte("garbage"))
	}))
	defer server.Close()
	SetGeoSiteUrl(server.URL)

	if err := InitGeoSite(); err != nil {
		t.Fatalf("InitGeoSite: %v", err)
	}
	if hits != 0 {
		t.Fatalf("complete file triggered %d downloads, want 0", hits)
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != string(full) {
		t.Fatal("complete file was modified")
	}
}

func TestInitGeoSiteRedownloadStillTruncatedFails(t *testing.T) {
	dir := setupGeoHome(t)
	_, truncated := geoSiteFixtures(t)
	target := filepath.Join(dir, "GeoSite.dat")
	if err := os.WriteFile(target, truncated, 0o644); err != nil {
		t.Fatal(err)
	}

	// The server can only offer the same truncated image (with a matching
	// Content-Length, so the download itself "succeeds"): the re-verify
	// after the self-heal download must reject it in this same launch.
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(truncated)))
		_, _ = w.Write(truncated)
	}))
	defer server.Close()
	SetGeoSiteUrl(server.URL)

	if err := InitGeoSite(); err == nil {
		t.Fatal("InitGeoSite trusted a re-download that is still truncated")
	}
	if _, err := os.Stat(target); !os.IsNotExist(err) {
		t.Fatalf("still-invalid file left at the target path (stat err=%v)", err)
	}
}

func TestDownloadToPathFailurePreservesExistingFile(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Length", strconv.Itoa(len(full)))
		_, _ = w.Write(full[:len(full)/2]) // connection ends early
	}))
	defer server.Close()

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := os.WriteFile(target, full, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := downloadToPath(server.URL, target); err == nil {
		t.Fatal("downloadToPath succeeded on a truncated body")
	}
	got, err := os.ReadFile(target)
	if err != nil {
		t.Fatal(err)
	}
	if string(got) != string(full) {
		t.Fatal("failed download clobbered the existing complete file")
	}
}

func TestVerifyGeoIPTruncated(t *testing.T) {
	dir := setupGeoHome(t)
	cn := &router.GeoIP{
		CountryCode: "CN",
		Cidr:        []*router.CIDR{{Ip: []byte{1, 0, 1, 0}, Prefix: 24}},
	}
	tailDomains := &router.GeoIP{
		CountryCode: "ZZ",
		Cidr:        []*router.CIDR{{Ip: []byte{8, 8, 8, 0}, Prefix: 24}, {Ip: []byte{9, 9, 9, 0}, Prefix: 24}},
	}
	full, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{cn, tailDomains}})
	if err != nil {
		t.Fatal(err)
	}
	cnOnly, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{cn}})
	if err != nil {
		t.Fatal(err)
	}
	truncated := full[:len(cnOnly)+4]

	target := filepath.Join(dir, "GeoIP.dat")
	if err := os.WriteFile(target, full, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := Verify(C.GeoipName); err != nil {
		t.Fatalf("Verify rejected a complete GeoIP.dat: %v", err)
	}
	ClearGeoIPCache()
	if err := os.WriteFile(target, truncated, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := Verify(C.GeoipName); err == nil {
		t.Fatal("Verify accepted a GeoIP.dat truncated after the CN section")
	}
}

func TestVerifyGeoIPStream(t *testing.T) {
	cn := &router.GeoIP{
		CountryCode: "CN",
		Cidr:        []*router.CIDR{{Ip: []byte{1, 0, 1, 0}, Prefix: 24}},
	}
	tail := &router.GeoIP{
		CountryCode: "ZZ",
		Cidr:        []*router.CIDR{{Ip: []byte{8, 8, 8, 0}, Prefix: 24}, {Ip: []byte{9, 9, 9, 0}, Prefix: 24}},
	}
	full, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{cn, tail}})
	if err != nil {
		t.Fatal(err)
	}
	cnOnly, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{cn}})
	if err != nil {
		t.Fatal(err)
	}
	truncated := full[:len(cnOnly)+4]
	if len(truncated) >= len(full) {
		t.Fatal("fixture too small")
	}

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoIP.dat")
	if err := os.WriteFile(target, full, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := verifyGeoDataStream(target, false); err != nil {
		t.Fatalf("stream verify rejected a complete GeoIP.dat: %v", err)
	}
	if err := os.WriteFile(target, truncated, 0o644); err != nil {
		t.Fatal(err)
	}
	if err := verifyGeoDataStream(target, false); err == nil {
		t.Fatal("stream verify accepted a truncated GeoIP.dat")
	}
}

func TestDownloadToPathHTTPErrorLeavesNoFile(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		http.Error(w, "not found", http.StatusNotFound)
	}))
	defer server.Close()
	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err == nil {
		t.Fatal("downloadToPath succeeded on HTTP 404")
	}
	if names := dirEntries(t, dir); len(names) != 0 {
		t.Fatalf("error download left residue: %v", names)
	}
}

func TestDownloadToPathOversizeRejected(t *testing.T) {
	old := maxGeoDownloadBytes
	maxGeoDownloadBytes = 16
	t.Cleanup(func() { maxGeoDownloadBytes = old })
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		flusher := w.(http.Flusher)
		_, _ = w.Write(make([]byte, 64)) // chunked: no Content-Length
		flusher.Flush()
	}))
	defer server.Close()
	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	if err := downloadToPath(server.URL, target); err == nil {
		t.Fatal("downloadToPath silently truncated an oversize payload")
	}
	if names := dirEntries(t, dir); len(names) != 0 {
		t.Fatalf("oversize download left residue: %v", names)
	}
}
