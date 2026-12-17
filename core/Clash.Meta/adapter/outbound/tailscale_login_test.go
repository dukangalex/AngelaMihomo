//go:build with_gvisor && !no_tailscale

package outbound

import (
	"strings"
	"testing"
	"time"
)

// The login-request discipline that fixes the 2026-12-17
// livelock: status polls must not cancel the in-flight
// registration, and a saved auth key signs in first.
func TestShouldRequestLogin(t *testing.T) {
	start := time.Unix(1_700_000_000, 0)

	keyless := &Tailscale{startedAt: start}
	if !keyless.shouldRequestLogin(start.Add(time.Second)) {
		t.Fatal("keyless: first request must go out immediately")
	}
	if keyless.shouldRequestLogin(start.Add(3 * time.Second)) {
		t.Fatal("keyless: poll inside throttle window must not re-request")
	}
	if !keyless.shouldRequestLogin(start.Add(tailscaleLoginThrottle + time.Second)) {
		t.Fatal("keyless: request after throttle window must go out")
	}

	keyed := &Tailscale{startedAt: start}
	keyed.option.AuthKey = "tskey-auth-example"
	if keyed.shouldRequestLogin(start.Add(10 * time.Second)) {
		t.Fatal("keyed: auth key window must not be cancelled by interactive login")
	}
	if !keyed.shouldRequestLogin(start.Add(tailscaleAuthKeyWindow + time.Second)) {
		t.Fatal("keyed: after key window, interactive link must be requested")
	}
	if keyed.shouldRequestLogin(start.Add(tailscaleAuthKeyWindow + 3*time.Second)) {
		t.Fatal("keyed: throttle applies after the key window too")
	}
}

func TestRedactTailscaleLogLine(t *testing.T) {
	line := "register failed for user@example.com node host.tailnet-name.ts.net ip 100.64.1.2 key tskey-auth-abc123 url https://login.example.com/a/secret hex 0123456789abcdef0123456789abcdef"
	got := redactTailscaleLogLine(line)
	for _, leak := range []string{"user@example.com", "ts.net", "100.64.1.2", "tskey-auth-abc123", "login.example.com", "0123456789abcdef"} {
		if strings.Contains(got, leak) {
			t.Fatalf("redacted line leaks %q: %s", leak, got)
		}
	}
	if !strings.Contains(got, "register failed") {
		t.Fatalf("redaction ate the failure wording: %s", got)
	}
}

func TestTailscaleDialClass(t *testing.T) {
	cases := map[string]string{
		"controlplane.tailscale.com:443": "control",
		"derp1.tailscale.com:443":        "derp",
		"log.tailscale.com:443":          "logtail",
		"192.0.2.1:41641":                "ip",
		"example.org:443":                "other",
	}
	for address, want := range cases {
		if got := tailscaleDialClass(address); got != want {
			t.Errorf("class(%q) = %q, want %q", address, got, want)
		}
	}
}
