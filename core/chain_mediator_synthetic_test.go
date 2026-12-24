package main

// Synthetic acceptance for the native mediator conversion
// (combined16, design: mediator-conversion-design.md). The
// mediator is a traffic translator: whatever protocol the
// exit speaks, the entry must carry it in a form the entry
// server understands, in both directions, with zero user
// configuration. These tests stand up the whole path on
// loopback with the vendored kernel itself:
//
//	entry server (vless/vmess inbound, ws or tcp)
//	  -> real UDP relay to a pure-IPv6 WireGuard exit server
//	  -> inner TCP/UDP echo inside the WG tunnel
//
// The client side is a full parsed config whose WG exit
// chains through the entry via dialer-proxy, exactly the
// shape the chain policy generates. Assertions cover both
// directions (request encapsulation and reply
// decapsulation), exit identity (the echo server must see
// the WG tunnel address, never the entry), and zero leak
// (the entry relay only ever sees the WG endpoint).
//
// The sandbox forbids UDP sockets, so this suite is gated:
// it skips unless ANGELA_SYNTHETIC_MEDIATOR=1. Run it in a
// real environment (CI or the spare device):
//
//	cd core && ANGELA_SYNTHETIC_MEDIATOR=1 \
//	  go test -run TestMediatorSynthetic -count=1 -v .
//
// A skip here is not a pass; the gate exists so the suite
// never silently pretends the sandbox verified UDP.

import (
	"context"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"io"
	"net"
	"net/netip"
	"os"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/listener/inbound"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mipstack"
	wgconn "github.com/metacubex/wireguard-go/conn"
	"github.com/metacubex/wireguard-go/device"
	"github.com/metacubex/wireguard-go/tun"
	"golang.org/x/crypto/curve25519"
)

func mediatorGate(t *testing.T) {
	t.Helper()
	if os.Getenv("ANGELA_SYNTHETIC_MEDIATOR") != "1" {
		t.Skip("synthetic mediator suite needs real UDP sockets; " +
			"run: ANGELA_SYNTHETIC_MEDIATOR=1 go test -run TestMediatorSynthetic -count=1 -v . (in core/)")
	}
}

// relayTunnel is the entry server's egress: it really dials
// the destination the entry client asked for, recording
// every UDP destination so tests can prove only the WG
// endpoint was ever contacted. dropUDP simulates an entry
// server with no UDP carriage at all (mux refused /
// blackholed): packets vanish, nothing reaches the exit.
type relayTunnel struct {
	dropUDP bool

	mu      sync.Mutex
	udpDst  []netip.AddrPort
	udpSess map[string]*net.UDPConn
}

func newRelayTunnel(dropUDP bool) *relayTunnel {
	return &relayTunnel{dropUDP: dropUDP, udpSess: map[string]*net.UDPConn{}}
}

func (r *relayTunnel) HandleTCPConn(c net.Conn, metadata *constant.Metadata) {
	defer c.Close()
	dst := metadata.AddrPort()
	if !dst.IsValid() {
		return
	}
	up, err := net.DialTimeout("tcp", dst.String(), 5*time.Second)
	if err != nil {
		return
	}
	defer up.Close()
	go func() { _, _ = io.Copy(up, c); _ = up.Close() }()
	_, _ = io.Copy(c, up)
}

func (r *relayTunnel) HandleUDPPacket(packet constant.UDPPacket, metadata *constant.Metadata) {
	defer packet.Drop()
	dst := metadata.AddrPort()
	if !dst.IsValid() {
		return
	}
	r.mu.Lock()
	r.udpDst = append(r.udpDst, dst)
	r.mu.Unlock()
	if r.dropUDP {
		return
	}
	key := fmt.Sprintf("%v|%v", metadata.SrcIP, metadata.SrcPort)
	r.mu.Lock()
	sess, ok := r.udpSess[key]
	if !ok {
		uc, err := net.DialUDP("udp", nil, net.UDPAddrFromAddrPort(dst))
		if err != nil {
			r.mu.Unlock()
			return
		}
		sess = uc
		r.udpSess[key] = uc
		go func() {
			buf := make([]byte, 65535)
			for {
				_ = uc.SetReadDeadline(time.Now().Add(30 * time.Second))
				n, addr, err := uc.ReadFromUDP(buf)
				if err != nil {
					return
				}
				_, _ = packet.WriteBack(buf[:n], addr)
			}
		}()
	}
	r.mu.Unlock()
	_, _ = sess.Write(packet.Data())
}

