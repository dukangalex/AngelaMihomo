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

// A member with no packet adapter (stream-only type, no UDP
// claim) is never the UDP pick, even when it is first/alive;
// the packet-capable member wins.
func TestPickUDPProxySkipsNonUDP(t *testing.T) {
	noUDP := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-entry", Type: C.Http, UDP: false,
	}))
	yesUDP := urlTestProxy("udp-entry")
	tracker := &udpDeadTracker{}
	pick := pickUDPProxy([]C.Proxy{noUDP, yesUDP}, "", tracker, nil, 0, false)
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
	tracker.markProxy(first)
	pick := pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false)
	require.Equal(t, "second", pick.Name())

	tracker.clear("first")
	pick = pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false)
	require.Equal(t, "first", pick.Name())

	tracker.markProxy(first)
	tracker.dead[deadKey("first", "native-udp")] = udpDeadMark{at: time.Now().Add(-udpDeadCooldown - time.Second), adapter: "native-udp", carrier: carrierNative}
	require.False(t, tracker.isDead(first))
}

// When every member is learned UDP-dead, picks rotate through
// all UDP-claiming members instead of re-hammering the fastest
// (the entry that just refused); nil only when none can carry packets.
func TestPickUDPProxyAllDeadRotates(t *testing.T) {
	first, second := urlTestProxy("first"), urlTestProxy("second")
	tracker := &udpDeadTracker{}
	tracker.markProxy(first)
	tracker.markProxy(second)
	require.Equal(t, "first", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name())
	require.Equal(t, "second", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name())
	require.Equal(t, "first", pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name())

	noUDP := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-entry", Type: C.Http, UDP: false,
	}))
	require.Nil(t, pickUDPProxy([]C.Proxy{noUDP}, "", tracker, nil, 0, false))
}

// Native-UDP entries outrank encapsulation entries, and an
// encapsulation entry (vless over ws: the transport does not
// decide, the XUDP carrier does) outranks a member that merely
// claims udp:true. Learned-unreachable overrides the tier.
func TestPickUDPProxyPrefersUDPNative(t *testing.T) {
	ws := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-fast", Type: C.Vless, UDP: true,
	}))
	hy2 := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "hy2-slow", Type: C.Hysteria2, UDP: true,
	}))
	tracker := &udpDeadTracker{}
	pick := pickUDPProxy([]C.Proxy{ws, hy2}, "", tracker, nil, 0, false)
	require.Equal(t, "hy2-slow", pick.Name())
	// Learned-dead overrides the tier.
	tracker.markProxy(hy2)
	pick = pickUDPProxy([]C.Proxy{ws, hy2}, "", tracker, nil, 0, false)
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
		// XUDP mux refused by the server.
		"mux closed",
		"read packet: mux: closed",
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
	closed   bool
}

func (c *fakePacketConn) Close() error { c.closed = true; return nil }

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
		tracker, "链式入口-自动选择", proxy, nil, 0)
	_, err := dead.WriteTo([]byte{1}, &net.UDPAddr{})
	require.NoError(t, err)
	require.False(t, tracker.isDead(proxy), "write success must not teach or clear")
	_, _, err = dead.ReadFrom(make([]byte, 8))
	require.Error(t, err)
	require.True(t, tracker.isDead(proxy))

	alive := wrapUDPFirstPacket(&fakePacketConn{}, tracker, "g", proxy, nil, 0)
	_, _, err = alive.ReadFrom(make([]byte, 8))
	require.NoError(t, err)
	require.False(t, tracker.isDead(proxy), "read success clears the mark")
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
	require.Equal(t, "first", group.fastUDP(false, 0).Name())
	group.udpDead.markProxy(first)
	require.Equal(t, "second", group.fastUDP(false, 0).Name())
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
		tracker, "g", proxy, nil, 0)
	_, err := conn.WriteTo([]byte{1}, &net.UDPAddr{})
	require.Error(t, err)
	require.True(t, tracker.isDead(proxy))

	// And the next UDP pick moves off it.
	other := urlTestProxy("other")
	pick := pickUDPProxy([]C.Proxy{proxy, other}, "", tracker, nil, 0, false)
	require.Equal(t, "other", pick.Name())
}

