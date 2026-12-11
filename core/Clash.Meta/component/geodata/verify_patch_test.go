package geodata

import (
	"crypto/ed25519"
	"crypto/rand"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"testing"
)

func TestVerifyProjectGeoPayload(t *testing.T) {
	pub, priv, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	pubB64 := base64.StdEncoding.EncodeToString(pub)
	data := []byte("geo-payload")
	sum := sha256.Sum256(data)
	sums := []byte(fmt.Sprintf("%s  geosite.dat\n", hex.EncodeToString(sum[:])))
	sig := ed25519.Sign(priv, sums)
	url := "https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/geosite.dat"

	if !IsProjectGeoURL(url) {
		t.Fatal("project URL not recognized")
	}
	if IsProjectGeoURL("https://example.com/geosite.dat") {
		t.Fatal("custom URL misrecognized as project")
	}
	if err := verifyProjectGeoPayloadWithKey(url, data, sums, sig, pubB64); err != nil {
		t.Fatalf("valid payload rejected: %v", err)
	}
	if err := verifyProjectGeoPayloadWithKey(url, []byte("tampered"), sums, sig, pubB64); err == nil {
		t.Fatal("tampered payload accepted")
	}
	badSig := append([]byte{}, sig...)
	badSig[0] ^= 0xff
	if err := verifyProjectGeoPayloadWithKey(url, data, sums, badSig, pubB64); err == nil {
		t.Fatal("bad signature accepted")
	}
	otherSums := []byte(fmt.Sprintf("%s  other.dat\n", hex.EncodeToString(sum[:])))
	otherSig := ed25519.Sign(priv, otherSums)
	if err := verifyProjectGeoPayloadWithKey(url, data, otherSums, otherSig, pubB64); err == nil {
		t.Fatal("manifest without entry accepted")
	}
	sumsURL, sigURL, err := GeoManifestURLs(url)
	if err != nil {
		t.Fatal(err)
	}
	wantSums := "https://github.com/dukangalex/angelamihomo-geo/releases/download/geo-data-2026.11/sha256sums.txt"
	if sumsURL != wantSums || sigURL != wantSums+".sig" {
		t.Fatalf("manifest URLs = %q %q", sumsURL, sigURL)
	}
	// Custom source: unsigned, no error, fetch never called.
	signed, err := VerifyGeoDownload("https://example.com/geosite.dat", data, func(string) ([]byte, error) {
		t.Fatal("fetch called for custom source")
		return nil, nil
	})
	if err != nil || signed {
		t.Fatalf("custom source signed=%v err=%v", signed, err)
	}
}