func (r *relayTunnel) NatTable() constant.NatTable { return nil }

func (r *relayTunnel) udpDestinations() []netip.AddrPort {
	r.mu.Lock()
	defer r.mu.Unlock()
	return append([]netip.AddrPort(nil), r.udpDst...)
}

// wgExitServer is a pure-IPv6-endpoint WireGuard server
// whose tunnel carries an inner echo service. The echo
// reply names the source address it observed, which is how
// exit identity is asserted.
type wgExitServer struct {
	port     int
	clientIP netip.Addr
	innerIP  netip.Addr
	dev      *device.Device
	stack    *mipstack.Stack

	mu       sync.Mutex
	contacts int
}

func wgKeyPair(t *testing.T) (privB64, pubB64 string, privHex, pubHex string) {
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
	return base64.StdEncoding.EncodeToString(priv[:]),
		base64.StdEncoding.EncodeToString(pub),
		hex.EncodeToString(priv[:]), hex.EncodeToString(pub)
}

// startWGExit builds the exit server and returns it plus
// the client keypair the config must use.
func startWGExit(t *testing.T) (srv *wgExitServer, clientPrivB64, serverPubB64 string) {
	t.Helper()
	innerIP := netip.MustParseAddr("fd00::1")
	clientIP := netip.MustParseAddr("fd00::2")
	stack, err := mipstack.New(mipstack.Config{
		LocalAddresses: []netip.Prefix{netip.PrefixFrom(innerIP, 128)},
		MTU:            1280,
	})
	if err != nil {
		t.Fatal(err)
	}
	if err := stack.Start(); err != nil {
		t.Fatal(err)
	}
	clientPrivB64, _, _, clientPubHex := wgKeyPair(t)
	_, serverPubB64, serverPrivHex, _ := wgKeyPair(t)

	dev := device.NewDevice(&mediatorTunDevice{Stack: stack, events: make(chan tun.Event, 1)}, wgconn.NewStdNetBind(),
		device.NewLogger(device.LogLevelError, "wg-exit "), 1)
	ipc := fmt.Sprintf("private_key=%s\nlisten_port=0\npublic_key=%s\nallowed_ip=%s/128\n",
		serverPrivHex, clientPubHex, clientIP)
	if err := dev.IpcSet(ipc); err != nil {
		t.Fatal(err)
	}
	if err := dev.Up(); err != nil {
		t.Fatal(err)
	}
	got, err := dev.IpcGet()
	if err != nil {
		t.Fatal(err)
	}
	port := 0
	for _, line := range strings.Split(got, "\n") {
		if v, ok := strings.CutPrefix(line, "listen_port="); ok {
			port, _ = strconv.Atoi(strings.TrimSpace(v))
		}
	}
	if port == 0 {
		t.Fatalf("wg exit server has no listen port: %q", got)
	}
	srv = &wgExitServer{
		port: port, clientIP: clientIP, innerIP: innerIP,
		dev: dev, stack: stack,
	}
	t.Cleanup(func() { dev.Close() })
	srv.serveEcho(t)
	return srv, clientPrivB64, serverPubB64
}