// carrierProxy is a Direct-backed member with a chosen adapter
// type / UoT claim / measured state, so carrier grading can be
// tested without real UDP sockets or servers.
type carrierProxy struct {
	C.Proxy
	typ   C.AdapterType
	uot   bool
	xudp  bool
	alive bool
	delay uint16 // 0xffff = never measured
}

func (p *carrierProxy) Type() C.AdapterType { return p.typ }
func (p *carrierProxy) SupportUDP() bool    { return true }
func (p *carrierProxy) SupportUOT() bool    { return p.uot }
func (p *carrierProxy) ProxyInfo() C.ProxyInfo {
	info := p.Proxy.ProxyInfo()
	info.XUDP = p.xudp
	return info
}
func (p *carrierProxy) AliveForTestUrl(string) bool { return p.alive }
func (p *carrierProxy) LastDelayForTestUrl(string) uint16 {
	return p.delay
}

func unprovenCarrier(name string, typ C.AdapterType, uot bool) C.Proxy {
	return &carrierProxy{Proxy: urlTestProxy(name), typ: typ, uot: uot, alive: true, delay: 0xffff}
}

func provenCarrier(name string, typ C.AdapterType, uot bool, delay uint16) C.Proxy {
	return &carrierProxy{Proxy: urlTestProxy(name), typ: typ, uot: uot, alive: true, delay: delay}
}

// Carrier grading is by protocol encapsulation, not transport:
// vless/vmess/trojan/anytls/mieru are XUDP/UoT carriers even
// though a bare Base fake reports SupportUOT=false (the real
// outbounds report true); ss is native until udp-over-tcp;
// SupportUOT alone (snell/sudoku/trusttunnel/singmux shape)
// also lands in the encapsulation tier.
func TestUDPCarrierGrading(t *testing.T) {
	for _, typ := range []C.AdapterType{
		C.Hysteria, C.Hysteria2, C.Tuic, C.WireGuard, C.Masque,
		C.ShadowQuic, C.Direct, C.Shadowsocks, C.ShadowsocksR, C.Socks5,
	} {
		require.Equal(t, carrierNative, udpCarrierOf(unprovenCarrier("n", typ, false)), typ.String())
	}
	for _, typ := range []C.AdapterType{C.Vless, C.Vmess, C.Trojan, C.AnyTLS, C.Mieru} {
		require.Equal(t, carrierEncapsulation, udpCarrierOf(unprovenCarrier("e", typ, false)), typ.String())
	}
	require.Equal(t, carrierEncapsulation,
		udpCarrierOf(unprovenCarrier("ss-uot", C.Shadowsocks, true)), "ss udp-over-tcp")
	for _, typ := range []C.AdapterType{C.Snell, C.Sudoku, C.TrustTunnel} {
		require.Equal(t, carrierEncapsulation, udpCarrierOf(unprovenCarrier("u", typ, true)), typ.String())
	}
	require.Equal(t, carrierOther, udpCarrierOf(unprovenCarrier("o", C.Http, false)))
	require.Equal(t, carrierOther, udpCarrierOf(unprovenCarrier("o", C.Ssh, false)))
}

