package main

import (
	"context"
	"encoding/json"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"reflect"
	"strings"
	"sync/atomic"
	"testing"
	"unsafe"

	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	cProxy "github.com/metacubex/mihomo/constant"
	cp "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

// T461: a config reload must Close WireGuard outbounds it replaced.
// tunnel.UpdateProxies only swaps the lookup maps and closeIdleOutbounds
// only reaches IdleCloser adapters, so a replaced WG outbound kept its
// device (and its per-second dialer-proxy lookups) alive forever.

// --- fakes ---------------------------------------------------------------

type fakeSweepProxy struct {
	name   string
	typ    cProxy.AdapterType
	closed atomic.Int32
}

func (f *fakeSweepProxy) Name() string                { return f.name }
func (f *fakeSweepProxy) Type() cProxy.AdapterType    { return f.typ }
func (f *fakeSweepProxy) Addr() string                { return "127.0.0.1:1" }
func (f *fakeSweepProxy) SupportUDP() bool            { return true }
func (f *fakeSweepProxy) ProxyInfo() cProxy.ProxyInfo { return cProxy.ProxyInfo{} }
func (f *fakeSweepProxy) MarshalJSON() ([]byte, error) {
	return json.Marshal(map[string]string{"name": f.name})
}
func (f *fakeSweepProxy) DialContext(context.Context, *cProxy.Metadata) (cProxy.Conn, error) {
	return nil, errors.New("fake")
}
func (f *fakeSweepProxy) ListenPacketContext(context.Context, *cProxy.Metadata) (cProxy.PacketConn, error) {
	return nil, errors.New("fake")
}
func (f *fakeSweepProxy) SupportUOT() bool                           { return false }
func (f *fakeSweepProxy) IsL3Protocol(*cProxy.Metadata) bool         { return false }
func (f *fakeSweepProxy) Unwrap(*cProxy.Metadata, bool) cProxy.Proxy { return nil }
func (f *fakeSweepProxy) Close() error {
	f.closed.Add(1)
	return nil
}
func (f *fakeSweepProxy) Adapter() cProxy.ProxyAdapter { return f }
func (f *fakeSweepProxy) AliveForTestUrl(string) bool  { return true }
func (f *fakeSweepProxy) DelayHistory() []cProxy.DelayHistory {
	return nil
}
func (f *fakeSweepProxy) ExtraDelayHistories() map[string]cProxy.ProxyState { return nil }
func (f *fakeSweepProxy) LastDelayForTestUrl(string) uint16                 { return 0 }
func (f *fakeSweepProxy) URLTest(context.Context, string, utils.IntRanges[uint16]) (uint16, error) {
	return 0, nil
}

type fakeSweepProvider struct {
	name    string
	proxies []cProxy.Proxy
}

func (f *fakeSweepProvider) Name() string                { return f.name }
func (f *fakeSweepProvider) VehicleType() cp.VehicleType { return cp.Inline }
func (f *fakeSweepProvider) Type() cp.ProviderType       { return cp.Proxy }
func (f *fakeSweepProvider) Initial() error              { return nil }
func (f *fakeSweepProvider) Update() error               { return nil }
func (f *fakeSweepProvider) Proxies() []cProxy.Proxy     { return f.proxies }
func (f *fakeSweepProvider) Count() int                  { return len(f.proxies) }
func (f *fakeSweepProvider) Touch()                      {}
func (f *fakeSweepProvider) HealthCheck()                {}
func (f *fakeSweepProvider) Version() uint32             { return 0 }
func (f *fakeSweepProvider) HealthCheckURL() string      { return "" }
func (f *fakeSweepProvider) RegisterHealthCheckTask(string, utils.IntRanges[uint16], string, uint) {
}

// --- unit tests ----------------------------------------------------------

func TestCloseStaleStatefulOutbounds(t *testing.T) {
	wgGone := &fakeSweepProxy{name: "warp-gone", typ: cProxy.WireGuard}
	wgKept := &fakeSweepProxy{name: "warp-kept", typ: cProxy.WireGuard}
	wgReplacedOld := &fakeSweepProxy{name: "warp-replaced", typ: cProxy.WireGuard}
	wgReplacedNew := &fakeSweepProxy{name: "warp-replaced", typ: cProxy.WireGuard}
	ssGone := &fakeSweepProxy{name: "ss-gone", typ: cProxy.Shadowsocks}
	wgProviderGone := &fakeSweepProxy{name: "warp-prov-gone", typ: cProxy.WireGuard}
	wgProviderKept := &fakeSweepProxy{name: "warp-prov-kept", typ: cProxy.WireGuard}
	wgDup := &fakeSweepProxy{name: "warp-dup", typ: cProxy.WireGuard}
	masqueGone := &fakeSweepProxy{name: "masque-gone", typ: cProxy.Masque}
	tailscaleGone := &fakeSweepProxy{name: "tailscale-gone", typ: cProxy.Tailscale}
	hy2Gone := &fakeSweepProxy{name: "hy2-gone", typ: cProxy.Hysteria2}
	anytlsKept := &fakeSweepProxy{name: "anytls-kept", typ: cProxy.AnyTLS}

	oldProxies := map[string]cProxy.Proxy{
		"warp-gone":      wgGone,
		"warp-kept":      wgKept,
		"warp-replaced":  wgReplacedOld,
		"ss-gone":        ssGone,
		"warp-dup":       wgDup,
		"masque-gone":    masqueGone,
		"tailscale-gone": tailscaleGone,
		"hy2-gone":       hy2Gone,
		"anytls-kept":    anytlsKept,
	}
	oldProviders := map[string]cp.ProxyProvider{
		"old-provider": &fakeSweepProvider{name: "old-provider", proxies: []cProxy.Proxy{wgProviderGone, wgProviderKept, wgDup}},
	}
	newProxies := map[string]cProxy.Proxy{
		"warp-kept":     wgKept,
		"warp-replaced": wgReplacedNew,
		"anytls-kept":   anytlsKept,
	}
	newProviders := map[string]cp.ProxyProvider{
		"new-provider": &fakeSweepProvider{name: "new-provider", proxies: []cProxy.Proxy{wgProviderKept}},
	}

	closeStaleStatefulOutbounds(oldProxies, oldProviders, newProxies, newProviders)

	cases := []struct {
		name string
		p    *fakeSweepProxy
		want int32
	}{
		{"wg removed from map is closed", wgGone, 1},
		{"wg kept as same object is not closed", wgKept, 0},
		{"wg replaced by new object under same name is closed", wgReplacedOld, 1},
		{"replacement object itself is untouched", wgReplacedNew, 0},
		{"stateless removed outbound is not closed by this sweep", ssGone, 0},
		{"provider wg removed is closed", wgProviderGone, 1},
		{"provider wg kept as same object is not closed", wgProviderKept, 0},
		{"wg present in both old map and old provider closes exactly once", wgDup, 1},
		{"masque removed from map is closed", masqueGone, 1},
		{"tailscale removed from map is closed", tailscaleGone, 1},
		{"hysteria2 removed from map is closed", hy2Gone, 1},
		{"stateful kept as same object is not closed", anytlsKept, 0},
	}
	for _, c := range cases {
		if got := c.p.closed.Load(); got != c.want {
			t.Errorf("%s: Close called %d times, want %d", c.name, got, c.want)
		}
	}
}

// --- integration: setup A (with WG) -> setup B (without WG) -------------

const t461HelperEnv = "T461_WG_STALE_HELPER"

// Throwaway test keys (random 32-byte base64, generated for this fixture
// only; they belong to no account and guard nothing).
const t461ProfileA = `mixed-port: 7890
mode: rule
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver: [223.5.5.5]
proxies:
  - {name: "US node", type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}
  - name: "Cloudflare WARP"
    type: wireguard
    server: 162.159.192.1
    port: 2408
    ip: 172.16.0.2
    private-key: "OizZwGBIiiVEY4EnkgnshBVCJw9kwfIyFR/LDTZ+/nc="
    public-key: "tdnVOeo0X09Ax7fzUrbXy+r0Qa/F5v0zAw9RgmnI60I="
    allowed-ips: ['0.0.0.0/0']
    udp: true
    dialer-proxy: "美国"
proxy-groups:
  - {name: "美国", type: select, proxies: ["US node"]}
rules:
  - MATCH,美国
`

const t461ProfileB = `mixed-port: 7890
mode: rule
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-range: 198.18.0.1/16
  nameserver: [223.5.5.5]
proxies:
  - {name: "US node", type: ss, server: 127.0.0.1, port: 8388, cipher: aes-128-gcm, password: x}
proxy-groups:
  - {name: "美国", type: select, proxies: ["US node"]}
rules:
  - MATCH,美国
`

func t461WGRunCtx(t *testing.T, p cProxy.Proxy) context.Context {
	t.Helper()
	f := findFieldByName(reflect.ValueOf(p.Adapter()), "runCtx")
	if !f.IsValid() {
		t.Fatal("wireguard adapter has no runCtx field")
	}
	v := reflect.NewAt(f.Type(), unsafe.Pointer(f.UnsafeAddr())).Elem()
	ctx, ok := v.Interface().(context.Context)
	if !ok || ctx == nil {
		t.Fatal("runCtx is not a context.Context")
	}
	return ctx
}

func TestSetupConfigClosesReplacedWireGuard(t *testing.T) {
	if os.Getenv(t461HelperEnv) != "1" {
		cmd := exec.Command(
			os.Args[0],
			"-test.run", "^TestSetupConfigClosesReplacedWireGuard$",
			"-test.count=1", "-test.v",
		)
		cmd.Env = append(os.Environ(), t461HelperEnv+"=1")
		out, err := cmd.CombinedOutput()
		if err != nil {
			text := string(out)
			if len(text) > 4000 {
				text = text[len(text)-4000:]
			}
			t.Fatalf("wg stale-close helper failed: %v\n%s", err, text)
		}
		if !strings.Contains(string(out), "--- PASS: TestSetupConfigClosesReplacedWireGuard") {
			t.Fatalf("helper did not report PASS:\n%s", out)
		}
		return
	}

	previousHome := constant.Path.HomeDir()
	home := t.TempDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	write := func(file, content string) string {
		path := filepath.Join(home, file)
		if err := os.WriteFile(path, []byte(content), 0o644); err != nil {
			t.Fatal(err)
		}
		return path
	}

	if _, _, _, _, err := setupConfig(&SetupParams{ProfilePath: write("a.yaml", t461ProfileA), TestURL: "http://127.0.0.1/"}); err != nil {
		t.Fatalf("setup A failed: %v", err)
	}
	wg := tunnel.Proxies()["Cloudflare WARP"]
	if wg == nil {
		t.Fatal("config A did not install the Cloudflare WARP proxy")
	}
	runCtx := t461WGRunCtx(t, wg)
	if err := runCtx.Err(); err != nil {
		t.Fatalf("WG runCtx already canceled right after setup A: %v", err)
	}

	if _, _, _, _, err := setupConfig(&SetupParams{ProfilePath: write("b.yaml", t461ProfileB), TestURL: "http://127.0.0.1/"}); err != nil {
		t.Fatalf("setup B failed: %v", err)
	}
	if _, ok := tunnel.Proxies()["Cloudflare WARP"]; ok {
		t.Fatal("config B still lists Cloudflare WARP")
	}
	if err := runCtx.Err(); err == nil {
		t.Fatal("replaced WG outbound was not Closed: runCtx still live after setup B")
	}
}
