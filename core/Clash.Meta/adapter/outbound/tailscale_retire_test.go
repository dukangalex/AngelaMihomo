//go:build with_gvisor && !no_tailscale

package outbound

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/metacubex/tailscale/tsnet"
)

// Auth-key retirement: a spent key is recorded by hash in
// the state dir and withheld on the next start; a re-save
// newer than the retirement un-retires it. Fixtures are
// generic made-up keys.
func TestAuthKeyRetirement(t *testing.T) {
	dir := t.TempDir()
	key := "tskey-auth-example0000000000000000000000000000000000000"
	ts := &Tailscale{server: &tsnet.Server{AuthKey: key}}
	ts.option.AuthKey = key
	ts.option.StateDir = dir

	ts.retireAuthKey("test")
	if !ts.isAuthKeyRetired() {
		t.Fatal("key must read retired after retireAuthKey")
	}
	data, err := os.ReadFile(filepath.Join(dir, tailscaleRetiredKeyFile))
	if err != nil {
		t.Fatal(err)
	}
	if strings.Contains(string(data), key) {
		t.Fatal("retirement record must hold the hash, never the key")
	}

	// Next start with the same saved key: withheld.
	next := &Tailscale{server: &tsnet.Server{AuthKey: key}}
	next.option.AuthKey = key
	next.option.StateDir = dir
	next.applyAuthKeyRetirement()
	if next.server.AuthKey != "" || !next.isAuthKeyRetired() {
		t.Fatal("retired key must be withheld from tsnet")
	}

	// Re-saved after retirement: used again, record cleared.
	rec := readTailscaleRetiredKey(dir)
	resaved := &Tailscale{server: &tsnet.Server{AuthKey: key}}
	resaved.option.AuthKey = key
	resaved.option.StateDir = dir
	resaved.option.AuthKeySavedAt = rec.RetiredAt + 1
	resaved.applyAuthKeyRetirement()
	if resaved.server.AuthKey != key || resaved.isAuthKeyRetired() {
		t.Fatal("re-saved key must un-retire")
	}
	if readTailscaleRetiredKey(dir) != nil {
		t.Fatal("retirement record must be cleared on re-save")
	}

	// A different key is never withheld by another key's record.
	ts.retireAuthKey("test")
	other := &Tailscale{server: &tsnet.Server{AuthKey: "tskey-auth-other"}}
	other.option.AuthKey = "tskey-auth-other"
	other.option.StateDir = dir
	other.applyAuthKeyRetirement()
	if other.server.AuthKey == "" || other.isAuthKeyRetired() {
		t.Fatal("a different key must not be withheld")
	}
}

// Same-identity reuse is keyed by fingerprint: identical
// parameters match, any identity change does not.
func TestTailscaleFingerprint(t *testing.T) {
	base := TailscaleOption{Name: "Tailscale", Hostname: "device", StateDir: "/tmp/ts"}
	if tailscaleFingerprint(base) != tailscaleFingerprint(base) {
		t.Fatal("identical options must fingerprint equal")
	}
	changed := base
	changed.ExitNode = "exit.example.ts.net"
	if tailscaleFingerprint(base) == tailscaleFingerprint(changed) {
		t.Fatal("exit-node change must change the fingerprint")
	}
	changed = base
	changed.AuthKey = "tskey-auth-example"
	if tailscaleFingerprint(base) == tailscaleFingerprint(changed) {
		t.Fatal("auth-key change must change the fingerprint")
	}
}

// Reuse refcount: a replaced wrapper's Close must not kill
// the backend while another ref holds it; forceClose drains.
func TestTailscaleCloseRefcount(t *testing.T) {
	ts := &Tailscale{refs: 2}
	ts.option.StateDir = t.TempDir()
	if err := ts.Close(); err != nil {
		t.Fatal(err)
	}
	ts.refsMu.Lock()
	closed := ts.closed
	ts.refsMu.Unlock()
	if closed {
		t.Fatal("backend closed while a ref remained")
	}
	ts.forceClose()
	ts.refsMu.Lock()
	closed = ts.closed
	ts.refsMu.Unlock()
	if !closed {
		t.Fatal("forceClose must drain the backend")
	}
}
