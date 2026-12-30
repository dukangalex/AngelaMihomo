package constant

import (
	"os"
	"path/filepath"
	"testing"
)

// combined53 GeoIP: a legacy Country.mmdb must not shadow the
// seeded geoip.metadb — MMDB() used to return the first
// EqualFold match in ReadDir order, so a stale/corrupt
// Country.mmdb hid the valid metadb and the geodata-mode
// MMDB fallback never triggered.
func TestPathGeoPreference(t *testing.T) {
	dir := t.TempDir()
	for _, name := range []string{
		"Country.mmdb", "geoip.db", "geoip.metadb",
		"geoip.dat", "GeoIP.dat",
		"geosite.dat", "GeoSite.dat",
		"asn.mmdb", "ASN.mmdb",
	} {
		if err := os.WriteFile(filepath.Join(dir, name), []byte("x"), 0o644); err != nil {
			t.Fatal(err)
		}
	}
	p := &path{homeDir: dir}
	if got := filepath.Base(p.MMDB()); got != "geoip.metadb" {
		t.Fatalf("MMDB() = %q, want geoip.metadb (seeded name wins over legacy)", got)
	}
	if got := filepath.Base(p.GeoIP()); got != "GeoIP.dat" {
		t.Fatalf("GeoIP() = %q, want GeoIP.dat (canonical case wins over lowercase residue)", got)
	}
	if got := filepath.Base(p.GeoSite()); got != "GeoSite.dat" {
		t.Fatalf("GeoSite() = %q, want GeoSite.dat", got)
	}
	if got := filepath.Base(p.ASN()); got != "ASN.mmdb" {
		t.Fatalf("ASN() = %q, want ASN.mmdb", got)
	}
}

// A sole lowercase geoip.dat (legacy download residue) is still
// found, so geodata mode keeps working until the app promotes
// it to the canonical name.
func TestPathGeoLowercaseOnly(t *testing.T) {
	dir := t.TempDir()
	if err := os.WriteFile(filepath.Join(dir, "geoip.dat"), []byte("x"), 0o644); err != nil {
		t.Fatal(err)
	}
	p := &path{homeDir: dir}
	if got := filepath.Base(p.GeoIP()); got != "geoip.dat" {
		t.Fatalf("GeoIP() = %q, want geoip.dat", got)
	}
}
