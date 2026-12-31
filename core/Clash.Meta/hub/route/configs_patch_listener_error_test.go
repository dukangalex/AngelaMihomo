package route

import (
	"fmt"
	"net"
	"strings"
	"testing"

	"github.com/metacubex/http/httptest"
	"github.com/metacubex/mihomo/listener"
)

// T712 #799: PATCH /configs onto an occupied port must fail
// visibly instead of answering 204 with nothing listening.
func TestPatchConfigsListenerFailureIsNot204(t *testing.T) {
	old := embedMode
	SetEmbedMode(false)
	defer SetEmbedMode(old)
	listener.StopListener()
	defer listener.StopListener()

	block, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer block.Close()
	port := block.Addr().(*net.TCPAddr).Port

	body := fmt.Sprintf(`{"port":%d}`, port)
	req := httptest.NewRequest("PATCH", "/", strings.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	rec := httptest.NewRecorder()
	configRouter().ServeHTTP(rec, req)
	if rec.Code == 204 {
		t.Fatalf("PATCH onto occupied port answered 204, body=%s", rec.Body.String())
	}
	if !strings.Contains(rec.Body.String(), "message") {
		t.Fatalf("PATCH failure body carries no message: %s", rec.Body.String())
	}

	// A PATCH that can bind still succeeds with 204.
	block.Close()
	req = httptest.NewRequest("PATCH", "/", strings.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	rec = httptest.NewRecorder()
	configRouter().ServeHTTP(rec, req)
	if rec.Code != 204 {
		t.Fatalf("PATCH onto free port status = %d, body=%s", rec.Code, rec.Body.String())
	}
	if got := listener.GetPorts().Port; got != port {
		t.Fatalf("PATCH left HTTP port at %d, want %d", got, port)
	}
}
