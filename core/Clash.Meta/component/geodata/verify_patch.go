package geodata

// T647 slice5-m5: kernel geo downloads from the project's own data
// repository must meet the same standard as the app-side geo
// channel (lib/common/geo_data.dart + data_signature.dart): the
// sibling sha256sums.txt manifest's Ed25519 signature verifies
// against the embedded project data key and the payload's SHA-256
// matches the manifest entry, fail-closed. Custom (user-chosen)
// sources carry no project signature; they stay hash/label-only
// and the UI marks them unsigned — this verifier only governs the
// project path and reports custom URLs as not project-signed so
// callers can log the distinction instead of silently trusting.

import (
	"crypto/ed25519"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"net/url"
	"path"
	"strings"
)

// Same public half as manifestSigningPublicKeyBase64 in
// lib/common/data_signature.dart (data-manifest trust domain).
const projectGeoManifestPublicKeyBase64 = "L3lU2XPCir+gbj4wvHllAUiRta2YIsGznvIoUmMPzFA="

const projectGeoReleasePrefix = "/dukangalex/angelamihomo-geo/releases/download/"

// IsProjectGeoURL reports whether rawURL points at a release asset
// of the project's geo data repository.
func IsProjectGeoURL(rawURL string) bool {
	u, err := url.Parse(rawURL)
	if err != nil {
		return false
	}
	return u.Scheme == "https" && u.Host == "github.com" &&
		strings.HasPrefix(u.Path, projectGeoReleasePrefix) &&
		path.Base(u.Path) != "" && path.Base(u.Path) != "." &&
		path.Base(u.Path) != "/"
}

// GeoManifestURLs returns the sibling manifest and signature URLs
// for a geo payload URL.
func GeoManifestURLs(rawURL string) (sumsURL, sigURL string, err error) {
	u, err := url.Parse(rawURL)
	if err != nil {
		return "", "", err
	}
	dir := path.Dir(u.Path)
	sums := *u
	sums.Path = path.Join(dir, "sha256sums.txt")
	sums.RawQuery = ""
	sig := *u
	sig.Path = path.Join(dir, "sha256sums.txt.sig")
	sig.RawQuery = ""
	return sums.String(), sig.String(), nil
}

// VerifyProjectGeoPayload verifies data against a signed manifest.
// Any malformation is an error (fail-closed).
func VerifyProjectGeoPayload(rawURL string, data, sums, sig []byte) error {
	return verifyProjectGeoPayloadWithKey(rawURL, data, sums, sig, projectGeoManifestPublicKeyBase64)
}

func verifyProjectGeoPayloadWithKey(rawURL string, data, sums, sig []byte, pubKeyB64 string) error {
	u, err := url.Parse(rawURL)
	if err != nil {
		return fmt.Errorf("geo url: %w", err)
	}
	name := path.Base(u.Path)
	key, err := base64.StdEncoding.DecodeString(pubKeyB64)
	if err != nil || len(key) != ed25519.PublicKeySize {
		return fmt.Errorf("geo manifest public key malformed")
	}
	if len(sig) != ed25519.SignatureSize ||
		!ed25519.Verify(ed25519.PublicKey(key), sums, sig) {
		return fmt.Errorf("geo manifest signature verification failed for %s", name)
	}
	want := ""
	for _, line := range strings.Split(string(sums), "\n") {
		parts := strings.Fields(line)
		if len(parts) == 2 && strings.TrimPrefix(parts[1], "*") == name {
			want = strings.ToLower(parts[0])
			break
		}
	}
	if len(want) != 64 {
		return fmt.Errorf("geo manifest has no digest entry for %s", name)
	}
	if _, err := hex.DecodeString(want); err != nil {
		return fmt.Errorf("geo manifest digest for %s is malformed", name)
	}
	sum := sha256.Sum256(data)
	if hex.EncodeToString(sum[:]) != want {
		return fmt.Errorf("geo payload digest mismatch for %s", name)
	}
	return nil
}

// VerifyGeoDownload is the caller-facing gate: project URLs must
// verify against their signed sibling manifest (fetched through
// fetch, which callers wire to their tunnel-required transport);
// custom URLs return signed=false with no error so the caller can
// log/label the unsigned source explicitly.
func VerifyGeoDownload(rawURL string, data []byte, fetch func(string) ([]byte, error)) (signed bool, err error) {
	if !IsProjectGeoURL(rawURL) {
		return false, nil
	}
	sumsURL, sigURL, err := GeoManifestURLs(rawURL)
	if err != nil {
		return false, err
	}
	sums, err := fetch(sumsURL)
	if err != nil {
		return false, fmt.Errorf("fetch geo manifest: %w", err)
	}
	sig, err := fetch(sigURL)
	if err != nil {
		return false, fmt.Errorf("fetch geo manifest signature: %w", err)
	}
	if err := VerifyProjectGeoPayload(rawURL, data, sums, sig); err != nil {
		return false, err
	}
	return true, nil
}