// Unproven members rotate only within the best carrier tier
// present: a ws-shaped vless entry is not buried under a
// udp:true-only member, and native UDP still goes first.
// Same-tier encapsulation entries rotate between themselves.
func TestPickUDPProxyUnprovenRotatesWithinBestCarrier(t *testing.T) {
	other := unprovenCarrier("other", C.Http, false)
	vless := unprovenCarrier("vless-ws", C.Vless, true)
	tracker := &udpDeadTracker{}
	for range 3 {
		require.Equal(t, "vless-ws",
			pickUDPProxy([]C.Proxy{other, vless}, "", tracker, nil, 0, false).Name())
	}

	hy2 := unprovenCarrier("hy2", C.Hysteria2, false)
	for range 3 {
		require.Equal(t, "hy2",
			pickUDPProxy([]C.Proxy{vless, hy2}, "", tracker, nil, 0, false).Name())
	}

	trojan := unprovenCarrier("trojan", C.Trojan, true)
	tracker = &udpDeadTracker{}
	require.Equal(t, "vless-ws",
		pickUDPProxy([]C.Proxy{vless, trojan}, "", tracker, nil, 0, false).Name())
	require.Equal(t, "trojan",
		pickUDPProxy([]C.Proxy{vless, trojan}, "", tracker, nil, 0, false).Name())
	require.Equal(t, "vless-ws",
		pickUDPProxy([]C.Proxy{vless, trojan}, "", tracker, nil, 0, false).Name())
}

// Among proven members the carrier tier beats TCP delay;
// inside a tier url-test picks by delay and fallback keeps
// list order. A proven lower-tier member outranks an unproven
// native one (reachability evidence over carrier theory).
func TestPickUDPProxyProvenCarrierBeatsDelay(t *testing.T) {
	otherFast := provenCarrier("other-fast", C.Http, false, 10)
	vlessSlow := provenCarrier("vless-slow", C.Vless, true, 900)
	tracker := &udpDeadTracker{}
	require.Equal(t, "vless-slow",
		pickUDPProxy([]C.Proxy{otherFast, vlessSlow}, "", tracker, nil, 0, false).Name())

	trojanFast := provenCarrier("trojan-fast", C.Trojan, true, 20)
	require.Equal(t, "trojan-fast",
		pickUDPProxy([]C.Proxy{vlessSlow, trojanFast}, "", tracker, nil, 0, false).Name(),
		"url-test: delay inside the tier")
	require.Equal(t, "vless-slow",
		pickUDPProxy([]C.Proxy{vlessSlow, trojanFast}, "", tracker, nil, 0, true).Name(),
		"fallback: list order inside the tier")

	hy2Unproven := unprovenCarrier("hy2-unproven", C.Hysteria2, false)
	require.Equal(t, "other-fast",
		pickUDPProxy([]C.Proxy{hy2Unproven, otherFast}, "", tracker, nil, 0, false).Name())
}

// Encapsulation downgrade memory: a vless entry whose first
// packet is closed (mux refused) is remembered under the
// encapsulation dimension for the long cooldown, picks move to
// the next entry, and the mark outlives the native cooldown.
// A native close keeps the short cooldown. (No packet-addr
// flip is attempted: the encoding is fixed at outbound
// construction, so switching entry + remembering is the
// downgrade — see patch_udp.go header.)
func TestEncapsulationRefusalRememberedLonger(t *testing.T) {
	vless := unprovenCarrier("vless-ws", C.Vless, true)
	trojan := unprovenCarrier("trojan", C.Trojan, true)
	tracker := &udpDeadTracker{}

	conn := wrapUDPFirstPacket(
		&fakePacketConn{readErr: errors.New("read packet: ws closed: 1005")},
		tracker, "链式入口-自动选择", vless, nil, 0)
	_, _, err := conn.ReadFrom(make([]byte, 8))
	require.Error(t, err)
	mark, marked := tracker.deadMarkFor(vless)
	require.True(t, marked)
	require.Equal(t, carrierEncapsulation, mark.carrier)
	require.Equal(t, "packet-stream", mark.adapter,
		"memory is keyed by the adapter the entry was built with")
	require.Equal(t, "trojan",
		pickUDPProxy([]C.Proxy{vless, trojan}, "", tracker, nil, 0, false).Name(),
		"next pick moves to the next entry")

	// Past the native cooldown the encapsulation mark still
	// holds; past its own cooldown it expires.
	tracker.dead[deadKey("vless-ws", "packet-stream")] = udpDeadMark{
		at: time.Now().Add(-udpDeadCooldown - time.Minute), adapter: "packet-stream", carrier: carrierEncapsulation}
	require.True(t, tracker.isDead(vless))
	tracker.dead[deadKey("vless-ws", "packet-stream")] = udpDeadMark{
		at: time.Now().Add(-udpEncapsulationCooldown - time.Second), adapter: "packet-stream", carrier: carrierEncapsulation}
	require.False(t, tracker.isDead(vless))

	hy2 := unprovenCarrier("hy2", C.Hysteria2, false)
	require.Equal(t, "native-udp", tracker.markProxy(hy2).name)
	tracker.dead[deadKey("hy2", "native-udp")] = udpDeadMark{
		at: time.Now().Add(-udpDeadCooldown - time.Second), adapter: "native-udp", carrier: carrierNative}
	require.False(t, tracker.isDead(hy2), "native close keeps the short cooldown")
}

