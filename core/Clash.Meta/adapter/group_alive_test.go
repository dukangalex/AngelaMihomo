package adapter

import (
	"context"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

type fakeGroupAdapter struct {
	name    string
	typ     C.AdapterType
	now     string
	members []C.Proxy
}

func (f *fakeGroupAdapter) Name() string        { return f.name }
func (f *fakeGroupAdapter) Type() C.AdapterType { return f.typ }
func (f *fakeGroupAdapter) Addr() string        { return "" }
func (f *fakeGroupAdapter) SupportUDP() bool    { return true }
func (f *fakeGroupAdapter) SupportUOT() bool    { return false }
func (f *fakeGroupAdapter) ProxyInfo() C.ProxyInfo {
	return C.ProxyInfo{}
}
func (f *fakeGroupAdapter) MarshalJSON() ([]byte, error) { return []byte(`{}`), nil }
func (f *fakeGroupAdapter) DialContext(context.Context, *C.Metadata) (C.Conn, error) {
	return nil, nil
}
func (f *fakeGroupAdapter) ListenPacketContext(context.Context, *C.Metadata) (C.PacketConn, error) {
	return nil, nil
}
func (f *fakeGroupAdapter) IsL3Protocol(*C.Metadata) bool { return false }
func (f *fakeGroupAdapter) Unwrap(*C.Metadata, bool) C.Proxy {
	return nil
}
func (f *fakeGroupAdapter) Close() error       { return nil }
func (f *fakeGroupAdapter) Now() string        { return f.now }
func (f *fakeGroupAdapter) Proxies() []C.Proxy { return f.members }

func fakeLeaf(name string, alive bool) *Proxy {
	p := NewProxy(&fakeGroupAdapter{name: name, typ: C.Socks5})
	p.alive.Store(alive)
	return p
}

// T712 #808: a parent group judging a nested group member must
// see the nested group's current landing health, not the
// group's own stale probe flag.
func TestGroupAliveForTestUrlFollowsLanding(t *testing.T) {
	url := "https://example.com/generate_204"
	dead, alive := fakeLeaf("dead", false), fakeLeaf("alive", true)

	selector := NewProxy(&fakeGroupAdapter{
		name: "sel", typ: C.Selector, now: "dead", members: []C.Proxy{dead, alive},
	})
	selector.alive.Store(true) // stale own flag says healthy
	if selector.AliveForTestUrl(url) {
		t.Fatal("selector landing on a dead member reported alive")
	}
	selector.ProxyAdapter.(*fakeGroupAdapter).now = "alive"
	selector.alive.Store(false) // stale own flag says dead
	if !selector.AliveForTestUrl(url) {
		t.Fatal("selector landing on a healthy member reported dead")
	}

	for _, typ := range []C.AdapterType{C.Fallback, C.URLTest, C.LoadBalance} {
		auto := NewProxy(&fakeGroupAdapter{
			name: "auto", typ: typ, members: []C.Proxy{dead, alive},
		})
		auto.alive.Store(false)
		if !auto.AliveForTestUrl(url) {
			t.Fatalf("%s with a healthy member reported dead", typ)
		}
		auto.ProxyAdapter.(*fakeGroupAdapter).members = []C.Proxy{dead}
		auto.alive.Store(true)
		if auto.AliveForTestUrl(url) {
			t.Fatalf("%s with only dead members reported alive", typ)
		}
	}

	// Nested groups resolve through, and a membership cycle
	// terminates instead of recursing forever.
	inner := NewProxy(&fakeGroupAdapter{
		name: "inner", typ: C.Selector, now: "dead", members: []C.Proxy{dead},
	})
	outer := NewProxy(&fakeGroupAdapter{
		name: "outer", typ: C.Selector, now: "inner", members: []C.Proxy{inner},
	})
	if outer.AliveForTestUrl(url) {
		t.Fatal("outer selector landing through a dead inner group reported alive")
	}
	cycleA := &fakeGroupAdapter{name: "a", typ: C.Selector, now: "b"}
	cycleB := &fakeGroupAdapter{name: "b", typ: C.Selector, now: "a"}
	proxyA, proxyB := NewProxy(cycleA), NewProxy(cycleB)
	cycleA.members = []C.Proxy{proxyB}
	cycleB.members = []C.Proxy{proxyA}
	if proxyA.AliveForTestUrl(url) {
		t.Fatal("cyclic group membership reported alive")
	}
}