func (s *wgExitServer) serveEcho(t *testing.T) {
	t.Helper()
	ctx := context.Background()
	tcpLn, err := s.stack.ListenTCP(ctx, "tcp",
		netip.AddrPortFrom(s.innerIP, 18080))
	if err != nil {
		t.Fatal(err)
	}
	go func() {
		for {
			c, err := tcpLn.Accept()
			if err != nil {
				return
			}
			go func(c net.Conn) {
				defer c.Close()
				s.mu.Lock()
				s.contacts++
				s.mu.Unlock()
				buf := make([]byte, 4096)
				n, err := c.Read(buf)
				if err != nil {
					return
				}
				src := c.RemoteAddr().String()
				_, _ = fmt.Fprintf(c, "src=%s echo=%s", src, buf[:n])
			}(c)
		}
	}()
	udpLn, err := s.stack.ListenUDP(ctx, "udp",
		netip.AddrPortFrom(s.innerIP, 18081))
	if err != nil {
		t.Fatal(err)
	}
	go func() {
		buf := make([]byte, 4096)
		for {
			n, addr, err := udpLn.ReadFrom(buf)
			if err != nil {
				return
			}
			s.mu.Lock()
			s.contacts++
			s.mu.Unlock()
			reply := fmt.Sprintf("src=%s echo=%s", addr.String(), buf[:n])
			_, _ = udpLn.WriteTo([]byte(reply), addr)
		}
	}()
}

func (s *wgExitServer) contactCount() int {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.contacts
}

const mediatorUUID = "123e4567-e89b-12d3-a456-426614174000"

// startEntryServer starts a vless or vmess inbound (ws when
// wsPath is set, plain tcp otherwise) egressing through
// the relay tunnel. Returns the listen port.
func startEntryServer(t *testing.T, proto, wsPath string, relay *relayTunnel) int {
	t.Helper()
	base := inbound.BaseOption{Listen: "127.0.0.1", Port: "0"}
	var addr string
	switch proto {
	case "vless":
		in, err := inbound.NewVless(&inbound.VlessOption{
			BaseOption: base,
			Users:      []inbound.VlessUser{{UUID: mediatorUUID}},
			WsPath:     wsPath,
		})
		if err != nil {
			t.Fatal(err)
		}
		if err := in.Listen(relay); err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { _ = in.Close() })
		addr = in.Address()
	case "vmess":
		in, err := inbound.NewVmess(&inbound.VmessOption{
			BaseOption: base,
			Users:      []inbound.VmessUser{{UUID: mediatorUUID}},
			WsPath:     wsPath,
		})
		if err != nil {
			t.Fatal(err)
		}
		if err := in.Listen(relay); err != nil {
			t.Fatal(err)
		}
		t.Cleanup(func() { _ = in.Close() })
		addr = in.Address()
	default:
		t.Fatalf("unknown entry proto %q", proto)
	}
	_, portStr, err := net.SplitHostPort(addr)
	if err != nil {
		t.Fatal(err)
	}
	port, _ := strconv.Atoi(portStr)
	return port
}

// mediatorClientConfig builds the client config for one
// adapter combination and installs it as the live tunnel
// proxies, restoring the previous set afterwards.
func mediatorClientConfig(t *testing.T, entryYAML, exitExtra string,
	srv *wgExitServer, clientPrivB64, serverPubB64 string) constant.Proxy {
	t.Helper()
	profile := fmt.Sprintf(`
proxies:
%s
  - name: WgExit
    type: wireguard
    server: "::1"
    port: %d
    private-key: %s
    public-key: %s
    ipv6: fd00::2
    allowed-ips: ["fd00::/64"]
    udp: true
%s
proxy-groups:
  - {name: Manual, type: select, proxies: [WgExit]}
rules: ['MATCH,Manual']
`, entryYAML, srv.port, clientPrivB64, serverPubB64, exitExtra)
	raw := parsePatchProfile(t, profile)
	parsed := parseChainConfig(t, raw)
	oldProxies, oldProviders := tunnel.Proxies(), tunnel.Providers()
	tunnel.UpdateProxies(parsed.Proxies, parsed.Providers)
	t.Cleanup(func() { tunnel.UpdateProxies(oldProxies, oldProviders) })
	exit, ok := parsed.Proxies["WgExit"]
	if !ok {
		t.Fatal("WgExit missing from parsed config")
	}
	return exit
}

func entryYAML(proto string, port int, ws bool, packetEncoding string) string {
	network := ""
	wsOpts := ""
	if ws {
		network = "\n    network: ws"
		wsOpts = "\n    ws-opts: {path: /ws}"
	}
	extra := ""
	if proto == "vmess" {
		extra = "\n    cipher: auto\n    alterId: 0"
	}
	pe := ""
	if packetEncoding != "" {
		pe = "\n    packet-encoding: " + packetEncoding
	}
	return fmt.Sprintf(`  - name: Entry
    type: %s
    server: 127.0.0.1
    port: %d
    uuid: %s
    udp: true%s%s%s%s`, proto, port, mediatorUUID, extra, network, wsOpts, pe)
}

