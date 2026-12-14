package main

import (
	"bytes"
	"compress/flate"
	"compress/gzip"
	"compress/zlib"
	"crypto/sha256"
	"encoding/hex"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/age"
)

func TestPatchYamlTabs(t *testing.T) {
	plain := []byte("proxies:\n  - name: a\n    short-id: 0123abcd\n")
	if got := patchYamlTabs(plain); &got[0] != &plain[0] {
		t.Fatal("content without tabs was copied")
	}
	cases := map[string]string{
		"proxies:\n\t- name: \"a\tb\"\n \t  server: x\n": "proxies:\n  - name: \"a\tb\"\n     server: x\n",
		"a\r\tb \tc  \td":                                "a\r  b   c    d",
		"\t\n\t":                                         "  \n  ",
		"key: a\tb":                                      "key: a\tb",
	}
	for input, want := range cases {
		if got := string(patchYamlTabs([]byte(input))); got != want {
			t.Errorf("%q: got %q, want %q", input, got, want)
		}
	}
}

func TestPatchGeodataMode(t *testing.T) {
	cases := map[string]string{
		"geodata-mode: true\nmode: rule\n":       "geodata-mode: false\nmode: rule\n",
		"GEODATA-MODE : 'TRUE' # c\r\nx: y":      "GEODATA-MODE : false # c\r\nx: y",
		"a: b\n\n  geodata-mode:\n  \"true\"\n":  "a: b\n\n  geodata-mode:\n  false\n",
		"geodata-mode: false\n":                  "geodata-mode: false\n",
		"x geodata-mode: true\n":                 "x geodata-mode: true\n",
		"geodata-mode: true\rgeodata-mode: true": "geodata-mode: false\rgeodata-mode: false",
	}
	for input, want := range cases {
		if got := string(patchGeodataMode([]byte(input))); got != want {
			t.Errorf("%q: got %q, want %q", input, got, want)
		}
	}
}

func compress(t *testing.T, kind string, data []byte) []byte {
	t.Helper()
	var buffer bytes.Buffer
	var writer interface {
		Write([]byte) (int, error)
		Close() error
	}
	switch kind {
	case "gzip":
		writer = gzip.NewWriter(&buffer)
	case "zlib":
		writer = zlib.NewWriter(&buffer)
	default:
		writer, _ = flate.NewWriter(&buffer, flate.DefaultCompression)
	}
	if _, err := writer.Write(data); err != nil {
		t.Fatal(err)
	}
	if err := writer.Close(); err != nil {
		t.Fatal(err)
	}
	return buffer.Bytes()
}

func TestDecompressProfile(t *testing.T) {
	content := []byte("proxies: []\n")
	gzipped := compress(t, "gzip", content)
	cases := []struct {
		name      string
		data      []byte
		encodings []string
		want      []byte
	}{
		{"gzip header", gzipped, []string{"GZIP"}, content},
		{"gzip magic only", gzipped, nil, content},
		{"double gzip", compress(t, "gzip", gzipped), []string{"gzip"}, content},
		{"zlib deflate", compress(t, "zlib", content), []string{"deflate"}, content},
		{"raw deflate", compress(t, "raw", content), []string{"x, Deflate"}, content},
		{"gzip header on plain text", content, []string{"gzip"}, content},
		{"broken deflate", []byte("not deflate"), []string{"deflate"}, []byte("not deflate")},
		{"broken gzip", append([]byte{0x1f, 0x8b}, "xx"...), nil, append([]byte{0x1f, 0x8b}, "xx"...)},
	}
	for _, c := range cases {
		if got := decompressProfile(c.data, c.encodings); !bytes.Equal(got, c.want) {
			t.Errorf("%s: got %q", c.name, got)
		}
	}
}

func importProfileForTest(t *testing.T, params ImportProfileParams, data []byte) string {
	t.Helper()
	source := filepath.Join(t.TempDir(), "source")
	if err := os.WriteFile(source, data, 0o600); err != nil {
		t.Fatal(err)
	}
	params.Source = source
	return handleImportProfile(&params)
}

func TestImportProfileKeepsUnchangedFile(t *testing.T) {
	output := filepath.Join(t.TempDir(), "profiles", "p.yaml")
	params := ImportProfileParams{Output: output}
	first := []byte("proxies: []\n")
	if message := importProfileForTest(t, params, first); message != "" {
		t.Fatal(message)
	}
	stamp := time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC)
	if err := os.Chtimes(output, stamp, stamp); err != nil {
		t.Fatal(err)
	}
	if message := importProfileForTest(t, params, first); message != "" {
		t.Fatal(message)
	}
	if info, _ := os.Stat(output); !info.ModTime().Equal(stamp) {
		t.Fatalf("unchanged content rewrote the file: %v", info.ModTime())
	}
	// T146: the changed-content step uses a valid document; the previous
	// tab-indented variant is not valid YAML after tab patching and is now
	// rejected by the unvalidated-update gate (see
	// TestImportProfileUnvalidatedUpdateKeepsWorkingFile).
	if message := importProfileForTest(t, params, []byte("proxies: []\nrules: []\n")); message != "" {
		t.Fatal(message)
	}
	if data, _ := os.ReadFile(output); string(data) != "proxies: []\nrules: []\n" {
		t.Fatalf("content = %q", data)
	}
	if matches, _ := filepath.Glob(output + ".*.tmp"); len(matches) != 0 {
		t.Fatalf("temp files left: %v", matches)
	}
}

