package outbound

import (
	"context"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"net"
	"net/netip"
	"strings"
	"sync"
	"sync/atomic"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"

	wgconn "github.com/metacubex/wireguard-go/conn"
	"github.com/metacubex/wireguard-go/device"
	mdns "github.com/miekg/dns"
	"golang.org/x/crypto/curve25519"
)

// Synthetic chained-WireGuard tests (combined14 batch G): a pure
// IPv6 WG exit behind a ws entry. No real subscription, no real
// endpoint, loopback only. The WG server is a local wireguard-go
// device on [::1] (or 127.0.0.1 for the v4 control); the "entry"
// is a fake dialer standing in for the entry group: its first
// packet conn dies the way a ws server refusing UDP does
// ("ws closed: 1005"), later conns relay real UDP to the server.

func wgKeypair(t *testing.T) (privB64, pubHex string) {
	t.Helper()
	var priv [32]byte
	if _, err := rand.Read(priv[:]); err != nil {
		t.Fatal(err)
	}
	priv[0] &= 248
	priv[31] = (priv[31] & 127) | 64
	pub, err := curve25519.X25519(priv[:], curve25519.Basepoint)
	if err != nil {
		t.Fatal(err)
	}
	return base64.StdEncoding.EncodeToString(priv[:]), hex.EncodeToString(pub)
}

// startWGServer runs a WG device whose tunnel side echoes TCP on
// fd00::1:80 (v6) or 10.9.0.1:80 (v4). The server bind is an
// in-process datagram pipe (the sandbox forbids UDP sockets);
// the fake entry dialer plugs the client into it, exactly where
// a real entry's UDP relay would deliver the packets. Returns
// the pipe bind and the server public key (hex).
func startWGServer(t *testing.T, v6 bool, clientPubHex string) (*pipeBind, string) {
	t.Helper()
	serverPrivB64, serverPubHex := wgKeypair(t)
	serverPrivRaw, _ := base64.StdEncoding.DecodeString(serverPrivB64)

	var localPrefix, allowed string
	if v6 {
		localPrefix, allowed = "fd00::1/128", "fd00::2/128"
	} else {
		localPrefix, allowed = "10.9.0.1/32", "10.9.0.2/32"
	}
	prefix := netip.MustParsePrefix(localPrefix)
	stack, err := newIPStack(IPStackOption{Mode: ipStackMips}, []netip.Prefix{prefix}, 1408)
	if err != nil {
		t.Fatal(err)
	}
	tunDevice, err := newWireguardDevice(stack)
	if err != nil {
		t.Fatal(err)
	}
	logger := &device.Logger{
		Verbosef: func(string, ...interface{}) {},
		Errorf:   func(string, ...interface{}) {},
	}
	bind := newPipeBind()
	dev := device.NewDevice(tunDevice, bind, logger, 0)
	t.Cleanup(dev.Close)
	ipc := fmt.Sprintf("private_key=%s\nlisten_port=51820\npublic_key=%s\nallowed_ip=%s\n",
		hex.EncodeToString(serverPrivRaw), clientPubHex, allowed)
	if err := dev.IpcSet(ipc); err != nil {
		t.Fatal(err)
	}
	if err := dev.Up(); err != nil {
		t.Fatal(err)
	}
	ln, err := stack.ListenTCP(context.Background(), "tcp",
		netip.AddrPortFrom(prefix.Addr(), 80))
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { ln.Close() })
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			go func(c net.Conn) {
				defer c.Close()
				_, _ = io.Copy(c, c)
			}(c)
		}
	}()
	return bind, serverPubHex
}

// fakeEntryGroupDialer stands in for the entry group dialer the
// WG bind dials through. The first failFirst packet conns die on
// first read with failErr (ws server refusing UDP); the rest are
// real UDP sockets to the WG endpoint.
type fakeEntryGroupDialer struct {
	failFirst int32
	failErr   error
	dials     atomic.Int32
	bind      *pipeBind
}

