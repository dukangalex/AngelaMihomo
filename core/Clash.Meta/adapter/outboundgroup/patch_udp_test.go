package outboundgroup

import (
	"errors"
	"net"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"

	"github.com/stretchr/testify/require"
)

// A member that does not claim UDP is never the UDP pick, even
// when it is first/alive; the UDP-capable member wins.
func TestPickUDPProxySkipsNonUDP(t *testing.T) {
	noUDP := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-entry", Type: C.Vless, UDP: false,
	}))
	yesUDP := urlTestProxy("udp-entry")
	tracker := &udpDeadTracker{}
	pick := pickUDPProxy([]C.Proxy{noUDP, yesUDP}, "", tracker, nil, 0)
	require.NotNil(t, pick)
	require.Equal(t, "udp-entry", pick.Name())
}

// A member learned UDP-dead (ws closed on first packet) is
// skipped until the cooldown expires; then it is eligible
// again, and a successful first read clears the mark early.
func TestPickUDPProxySkipsLearnedDead(t *testing.T) {
	first := urlTestProxy("first")
	second := urlTestProxy("second")
	tracker := &udpDeadTracker{}
	tracker.mark("first")
	pick := pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0)
	require.Equal(t, "second", pick.Name())

	tracker.clear("first")
	pick = pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0)
	require.Equal(t, "first", pick.Name())

	tracker.mark("first")
	tracker.dead["first"] = time.Now().Add(-udpDeadCooldown - time.Second)
	require.False(t, tracker.isDead("first"))
}

// When every member is learned UDP-dead, picks rotate through
// all UDP-claiming members instead of re-hammering the fastest
// (the entry that just refused); nil only when none claims UDP.
func TestPickUDPProxyAllDeadRotates(t *testing.T) {
	first, second := urlTestProxy("first"), urlTestProxy("second")
	tracker := &udpDeadTracker{}
	tracker.mark("first")
	tracker.mark("second")
	require.Equal(t, "first", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0).Name())
	require.Equal(t, "second", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0).Name())
	require.Equal(t, "first", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0).Name())

	noUDP := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-entry", Type: C.Vless, UDP: false,
	}))
	require.Nil(t, pickUDPProxy([]C.Proxy{noUDP}, "", tracker, nil, 0))
}

// UDP-native protocols outrank transport-dependent ones for UDP
// picks regardless of TCP delay order: the fastest ws entry is
// usually the one whose CDN refuses UDP.
func TestPickUDPProxyPrefersUDPNative(t *testing.T) {
	ws := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-fast", Type: C.Vless, UDP: true,
	}))
	hy2 := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "hy2-slow", Type: C.Hysteria2, UDP: true,
	}))
	tracker := &udpDeadTracker{}
	pick := pickUDPProxy([]C.Proxy{ws, hy2}, "", tracker, nil, 0)
	require.Equal(t, "hy2-slow", pick.Name())
	// Learned-dead overrides the tier.
	tracker.mark("hy2-slow")
	pick = pickUDPProxy([]C.Proxy{ws, hy2}, "", tracker, nil, 0)
	require.Equal(t, "ws-fast", pick.Name())
}

func TestIsUDPTransportClosed(t *testing.T) {
	for _, text := range []string{
		"read packet: ws closed: 1005",
		"xhttp packet-up bad status: 400 Bad Request",
		// Download/stream rejections do not contain the
		// "packet-up bad status" substring and may carry
		// 403/404/405 instead of 400.
		"xhttp packet-up download bad status: 403 Forbidden",
		"xhttp stream-up download bad status: 404 Not Found",
		"xhttp stream-one bad status: 405 Method Not Allowed",
		"read packet: http2: response body closed",
		"connection reset by peer",
	} {
		require.True(t, isUDPTransportClosed(errors.New(text)), text)
	}
	for _, text := range []string{
		"i/o timeout",
		"context deadline exceeded",
		"dial tcp 203.0.113.1:443: operation was canceled",
		"dns resolve failed: couldn't find ip",
	} {
		require.False(t, isUDPTransportClosed(errors.New(text)), text)
	}
}

type fakePacketConn struct {
	C.PacketConn
	readErr  error
	writeErr error
}

func (c *fakePacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	if c.readErr != nil {
		return 0, nil, c.readErr
	}
	return copy(p, []byte{1}), &net.UDPAddr{}, nil
}

func (c *fakePacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	if c.writeErr != nil {
		return 0, c.writeErr
	}
	return len(p), nil
}

// First read dying with ws closed marks the member; a write
// success alone does not clear it, a read success does.
func TestUDPFirstPacketLearning(t *testing.T) {
	proxy := urlTestProxy("entry")
	tracker := &udpDeadTracker{}

	dead := wrapUDPFirstPacket(
		&fakePacketConn{readErr: errors.New("read packet: ws closed: 1005")},
		tracker, "链式入口-自动选择", proxy, nil)
	_, err := dead.WriteTo([]byte{1}, &net.UDPAddr{})
	require.NoError(t, err)
	require.False(t, tracker.isDead("entry"), "write success must not teach or clear")
	_, _, err = dead.ReadFrom(make([]byte, 8))
	require.Error(t, err)
	require.True(t, tracker.isDead("entry"))

	alive := wrapUDPFirstPacket(&fakePacketConn{}, tracker, "g", proxy, nil)
	_, _, err = alive.ReadFrom(make([]byte, 8))
	require.NoError(t, err)
	require.False(t, tracker.isDead("entry"), "read success clears the mark")
}

// End to end at group level: after the first member is learned
// UDP-dead, the url-test group's UDP pick moves to the next
// member while the TCP pick is unchanged.
func TestURLTestFastUDPMovesOffDeadEntry(t *testing.T) {
	first, second := urlTestProxy("first"), urlTestProxy("second")
	group, err := NewURLTest(
		GroupCommonOption{Name: "链式入口-自动选择", URL: "https://example.com/generate_204"},
		URLTestOption{},
		urlTestProxy("COMPATIBLE"),
		[]P.ProxyProvider{&urlTestFakeProvider{proxies: []C.Proxy{first, second}}},
	)
	require.NoError(t, err)
	require.Equal(t, "first", group.fastUDP(false).Name())
	group.udpDead.mark("first")
	require.Equal(t, "second", group.fastUDP(false).Name())
}

// A packet-up 400 on the first write (the upload POST itself
// rejected) marks the member just like a read-side close:
// the WG handshake retry must land on the next entry.
func TestUDPFirstPacketWriteRejectionMarksDead(t *testing.T) {
	proxy := urlTestProxy("entry")
	tracker := &udpDeadTracker{}
	conn := wrapUDPFirstPacket(
		&fakePacketConn{writeErr: errors.New(
			"xhttp packet-up bad status: 400 Bad Request")},
		tracker, "g", proxy, nil)
	_, err := conn.WriteTo([]byte{1}, &net.UDPAddr{})
	require.Error(t, err)
	require.True(t, tracker.isDead("entry"))

	// And the next UDP pick moves off it.
	other := urlTestProxy("other")
	pick := pickUDPProxy([]C.Proxy{proxy, other}, "", tracker, nil, 0)
	require.Equal(t, "other", pick.Name())
}
