package listener

import (
	"strings"
	"testing"

	C "github.com/metacubex/mihomo/constant"
	LC "github.com/metacubex/mihomo/listener/config"
	"github.com/metacubex/mihomo/tunnel"
)

// T630 M7: StopListener must forget LastTunConf. Before the fix a
// stop kept the enabled config, so the next ReCreateTun with the
// same config matched Equal with tunLister == nil and returned
// success without recreating — TUN silently never came back.
func TestStopListenerClearsLastTunConf(t *testing.T) {
	tunMux.Lock()
	LastTunConf = LC.Tun{Enable: true, Device: "utun-test"}
	tunLister = nil
	tunMux.Unlock()

	StopListener()

	tunMux.Lock()
	defer tunMux.Unlock()
	if LastTunConf.Enable || LastTunConf.Device != "" {
		t.Fatalf("LastTunConf not cleared by StopListener: %+v", LastTunConf)
	}
	if lastTunErr != nil {
		t.Fatalf("lastTunErr not cleared by StopListener: %v", lastTunErr)
	}
}

// T630 C7: a TUN creation failure must be returned, recorded, and
// leave TunRunning false with LastTunConf disabled (so a retry with
// the same enabled config attempts creation again instead of
// matching Equal). An invalid stack makes sing_tun.New fail before
// any privilege is needed.
func TestReCreateTunFailureIsVisible(t *testing.T) {
	StopListener()
	defer StopListener()

	// An invalid dns-mode is rejected by sing-tun validation before
	// any device is created, on every platform and privilege level.
	conf := LC.Tun{
		Enable:  true,
		Stack:   C.TunSystem,
		DNSMode: "not-a-dns-mode",
	}
	err := ReCreateTun(conf, tunnel.Tunnel)
	if err == nil {
		t.Fatal("ReCreateTun with an invalid dns-mode returned nil error")
	}
	if !strings.Contains(err.Error(), "tun start failed") {
		t.Fatalf("error does not name the TUN failure: %v", err)
	}
	if TunRunning() {
		t.Fatal("TunRunning reports true after a failed creation")
	}
	if LastTunError() == nil {
		t.Fatal("LastTunError not recorded after a failed creation")
	}
	tunMux.Lock()
	recorded := LastTunConf
	tunMux.Unlock()
	if recorded.Enable {
		t.Fatalf("LastTunConf still enabled after failure: %+v", recorded)
	}

	// Retry with the same enabled config must attempt creation
	// again (and fail again here), not match Equal and succeed.
	if err := ReCreateTun(conf, tunnel.Tunnel); err == nil {
		t.Fatal("retry with same config silently succeeded without a TUN")
	}

	// Disabling is a clean success and clears the recorded error.
	if err := ReCreateTun(LC.Tun{Enable: false}, tunnel.Tunnel); err != nil {
		t.Fatalf("disabling TUN returned error: %v", err)
	}
	if LastTunError() != nil {
		t.Fatalf("LastTunError not cleared by disable: %v", LastTunError())
	}
	if TunRunning() {
		t.Fatal("TunRunning reports true while TUN is disabled")
	}
}