// The WG bind dials its endpoint as a connected UDP conn
// (isConnect), which the real entry dialer turns into the entry
// group's ListenPacketContext. Mirror that here.
func (d *fakeEntryGroupDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	n := d.dials.Add(1)
	if n <= d.failFirst {
		return &dyingConn{err: d.failErr}, nil
	}
	ch := make(chan []byte, 64)
	d.bind.toClient.Store(ch)
	return &pipeConn{in: ch, out: d.bind.fromClient, closed: make(chan struct{})}, nil
}

type dyingConn struct{ err error }

func (c *dyingConn) Read(p []byte) (int, error) {
	time.Sleep(20 * time.Millisecond)
	return 0, c.err
}
func (c *dyingConn) Write(p []byte) (int, error)        { return len(p), nil }
func (c *dyingConn) Close() error                       { return nil }
func (c *dyingConn) LocalAddr() net.Addr                { return &net.UDPAddr{} }
func (c *dyingConn) RemoteAddr() net.Addr               { return &net.UDPAddr{} }
func (c *dyingConn) SetDeadline(t time.Time) error      { return nil }
func (c *dyingConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *dyingConn) SetWriteDeadline(t time.Time) error { return nil }

func (d *fakeEntryGroupDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	n := d.dials.Add(1)
	if n <= d.failFirst {
		return &dyingPacketConn{err: d.failErr}, nil
	}
	ch := make(chan []byte, 64)
	d.bind.toClient.Store(ch)
	return &pipePacketConn{pipeConn: &pipeConn{in: ch, out: d.bind.fromClient, closed: make(chan struct{})}}, nil
}

type dyingPacketConn struct{ err error }

func (c *dyingPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	// The ws server accepts the stream, takes the first packet,
	// then closes: the read side reports the close.
	time.Sleep(20 * time.Millisecond)
	return 0, nil, c.err
}
func (c *dyingPacketConn) WriteTo(p []byte, addr net.Addr) (int, error) { return len(p), nil }
func (c *dyingPacketConn) Close() error                                 { return nil }
func (c *dyingPacketConn) LocalAddr() net.Addr                          { return &net.UDPAddr{} }
func (c *dyingPacketConn) SetDeadline(t time.Time) error                { return nil }
func (c *dyingPacketConn) SetReadDeadline(t time.Time) error            { return nil }
func (c *dyingPacketConn) SetWriteDeadline(t time.Time) error           { return nil }

// newChainedWG builds server+client with matching keys. entry is
// injected as DialerForAPI (the entry-group stand-in) and
// DialerProxy is set so the chained single-family paths engage.
func newChainedWG(t *testing.T, v6 bool, entry *fakeEntryGroupDialer) (*WireGuard, string) {
	return newWGWithEntry(t, v6, entry, true)
}

func newWGWithEntry(t *testing.T, v6 bool, entry *fakeEntryGroupDialer, chained bool) (*WireGuard, string) {
	t.Helper()
	clientPrivB64, clientPubHex := wgKeypair(t)
	bind, serverPubHex := startWGServer(t, v6, clientPubHex)
	entry.bind = bind
	port := 51820
	serverPubRaw, _ := hex.DecodeString(serverPubHex)
	opt := WireGuardOption{
		Name:       "wg-exit-example",
		Port:       port,
		PrivateKey: clientPrivB64,
		PublicKey:  base64.StdEncoding.EncodeToString(serverPubRaw),
		UDP:        true,
	}
	if chained {
		opt.BasicOption.DialerProxy = "entry-example"
	}
	opt.BasicOption.DialerForAPI = entry
	var echoAddr string
	if v6 {
		opt.Server = "::1"
		opt.Ipv6 = "fd00::2"
		echoAddr = "fd00::1"
	} else {
		opt.Server = "127.0.0.1"
		opt.Ip = "10.9.0.2"
		echoAddr = "10.9.0.1"
	}
	w, err := NewWireGuard(opt)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { w.Close() })
	return w, echoAddr
}