// assertBidirectional drives one TCP and one UDP exchange
// through the chained WG exit and checks exit identity on
// both replies (the return path is decapsulated by the
// same translation, so a one-way-only success fails here).
func assertBidirectional(t *testing.T, exit constant.Proxy, srv *wgExitServer) {
	t.Helper()
	ctx, cancel := context.WithTimeout(context.Background(), 20*time.Second)
	defer cancel()

	conn, err := exit.DialContext(ctx, &constant.Metadata{
		NetWork: constant.TCP,
		DstIP:   srv.innerIP,
		DstPort: 18080,
	})
	if err != nil {
		t.Fatalf("tcp dial through chained wg exit: %v", err)
	}
	defer conn.Close()
	_ = conn.SetDeadline(time.Now().Add(15 * time.Second))
	if _, err := conn.Write([]byte("ping-tcp")); err != nil {
		t.Fatalf("tcp write: %v", err)
	}
	buf := make([]byte, 4096)
	n, err := conn.Read(buf)
	if err != nil {
		t.Fatalf("tcp read (return path): %v", err)
	}
	reply := string(buf[:n])
	if !strings.Contains(reply, "echo=ping-tcp") {
		t.Fatalf("tcp reply = %q, want echo of ping-tcp", reply)
	}
	if !strings.Contains(reply, "src=[fd00::2]:") &&
		!strings.Contains(reply, "src=fd00::2:") {
		t.Fatalf("tcp exit identity = %q, want source fd00::2 (wg tunnel)", reply)
	}

	pc, err := exit.ListenPacketContext(ctx, &constant.Metadata{
		NetWork: constant.UDP,
		DstIP:   srv.innerIP,
		DstPort: 18081,
	})
	if err != nil {
		t.Fatalf("udp listen through chained wg exit: %v", err)
	}
	defer pc.Close()
	_ = pc.SetDeadline(time.Now().Add(15 * time.Second))
	dst := &net.UDPAddr{IP: srv.innerIP.AsSlice(), Port: 18081}
	if _, err := pc.WriteTo([]byte("ping-udp"), dst); err != nil {
		t.Fatalf("udp write: %v", err)
	}
	n, _, err = pc.ReadFrom(buf)
	if err != nil {
		t.Fatalf("udp read (return path): %v", err)
	}
	reply = string(buf[:n])
	if !strings.Contains(reply, "echo=ping-udp") {
		t.Fatalf("udp reply = %q, want echo of ping-udp", reply)
	}
	if !strings.Contains(reply, "fd00::2") {
		t.Fatalf("udp exit identity = %q, want source fd00::2 (wg tunnel)", reply)
	}
}

// assertNoLeak proves the entry relay only ever contacted
// the WG endpoint: the inner target and tunnel addresses
// never appear on the entry side (true chain, no bypass).
func assertNoLeak(t *testing.T, relay *relayTunnel, srv *wgExitServer) {
	t.Helper()
	want := netip.AddrPortFrom(netip.MustParseAddr("::1"), uint16(srv.port))
	for _, dst := range relay.udpDestinations() {
		if dst != want {
			t.Fatalf("entry relay contacted %v, want only wg endpoint %v", dst, want)
		}
	}
	if len(relay.udpDestinations()) == 0 {
		t.Fatal("entry relay saw no UDP: chain did not go through the entry")
	}
}

