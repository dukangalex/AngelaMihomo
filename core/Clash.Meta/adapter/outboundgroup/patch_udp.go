package outboundgroup

import (
	"net"
	"strings"
	"sync"
	"time"

	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

// UDP entry learning (WG landing over ws/xhttp entries).
//
// A url-test/fallback group picks its member by TCP delay only.
// That is fine for TCP traffic, but a chained WireGuard exit
// needs the entry to relay UDP, and plenty of ws/xhttp entry
// nodes claim udp:true while their server (or the CDN in front
// of it) refuses UDP streams: the stream opens, the first WG
// handshake packet goes out, and the server closes the
// transport ("read packet: ws closed: 1005", xhttp packet-up
// 400). ListenPacketContext itself succeeds, so the existing
// dial-failure retest never fires and every WG retry lands on
// the same UDP-dead entry until the tunnel times out.
//
// The group now learns from the first packet: a transport-
// closed error on the first read (or any first write error of
// that class) marks the member UDP-dead for a cooldown, and
// UDP picks skip dead members and members that do not claim
// UDP at all. A successful first read clears the mark. TCP
// picks are untouched, a manually fixed selection is never
// overridden, and when every member is UDP-dead the group
// falls back to its normal pick so the failure stays honest
// (never a direct bypass).
const udpDeadCooldown = 5 * time.Minute

type udpDeadTracker struct {
	mu     sync.Mutex
	dead   map[string]time.Time
	cursor int
}

// rotate returns the next candidate in round-robin order. It is
// used when no member is proven UDP-capable (all unmeasured, or
// every member learned UDP-dead): retries must cycle through
// the entries instead of hammering the single fastest-TCP one,
// which is exactly the entry that just refused UDP.
func (t *udpDeadTracker) rotate(candidates []C.Proxy) C.Proxy {
	if len(candidates) == 0 {
		return nil
	}
	t.mu.Lock()
	defer t.mu.Unlock()
	pick := candidates[t.cursor%len(candidates)]
	t.cursor++
	return pick
}

func (t *udpDeadTracker) mark(name string) {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.dead == nil {
		t.dead = make(map[string]time.Time)
	}
	t.dead[name] = time.Now()
}

func (t *udpDeadTracker) clear(name string) {
	t.mu.Lock()
	defer t.mu.Unlock()
	delete(t.dead, name)
}

func (t *udpDeadTracker) isDead(name string) bool {
	t.mu.Lock()
	defer t.mu.Unlock()
	at, ok := t.dead[name]
	if !ok {
		return false
	}
	if time.Since(at) > udpDeadCooldown {
		delete(t.dead, name)
		return false
	}
	return true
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
// on either side marks it.
type udpFirstPacketConn struct {
	C.PacketConn
	once    sync.Once
	onFirst func(err error)
}

func (c *udpFirstPacketConn) report(err error) {
	c.once.Do(func() { c.onFirst(err) })
}

func (c *udpFirstPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	n, addr, err := c.PacketConn.ReadFrom(p)
	if err == nil {
		c.report(nil)
	} else if isUDPTransportClosed(err) {
		c.report(err)
	}
	return n, addr, err
}

func (c *udpFirstPacketConn) WaitReadFrom() (data []byte, put func(), addr net.Addr, err error) {
	data, put, addr, err = c.PacketConn.WaitReadFrom()
	if err == nil {
		c.report(nil)
	} else if isUDPTransportClosed(err) {
		c.report(err)
	}
	return data, put, addr, err
}

func (c *udpFirstPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	n, err := c.PacketConn.WriteTo(p, addr)
	if err != nil && isUDPTransportClosed(err) {
		c.report(err)
	}
	return n, err
}

func (c *udpFirstPacketConn) Upstream() any {
	return c.PacketConn
}

// wrapUDPFirstPacket attaches the learning callback for one
// member pick. groupName/memberName only feed the log line;
// node names stay on-device, as with every other group log.
func wrapUDPFirstPacket(pc C.PacketConn, tracker *udpDeadTracker, groupName string, proxy C.Proxy, onDead func()) C.PacketConn {
	return &udpFirstPacketConn{
		PacketConn: pc,
		onFirst: func(err error) {
			if err == nil {
				tracker.clear(proxy.Name())
				return
			}
			tracker.mark(proxy.Name())
			log.Warnln("[UDP](%s) entry %s cannot relay UDP (%v); UDP picks skip it for %s",
				groupName, proxy.Name(), err, udpDeadCooldown)
			if onDead != nil {
				onDead()
			}
		},
	}
}

// pickUDPProxy returns the fastest alive member that claims
// UDP and is not learned UDP-dead, honouring tolerance against
// the current fast node.
//
// Real subscriptions differ from synthetic ones: most entry
// members have never been health-checked for the group's test
// URL (lazy check), so requiring AliveForTestUrl left no
// eligible member and the caller fell back to the fastest-TCP
// pick — the same UDP-refusing ws entry on every WG retry.
// Unmeasured members are therefore eligible too, ranked below
// measured-alive ones, and successive picks rotate through
// them so a silently-dropping entry (no transport close to
// learn from) cannot pin every retry. When every UDP-claiming
// member is learned dead, picks rotate through all of them:
// a mark can be a transient close, and cycling gives each
// entry a chance instead of re-hammering the fastest. It
// returns nil only when no member claims UDP at all; the
// caller then uses its normal pick (honest failure, never a
// direct bypass).
func pickUDPProxy(proxies []C.Proxy, testUrl string, tracker *udpDeadTracker, current C.Proxy, tolerance uint16) C.Proxy {
	var best C.Proxy
	var bestDelay uint16
	bestTier := 99
	var unmeasured []C.Proxy
	var udpClaiming []C.Proxy
	for _, proxy := range proxies {
		if !proxy.SupportUDP() {
			continue
		}
		udpClaiming = append(udpClaiming, proxy)
		if tracker.isDead(proxy.Name()) {
			continue
		}
		if !proxy.AliveForTestUrl(testUrl) {
			unmeasured = append(unmeasured, proxy)
			continue
		}
		// TCP delay alone picks the fastest ws entry, which is
		// usually the one whose CDN refuses UDP. Rank by how
		// inherently the protocol carries UDP first, delay
		// second: QUIC-family entries relay UDP by construction,
		// ss/socks/snell natively, while vless/vmess/trojan
		// depend on transport (ws/xhttp behind a CDN often
		// cannot). Learned-dead marks still override the tier.
		tier := udpNativeTier(proxy.Type())
		delay := proxy.LastDelayForTestUrl(testUrl)
		if best == nil || tier < bestTier || (tier == bestTier && delay < bestDelay) {
			best, bestDelay, bestTier = proxy, delay, tier
		}
	}
	if best != nil {
		if current != nil && current.Name() != best.Name() &&
			udpNativeTier(current.Type()) <= bestTier &&
			current.SupportUDP() && !tracker.isDead(current.Name()) &&
			current.AliveForTestUrl(testUrl) &&
			current.LastDelayForTestUrl(testUrl) <= bestDelay+tolerance {
			return current
		}
		return best
	}
	if len(unmeasured) > 0 {
		return tracker.rotate(unmeasured)
	}
	if len(udpClaiming) > 0 {
		return tracker.rotate(udpClaiming)
	}
	return nil
}

// udpNativeTier ranks adapter types by how inherently they
// relay UDP (lower is more inherent). See pickUDPProxy.
func udpNativeTier(t C.AdapterType) int {
	switch t {
	case C.Hysteria, C.Hysteria2, C.Tuic, C.WireGuard, C.Masque, C.ShadowQuic:
		return 0
	case C.Shadowsocks, C.ShadowsocksR, C.Socks5, C.Snell, C.Mieru:
		return 1
	default:
		return 2
	}
}