// The pool-exhausted signal fires once per episode: all-marked
// rotation and the no-UDP-claim pool signal once, an eligible
// pick (or a successful first read) re-arms it.
func TestPoolExhaustedSignalsOncePerEpisode(t *testing.T) {
	first := unprovenCarrier("first", C.Vless, true)
	second := unprovenCarrier("second", C.Trojan, true)
	tracker := &udpDeadTracker{}
	tracker.markProxy(first)
	tracker.markProxy(second)

	require.Equal(t, "first",
		pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name())
	require.True(t, tracker.poolSignalled)
	require.False(t, tracker.notePoolExhausted(2), "no repeat within the episode")
	require.Equal(t, "second",
		pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name(),
		"all-marked picks keep rotating, not pinned")

	tracker.clear("first")
	require.False(t, tracker.poolSignalled, "success/clear re-arms the signal")
	require.Equal(t, "first",
		pickUDPProxy([]C.Proxy{first, second}, "", tracker, nil, 0, false).Name())

	noUDP := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "tcp-only", Type: C.Http, UDP: false,
	}))
	empty := &udpDeadTracker{}
	require.Nil(t, pickUDPProxy([]C.Proxy{noUDP}, "", empty, nil, 0, false))
	require.True(t, empty.poolSignalled, "no packet-capable member also signals once")
	require.False(t, empty.notePoolExhausted(0))
}

// All-marked rotation visits every member, best carrier first.
func TestPickUDPProxyAllDeadRotatesByCarrier(t *testing.T) {
	other := unprovenCarrier("other", C.Http, false)
	vless := unprovenCarrier("vless", C.Vless, true)
	hy2 := unprovenCarrier("hy2", C.Hysteria2, false)
	tracker := &udpDeadTracker{}
	for _, p := range []C.Proxy{other, vless, hy2} {
		tracker.markProxy(p)
	}
	pool := []C.Proxy{other, vless, hy2}
	require.Equal(t, "hy2", pickUDPProxy(pool, "", tracker, nil, 0, false).Name())
	require.Equal(t, "vless", pickUDPProxy(pool, "", tracker, nil, 0, false).Name())
	require.Equal(t, "other", pickUDPProxy(pool, "", tracker, nil, 0, false).Name())
	require.Equal(t, "hy2", pickUDPProxy(pool, "", tracker, nil, 0, false).Name())
}

