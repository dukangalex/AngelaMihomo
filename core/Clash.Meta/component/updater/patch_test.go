package updater

import (
	"os"
	"path/filepath"
	"testing"
)

// T647 M1: a manual geo sync whose download is byte-identical
// must report unchanged and leave the file (and its mtime)
// alone instead of stamping "updated".
func TestGeoFileUnchanged(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "geo.dat")
	if err := os.WriteFile(path, []byte("generic-fixture"), 0o644); err != nil {
		t.Fatal(err)
	}
	if !geoFileUnchanged(path, []byte("generic-fixture")) {
		t.Fatal("identical bytes must read as unchanged")
	}
	if geoFileUnchanged(path, []byte("generic-fixture-v2")) {
		t.Fatal("different bytes must read as changed")
	}
	if geoFileUnchanged(filepath.Join(dir, "missing.dat"), []byte("x")) {
		t.Fatal("missing file must read as changed")
	}
}

// Geo installs are atomic renames: the target is replaced
// whole and no temp file is left beside it.
func TestSaveFileAtomicReplace(t *testing.T) {
	dir := t.TempDir()
	path := filepath.Join(dir, "geoip.metadb")
	if err := os.WriteFile(path, []byte("old"), 0o644); err != nil {
		t.Fatal(err)
	}
	if err := saveFile([]byte("new-bytes"), path); err != nil {
		t.Fatal(err)
	}
	data, err := os.ReadFile(path)
	if err != nil || string(data) != "new-bytes" {
		t.Fatalf("saved = %q err=%v", data, err)
	}
	entries, err := os.ReadDir(dir)
	if err != nil {
		t.Fatal(err)
	}
	if len(entries) != 1 {
		t.Fatalf("temp residue beside target: %v", entries)
	}
}
