package outbound

import (
	"context"
	"net"
	"net/netip"
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"
)

// 2027-01-02: GeoIP(cn) pinned a single IPv6 literal that timed
// out; the host's IPv4 must be tried without waiting out the
// full dial timeout.
func TestDirectFallsBackToOtherFamily(t *testing.T) {
	ln, err := net.Listen("tcp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	go func() {
		for {
			conn, err := ln.Accept()
			if err != nil {
				return
			}
			_ = conn.Close()
		}
	}()
	port := uint16(ln.Addr().(*net.TCPAddr).Port)
	metadata := &C.Metadata{
		Host:    "localhost",
		DstIP:   netip.MustParseAddr("::1"),
		DstPort: port,
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	start := time.Now()
	conn, err := dialDirectWithFamilyFallback(ctx, metadata, nil)
	if err != nil {
		t.Fatalf("other-family fallback must connect: %v", err)
	}
	_ = conn.Close()
	if elapsed := time.Since(start); elapsed > 4*time.Second {
		t.Fatalf("fallback took %v, must not wait out the dial timeout", elapsed)
	}
}
