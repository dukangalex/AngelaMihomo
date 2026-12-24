package xhttp

import (
	"context"
	"errors"
	"io"
	"net"
	"testing"
	"time"

	"github.com/metacubex/http"
	"github.com/metacubex/http/httptest"
	"github.com/metacubex/tls"
	"github.com/stretchr/testify/require"
)

// Synthetic endpoint that only speaks one xhttp mode and
// echoes whatever stream reaches its handler. A packet-up
// upload against a stream-mode endpoint is rejected with a
// bad status, exactly like the real 400 in the field report.
func startModeOnlyEchoServer(t *testing.T, mode string) string {
	t.Helper()
	handler, err := NewServerHandler(ServerOption{
		Config: Config{Path: "/xhttp", Mode: mode},
		ConnHandler: func(conn net.Conn) {
			_, _ = io.Copy(conn, conn)
			_ = conn.Close()
		},
	})
	require.NoError(t, err)
	server := httptest.NewTLSServer(handler)
	t.Cleanup(server.Close)
	return server.Listener.Addr().String()
}

func newModeTestClient(t *testing.T, addr string, mode string) *Client {
	t.Helper()
	makeTransport := func() http.RoundTripper {
		return &http.Transport{
			DialContext: func(ctx context.Context, network, _ string) (net.Conn, error) {
				var dialer net.Dialer
				return dialer.DialContext(ctx, "tcp", addr)
			},
			TLSClientConfig: &tls.Config{
				InsecureSkipVerify: true, // synthetic test server
				NextProtos:         []string{"http/1.1"},
			},
			ForceAttemptHTTP2: false,
		}
	}
	client, err := NewClient(
		&Config{Host: "example.com", Path: "/xhttp", Mode: mode},
		makeTransport, nil, false)
	require.NoError(t, err)
	t.Cleanup(func() { _ = client.Close() })
	return client
}

func echoRoundTrip(t *testing.T, conn net.Conn, payload string) {
	t.Helper()
	require.NoError(t, conn.SetDeadline(time.Now().Add(10*time.Second)))
	_, err := conn.Write([]byte(payload))
	require.NoError(t, err)
	buf := make([]byte, len(payload))
	_, err = io.ReadFull(conn, buf)
	require.NoError(t, err)
	require.Equal(t, payload, string(buf))
}

// mode=auto guesses packet-up; a stream-up-only endpoint
// rejects the upload, and the same connection must recover
// in stream-up and remember it for the next dial.
func TestAutoFallbackPacketUpRejectedStreamUpEcho(t *testing.T) {
	addr := startModeOnlyEchoServer(t, "stream-up")
	client := newModeTestClient(t, addr, "auto")

	conn, err := client.Dial(context.Background())
	require.NoError(t, err)
	echoRoundTrip(t, conn, "wg-handshake")
	require.NoError(t, conn.Close())
	require.Equal(t, "stream-up", client.learnedMode)

	// Next dial starts from the learned mode and still works.
	conn, err = client.Dial(context.Background())
	require.NoError(t, err)
	echoRoundTrip(t, conn, "second-dial")
	require.NoError(t, conn.Close())
}

// A stream-one-only endpoint rejects both packet-up and
// stream-up shapes; the fallback chain must reach stream-one
// with the unproven bytes replayed.
func TestAutoFallbackReachesStreamOne(t *testing.T) {
	addr := startModeOnlyEchoServer(t, "stream-one")
	client := newModeTestClient(t, addr, "auto")

	conn, err := client.Dial(context.Background())
	require.NoError(t, err)
	echoRoundTrip(t, conn, "stream-one-please")
	require.NoError(t, conn.Close())
	require.Equal(t, "stream-one", client.learnedMode)
}

// An explicitly configured packet-up mode is the node's
// contract: no fallback, and the rejection surfaces on the
// first write instead of hiding behind the flush timer.
func TestExplicitPacketUpSurfacesRejectionOnFirstWrite(t *testing.T) {
	addr := startModeOnlyEchoServer(t, "stream-up")
	client := newModeTestClient(t, addr, "packet-up")

	conn, err := client.Dial(context.Background())
	require.NoError(t, err)
	defer conn.Close()
	require.NoError(t, conn.SetDeadline(time.Now().Add(10*time.Second)))
	_, err = conn.Write([]byte("wg-handshake"))
	require.Error(t, err)
	require.Contains(t, err.Error(), "packet-up bad status")
	require.Empty(t, client.learnedMode)
}

func TestIsXhttpModeRejected(t *testing.T) {
	for _, text := range []string{
		"xhttp packet-up bad status: 400 Bad Request",
		"xhttp packet-up download bad status: 403 Forbidden",
		"xhttp stream-up upload bad status: 404 Not Found",
		"read packet: http2: response body closed",
	} {
		require.True(t, isXhttpModeRejected(errors.New(text)), text)
	}
	for _, text := range []string{
		"i/o timeout",
		"context deadline exceeded",
		"dial tcp: operation was canceled",
	} {
		require.False(t, isXhttpModeRejected(errors.New(text)), text)
	}
}
