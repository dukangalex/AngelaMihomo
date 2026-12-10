package http

import (
	"context"
	"net/http"
	"strings"
	"testing"
)

// T614: with WithTunnelRequired, a tunnel failure (no tunnel is
// initialized in this test binary) must surface as an explicit
// tunnel-required error instead of silently dialing direct.
func TestHttpRequestTunnelRequiredRefusesDirectFallback(t *testing.T) {
	_, err := HttpRequest(context.Background(), "http://127.0.0.1:1/geo", http.MethodGet, nil, nil, WithTunnelRequired())
	if err == nil {
		t.Fatal("expected an error when the tunnel is unavailable")
	}
	if !strings.Contains(err.Error(), "tunnel-required: direct fallback refused") {
		t.Fatalf("expected tunnel-required refusal, got: %v", err)
	}
}

// Without the option the upstream behavior is preserved: the request
// falls back to a direct dial, which here fails with a plain dial error
// (connection refused), not the tunnel-required refusal.
func TestHttpRequestDefaultStillFallsBack(t *testing.T) {
	_, err := HttpRequest(context.Background(), "http://127.0.0.1:1/geo", http.MethodGet, nil, nil)
	if err == nil {
		t.Fatal("expected a dial error for an unreachable address")
	}
	if strings.Contains(err.Error(), "tunnel-required") {
		t.Fatalf("default path must not claim tunnel-required, got: %v", err)
	}
}