func wgEchoRoundTrip(t *testing.T, w *WireGuard, echoAddr string, timeout time.Duration) error {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()
	md := &C.Metadata{DstIP: netip.MustParseAddr(echoAddr), DstPort: 80}
	conn, err := w.DialContext(ctx, md)
	if err != nil {
		return err
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(timeout))
	if _, err := conn.Write([]byte("ping")); err != nil {
		return err
	}
	buf := make([]byte, 4)
	if _, err := io.ReadFull(conn, buf); err != nil {
		return err
	}
	if string(buf) != "ping" {
		return fmt.Errorf("echo = %q", buf)
	}
	return nil
}

// Control: pure-IPv6 WG exit, entry relays UDP fine from the
// first dial — handshake and in-tunnel TCP work.
func TestChainedWGv6EntryRelaysUDP(t *testing.T) {
	entry := &fakeEntryGroupDialer{}
	w, echo := newChainedWG(t, true, entry)
	if err := wgEchoRoundTrip(t, w, echo, 10*time.Second); err != nil {
		t.Fatalf("chained v6 WG echo: %v (entry dials=%d)", err, entry.dials.Load())
	}
}

// The reported failure shape: the first entry's ws server closes
// the UDP stream (1005). The bind must redial (the group has
// learned that entry UDP-dead and picks the next), and the
// handshake must complete on the next entry.
func TestChainedWGv6RedialsAfterWSClosed(t *testing.T) {
	// ws server refusing UDP and xhttp mode rejection are the
	// same scene: first entry dies on the first packet, the
	// handshake must complete on the next entry.
	for _, failErr := range []error{
		errors.New("read packet: ws closed: 1005"),
		errors.New("xhttp packet-up bad status: 400 Bad Request"),
	} {
		entry := &fakeEntryGroupDialer{failFirst: 1, failErr: failErr}
		w, echo := newChainedWG(t, true, entry)
		start := time.Now()
		if err := wgEchoRoundTrip(t, w, echo, 15*time.Second); err != nil {
			t.Fatalf("chained v6 WG echo after %v: %v (entry dials=%d, %s)",
				failErr, err, entry.dials.Load(), time.Since(start))
		}
		t.Logf("recovered from %v in %s after %d entry dials",
			failErr, time.Since(start), entry.dials.Load())
	}
}

// Pure-IPv6 WG alone (unchained, the user's working control):
// same tunnel, no entry in between.
func TestUnchainedWGv6Alone(t *testing.T) {
	entry := &fakeEntryGroupDialer{}
	w, echo := newWGWithEntry(t, true, entry, false)
	if err := wgEchoRoundTrip(t, w, echo, 10*time.Second); err != nil {
		t.Fatalf("unchained v6 WG echo: %v", err)
	}
}

// v4 control for the same redial path.
func TestChainedWGv4RedialsAfterWSClosed(t *testing.T) {
	entry := &fakeEntryGroupDialer{
		failFirst: 1,
		failErr:   errors.New("read packet: ws closed: 1005"),
	}
	w, echo := newChainedWG(t, false, entry)
	if err := wgEchoRoundTrip(t, w, echo, 15*time.Second); err != nil {
		t.Fatalf("chained v4 WG echo after ws closed: %v (entry dials=%d)", err, entry.dials.Load())
	}
}

// When every entry refuses UDP, the bind's receive loop must not
// hammer the entry with a fresh ws dial per loop iteration: dial
// attempts back off instead of spinning at dial-RTT rate.
func TestChainedWGAllEntriesRefuseUDPBacksOff(t *testing.T) {
	entry := &fakeEntryGroupDialer{
		failFirst: 1 << 30,
		failErr:   errors.New("read packet: ws closed: 1005"),
	}
	w, echo := newChainedWG(t, true, entry)
	_ = wgEchoRoundTrip(t, w, echo, 6*time.Second) // expected to fail
	dials := entry.dials.Load()
	t.Logf("entry dials in ~6s of total UDP refusal: %d", dials)
	if dials > 40 {
		t.Fatalf("entry dial storm: %d dials in 6s, want backed off (<=40)", dials)
	}
}

// pipeBind is the WG server's conn.Bind over in-process channels.
type pipeBind struct {
	fromClient chan []byte
	toClient   atomic.Value // chan []byte, swapped on each entry redial
	mu         sync.Mutex
	closed     chan struct{} // recreated on each Open; device closes the bind on config updates
}