func TestImportProfileSkipsValidationForUnchangedFile(t *testing.T) {
	output := filepath.Join(t.TempDir(), "profiles", "p.yaml")
	content := []byte("proxies: []\n")
	if message := importProfileForTest(t, ImportProfileParams{Output: output}, content); message != "" {
		t.Fatal(message)
	}
	stamp := time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC)
	if err := os.Chtimes(output, stamp, stamp); err != nil {
		t.Fatal(err)
	}
	params := ImportProfileParams{Output: output, Validate: true, Setup: &SetupParams{ProfilePath: "missing"}}
	if message := importProfileForTest(t, params, content); message != "" {
		t.Fatalf("unchanged content should not be validated again: %s", message)
	}
	if info, _ := os.Stat(output); !info.ModTime().Equal(stamp) {
		t.Fatalf("unchanged content rewrote the file: %v", info.ModTime())
	}
}

// T146: an unvalidated update (validate=false, the auto-update path) must
// not replace a working profile file with content the core rejects; the
// previous file stays and the update reports failure. Valid replacement
// content still lands, and a first-time unvalidated import is unchanged.
func TestImportProfileUnvalidatedUpdateKeepsWorkingFile(t *testing.T) {
	output := filepath.Join(t.TempDir(), "profiles", "p.yaml")
	good := []byte("proxies: []\nrules:\n  - MATCH,DIRECT\n")
	if message := importProfileForTest(t, ImportProfileParams{Output: output}, good); message != "" {
		t.Fatal(message)
	}
	broken := []byte("proxies:\n  - {name: A, type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}\n  - {name: A, type: ss, server: 127.0.0.1, port: 8389, cipher: aes-128-gcm, password: x}\nrules:\n  - MATCH,DIRECT\n")
	message := importProfileForTest(t, ImportProfileParams{Output: output, Validate: false}, broken)
	if message == "" {
		t.Fatal("core-rejected replacement content was accepted")
	}
	if data, _ := os.ReadFile(output); string(data) != string(good) {
		t.Fatalf("working profile was replaced: %q", data)
	}
	replacement := []byte("proxies: []\nrules:\n  - MATCH,REJECT\n")
	if message := importProfileForTest(t, ImportProfileParams{Output: output, Validate: false}, replacement); message != "" {
		t.Fatalf("valid replacement rejected: %s", message)
	}
	if data, _ := os.ReadFile(output); string(data) != string(replacement) {
		t.Fatalf("replacement not stored: %q", data)
	}
}

func TestImportProfileRejectsInvalidInput(t *testing.T) {
	output := filepath.Join(t.TempDir(), "p.yaml")
	if message := importProfileForTest(t, ImportProfileParams{Output: output}, []byte{'a', 0xff}); message != errInvalidProfileEncoding.Error() {
		t.Fatalf("message = %q", message)
	}
	if message := importProfileForTest(t, ImportProfileParams{Output: output, Validate: true}, []byte("proxies: [")); message == "" {
		t.Fatal("broken yaml passed validation")
	}
	if _, err := os.Stat(output); !os.IsNotExist(err) {
		t.Fatal("rejected profile was written")
	}
	if message := handleImportProfile(&ImportProfileParams{Source: filepath.Join(t.TempDir(), "missing"), Output: output}); message == "" {
		t.Fatal("missing source accepted")
	}
}

// T282: a first-time import that skips full validation (Validate=false, no
// existing file) still passes the minimal shape gate: response garbage and
// empty bodies are rejected with a reason instead of being stored, while a
// minimal valid mapping imports as before.
func TestImportProfileFirstImportShapeGate(t *testing.T) {
	dir := t.TempDir()
	garbage := map[string][]byte{
		"html":  []byte("<html><body>502 Bad Gateway</body></html>"),
		"empty": {},
		"blank": []byte("  \n\n"),
		"text":  []byte("subscription expired, renew now"),
		"list":  []byte("- just\n- a\n- list\n"),
	}
	for name, content := range garbage {
		output := filepath.Join(dir, name+".yaml")
		if message := importProfileForTest(t, ImportProfileParams{Output: output}, content); message == "" {
			t.Errorf("%s: garbage first import accepted", name)
		}
		if _, err := os.Stat(output); !os.IsNotExist(err) {
			t.Errorf("%s: rejected content was written", name)
		}
	}
	output := filepath.Join(dir, "ok.yaml")
	if message := importProfileForTest(t, ImportProfileParams{Output: output}, []byte("proxies: []\n")); message != "" {
		t.Fatalf("valid first import rejected: %s", message)
	}
}

