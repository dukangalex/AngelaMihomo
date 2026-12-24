package geodata

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/metacubex/mihomo/component/geodata/router"

	"google.golang.org/protobuf/proto"
)

// Memory-opt: the raw geosite domain list must not be retained after a
// matcher is built (it was pinned forever by StoreResult on
// loadGeoSiteMatcherListSF). @attr variants and rebuilds re-decode the
// list from disk; matching behavior is unchanged.
func TestGeoSiteRawListNotRetained(t *testing.T) {
	dir := setupGeoHome(t)
	target := filepath.Join(dir, "GeoSite.dat")

	write := func(domains ...*router.Domain) {
		t.Helper()
		data := marshalGeoSiteList(t, &router.GeoSite{CountryCode: "CN", Domain: domains})
		if err := os.WriteFile(target, data, 0o644); err != nil {
			t.Fatal(err)
		}
	}
	plain := &router.Domain{Type: router.Domain_Domain, Value: "example.cn"}
	ads := &router.Domain{
		Type:  router.Domain_Domain,
		Value: "ads.example.com",
		Attribute: []*router.Domain_Attribute{
			{Key: "ads", TypedValue: &router.Domain_Attribute_BoolValue{BoolValue: true}},
		},
	}
	write(plain, ads)

	matcher, err := LoadGeoSiteMatcher("cn")
	if err != nil {
		t.Fatalf("LoadGeoSiteMatcher(cn): %v", err)
	}
	if !matcher.ApplyDomain("www.example.cn") || !matcher.ApplyDomain("ads.example.com") {
		t.Fatal("cn matcher lost domains")
	}

	// @attr variant built after the plain matcher: the raw list is no
	// longer cached, so this must re-decode and still filter correctly.
	adsMatcher, err := LoadGeoSiteMatcher("cn@ads")
	if err != nil {
		t.Fatalf("LoadGeoSiteMatcher(cn@ads): %v", err)
	}
	if !adsMatcher.ApplyDomain("ads.example.com") {
		t.Fatal("cn@ads matcher does not match the ads domain")
	}
	if adsMatcher.ApplyDomain("www.example.cn") {
		t.Fatal("cn@ads matcher matches a domain without the attribute")
	}

	// Behavioral proof the raw list is not retained: replace the file,
	// then build a different @attr variant. A retained list would serve
	// the old domains; a re-decode sees the new attribute domain.
	write(&router.Domain{
		Type:  router.Domain_Domain,
		Value: "tracker.example.net",
		Attribute: []*router.Domain_Attribute{
			{Key: "tracker", TypedValue: &router.Domain_Attribute_BoolValue{BoolValue: true}},
		},
	})
	trackerMatcher, err := LoadGeoSiteMatcher("cn@tracker")
	if err != nil {
		t.Fatalf("LoadGeoSiteMatcher(cn@tracker): %v", err)
	}
	if !trackerMatcher.ApplyDomain("tracker.example.net") {
		t.Fatal("cn@tracker matcher served a retained raw list instead of re-decoding")
	}

	// Rebuild after cache clear picks up the new file contents,
	// proving the list is re-decoded rather than served stale.
	ClearGeoSiteCache()
	write(&router.Domain{Type: router.Domain_Domain, Value: "rebuilt.example.org"})
	rebuilt, err := LoadGeoSiteMatcher("cn")
	if err != nil {
		t.Fatalf("LoadGeoSiteMatcher(cn) after clear: %v", err)
	}
	if !rebuilt.ApplyDomain("rebuilt.example.org") {
		t.Fatal("rebuilt matcher does not match the new domain")
	}
	if rebuilt.ApplyDomain("www.example.cn") {
		t.Fatal("rebuilt matcher still matches the old domain")
	}
}

// Memory-opt: verifyGeoDataStream walks the wire format streaming
// instead of fully decoding. Every truncation of a two-entry file
// must be rejected except the known entry-boundary case (a prefix
// ending exactly after a complete entry is a valid smaller list,
// guarded by the download Content-Length check — see T612).
func TestVerifyGeoDataStreamStreamingTruncationSweep(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	cnOnly := marshalGeoSiteList(t, geoSiteEntry("CN", "example.cn", "example.com.cn"))

	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	for cut := 0; cut <= len(full); cut++ {
		if err := os.WriteFile(target, full[:cut], 0o644); err != nil {
			t.Fatal(err)
		}
		err := verifyGeoDataStream(target, true)
		switch {
		case cut == len(full) || cut == len(cnOnly):
			if err != nil {
				t.Fatalf("cut=%d (complete/boundary): rejected: %v", cut, err)
			}
		default:
			if err == nil {
				t.Fatalf("cut=%d: truncated stream accepted", cut)
			}
		}
	}
}

func TestVerifyGeoDataStreamStreamingCorruption(t *testing.T) {
	full, _ := geoSiteFixtures(t)
	dir := t.TempDir()
	target := filepath.Join(dir, "GeoSite.dat")
	check := func(name string, data []byte, site bool, wantErr bool) {
		t.Helper()
		if err := os.WriteFile(target, data, 0o644); err != nil {
			t.Fatal(err)
		}
		err := verifyGeoDataStream(target, site)
		if wantErr && err == nil {
			t.Fatalf("%s: corrupt stream accepted", name)
		}
		if !wantErr && err != nil {
			t.Fatalf("%s: valid stream rejected: %v", name, err)
		}
	}

	check("empty", nil, true, true)
	check("garbage", []byte{0xff, 0xff, 0xff, 0xff}, true, true)
	// Field 1 with varint wire type instead of length-delimited.
	check("wrong wire type", []byte{0x08, 0x01}, true, true)
	// Unknown field only: structurally fine but no entries.
	check("no entries", []byte{0x78, 0x01}, true, true)
	// Unknown varint field after a complete list stays acceptable,
	// matching full-decode unknown-field handling.
	check("unknown field tail", append(append([]byte{}, full...), 0x78, 0x01), true, false)
	// Unknown group field after a complete list.
	check("unknown group tail", append(append([]byte{}, full...), 0x7b, 0x08, 0x01, 0x7c), true, false)
	// Inner length corruption: inflate the first entry length.
	corrupt := append([]byte{}, full...)
	corrupt[1] += 8
	check("inflated entry length", corrupt, true, true)
	// A geosite stream is not a geoip stream entry-wise identical
	// shape, but a geoip file must verify under its own schema.
	ipFull, err := proto.Marshal(&router.GeoIPList{Entry: []*router.GeoIP{
		{CountryCode: "CN", Cidr: []*router.CIDR{{Ip: []byte{1, 0, 1, 0}, Prefix: 24}}},
		{CountryCode: "ZZ", Cidr: []*router.CIDR{{Ip: []byte{8, 8, 8, 0}, Prefix: 24}}},
	}})
	if err != nil {
		t.Fatal(err)
	}
	check("geoip complete", ipFull, false, false)
	check("geoip truncated", ipFull[:len(ipFull)-3], false, true)
}