func newPipeBind() *pipeBind {
	b := &pipeBind{fromClient: make(chan []byte, 64), closed: make(chan struct{})}
	b.toClient.Store(make(chan []byte, 64))
	return b
}

func (b *pipeBind) Open(port uint16) ([]wgconn.ReceiveFunc, uint16, error) {
	b.mu.Lock()
	b.closed = make(chan struct{})
	closed := b.closed
	b.mu.Unlock()
	receive := func(packets [][]byte, sizes []int, eps []wgconn.Endpoint) (int, error) {
		select {
		case pkt := <-b.fromClient:
			sizes[0] = copy(packets[0], pkt)
			eps[0] = pipeEndpoint{addr: netip.MustParseAddrPort("[2001:db8::99]:40000")}
			return 1, nil
		case <-closed:
			return 0, net.ErrClosed
		}
	}
	return []wgconn.ReceiveFunc{receive}, port, nil
}

func (b *pipeBind) Close() error {
	b.mu.Lock()
	defer b.mu.Unlock()
	select {
	case <-b.closed:
	default:
		close(b.closed)
	}
	return nil
}
func (b *pipeBind) SetMark(mark uint32) error { return nil }
func (b *pipeBind) BatchSize() int            { return 1 }
func (b *pipeBind) ParseEndpoint(s string) (wgconn.Endpoint, error) {
	ap, err := netip.ParseAddrPort(s)
	if err != nil {
		return nil, err
	}
	return pipeEndpoint{addr: ap}, nil
}
func (b *pipeBind) Send(bufs [][]byte, ep wgconn.Endpoint) error {
	ch := b.toClient.Load().(chan []byte)
	for _, buf := range bufs {
		pkt := append([]byte(nil), buf...)
		ch <- pkt
	}
	return nil
}

type pipeEndpoint struct{ addr netip.AddrPort }

func (e pipeEndpoint) ClearSrc()           {}
func (e pipeEndpoint) SrcToString() string { return e.addr.String() }
func (e pipeEndpoint) DstToString() string { return e.addr.String() }
func (e pipeEndpoint) DstToBytes() []byte  { return e.addr.Addr().AsSlice() }
func (e pipeEndpoint) DstIP() netip.Addr   { return e.addr.Addr() }
func (e pipeEndpoint) SrcIP() netip.Addr   { return e.addr.Addr() }

// pipeConn is the client side of the pipe: one Read = one
// datagram, as a connected UDP conn through the entry relay.
type pipeConn struct {
	in        chan []byte
	out       chan []byte
	closed    chan struct{}
	closeOnce sync.Once
}

func (c *pipeConn) Read(p []byte) (int, error) {
	select {
	case pkt := <-c.in:
		return copy(p, pkt), nil
	case <-c.closed:
		return 0, net.ErrClosed
	}
}
func (c *pipeConn) Write(p []byte) (int, error) {
	pkt := append([]byte(nil), p...)
	select {
	case c.out <- pkt:
		return len(p), nil
	case <-c.closed:
		return 0, net.ErrClosed
	}
}
func (c *pipeConn) Close() error {
	c.closeOnce.Do(func() { close(c.closed) })
	return nil
}
func (c *pipeConn) LocalAddr() net.Addr                { return &net.UDPAddr{} }
func (c *pipeConn) RemoteAddr() net.Addr               { return &net.UDPAddr{} }
func (c *pipeConn) SetDeadline(t time.Time) error      { return nil }
func (c *pipeConn) SetReadDeadline(t time.Time) error  { return nil }
func (c *pipeConn) SetWriteDeadline(t time.Time) error { return nil }

type pipePacketConn struct{ *pipeConn }

func (c *pipePacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	n, err := c.pipeConn.Read(p)
	return n, &net.UDPAddr{}, err
}
func (c *pipePacketConn) WriteTo(p []byte, addr net.Addr) (int, error) {
	return c.pipeConn.Write(p)
}