// Capability probing goes through the registry: the adapter
// serving a member, its tier, and bidirectional packet/stream
// carriage. Exit probing reports what carrier an exit's
// handshake needs.
func TestProbeCarrierAndExitRequirement(t *testing.T) {
	xudp := &carrierProxy{Proxy: urlTestProxy("vless-xudp"), typ: C.Vless, uot: true, xudp: true, alive: true, delay: 0xffff}
	capability := probeCarrier(xudp)
	require.Equal(t, "xudp", capability.Adapter)
	require.Equal(t, carrierEncapsulation, capability.Carrier)
	require.True(t, capability.Bidirectional)
	require.True(t, capability.CanCarry(requirePacket))
	require.True(t, capability.CanCarry(requireStream))

	plain := unprovenCarrier("vless-plain", C.Vless, true)
	require.Equal(t, "packet-stream", probeCarrier(plain).Adapter,
		"XUDP off at construction is a different adapter")

	// No udp claim does not make a VLESS node stream-only:
	// capability is by construction (combined17, see
	// patch_udp.go header). A stream-only type without a UDP
	// claim is tcp-stream.
	noClaim := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "no-claim", Type: C.Vless, UDP: false,
	}))
	capability = probeCarrier(noClaim)
	require.Equal(t, "packet-stream", capability.Adapter)
	require.True(t, capability.CanCarry(requirePacket))

	tcpOnly := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "tcp-only", Type: C.Http, UDP: false,
	}))
	capability = probeCarrier(tcpOnly)
	require.Equal(t, "tcp-stream", capability.Adapter)
	require.False(t, capability.CanCarry(requirePacket))
	require.True(t, capability.CanCarry(requireStream))

	require.Equal(t, requirePacket, exitRequirementFor(unprovenCarrier("wg", C.WireGuard, false)))
	require.Equal(t, requirePacket, exitRequirementFor(unprovenCarrier("masque", C.Masque, false)))
	require.Equal(t, requireStream, exitRequirementFor(unprovenCarrier("vless", C.Vless, true)))
}

// A new protocol joins by registering one adapter: negotiation
// then grades it by its registered carrier with no selection
// code change, and unregistering restores the fallback.
func TestRegisterCarrierAdapterExtendsNegotiation(t *testing.T) {
	gost := unprovenCarrier("gost", C.GostRelay, false)
	other := unprovenCarrier("other", C.Http, false)
	require.Equal(t, "udp-claim", probeCarrier(gost).Adapter)

	unregister := registerCarrierAdapter(carrierAdapter{
		name: "gost-native", carrier: carrierNative,
		bidirectional: true, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool { return p.Type() == C.GostRelay },
	})
	require.Equal(t, "gost-native", probeCarrier(gost).Adapter)
	tracker := &udpDeadTracker{}
	for range 3 {
		require.Equal(t, "gost",
			pickUDPProxy([]C.Proxy{other, gost}, "", tracker, nil, 0, false).Name(),
			"registered native adapter outranks udp-claim in negotiation")
	}
	unregister()
	require.Equal(t, "udp-claim", probeCarrier(gost).Adapter)
}

// Downgrade memory is per adapter: an entry marked unreachable
// through xudp is not blocked when rebuilt under
// packet-stream (packet-encoding changed), and vice versa.
func TestDowngradeMemoryIsPerAdapter(t *testing.T) {
	asXUDP := &carrierProxy{Proxy: urlTestProxy("entry"), typ: C.Vless, uot: true, xudp: true, alive: true, delay: 0xffff}
	asPacketStream := &carrierProxy{Proxy: urlTestProxy("entry"), typ: C.Vless, uot: true, xudp: false, alive: true, delay: 0xffff}
	tracker := &udpDeadTracker{}
	require.Equal(t, "xudp", tracker.markProxy(asXUDP).name)
	require.True(t, tracker.isDead(asXUDP))
	require.False(t, tracker.isDead(asPacketStream),
		"a different adapter for the same entry is not blocked by the xudp mark")
}

// Combined16 real-device log shape: the whole chain entry
// pool omits udp:true (SupportUDP=false everywhere), the
// TCP-fastest ws entry refuses UDP with ws closed 1005, and
// negotiation must still engage — mark that entry through
// its xudp adapter (30m encapsulation cooldown, not the old
// tcp-stream 5m) and rotate to the next entry instead of
// returning nil and pinning the refuser forever.
func TestPickUDPProxyNoUDPClaimPoolStillNegotiates(t *testing.T) {
	wsEntry := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "ws-entry", Type: C.Vmess, UDP: false, XUDP: true,
	}))
	nextEntry := adapter.NewProxy(outbound.NewBase(outbound.BaseOption{
		Name: "next-entry", Type: C.Vless, UDP: false, XUDP: true,
	}))
	require.False(t, wsEntry.SupportUDP())
	require.False(t, nextEntry.SupportUDP())
	tracker := &udpDeadTracker{}
	pool := []C.Proxy{wsEntry, nextEntry}

	pick := pickUDPProxy(pool, "", tracker, nil, 0, false)
	require.NotNil(t, pick, "packet-capable pool must not read as no UDP carrier")
	require.False(t, tracker.poolSignalled)

	adapterUsed := tracker.markProxy(pick)
	require.Equal(t, "xudp", adapterUsed.name)
	require.Equal(t, udpEncapsulationCooldown, adapterUsed.carrier.cooldown())

	second := pickUDPProxy(pool, "", tracker, nil, 0, false)
	require.NotNil(t, second)
	require.NotEqual(t, pick.Name(), second.Name(),
		"marked refuser is skipped; negotiation moves to the next entry")

	// All marked: rotate through both, never nil-pin one.
	tracker.markProxy(second)
	seen := map[string]bool{}
	for range 4 {
		seen[pickUDPProxy(pool, "", tracker, nil, 0, false).Name()] = true
	}
	require.Len(t, seen, 2)
}

