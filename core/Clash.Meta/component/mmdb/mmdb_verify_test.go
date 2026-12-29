package mmdb

import (
	"os"
	"path/filepath"
	"testing"
)

// minimalMMDB mirrors the geodata package fixture: smallest valid
// MaxMind DB (one node, no data records).
func minimalMMDB() []byte {
	str := func(s string) []byte {
		return append([]byte{0x40 | byte(len(s))}, s...)
	}
	u16 := func(v byte) []byte { return []byte{0xa1, v} }
	u32 := func(v byte) []byte { return []byte{0xc1, v} }
	var meta []byte
	meta = append(meta, 0xe0|9)
	meta = append(meta, str("binary_format_major_version")...)
	meta = append(meta, u16(2)...)
	meta = append(meta, str("binary_format_minor_version")...)
	meta = append(meta, u16(0)...)
	meta = append(meta, str("build_epoch")...)
	meta = append(meta, u32(1)...)
	meta = append(meta, str("database_type")...)
	meta = append(meta, str("Meta-geoip0")...)
	meta = append(meta, str("description")...)
	meta = append(meta, 0xe1)
	meta = append(meta, str("en")...)
	meta = append(meta, str("test")...)
	meta = append(meta, str("ip_version")...)
	meta = append(meta, u16(4)...)
	meta = append(meta, str("languages")...)
	meta = append(meta, 0x01, 0x04)
	meta = append(meta, str("en")...)
	meta = append(meta, str("node_count")...)
	meta = append(meta, u32(1)...)
	meta = append(meta, str("record_size")...)
	meta = append(meta, u16(24)...)

	out := []byte{0, 0, 1, 0, 0, 1}
	out = append(out, make([]byte, 16)...)
	out = append(out, 0xab, 0xcd, 0xef)
	out = append(out, []byte("MaxMind.com")...)
	out = append(out, meta...)
	return out
}

func writeTemp(t *testing.T, data []byte) string {
	t.Helper()
	path := filepath.Join(t.TempDir(), "geoip.metadb")
	if err := os.WriteFile(path, data, 0o644); err != nil {
		t.Fatal(err)
	}
	return path
}

func TestVerifyValidMMDB(t *testing.T) {
	if !Verify(writeTemp(t, minimalMMDB())) {
		t.Fatal("Verify rejected a valid MMDB")
	}
}

func TestVerifyTruncatedMMDB(t *testing.T) {
	full := minimalMMDB()
	for _, cut := range []int{0, 6, len(full) / 2, len(full) - 1} {
		if Verify(writeTemp(t, full[:cut])) {
			t.Fatalf("Verify accepted MMDB truncated to %d bytes", cut)
		}
	}
	if Verify(writeTemp(t, []byte("not an mmdb at all"))) {
		t.Fatal("Verify accepted garbage")
	}
}

// A tree record pointing far past the data section opens fine
// (metadata parses) but must fail the lookup probe, so Init
// self-heals instead of IPInstance Fatalln on first use.
func TestVerifyCorruptTreeMMDB(t *testing.T) {
	data := minimalMMDB()
	data[0], data[1], data[2] = 0xff, 0xff, 0xff // left record -> bogus data pointer
	data[3], data[4], data[5] = 0xff, 0xff, 0xff
	if Verify(writeTemp(t, data)) {
		t.Fatal("Verify accepted MMDB with corrupt search tree")
	}
}