// ECH config resolution under the entry-DNS race budget: the
// bootstrap HTTPS-record query is slower than the 2.5s
// queryEntryDNS budget, so the ws dial dies with
// "resolve ECH config error: context canceled" even though the
// entry itself is fine. After the fix the ECH fetch is detached
// and cached: the first dial may still miss the budget, but the
// next dial must not re-pay the slow query.
type slowECHResolver struct {
	delay time.Duration
	calls atomic.Int32
}

func (r *slowECHResolver) LookupIP(ctx context.Context, host string) ([]netip.Addr, error) {
	return []netip.Addr{netip.MustParseAddr("127.0.0.1")}, nil
}
func (r *slowECHResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	return []netip.Addr{netip.MustParseAddr("127.0.0.1")}, nil
}
func (r *slowECHResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	return nil, nil
}
func (r *slowECHResolver) ResolveECH(ctx context.Context, host string) ([]byte, error) {
	r.calls.Add(1)
	select {
	case <-time.After(r.delay):
		// A syntactically present config list; the dial will fail
		// later at TLS to the dead local port, which is fine —
		// what matters is it no longer fails at ECH resolution.
		return []byte{0, 0}, nil
	case <-ctx.Done():
		return nil, ctx.Err()
	}
}
func (r *slowECHResolver) ExchangeContext(ctx context.Context, m *mdns.Msg) (*mdns.Msg, error) {
	return nil, nil
}
func (r *slowECHResolver) Invalid() bool    { return true }
func (r *slowECHResolver) ClearCache()      {}
func (r *slowECHResolver) ResetConnection() {}

func TestECHSlowBootstrapDoesNotPoisonEveryDial(t *testing.T) {
	slow := &slowECHResolver{delay: 3 * time.Second}
	old := resolver.ProxyServerHostResolver
	resolver.ProxyServerHostResolver = slow
	t.Cleanup(func() { resolver.ProxyServerHostResolver = old })
	// The ECH cache is process-wide (combined22); start cold.
	echFetchers.Delete("entry.example.com")
	t.Cleanup(func() { echFetchers.Delete("entry.example.com") })

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { ln.Close() })
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			go func(c net.Conn) { _, _ = io.Copy(io.Discard, c); c.Close() }(c)
		}
	}()
	entry, err := NewVless(VlessOption{
		Name:           "ws-entry-example",
		Server:         "127.0.0.1",
		ServerName:     "entry.example.com",
		Port:           ln.Addr().(*net.TCPAddr).Port,
		UUID:           "00000000-0000-4000-8000-000000000001",
		TLS:            true,
		UDP:            true,
		Network:        "ws",
		SkipCertVerify: true,
		ECHOpts:        ECHOptions{Enable: true},
		WSOpts:         WSOptions{Path: "/ws"},
	})
	if err != nil {
		t.Fatal(err)
	}
	md := &C.Metadata{DstIP: netip.MustParseAddr("1.1.1.1"), DstPort: 53}

	// First dial under the entry-DNS budget: ECH query (3s)
	// outlives it — the reported error.
	ctx, cancel := context.WithTimeout(context.Background(), wgEntryDNSTimeout)
	_, err1 := entry.ListenPacketContext(ctx, md.Clone())
	cancel()
	t.Logf("first dial err: %v", err1)
	if err1 == nil || !strings.Contains(err1.Error(), "resolve ECH config error") {
		t.Fatalf("first dial err = %v, want ECH resolution failure under budget", err1)
	}

	// Let the detached fetch land, then dial again under the
	// same budget: ECH must come from cache, not another 3s
	// query dying at the budget.
	time.Sleep(1500 * time.Millisecond)
	ctx2, cancel2 := context.WithTimeout(context.Background(), wgEntryDNSTimeout)
	start := time.Now()
	_, err2 := entry.ListenPacketContext(ctx2, md.Clone())
	cancel2()
	t.Logf("second dial err after %s: %v (ECH queries=%d)", time.Since(start), err2, slow.calls.Load())
	if err2 != nil && strings.Contains(err2.Error(), "resolve ECH config error") {
		t.Fatalf("second dial still dies at ECH resolution: %v", err2)
	}
	if slow.calls.Load() != 1 {
		t.Fatalf("ECH bootstrap queries = %d, want 1 (cached)", slow.calls.Load())
	}
}