// Silent blackhole (combined17): the entry accepts the first
// packet and never replies — no transport-closed error ever
// fires. After udpFirstPacketTimeout the entry is marked
// silent-dead for that destination family only, the conn is
// closed so the WG bind redials, and the next family-scoped
// pick moves to the next entry; the other family still picks
// it, and a caller Close before the deadline teaches nothing.
func TestUDPFirstPacketSilenceMarksFamilyDead(t *testing.T) {
	old := udpFirstPacketTimeout
	udpFirstPacketTimeout = 50 * time.Millisecond
	defer func() { udpFirstPacketTimeout = old }()

	hy2 := provenCarrier("hy2", C.Hysteria2, false, 70)
	vless := provenCarrier("vless", C.Vless, true, 71)
	tracker := &udpDeadTracker{}
	pool := []C.Proxy{hy2, vless}
	require.Equal(t, "hy2",
		pickUDPProxyFamily(pool, "", tracker, nil, 0, false, 6).Name(),
		"native tier wins before any learning")

	fake := &fakePacketConn{}
	conn := wrapUDPFirstPacket(fake, tracker, "链式入口-自动选择", hy2, nil, 6)
	_, err := conn.WriteTo([]byte{1}, &net.UDPAddr{})
	require.NoError(t, err)
	require.Eventually(t, func() bool {
		return tracker.isDeadFamily(hy2, 6)
	}, 2*time.Second, 10*time.Millisecond, "silence marks the entry")
	require.Eventually(t, func() bool { return fake.closed },
		2*time.Second, 10*time.Millisecond, "conn closed so the WG bind redials")
	require.False(t, tracker.isDeadFamily(hy2, 4),
		"silent mark is family-scoped: v4 relay may be fine")
	require.Equal(t, "vless",
		pickUDPProxyFamily(pool, "", tracker, nil, 0, false, 6).Name(),
		"next v6 pick moves to the next entry")
	require.Equal(t, "hy2",
		pickUDPProxyFamily(pool, "", tracker, nil, 0, false, 4).Name(),
		"v4 pick still uses the native entry")

	// A reply inside the deadline clears instead of marking.
	alive := wrapUDPFirstPacket(&fakePacketConn{}, tracker, "g", hy2, nil, 6)
	_, err = alive.WriteTo([]byte{1}, &net.UDPAddr{})
	require.NoError(t, err)
	_, _, err = alive.ReadFrom(make([]byte, 8))
	require.NoError(t, err)
	require.False(t, tracker.isDeadFamily(hy2, 6), "first reply clears the silent mark")

	// Caller Close before the deadline (entry-DNS race loser)
	// teaches nothing.
	loser := wrapUDPFirstPacket(&fakePacketConn{}, tracker, "g", hy2, nil, 6)
	_, err = loser.WriteTo([]byte{1}, &net.UDPAddr{})
	require.NoError(t, err)
	require.NoError(t, loser.Close())
	time.Sleep(120 * time.Millisecond)
	require.False(t, tracker.isDeadFamily(hy2, 6), "caller-closed flow must not mark")
}
