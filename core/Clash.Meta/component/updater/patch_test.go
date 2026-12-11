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
