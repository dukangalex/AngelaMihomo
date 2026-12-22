package outboundgroup

import (
	"net"
	"sort"
	"strings"
	"sync"
	"time"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

// Unified carrier layer: protocol adapter registry + automatic
// negotiation (native mediator conversion, combined16).
//
// The middle of a chain is a traffic translator: whatever
// protocol the exit speaks, the entry must carry it in a form
// the entry server can read, and replies must come back the
// same way. That translation is not one hard-coded path; it is
// a registry of carrier adapters, each describing how one
// family of entry protocols carries traffic:
//
//	entry adapters (how an entry relays):
//	  native-udp    true datagrams (hy2/tuic/WG/MASQUE/
//	                ShadowQuic, direct, ss/ssr without
//	                udp-over-tcp, socks5 UDP associate)
//	  xudp          vless/vmess XUDP encapsulation over any
//	                transport (ws/xhttp/grpc/tcp) — the
//	                transport does not decide, the
//	                encapsulation does
//	  packet-stream vless/vmess packet-addr / plain packet
//	                stream (XUDP off at construction)
//	  uot           UDP-over-TCP encapsulation (trojan,
//	                anytls, mieru, ss udp-over-tcp, and
//	                anything else reporting SupportUOT:
//	                snell, sudoku, trusttunnel, singmux)
//	  tcp-stream    stream only, cannot carry packets
//	  udp-claim     merely claims udp:true, carrier unknown
//	exit adapters (what an exit needs carried):
//	  packet-exit   WG/MASQUE/hy2/tuic/ShadowQuic handshakes
//	                need a packet carrier
//	  stream-exit   everything else needs a stream carrier
//
// Capability probing (probeCarrier) asks the registry which
// adapter serves a member and what it can carry, in both
// directions; negotiation (pickUDPProxy) then grades entry
// picks by adapter carrier tier — native UDP first, then
// XUDP/UoT encapsulation, then the rest — instead of by TCP
// delay alone or by transport shape. A new protocol joins by
// registering one adapter (registerCarrierAdapter); no
// selection code changes.
//
// Capability is by construction, not by the udp claim: most
// subscriptions omit udp:true on vmess/vless/trojan nodes, so
// SupportUDP() is false for the whole entry pool even though
// the outbound carries packets (XUDP/UoT) fine. Gating
// negotiation on the claim made pickUDPProxy return nil, the
// caller fell back to the TCP-fastest pick, and the same
// refusing ws entry was re-picked forever — its first-packet
// marks were recorded (as tcp-stream, 5m) but never consulted
// (combined16 real-device log: 35 identical marks in ~100s,
// pool signal "no member claims UDP"). Adapters therefore
// match on protocol type / constructed XUDP / SupportUOT;
// SupportUDP only distinguishes the udp-claim fallback from
// tcp-stream. An explicit udp:false inline node is already
// dropped from the chain auto subgroup at config assembly
// (filterUDPEntryMembers); elsewhere rotation with learning
// still beats pinning the fastest refuser.
//
// Grading ranks members proven alive for the test URL
// (measured delay); unproven members (never measured, or last
// check failed) rotate least-recently-picked within the best
// carrier tier present among them, so a silently-dropping
// entry cannot pin every WG retry. A proven lower-tier entry
// still outranks an unproven higher-tier one: reachability
// evidence beats carrier theory, and the unproven pool gets
// its turn as soon as no proven member remains.
//
// Learning / downgrade memory, per adapter: plenty of entry
// nodes claim udp:true while their server (or the CDN in front
// of it) refuses UDP streams — the stream opens, the first WG
// handshake packet goes out, and the server closes the
// transport ("read packet: ws closed: 1005", xhttp packet-up
// 400, mux refused). ListenPacketContext itself succeeds, so
// the dial-failure retest never fires. A transport-closed
// error on the first read/write marks that entry unreachable
// *through that adapter* and negotiation moves to the next
// entry. The mark is keyed by (entry, adapter): an
// encapsulation refusal is a server configuration fact (mux
// disabled), remembered longer (udpEncapsulationCooldown) than
// a native/other close (udpDeadCooldown), and if the node is
// rebuilt under a different adapter (e.g. packet-encoding
// changed from xudp to packetaddr) the old adapter's mark does
// not block the new one. A successful first read clears the
// entry's marks. TCP picks are untouched, a manually fixed
// selection is never overridden, and when every UDP-claiming
// member is marked, picks rotate through all of them (best
// carrier first) so the failure stays honest — never a direct
// bypass — while each entry periodically gets another chance.
// The pool having no carrier at all is signalled once per
// exhaustion episode (notePoolExhausted), not once per retry.
//
// Silent blackholes teach too (combined17, 2026-12-22): an
// entry can accept the UDP stream and simply never relay a
// reply — the common case is a native-UDP entry whose server
// has no IPv6 egress, chosen fastest for a pure-IPv6 WG
// landing. No transport-closed error ever fires, so the mark
// above never lands and every WG handshake retry pins the
// same blackhole for the whole session (cold start on device:
// chain selected, traffic dead; it only recovered when delay
// drift moved the pick). A first packet with no reply inside
// udpFirstPacketTimeout therefore marks the entry silent-dead
// for that destination family only (its other-family relay
// may be fine), closes the packet conn so the WG bind
// redials, and negotiation moves to the next entry. The
// silent cooldown is short: silence can also be a dead far
// endpoint, not the entry.
//
// Boundary, stated plainly: there is no in-place XUDP ->
// packet-addr downgrade for the same entry instance. The
// packet encoding is fixed when the outbound is constructed
// (vless/vmess option.XUDP / option.PacketAddr, chosen from
// the node's packet-encoding at config parse); the group holds
// only the C.Proxy interface and has no path to rebuild that
// outbound under another adapter. Downgrading therefore means:
// remember this entry's adapter as unreachable, negotiate the
// next entry, and let the converter/config layer own which
// adapter a node is built with. Nothing here pretends to flip
// an encoding it cannot reach.
const (
	udpDeadCooldown          = 5 * time.Minute
	udpEncapsulationCooldown = 30 * time.Minute
	udpSilentCooldown        = 2 * time.Minute
)

// udpFirstPacketTimeout bounds the wait for the first reply
// packet after the first write. WG retransmits its handshake
// every ~5s, so 10s covers two handshakes; DNS/QUIC first
// replies land far sooner. A var so tests can shrink it.
var udpFirstPacketTimeout = 10 * time.Second

// dstFamilyOf reports the destination IP family (4, 6, or 0
// when the destination is a hostname / unknown) for
// family-scoped silent marks.
func dstFamilyOf(metadata *C.Metadata) int {
	if metadata == nil || !metadata.DstIP.IsValid() {
		return 0
	}
	if metadata.DstIP.Unmap().Is4() {
		return 4
	}
	return 6
}

// udpCarrier is an adapter's carrier tier (lower carries UDP
// more inherently) and the dimension downgrade memory uses for
// its cooldown.
type udpCarrier int

const (
	carrierNative udpCarrier = iota
	carrierEncapsulation
	carrierOther
)

func (c udpCarrier) String() string {
	switch c {
	case carrierNative:
		return "native-udp"
	case carrierEncapsulation:
		return "xudp/uot encapsulation"
	default:
		return "udp"
	}
}

func (c udpCarrier) cooldown() time.Duration {
	if c == carrierEncapsulation {
		return udpEncapsulationCooldown
	}
	return udpDeadCooldown
}

// carrierRequirement is what the exit side needs carried.
type carrierRequirement int

const (
	requirePacket carrierRequirement = iota
	requireStream
)

// carrierAdapter is one registered entry-side translation: how
// a family of entry protocols carries traffic, and whether the
// translation is bidirectional (packets in, packets back).
type carrierAdapter struct {
	name          string
	carrier       udpCarrier
	bidirectional bool
	carriesPacket bool
	carriesStream bool
	match         func(C.Proxy) bool
}

func (a carrierAdapter) canCarry(req carrierRequirement) bool {
	if req == requirePacket {
		return a.carriesPacket
	}
	return a.carriesStream
}

// carrierCapability is the probe result for one member.
type carrierCapability struct {
	Adapter       string
	Carrier       udpCarrier
	Bidirectional bool
	CanCarry      func(carrierRequirement) bool
}

var (
	carrierRegistryMu sync.RWMutex
	carrierRegistry   []carrierAdapter
	exitRegistry      []exitAdapter
)

// registerCarrierAdapter adds an entry adapter to the registry
// and returns an unregister function. First match wins;
// adapters registered after init are inserted before the
// udp-claim/tcp-stream fallbacks, so a new protocol's adapter
// takes effect without touching selection code. This is the
// whole integration surface for a new protocol.
func registerCarrierAdapter(adapter carrierAdapter) func() {
	carrierRegistryMu.Lock()
	defer carrierRegistryMu.Unlock()
	insertAt := len(carrierRegistry)
	if adapter.name == "udp-claim" || adapter.name == "tcp-stream" {
		// The fallbacks themselves register last, in order.
		carrierRegistry = append(carrierRegistry, adapter)
		return unregisterCarrierAdapter(adapter.name)
	}
	for i, registered := range carrierRegistry {
		if registered.name == "udp-claim" || registered.name == "tcp-stream" {
			insertAt = i
			break
		}
	}
	carrierRegistry = append(carrierRegistry, carrierAdapter{})
	copy(carrierRegistry[insertAt+1:], carrierRegistry[insertAt:])
	carrierRegistry[insertAt] = adapter
	return unregisterCarrierAdapter(adapter.name)
}

func unregisterCarrierAdapter(name string) func() {
	return func() {
		carrierRegistryMu.Lock()
		defer carrierRegistryMu.Unlock()
		for i, registered := range carrierRegistry {
			if registered.name == name {
				carrierRegistry = append(carrierRegistry[:i], carrierRegistry[i+1:]...)
				return
			}
		}
	}
}

type exitAdapter struct {
	name        string
	requirement carrierRequirement
	match       func(C.Proxy) bool
}

func registerExitAdapter(adapter exitAdapter) {
	carrierRegistryMu.Lock()
	defer carrierRegistryMu.Unlock()
	exitRegistry = append(exitRegistry, adapter)
}

func init() {
	// Entry adapters, most specific first. Protocol type,
	// SupportUOT and the constructed XUDP flag decide — never
	// the transport, which the group cannot even see.
	registerCarrierAdapter(carrierAdapter{
		name: "xudp", carrier: carrierEncapsulation,
		bidirectional: true, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool {
			return (p.Type() == C.Vless || p.Type() == C.Vmess) && p.ProxyInfo().XUDP
		},
	})
	registerCarrierAdapter(carrierAdapter{
		name: "packet-stream", carrier: carrierEncapsulation,
		bidirectional: true, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool {
			return p.Type() == C.Vless || p.Type() == C.Vmess
		},
	})
	registerCarrierAdapter(carrierAdapter{
		name: "uot", carrier: carrierEncapsulation,
		bidirectional: true, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool {
			switch p.Type() {
			case C.Trojan, C.AnyTLS, C.Mieru:
				return true
			}
			return p.SupportUOT()
		},
	})
	registerCarrierAdapter(carrierAdapter{
		name: "native-udp", carrier: carrierNative,
		bidirectional: true, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool {
			switch p.Type() {
			case C.Hysteria, C.Hysteria2, C.Tuic, C.WireGuard, C.Masque,
				C.ShadowQuic, C.Direct, C.Shadowsocks, C.ShadowsocksR, C.Socks5:
				return true
			}
			return false
		},
	})
	registerCarrierAdapter(carrierAdapter{
		name: "udp-claim", carrier: carrierOther,
		bidirectional: false, carriesPacket: true, carriesStream: true,
		match: func(p C.Proxy) bool { return p.SupportUDP() },
	})
	// Fallback: no packet adapter and no UDP claim — stream
	// only. Registered last; probeCarrier also falls back to
	// udp-claim if nothing matches (custom adapters).
	registerCarrierAdapter(carrierAdapter{
		name: "tcp-stream", carrier: carrierOther,
		bidirectional: true, carriesPacket: false, carriesStream: true,
		match: func(p C.Proxy) bool { return true },
	})

	// Exit adapters: packet-handshake exits need a packet
	// carrier from the entry; the rest need a stream.
	registerExitAdapter(exitAdapter{
		name: "packet-exit", requirement: requirePacket,
		match: func(p C.Proxy) bool {
			switch p.Type() {
			case C.WireGuard, C.Masque, C.Hysteria, C.Hysteria2, C.Tuic, C.ShadowQuic:
				return true
			}
			return false
		},
	})
	registerExitAdapter(exitAdapter{
		name: "stream-exit", requirement: requireStream,
		match: func(p C.Proxy) bool { return true },
	})
}

// carrierAdapterFor queries the registry for the adapter that
// serves a member.
func carrierAdapterFor(proxy C.Proxy) carrierAdapter {
	carrierRegistryMu.RLock()
	defer carrierRegistryMu.RUnlock()
	for _, adapter := range carrierRegistry {
		if adapter.match(proxy) {
			return adapter
		}
	}
	return carrierAdapter{name: "udp-claim", carrier: carrierOther, carriesPacket: true, carriesStream: true}
}

// probeCarrier is capability probing: which adapter serves
// this member, its carrier tier, and what it can carry.
func probeCarrier(proxy C.Proxy) carrierCapability {
	adapter := carrierAdapterFor(proxy)
	return carrierCapability{
		Adapter:       adapter.name,
		Carrier:       adapter.carrier,
		Bidirectional: adapter.bidirectional,
		CanCarry:      adapter.canCarry,
	}
}

// exitRequirementFor queries the exit registry: what carrier
// this exit's handshake needs from the entry.
func exitRequirementFor(proxy C.Proxy) carrierRequirement {
	carrierRegistryMu.RLock()
	defer carrierRegistryMu.RUnlock()
	for _, adapter := range exitRegistry {
		if adapter.match(proxy) {
			return adapter.requirement
		}
	}
	return requireStream
}

func udpCarrierOf(proxy C.Proxy) udpCarrier {
	return carrierAdapterFor(proxy).carrier
}

type udpDeadMark struct {
	at      time.Time
	adapter string
	carrier udpCarrier
	silent  bool
}

func (m udpDeadMark) cooldown() time.Duration {
	if m.silent {
		return udpSilentCooldown
	}
	return m.carrier.cooldown()
}

type udpDeadTracker struct {
	mu     sync.Mutex
	dead   map[string]udpDeadMark // key: entry + "\x00" + adapter + "\x00" + family
	picked map[string]uint64
	seq    uint64
	// poolSignalled latches the once-per-episode "no UDP
	// carrier in pool" signal; cleared when an eligible member
	// exists again or a first read succeeds.
	poolSignalled bool
}

func deadKey(entry, adapter string) string { return deadKeyFamily(entry, adapter, 0) }

func deadKeyFamily(entry, adapter string, family int) string {
	return entry + "\x00" + adapter + "\x00" + string(rune('0'+family))
}

// rotate returns the least-recently-picked candidate (list
// order breaks ties). It is used when no member is proven
// capable (all unproven, or every member learned unreachable):
// retries must cycle through the entries instead of hammering
// the single fastest-TCP one, which is exactly the entry that
// just refused UDP.
func (t *udpDeadTracker) rotate(candidates []C.Proxy) C.Proxy {
	if len(candidates) == 0 {
		return nil
	}
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.picked == nil {
		t.picked = make(map[string]uint64)
	}
	pick := candidates[0]
	for _, candidate := range candidates[1:] {
		if t.picked[candidate.Name()] < t.picked[pick.Name()] {
			pick = candidate
		}
	}
	t.seq++
	t.picked[pick.Name()] = t.seq
	return pick
}

// markProxy remembers proxy as unreachable through its current
// adapter: an encapsulation entry whose first packet was
// closed is not retried through that adapter until the
// encapsulation cooldown expires.
func (t *udpDeadTracker) markProxy(proxy C.Proxy) carrierAdapter {
	return t.markProxyFamily(proxy, 0, false)
}

// markProxyFamily records a mark scoped to one destination
// family (0 = every family, used for transport-closed
// refusals, which are family-independent). Silent marks are
// always family-scoped when the family is known.
func (t *udpDeadTracker) markProxyFamily(proxy C.Proxy, family int, silent bool) carrierAdapter {
	adapter := carrierAdapterFor(proxy)
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.dead == nil {
		t.dead = make(map[string]udpDeadMark)
	}
	t.dead[deadKeyFamily(proxy.Name(), adapter.name, family)] = udpDeadMark{
		at: time.Now(), adapter: adapter.name, carrier: adapter.carrier, silent: silent,
	}
	return adapter
}

// clear forgets every adapter mark for an entry (a successful
// first read proves the entry carries UDP).
func (t *udpDeadTracker) clear(name string) { t.clearFamily(name, 0) }

// clearFamily forgets the unscoped marks and the marks for
// one family: a v4 first-reply success proves nothing about
// the entry's v6 relay, so the other family's silent mark
// survives.
func (t *udpDeadTracker) clearFamily(name string, family int) {
	t.mu.Lock()
	defer t.mu.Unlock()
	prefix := name + "\x00"
	for key := range t.dead {
		if !strings.HasPrefix(key, prefix) {
			continue
		}
		if family == 0 || strings.HasSuffix(key, "\x00"+string(rune('0'+family))) ||
			strings.HasSuffix(key, "\x000") {
			delete(t.dead, key)
		}
	}
	t.poolSignalled = false
}

// isDead reports whether proxy is marked unreachable through
// the adapter it would currently use. A mark recorded under a
// different adapter (node rebuilt with another packet
// encoding) does not block this one.
func (t *udpDeadTracker) isDead(proxy C.Proxy) bool {
	return t.isDeadFamily(proxy, 0)
}

// isDeadFamily reports whether proxy is marked for the given
// destination family: an unscoped (family 0) mark blocks
// every family; a silent mark blocks only its own. Asking
// with family 0 (unknown destination) honours every mark.
func (t *udpDeadTracker) isDeadFamily(proxy C.Proxy, family int) bool {
	adapter := carrierAdapterFor(proxy)
	t.mu.Lock()
	defer t.mu.Unlock()
	dead := false
	for _, fam := range []int{0, 4, 6} {
		if family != 0 && fam != 0 && fam != family {
			continue
		}
		key := deadKeyFamily(proxy.Name(), adapter.name, fam)
		mark, ok := t.dead[key]
		if !ok {
			continue
		}
		if time.Since(mark.at) > mark.cooldown() {
			delete(t.dead, key)
			continue
		}
		dead = true
	}
	return dead
}

// deadMarkFor reports the mark recorded for proxy's current
// adapter, for logs and tests.
func (t *udpDeadTracker) deadMarkFor(proxy C.Proxy) (udpDeadMark, bool) {
	adapter := carrierAdapterFor(proxy)
	t.mu.Lock()
	defer t.mu.Unlock()
	mark, ok := t.dead[deadKey(proxy.Name(), adapter.name)]
	return mark, ok
}

// notePoolExhausted emits the kernel-side "entry pool has no
// UDP carrier" signal once per exhaustion episode. Per-entry
// refusals already log in wrapUDPFirstPacket and the app side
// dedupes its toast; what was missing is one explicit line
// when the whole pool is out, instead of a stream of per-retry
// refusals the user has to infer the conclusion from. Returns
// whether the signal fired (tests).
func (t *udpDeadTracker) notePoolExhausted(claiming int) bool {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.poolSignalled {
		return false
	}
	t.poolSignalled = true
	if claiming == 0 {
		log.Warnln("[UDP] entry pool has no UDP carrier: no member can carry packets; " +
			"UDP traffic keeps the normal pick and fails honestly, never direct")
	} else {
		log.Warnln("[UDP] entry pool has no UDP carrier: all %d packet-capable entries "+
			"learned unreachable (native/encapsulation); rotating through them, never direct", claiming)
	}
	return true
}

func (t *udpDeadTracker) notePoolAvailable() {
	t.mu.Lock()
	defer t.mu.Unlock()
	t.poolSignalled = false
}

// isUDPTransportClosed reports whether err is the entry
// transport being closed/refused by its server, as opposed to
// a timeout (the far endpoint may simply be silent) or a
// cancellation (our own doing). Only this class teaches the
// group that the member cannot relay UDP.
func isUDPTransportClosed(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	if strings.Contains(text, "timeout") ||
		strings.Contains(text, "deadline exceeded") ||
		strings.Contains(text, "context canceled") ||
		strings.Contains(text, "context cancelled") ||
		strings.Contains(text, "operation was canceled") {
		return false
	}
	for _, marker := range []string{
		"ws closed",
		"websocket: close",
		"response body closed",
		// Any xhttp mode rejection: packet-up upload, packet-up/
		// stream-up download and stream-one all report
		// "… bad status: <code>" — the download form does not
		// contain the "packet-up bad status" substring, and a
		// stream endpoint may answer 403/404/405, not only 400.
		"bad status",
		// XUDP mux refused/closed by the server (mux disabled).
		"mux closed",
		"mux: closed",
		"closed mux",
		"connection reset",
		"broken pipe",
		"stream reset",
		"unexpected eof",
		": eof",
	} {
		if strings.Contains(text, marker) {
			return true
		}
	}
	return strings.HasSuffix(text, " eof")
}

// udpFirstPacketConn observes the first read/write outcome of
// a group UDP connection. A write success proves nothing (ws
// accepts the packet, then the server closes), so only a
// read success clears the member; a transport-closed error
// on either side marks it. A first write followed by silence
// for udpFirstPacketTimeout marks it silent-dead for this
// destination family and closes the conn, so a chained WG
// bind redials onto the next entry instead of retransmitting
// its handshake into a blackhole for the whole session.
type udpFirstPacketConn struct {
	C.PacketConn
	family  int
	onFirst func(err error, silent bool)

	mu       sync.Mutex
	reported bool
	closed   bool
	timer    *time.Timer
}

func (c *udpFirstPacketConn) report(err error, silent bool) {
	c.mu.Lock()
	if c.reported || c.closed {
		c.mu.Unlock()
		return
	}
	c.reported = true
	if c.timer != nil {
		c.timer.Stop()
	}
	c.mu.Unlock()
	c.onFirst(err, silent)
}

// armSilentWatchdog starts the first-reply deadline on the
// first successful write. Caller-side Close (entry-DNS race
// losers, short-lived flows) disarms it: a flow the caller
// ended says nothing about the entry.
func (c *udpFirstPacketConn) armSilentWatchdog() {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.reported || c.closed || c.timer != nil {
		return
	}
	c.timer = time.AfterFunc(udpFirstPacketTimeout, func() {
		c.report(nil, true)
		// Close so the WG bind's receive loop errors and
		// redials; negotiation then picks the next entry.
		_ = c.PacketConn.Close()
	})
}

func (c *udpFirstPacketConn) Close() error {
	c.mu.Lock()
	c.closed = true
	if c.timer != nil {
		c.timer.Stop()
	}
	c.mu.Unlock()
	return c.PacketConn.Close()
}

func (c *udpFirstPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	n, addr, err := c.PacketConn.ReadFrom(p)
	if err == nil {
		c.report(nil, false)
	} else if isUDPTransportClosed(err) {
		c.report(err, false)
	}
	return n, addr, err
}

func (c *udpFirstPacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	data, put, addr, err = c.PacketConn.WaitReadFrom()
	if err == nil {
		c.report(nil, false)
	} else if isUDPTransportClosed(err) {
		c.report(err, false)
	}
	return data, put, addr, err
}

func (c *udpFirstPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	n, err := c.PacketConn.WriteTo(p, addr)
	if err != nil && isUDPTransportClosed(err) {
		c.report(err, false)
	} else if err == nil {
		c.armSilentWatchdog()
	}
	return n, err
}

func (c *udpFirstPacketConn) Upstream() any {
	return c.PacketConn
}

// wrapUDPFirstPacket attaches the learning callback for one
// member pick. family is the destination IP family (0 =
// unknown) scoping silent marks. groupName/memberName only
// feed the log line; node names stay on-device, as with
// every other group log. The "[UDP](group) entry NAME cannot
// relay UDP" segment is load-bearing: the app-side log
// redactor keys on it.
func wrapUDPFirstPacket(pc C.PacketConn, tracker *udpDeadTracker, groupName string, proxy C.Proxy, onDead func(), family int) C.PacketConn {
	return &udpFirstPacketConn{
		PacketConn: pc,
		family:     family,
		onFirst: func(err error, silent bool) {
			if err == nil && !silent {
				tracker.clearFamily(proxy.Name(), family)
				return
			}
			if silent {
				adapter := tracker.markProxyFamily(proxy, family, true)
				log.Warnln("[UDP](%s) entry %s cannot relay UDP (%s adapter silent: no reply to first packet within %s, ipv%d destination); UDP picks skip it for %s",
					groupName, proxy.Name(), adapter.name, udpFirstPacketTimeout, family, udpSilentCooldown)
			} else {
				adapter := tracker.markProxy(proxy)
				log.Warnln("[UDP](%s) entry %s cannot relay UDP (%s adapter unreachable: %v); UDP picks skip it for %s",
					groupName, proxy.Name(), adapter.name, err, adapter.carrier.cooldown())
			}
			if onDead != nil {
				onDead()
			}
		},
	}
}

// bestCarrierOnly restricts candidates to the best carrier
// tier present (registry query per member), preserving list
// order within the tier.
func bestCarrierOnly(candidates []C.Proxy) []C.Proxy {
	best := carrierOther
	for _, proxy := range candidates {
		if carrier := udpCarrierOf(proxy); carrier < best {
			best = carrier
		}
	}
	kept := make([]C.Proxy, 0, len(candidates))
	for _, proxy := range candidates {
		if udpCarrierOf(proxy) == best {
			kept = append(kept, proxy)
		}
	}
	return kept
}

// byCarrier returns candidates ordered best-carrier-first,
// stable within a tier. Used for the all-marked rotation:
// every member still gets its turn, native/encapsulation
// first.
func byCarrier(candidates []C.Proxy) []C.Proxy {
	ordered := make([]C.Proxy, len(candidates))
	copy(ordered, candidates)
	sort.SliceStable(ordered, func(i, j int) bool {
		return udpCarrierOf(ordered[i]) < udpCarrierOf(ordered[j])
	})
	return ordered
}

// pickUDPProxy is automatic negotiation for a packet-carrier
// requirement: it probes each member's adapter through the
// registry and grades picks by carrier tier (see the file
// header). Among proven-alive members (alive for the test URL
// with a measured delay) the best carrier tier wins; inside
// the tier, url-test semantics pick by delay (honouring
// tolerance against current) and fallback semantics (ordered)
// keep list order. With no proven member, unproven members
// rotate within their best carrier tier. With every
// packet-capable member learned unreachable, picks rotate
// through all of them. It returns nil only when no member
// can carry packets at all; the caller then uses its normal pick
// (honest failure, never a direct bypass), and the
// pool-exhausted signal has fired once.
func pickUDPProxy(proxies []C.Proxy, testUrl string, tracker *udpDeadTracker, current C.Proxy, tolerance uint16, ordered bool) C.Proxy {
	return pickUDPProxyFamily(proxies, testUrl, tracker, current, tolerance, ordered, 0)
}

func pickUDPProxyFamily(proxies []C.Proxy, testUrl string, tracker *udpDeadTracker, current C.Proxy, tolerance uint16, ordered bool, family int) C.Proxy {
	var best C.Proxy
	var bestDelay uint16
	bestCarrier := carrierOther + 1
	var unproven []C.Proxy
	var udpClaiming []C.Proxy
	for _, proxy := range proxies {
		if !probeCarrier(proxy).CanCarry(requirePacket) {
			continue
		}
		udpClaiming = append(udpClaiming, proxy)
		if tracker.isDeadFamily(proxy, family) {
			continue
		}
		delay := proxy.LastDelayForTestUrl(testUrl)
		if !proxy.AliveForTestUrl(testUrl) || delay == 0xffff {
			// Never measured (fresh members report alive with
			// max delay) or last check failed: unproven, but
			// still eligible to rotate.
			unproven = append(unproven, proxy)
			continue
		}
		carrier := udpCarrierOf(proxy)
		if best == nil || carrier < bestCarrier ||
			(carrier == bestCarrier && !ordered && delay < bestDelay) {
			best, bestDelay, bestCarrier = proxy, delay, carrier
		}
	}
	if best != nil {
		tracker.notePoolAvailable()
		if current != nil && current.Name() != best.Name() &&
			udpCarrierOf(current) <= bestCarrier &&
			probeCarrier(current).CanCarry(requirePacket) && !tracker.isDeadFamily(current, family) &&
			current.AliveForTestUrl(testUrl) &&
			current.LastDelayForTestUrl(testUrl) != 0xffff &&
			current.LastDelayForTestUrl(testUrl) <= bestDelay+tolerance {
			return current
		}
		return best
	}
	if len(unproven) > 0 {
		tracker.notePoolAvailable()
		return tracker.rotate(bestCarrierOnly(unproven))
	}
	tracker.notePoolExhausted(len(udpClaiming))
	if len(udpClaiming) > 0 {
		return tracker.rotate(byCarrier(udpClaiming))
	}
	return nil
}
