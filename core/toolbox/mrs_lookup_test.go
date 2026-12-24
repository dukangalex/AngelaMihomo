package toolbox

import (
	"bytes"
	"context"
	"os"
	"path/filepath"
	"runtime"
	"testing"

	"github.com/klauspost/compress/zstd"
)

func TestMrsBundleScanReal(t *testing.T) {
	if os.Getenv("MRS_REAL") == "" {
		t.Skip("set MRS_REAL=1")
	}
	bundle := filepath.Join("..", "..", "assets", "data", "BundleMRS.7z")
	dir := filepath.Join(os.Getenv("MRS_DIR"), "mrs")
	version, err := mrsBundleVersion(bundle)
	if err != nil {
		t.Fatal(err)
	}
	if err := extractMrsBundle(bundle, dir, version); err != nil {
		t.Fatal(err)
	}
	files, err := listMrsFiles(dir)
	if err != nil {
		t.Fatal(err)
	}
	var total int64
	for _, f := range files {
		if info, err := os.Stat(f.path); err == nil {
			total += info.Size()
		}
	}
	t.Logf("files=%d extractedMB=%.1f", len(files), float64(total)/1048576)
	var before, after runtime.MemStats
	runtime.GC()
	runtime.ReadMemStats(&before)
	result := lookupMrs(context.Background(), files, "example.com", false)
	runtime.ReadMemStats(&after)
	t.Logf("matches=%d elapsed=%.0fms heapMB=%.1f sysMB=%.1f", len(result.Matches), result.Elapsed,
		float64(after.HeapAlloc)/1048576, float64(after.Sys)/1048576)
	if result.Error != "" {
		t.Fatalf("lookup error %s", result.Error)
	}
}

// Regression: asn/*.mrs IPCIDR payloads were parsed as domain
// tries (path kind hint) and panicked makeslice len out of
// range, crashing the app on MRS lookup. Behavior byte wins;
// corrupt payloads error instead of panicking.
func TestReadMrsMatcherBehaviorByteAndCorrupt(t *testing.T) {
	corrupt := []byte{'M', 'R', 'S', 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff, 0xff, 0xff}
	if _, _, _, err := readMrsMatcher(bytes.NewReader(corrupt), mrsKindGeosite); err == nil {
		t.Fatal("corrupt payload must error, not panic or succeed")
	}
	asn := filepath.Join(os.Getenv("MRS_DIR"), "mrs", "asn")
	entries, err := os.ReadDir(asn)
	if err != nil || len(entries) == 0 {
		t.Skip("no extracted asn bundle")
	}
	handle, err := os.Open(filepath.Join(asn, entries[0].Name()))
	if err != nil {
		t.Fatal(err)
	}
	defer handle.Close()
	decoder, err := zstd.NewReader(handle)
	if err != nil {
		t.Fatal(err)
	}
	defer decoder.Close()
	_, _, kind, err := readMrsMatcher(decoder, mrsKindGeosite)
	if err != nil {
		t.Fatal(err)
	}
	if kind != mrsKindGeoip {
		t.Fatalf("asn payload kind = %s, want geoip", kind)
	}
}
