package outbound

import (
	"context"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
)

// Combined22: the ECH cache is process-wide per query name.
// Outbound recreation on every config apply and dozens of
// same-name Cloudflare ws variants must not each re-pay the
// slow bootstrap HTTPS-record query (the real-device
// "resolve ECH config error: context canceled" recurrence).
func TestECHCacheSharedAcrossOutbounds(t *testing.T) {
	slow := &slowECHResolver{delay: 300 * time.Millisecond}
	old := resolver.ProxyServerHostResolver
	resolver.ProxyServerHostResolver = slow
	t.Cleanup(func() { resolver.ProxyServerHostResolver = old })
	echFetchers.Delete("shared.example.com")
	t.Cleanup(func() { echFetchers.Delete("shared.example.com") })

	first, err := ECHOptions{Enable: true}.Parse()
	if err != nil {
		t.Fatal(err)
	}
	// First dial under a budget shorter than the query dies
	// with context canceled, but the detached fetch continues.
	ctx, cancel := context.WithTimeout(context.Background(), 50*time.Millisecond)
	if _, err := first.GetEncryptedClientHelloConfigList(ctx, "shared.example.com"); err == nil {
		t.Fatal("first get under short budget unexpectedly succeeded")
	}
	cancel()
	time.Sleep(400 * time.Millisecond)

	// A recreated outbound (next apply) hits the shared cache:
	// no second bootstrap query, no budget death.
	second, err := ECHOptions{Enable: true}.Parse()
	if err != nil {
		t.Fatal(err)
	}
	ctx2, cancel2 := context.WithTimeout(context.Background(), 50*time.Millisecond)
	defer cancel2()
	list, err := second.GetEncryptedClientHelloConfigList(ctx2, "shared.example.com")
	if err != nil {
		t.Fatalf("recreated outbound get: %v", err)
	}
	if len(list) == 0 {
		t.Fatal("empty ECH config list from shared cache")
	}
	if slow.calls.Load() != 1 {
		t.Fatalf("ECH bootstrap queries = %d, want 1 shared", slow.calls.Load())
	}
}

// An expired positive answer is served stale while a detached
// refresh runs; no dial waits on the refresh.
func TestECHStaleServedWhileRefreshing(t *testing.T) {
	stub := &slowECHResolver{delay: 10 * time.Millisecond}
	old := resolver.ProxyServerHostResolver
	resolver.ProxyServerHostResolver = stub
	t.Cleanup(func() { resolver.ProxyServerHostResolver = old })
	echFetchers.Delete("stale.example.com")
	t.Cleanup(func() { echFetchers.Delete("stale.example.com") })

	config, err := ECHOptions{Enable: true}.Parse()
	if err != nil {
		t.Fatal(err)
	}
	if _, err := config.GetEncryptedClientHelloConfigList(context.Background(), "stale.example.com"); err != nil {
		t.Fatal(err)
	}
	// Expire the entry and make the refresh slow.
	fetcher := echFetcherFor("stale.example.com")
	fetcher.mu.Lock()
	fetcher.expires = time.Now().Add(-time.Second)
	fetcher.mu.Unlock()
	stub.delay = 3 * time.Second

	ctx, cancel := context.WithTimeout(context.Background(), 100*time.Millisecond)
	defer cancel()
	start := time.Now()
	list, err := config.GetEncryptedClientHelloConfigList(ctx, "stale.example.com")
	if err != nil {
		t.Fatalf("stale get: %v", err)
	}
	if len(list) == 0 {
		t.Fatal("empty stale ECH config list")
	}
	if elapsed := time.Since(start); elapsed > time.Second {
		t.Fatalf("stale get took %s, want immediate", elapsed)
	}
}