// Adapter combinations: every entry form the translator
// claims to adapt must carry the pure-IPv6 WG exit both
// ways. packetaddr rows pin the downgrade form the
// fallback chain tries when a server refuses mux.
func TestMediatorSyntheticAdapterCombinations(t *testing.T) {
	mediatorGate(t)
	cases := []struct {
		name           string
		proto          string
		ws             bool
		packetEncoding string
	}{
		{"vless-ws-xudp", "vless", true, "xudp"},
		{"vmess-ws-xudp", "vmess", true, "xudp"},
		{"vless-tcp-xudp", "vless", false, "xudp"},
		{"vmess-tcp-xudp", "vmess", false, "xudp"},
		{"vless-ws-packetaddr", "vless", true, "packetaddr"},
		{"vmess-ws-packetaddr", "vmess", true, "packetaddr"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			srv, clientPriv, serverPub := startWGExit(t)
			relay := newRelayTunnel(false)
			wsPath := ""
			if tc.ws {
				wsPath = "/ws"
			}
			port := startEntryServer(t, tc.proto, wsPath, relay)
			exit := mediatorClientConfig(t,
				entryYAML(tc.proto, port, tc.ws, tc.packetEncoding),
				"    dialer-proxy: Entry", srv, clientPriv, serverPub)
			assertBidirectional(t, exit, srv)
			assertNoLeak(t, relay, srv)
		})
	}
}

// Baseline: the same WG exit without an entry (native UDP)
// must keep working; the translator must not be required
// where no translation is needed.
func TestMediatorSyntheticDirectWG(t *testing.T) {
	mediatorGate(t)
	srv, clientPriv, serverPub := startWGExit(t)
	exit := mediatorClientConfig(t, "", "", srv, clientPriv, serverPub)
	assertBidirectional(t, exit, srv)
}

// Entry with no UDP carriage (server refuses mux /
// blackholes UDP): the chain must fail in bounded time,
// reach nothing, and leak nothing — never fall back to
// dialing the exit directly. Switching to a working entry
// then succeeds with the same exit (the behaviour the
// automatic entry rotation relies on).
func TestMediatorSyntheticBlackholeEntryThenSwitch(t *testing.T) {
	mediatorGate(t)
	srv, clientPriv, serverPub := startWGExit(t)

	deadRelay := newRelayTunnel(true)
	deadPort := startEntryServer(t, "vless", "/ws", deadRelay)
	exit := mediatorClientConfig(t,
		entryYAML("vless", deadPort, true, "xudp"),
		"    dialer-proxy: Entry", srv, clientPriv, serverPub)

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	start := time.Now()
	conn, err := exit.DialContext(ctx, &constant.Metadata{
		NetWork: constant.TCP,
		DstIP:   srv.innerIP,
		DstPort: 18080,
	})
	if err == nil {
		_ = conn.SetDeadline(time.Now().Add(5 * time.Second))
		_, _ = conn.Write([]byte("ping-tcp"))
		buf := make([]byte, 64)
		if _, rerr := conn.Read(buf); rerr == nil {
			t.Fatal("blackhole entry unexpectedly carried traffic")
		}
		_ = conn.Close()
	}
	if elapsed := time.Since(start); elapsed > 25*time.Second {
		t.Fatalf("blackhole failure took %v, want bounded", elapsed)
	}
	if got := srv.contactCount(); got != 0 {
		t.Fatalf("exit inner service contacted %d times via dead entry, want 0", got)
	}
	assertNoLeak(t, deadRelay, srv)

	// Switch entry: same exit, working vless-ws entry.
	relay := newRelayTunnel(false)
	port := startEntryServer(t, "vless", "/ws", relay)
	exit = mediatorClientConfig(t,
		entryYAML("vless", port, true, "xudp"),
		"    dialer-proxy: Entry", srv, clientPriv, serverPub)
	assertBidirectional(t, exit, srv)
	assertNoLeak(t, relay, srv)
}

// mediatorTunDevice adapts mipstack to tun.Device the same
// way the WG outbound does (Events/File/Start/Close shim).
type mediatorTunDevice struct {
	*mipstack.Stack
	events    chan tun.Event
	closeOnce sync.Once
}

func (d *mediatorTunDevice) File() *os.File { return nil }

func (d *mediatorTunDevice) Events() <-chan tun.Event { return d.events }

func (d *mediatorTunDevice) Start() error {
	d.events <- tun.EventUp
	return nil
}

func (d *mediatorTunDevice) Close() error {
	d.closeOnce.Do(func() { close(d.events) })
	return d.Stack.Close()
}