// T282: import source/output paths are confined to the core home and temp
// roots; anything outside is rejected before any file is read or written.
func TestImportProfileRejectsPathsOutsideRoots(t *testing.T) {
	outside := filepath.Join(filepath.Dir(os.TempDir()), "am-import-outside-roots", "p.yaml")
	output := filepath.Join(t.TempDir(), "p.yaml")
	if message := handleImportProfile(&ImportProfileParams{Source: outside, Output: output}); !strings.Contains(message, "import source rejected") {
		t.Fatalf("outside source: message = %q", message)
	}
	source := filepath.Join(t.TempDir(), "source")
	if err := os.WriteFile(source, []byte("proxies: []\n"), 0o600); err != nil {
		t.Fatal(err)
	}
	if message := handleImportProfile(&ImportProfileParams{Source: source, Output: outside}); !strings.Contains(message, "import output rejected") {
		t.Fatalf("outside output: message = %q", message)
	}
	escape := filepath.Join(os.TempDir(), "..", "am-import-escape", "p.yaml")
	if message := handleImportProfile(&ImportProfileParams{Source: escape, Output: output}); !strings.Contains(message, "import source rejected") {
		t.Fatalf("escaping source: message = %q", message)
	}
}

func TestImportProfileDecryptsAndDecompresses(t *testing.T) {
	secretKey, publicKey, err := age.GenX25519KeyPair()
	if err != nil {
		t.Fatal(err)
	}
	encrypted, err := age.EncryptBytes([]byte("mode: rule\n\tproxies: []\n"), publicKey)
	if err != nil {
		t.Fatal(err)
	}
	output := filepath.Join(t.TempDir(), "p.yaml")
	params := ImportProfileParams{Output: output, Decompress: true, Encodings: []string{"gzip"}, AgeSecretKey: secretKey}
	if message := importProfileForTest(t, params, compress(t, "gzip", encrypted)); message != "" {
		t.Fatal(message)
	}
	if data, _ := os.ReadFile(output); string(data) != "mode: rule\n  proxies: []\n" {
		t.Fatalf("content = %q", data)
	}
	params.AgeSecretKey = "AGE-SECRET-KEY-1INVALID"
	if message := importProfileForTest(t, params, compress(t, "gzip", []byte("mode: global\n"))); message != "" {
		t.Fatal(message)
	}
	if data, _ := os.ReadFile(output); string(data) != "mode: global\n" {
		t.Fatalf("undecryptable content = %q", data)
	}
}

// The stored profile is encrypted at rest, so an unchanged sync
// cannot be recognized by comparing the download with the stored
// file's bytes. The app passes the stored plaintext's hash; a
// matching normalized download must skip validation and the
// rewrite entirely.
func TestImportProfileUnchangedHashSkipsValidationAndRewrite(t *testing.T) {
	dir := t.TempDir()
	output := filepath.Join(dir, "p.yaml")
	// At-rest form: opaque ciphertext, never equal to plaintext.
	stored := []byte("ENC2~Z2VuZXJpYy1maXh0dXJl")
	if err := os.WriteFile(output, stored, 0o600); err != nil {
		t.Fatal(err)
	}
	stamp := time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC)
	if err := os.Chtimes(output, stamp, stamp); err != nil {
		t.Fatal(err)
	}
	// Content the full parser would reject: if validation ran,
	// this import would fail, so success proves the skip. It is
	// byte-identical to the stored plaintext by construction of
	// the hash, which is the only case the skip may fire in.
	content := []byte("proxies: [")
	sum := sha256.Sum256(content)
	params := ImportProfileParams{
		Output:                output,
		Validate:              true,
		PreviousContentSHA256: hex.EncodeToString(sum[:]),
	}
	if message := importProfileForTest(t, params, content); message != "" {
		t.Fatalf("unchanged import: %q", message)
	}
	if info, _ := os.Stat(output); !info.ModTime().Equal(stamp) {
		t.Fatalf("unchanged import rewrote the file: %v", info.ModTime())
	}
	if data, _ := os.ReadFile(output); !bytes.Equal(data, stored) {
		t.Fatalf("unchanged import replaced stored content: %q", data)
	}

	// A changed download must not ride the skip: validation runs
	// and the stored file survives the rejection.
	if message := importProfileForTest(t, params, []byte("proxies: []\n")); message != "" {
		t.Fatalf("changed valid import: %q", message)
	}
	if data, _ := os.ReadFile(output); string(data) != "proxies: []\n" {
		t.Fatalf("changed import content = %q", data)
	}
}
