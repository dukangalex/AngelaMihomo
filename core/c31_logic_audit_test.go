package main

import (
	"strings"
	"testing"
)

// c31 audit: the runtime-config preview must not carry
// credentials in clear (only Tailscale keys were masked).
func TestRuntimePreviewRedactsCredentials(t *testing.T) {
	profile := "mixed-port: 7890\n" +
		"secret: <redacted>\n" +
		"authentication:\n  - user:pass\n" +
		"proxies:\n" +
		"  - name: A\n    type: ss\n    server: a.example.com\n    port: 8388\n    cipher: aes-128-gcm\n    password: <redacted>\n" +
		"  - name: B\n    type: wireguard\n    server: b.example.com\n    port: 51820\n    private-key: <redacted>\n    public-key: PUBKEYOK\n" +
		"proxy-providers:\n  p:\n    type: http\n    url: https://sub.example.com/token-path?token=abc\n" +
		"rules:\n  - MATCH,DIRECT\n"
	out := runtimeConfigFor(t, "preview.yaml", profile, nil)
	for _, leaked := range []string{
		"topsecret", "user:pass", "nodepass", "WGPRIVATE", "token-path", "token=abc",
	} {
		if strings.Contains(out, leaked) {
			t.Fatalf("preview leaks %q:\n%s", leaked, out)
		}
	}
	// Structure stays diagnosable.
	for _, kept := range []string{"a.example.com", "8388", "PUBKEYOK", "MATCH,DIRECT"} {
		if !strings.Contains(out, kept) {
			t.Fatalf("preview lost %q:\n%s", kept, out)
		}
	}
}
