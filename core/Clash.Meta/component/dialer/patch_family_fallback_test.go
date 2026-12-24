package dialer

import (
	"context"
	"errors"
	"net"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
)

// Synthetic reproduction: an IPv6-only request (ip-version: ipv6)
// to an IPv4 literal used to fail outright with "ip version
// error". It must fall back to the literal's family and connect.
func TestDialContextFamilyFallbackToIPv4Literal(t *testing.T) {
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
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, err := DialContext(ctx, "tcp", ln.Addr().String(), WithOnlySingleStack(false))
	if err != nil {
		t.Fatalf("ipv6-only dial to ipv4 literal must fall back: %v", err)
	}
	_ = conn.Close()
}

func TestDialContextFamilyFallbackToIPv6Literal(t *testing.T) {
	ln, err := net.Listen("tcp6", "[::1]:0")
	if err != nil {
		t.Skipf("no ipv6 loopback: %v", err)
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
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	conn, err := DialContext(ctx, "tcp", ln.Addr().String(), WithOnlySingleStack(true))
	if err != nil {
		t.Fatalf("ipv4-only dial to ipv6 literal must fall back: %v", err)
	}
	_ = conn.Close()
}

func TestFamilyFallbackNetworkOnlyOnMismatch(t *testing.T) {
	if _, ok := familyFallbackNetwork("tcp4", errors.New("no such host")); ok {
		t.Fatal("real DNS errors must not fall back")
	}
	if got, ok := familyFallbackNetwork("udp6", resolver.ErrIPVersion); !ok || got != "udp4" {
		t.Fatalf("udp6 mismatch must map to udp4, got %q %v", got, ok)
	}
	if _, ok := familyFallbackNetwork("tcp", resolver.ErrIPVersion); ok {
		t.Fatal("dual-stack network has no fallback")
	}
}
