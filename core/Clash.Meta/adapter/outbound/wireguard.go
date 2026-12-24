package outbound

import (
	"context"
	"encoding/base64"
	"encoding/hex"
	"errors"
	"fmt"
	"net"
	"net/netip"
	"os"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/atomic"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/proxydialer"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/component/slowdown"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/constant/features"
	"github.com/metacubex/mihomo/dns"
	"github.com/metacubex/mihomo/log"

	mdns "github.com/miekg/dns"

	amneziav3 "github.com/metacubex/amneziawg-go/device"
	amnezia "github.com/metacubex/amneziawg-go/device_v1"
	"github.com/metacubex/mipstack"
	wireguard "github.com/metacubex/sing-wireguard"
	"github.com/metacubex/wireguard-go/device"
	"github.com/metacubex/wireguard-go/tun"

	"github.com/metacubex/sing/common/debug"
	E "github.com/metacubex/sing/common/exceptions"
	M "github.com/metacubex/sing/common/metadata"
)

const (
	ipStackAuto   = "auto"
	ipStackGVisor = "gvisor"
	ipStackMips   = "mips"
)

type wireguardGoDevice interface {
	Close()
	IpcSet(uapiConf string) error
}

type WireGuard struct {
	*Base
	bind      *wireguard.ClientBind
	device    wireguardGoDevice
	tunDevice wireguardDevice
	resolver  resolver.Resolver

	runCtx        context.Context
	runCancel     context.CancelFunc
	deviceMutex   sync.Mutex
	initOk        atomic.Bool
	initMutex     sync.Mutex
	initErr       error
	option        WireGuardOption
	connectAddr   M.Socksaddr
	localPrefixes []netip.Prefix

	serverAddrMap   map[M.Socksaddr]netip.AddrPort
	serverAddrTime  atomic.TypedValue[time.Time]
	serverAddrMutex sync.Mutex
}

type WireGuardOption struct {
	BasicOption
	WireGuardPeerOption
	Name                string `proxy:"name"`
	Ip                  string `proxy:"ip,omitempty"`
	Ipv6                string `proxy:"ipv6,omitempty"`
	PrivateKey          string `proxy:"private-key"`
	Workers             int    `proxy:"workers,omitempty"`
	MTU                 int    `proxy:"mtu,omitempty"`
	UDP                 bool   `proxy:"udp,omitempty"`
	PersistentKeepalive int    `proxy:"persistent-keepalive,omitempty"`

	IPStack IPStackOption `proxy:"ip-stack,omitempty"`

	AmneziaWGOption *AmneziaWGOption `proxy:"amnezia-wg-option,omitempty"`

	Peers []WireGuardPeerOption `proxy:"peers,omitempty"`

	RemoteDnsResolve bool     `proxy:"remote-dns-resolve,omitempty"`
	Dns              []string `proxy:"dns,omitempty"`

	RefreshServerIPInterval int `proxy:"refresh-server-ip-interval,omitempty"`
}

type WireGuardPeerOption struct {
	Server       string   `proxy:"server,omitempty"`
	Port         int      `proxy:"port,omitempty"`
	PublicKey    string   `proxy:"public-key,omitempty"`
	PreSharedKey string   `proxy:"pre-shared-key,omitempty"`
	Reserved     []uint8  `proxy:"reserved,omitempty"`
	AllowedIPs   []string `proxy:"allowed-ips,omitempty"`
}

type AmneziaWGOption struct {
	Version int `proxy:"version,omitempty"` // Only version 3 uses the v3 implementation; all other values use the legacy implementation.

	JC   int `proxy:"jc,omitempty"`
	JMin int `proxy:"jmin,omitempty"`
	JMax int `proxy:"jmax,omitempty"`
	S1   int `proxy:"s1,omitempty"`
	S2   int `proxy:"s2,omitempty"`
	S3   int `proxy:"s3,omitempty"` // AmneziaWG v1.5+
	S4   int `proxy:"s4,omitempty"` // AmneziaWG v1.5+

	// H1-H4 accept uint32 values in v1.x and uint32 values or ranges in v2+.
	// WeaklyTypedInput accepts both numeric and string representations.
	H1 string `proxy:"h1,omitempty"`
	H2 string `proxy:"h2,omitempty"`
	H3 string `proxy:"h3,omitempty"`
	H4 string `proxy:"h4,omitempty"`

	I1 string `proxy:"i1,omitempty"` // AmneziaWG v1.5+
	I2 string `proxy:"i2,omitempty"` // AmneziaWG v1.5+
	I3 string `proxy:"i3,omitempty"` // AmneziaWG v1.5+
	I4 string `proxy:"i4,omitempty"` // AmneziaWG v1.5+
	I5 string `proxy:"i5,omitempty"` // AmneziaWG v1.5+

	J1    string `proxy:"j1,omitempty"`    // AmneziaWG v1.5 only (removed in v2+)
	J2    string `proxy:"j2,omitempty"`    // AmneziaWG v1.5 only (removed in v2+)
	J3    string `proxy:"j3,omitempty"`    // AmneziaWG v1.5 only (removed in v2+)
	Itime int64  `proxy:"itime,omitempty"` // AmneziaWG v1.5 only (removed in v2+)

	// AmneziaWG v3+ only. Version must be 3, and these options cannot be combined with the v1.5-only options above.
	HeaderProtectionKey    string `proxy:"header-protection-key,omitempty"`
	ContentPaddingAddition string `proxy:"content-padding-addition,omitempty"`
	RekeyAfterTime         string `proxy:"rekey-after-time,omitempty"`
	RekeyTimeout           string `proxy:"rekey-timeout,omitempty"`
	RejectAfterTime        string `proxy:"reject-after-time,omitempty"`
	KeepaliveTimeout       string `proxy:"keepalive-timeout,omitempty"`
	MaxHandshakeAttempts   string `proxy:"max-handshake-attempts,omitempty"`
	RandomTrailers         bool   `proxy:"random-trailers,omitempty"` // AmneziaWG v3.1+
	DisableCookies         bool   `proxy:"disable-cookies,omitempty"` // AmneziaWG v3.1+
}

type IPStackOption struct {
	Mode                 string `proxy:"mode,omitempty"`
	CongestionController string `proxy:"congestion-controller,omitempty"`
}

func (o *IPStackOption) normalize() {
	o.Mode = strings.ToLower(o.Mode)
	if o.Mode == "" {
		o.Mode = ipStackAuto
	}
	o.CongestionController = strings.ToLower(o.CongestionController)
}

func (o IPStackOption) validate() error {
	switch o.Mode {
	case ipStackAuto, ipStackMips:
	case ipStackGVisor:
		if !features.WithGVisor {
			return errors.New("gVisor IP stack requires the with_gvisor build tag")
		}
	default:
		return fmt.Errorf("invalid IP stack mode %q; expected auto, gvisor, or mips", o.Mode)
	}
	switch o.CongestionController {
	case "", mipstack.CongestionControlCUBIC, mipstack.CongestionControlReno, mipstack.CongestionControlBBR, mipstack.CongestionControlBBR3:
		return nil
	default:
		return fmt.Errorf("invalid IP stack congestion controller %q; expected cubic, reno, bbr, or bbr3", o.CongestionController)
	}
}

// ipStack is the mihomo IP stack's packet and socket surface, adapted from
// sing-wireguard only for gVisor.
type ipStack interface {
	Start() error
	DialTCP(ctx context.Context, network string, source, destination netip.AddrPort) (net.Conn, error)
	DialUDP(ctx context.Context, network string, source, destination netip.AddrPort) (net.Conn, error)
	DialIP(ctx context.Context, network string, source, destination netip.Addr) (net.Conn, error)
	ListenTCP(ctx context.Context, network string, local netip.AddrPort) (net.Listener, error)
	ListenUDP(ctx context.Context, network string, local netip.AddrPort) (net.PacketConn, error)
	ListenIP(ctx context.Context, network string, local netip.Addr) (net.PacketConn, error)
	Read(buffers [][]byte, sizes []int, offset int) (int, error)
	Write(buffers [][]byte, offset int) (int, error)
	MTU() (int, error)
	Name() (string, error)
	BatchSize() int
	Close() error
}

// newIPStack constructs the selected userspace IP stack.
func newIPStack(option IPStackOption, localAddresses []netip.Prefix, mtu uint32) (ipStack, error) {
	mode := option.Mode
	if mode == ipStackAuto {
		mode = ipStackMips
	}
	switch mode {
	case ipStackGVisor:
		return wireguard.NewStackDevice(localAddresses, mtu)
	case ipStackMips:
		return mipstack.New(mipstack.Config{
			LocalAddresses: localAddresses,
			MTU:            mtu,
			TCP: mipstack.TCPSocketDefaults{
				CongestionControl: option.CongestionController,
				// Align with sing-wireguard: enable keepalive with 15-second
				// idle/interval timing and gVisor's default probe count.
				KeepAlive: true,
				KeepAliveConfig: mipstack.KeepAliveConfig{
					Idle: 15 * time.Second, Interval: 15 * time.Second, Count: 9,
				},
			},
			IP: mipstack.IPSocketDefaults{
				// Align with sing-wireguard: fellow its IP socket semantics
				IPHeaderIncludedOnRead:  true,
				IPHeaderIncludedOnWrite: true,
			},
		})
	default:
		return nil, errors.New("invalid IP stack mode")
	}
}

var _ ipStack = (*mipstack.Stack)(nil)
var _ ipStack = (wireguard.Device)(nil)

type ipStackNetDialer struct {
	stack ipStack
}

var _ dialer.NetDialer = (*ipStackNetDialer)(nil)

func (d ipStackNetDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	dst, err := netip.ParseAddrPort(address)
	if err != nil {
		return nil, fmt.Errorf("invalid address %q: %w", address, err)
	}
	switch {
	case strings.HasPrefix(network, "tcp"):
		return d.stack.DialTCP(ctx, network, netip.AddrPort{}, dst)
	case strings.HasPrefix(network, "udp"):
		return d.stack.DialUDP(ctx, network, netip.AddrPort{}, dst)
	default:
		return nil, fmt.Errorf("invalid network %q", network)
	}
}

type wireguardDevice interface {
	ipStack
	tun.Device
}

type ipStackWireguardDevice struct {
	ipStack
	events    chan tun.Event
	closeOnce sync.Once
}

func (d *ipStackWireguardDevice) File() *os.File {
	return nil
}

func (d *ipStackWireguardDevice) Events() <-chan tun.Event {
	return d.events
}

func (d *ipStackWireguardDevice) Start() error {
	d.events <- tun.EventUp
	return nil
}

func (d *ipStackWireguardDevice) Close() error {
	d.closeOnce.Do(func() {
		close(d.events)
	})
	return d.ipStack.Close()
}

func newWireguardDevice(stack ipStack) (wireguardDevice, error) {
	if wgDevice, ok := stack.(wireguardDevice); ok {
		return wgDevice, nil
	}
	// mipstack must start at here
	err := stack.Start()
	if err != nil {
		return nil, err
	}
	return &ipStackWireguardDevice{
		ipStack: stack,
		events:  make(chan tun.Event, 1),
	}, nil
}

type wgSingErrorHandler struct {
	name string
}

var _ E.Handler = (*wgSingErrorHandler)(nil)

func (w wgSingErrorHandler) NewError(ctx context.Context, err error) {
	if E.IsClosedOrCanceled(err) {
		log.SingLogger.Debug(fmt.Sprintf("[WG](%s) connection closed: %s", w.name, err))
		return
	}
	log.SingLogger.Error(fmt.Sprintf("[WG](%s) %s", w.name, err))
}

type wgNetDialer struct {
	tunDevice wireguard.Device
}

var _ dialer.NetDialer = (*wgNetDialer)(nil)

func (d wgNetDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	return d.tunDevice.DialContext(ctx, network, M.ParseSocksaddr(address).Unwrap())
}

func (option WireGuardPeerOption) Addr() M.Socksaddr {
	return M.ParseSocksaddrHostPort(option.Server, uint16(option.Port))
}

func (option WireGuardOption) Prefixes() ([]netip.Prefix, error) {
	localPrefixes := make([]netip.Prefix, 0, 2)
	if len(option.Ip) > 0 {
		if !strings.Contains(option.Ip, "/") {
			option.Ip = option.Ip + "/32"
		}
		if prefix, err := netip.ParsePrefix(option.Ip); err == nil {
			localPrefixes = append(localPrefixes, prefix)
		} else {
			return nil, E.Cause(err, "ip address parse error")
		}
	}
	if len(option.Ipv6) > 0 {
		if !strings.Contains(option.Ipv6, "/") {
			option.Ipv6 = option.Ipv6 + "/128"
		}
		if prefix, err := netip.ParsePrefix(option.Ipv6); err == nil {
			localPrefixes = append(localPrefixes, prefix)
		} else {
			return nil, E.Cause(err, "ipv6 address parse error")
		}
	}
	if len(localPrefixes) == 0 {
		return nil, E.New("missing local address")
	}
	return localPrefixes, nil
}

func NewWireGuard(option WireGuardOption) (*WireGuard, error) {
	outbound := &WireGuard{
		Base: NewBase(BaseOption{
			Name:         option.Name,
			Addr:         net.JoinHostPort(option.Server, strconv.Itoa(option.Port)),
			Type:         C.WireGuard,
			ProviderName: option.ProviderName,
			UDP:          option.UDP,
			Interface:    option.Interface,
			RoutingMark:  option.RoutingMark,
			Prefer:       option.IPVersion,
		}),
	}
	outbound.dialer = option.NewDialer(outbound.DialOptions())
	singDialer := proxydialer.NewSingDialer(proxydialer.NewSlowDownDialer(&wgEntryBackoffDialer{Dialer: outbound.dialer}, slowdown.New()))

	var reserved [3]uint8
	if len(option.Reserved) > 0 {
		if len(option.Reserved) != 3 {
			return nil, E.New("invalid reserved value, required 3 bytes, got ", len(option.Reserved))
		}
		copy(reserved[:], option.Reserved)
	}
	var isConnect bool
	if len(option.Peers) < 2 {
		isConnect = true
		if len(option.Peers) == 1 {
			outbound.connectAddr = option.Peers[0].Addr()
		} else {
			outbound.connectAddr = option.Addr()
		}
	}
	outbound.runCtx, outbound.runCancel = context.WithCancel(context.Background())
	outbound.bind = wireguard.NewClientBind(outbound.runCtx, wgSingErrorHandler{outbound.Name()}, singDialer, isConnect, outbound.connectAddr.AddrPort(), reserved)

	if outbound.bind == nil {
		return nil, E.New("failed to create wireguard client bind")
	}

	var err error
	outbound.localPrefixes, err = option.Prefixes()
	if err != nil {
		return nil, err
	}

	{
		bytes, err := base64.StdEncoding.DecodeString(option.PrivateKey)
		if err != nil {
			return nil, E.Cause(err, "decode private key")
		}
		option.PrivateKey = hex.EncodeToString(bytes)
	}

	if len(option.Peers) > 0 {
		for i := range option.Peers {
			peer := &option.Peers[i] // we need modify option here
			bytes, err := base64.StdEncoding.DecodeString(peer.PublicKey)
			if err != nil {
				return nil, E.Cause(err, "decode public key for peer ", i)
			}
			peer.PublicKey = hex.EncodeToString(bytes)

			if peer.PreSharedKey != "" {
				bytes, err := base64.StdEncoding.DecodeString(peer.PreSharedKey)
				if err != nil {
					return nil, E.Cause(err, "decode pre shared key for peer ", i)
				}
				peer.PreSharedKey = hex.EncodeToString(bytes)
			}

			if len(peer.AllowedIPs) == 0 {
				return nil, E.New("missing allowed_ips for peer ", i)
			}

			if len(peer.Reserved) > 0 {
				if len(peer.Reserved) != 3 {
					return nil, E.New("invalid reserved value for peer ", i, ", required 3 bytes, got ", len(peer.Reserved))
				}
			}
		}
	} else {
		{
			bytes, err := base64.StdEncoding.DecodeString(option.PublicKey)
			if err != nil {
				return nil, E.Cause(err, "decode peer public key")
			}
			option.PublicKey = hex.EncodeToString(bytes)
		}
		if option.PreSharedKey != "" {
			bytes, err := base64.StdEncoding.DecodeString(option.PreSharedKey)
			if err != nil {
				return nil, E.Cause(err, "decode pre shared key")
			}
			option.PreSharedKey = hex.EncodeToString(bytes)
		}
	}
	if option.AmneziaWGOption != nil && option.AmneziaWGOption.HeaderProtectionKey != "" {
		bytes, err := base64.StdEncoding.DecodeString(option.AmneziaWGOption.HeaderProtectionKey)
		if err != nil {
			return nil, E.Cause(err, "decode header protection key")
		}
		option.AmneziaWGOption.HeaderProtectionKey = hex.EncodeToString(bytes)
	}
	if option.MTU == 0 {
		option.MTU = 1408
	}
	option.IPStack.normalize()
	if err = option.IPStack.validate(); err != nil {
		return nil, err
	}
	if len(outbound.localPrefixes) == 0 {
		return nil, E.New("missing local address")
	}

	outbound.option = option
	if option.AmneziaWGOption != nil {
		outbound.bind.SetParseReserved(false) // AmneziaWG don't need parse reserved
	}

	var has6 bool
	for _, address := range outbound.localPrefixes {
		if !address.Addr().Unmap().Is4() {
			has6 = true
			break
		}
	}

	if option.RemoteDnsResolve && len(option.Dns) > 0 {
		nss, err := dns.ParseNameServer(option.Dns)
		if err != nil {
			return nil, err
		}
		for i := range nss {
			nss[i].ProxyAdapter = outbound
		}
		outbound.resolver = dns.NewResolver(dns.Config{
			Main: nss,
			IPv6: has6,
		})
	}

	return outbound, nil
}

// WireGuard endpoint resolution.
//
// The endpoint hostname used to resolve in exactly one place:
// ProxyServerHostResolver, the bootstrap (direct, domestic DoH)
// resolver, in exactly the node's preferred family. For a chained
// exit that both leaks the exit endpoint domain to the direct
// resolver and dies outright ("couldn't find ip") whenever that
// resolver returns an empty or single-family answer for a foreign
// endpoint — the entry, which could have resolved it, was never
// asked, and every retry repeated the same failing lookup.
//
// Resolution now falls back in stages, preferred family first and
// the other family second (the endpoint's family is independent
// of the tunnel's local family; the entry relays UDP to either):
//
//   - chained (dialer-proxy set): DNS query through the entry
//     dialer first (no direct leak, answer from the entry's
//     vantage), then DefaultResolver (foreign DoH via the proxy
//     group), then the bootstrap resolver as the guide-resolution
//     last resort. Traffic itself never leaves the chain; only
//     this bootstrap lookup may, and only after the entry paths
//     have failed.
//   - unchained: bootstrap resolver first (unchanged behaviour),
//     then DefaultResolver.
//
// If every stage fails but this instance resolved the same
// endpoint before, the last good address is reused instead of
// killing the tunnel on a transient DNS failure.
const (
	wgEntryDNSTimeout   = 2500 * time.Millisecond
	wgResolverStageTime = 5 * time.Second
)

// wgEntryStageTime caps the whole via-entry stage so a dead or
// slow entry cannot eat the caller's entire dial budget and
// starve the default/bootstrap fallback stages (each family
// round alone can burn wgEntryDNSTimeout, twice with the
// transport-closed retry). A var so tests can shrink it.
var wgEntryStageTime = 3 * time.Second

// Public resolvers queried through the entry dialer. The query
// travels inside the entry tunnel; the resolver sees the entry's
// egress address, never the local one.
var wgEntryDNSResolvers = []netip.Addr{
	netip.MustParseAddr("1.1.1.1"),
	netip.MustParseAddr("8.8.8.8"),
	netip.MustParseAddr("2606:4700:4700::1111"),
	netip.MustParseAddr("2001:4860:4860::8888"),
}

func (w *WireGuard) resolve(ctx context.Context, address M.Socksaddr) (netip.AddrPort, error) {
	if address.Addr.IsValid() {
		return address.AddrPort(), nil
	}
	host := address.Fqdn
	port := strconv.Itoa(int(address.Port))
	if host == "" {
		h, p, err := net.SplitHostPort(address.String())
		if err != nil {
			return netip.AddrPort{}, err
		}
		host, port = h, p
	}
	families := []int{4, 6}
	if w.prefer == C.IPv6Only || w.prefer == C.IPv6Prefer {
		families = []int{6, 4}
	}
	type stage struct {
		name string
		fn   func(context.Context) (netip.Addr, error)
	}
	viaResolver := func(r resolver.Resolver) func(context.Context) (netip.Addr, error) {
		return func(ctx context.Context) (netip.Addr, error) {
			return wgResolveWithResolver(ctx, host, families, r)
		}
	}
	var stages []stage
	if w.option.DialerProxy != "" {
		stages = append(stages, stage{"via entry", func(ctx context.Context) (netip.Addr, error) {
			ectx, cancel := context.WithTimeout(ctx, wgEntryStageTime)
			defer cancel()
			return w.resolveViaEntry(ectx, host, families)
		}})
		stages = append(stages, stage{"default resolver", viaResolver(resolver.DefaultResolver)})
		stages = append(stages, stage{"bootstrap resolver", viaResolver(resolver.ProxyServerHostResolver)})
	} else {
		stages = append(stages, stage{"bootstrap resolver", viaResolver(resolver.ProxyServerHostResolver)})
		stages = append(stages, stage{"default resolver", viaResolver(resolver.DefaultResolver)})
	}
	var errs []error
	for _, s := range stages {
		ip, err := s.fn(ctx)
		if err == nil && ip.IsValid() {
			ip, port = resolver.LookupIP4P(ip.Unmap(), port)
			portNum, perr := strconv.ParseUint(port, 10, 16)
			if perr != nil {
				return netip.AddrPort{}, perr
			}
			return netip.AddrPortFrom(ip.Unmap(), uint16(portNum)), nil
		}
		if err != nil {
			errs = append(errs, fmt.Errorf("%s: %w", s.name, err))
		}
		if ctx.Err() != nil {
			break
		}
	}
	// Last good address for this endpoint beats a dead tunnel.
	// Callers serialize map access (initMutex on init,
	// serverAddrMutex on refresh), so no lock here — taking it
	// would deadlock the refresh path, which already holds it.
	lastGood, ok := w.serverAddrMap[address]
	if ok && lastGood.IsValid() {
		log.Warnln("[WG](%s) endpoint %s resolution failed (%v), reusing last known address %s",
			w.option.Name, host, errors.Join(errs...), lastGood)
		return lastGood, nil
	}
	return netip.AddrPort{}, fmt.Errorf("couldn't find ip: %s: %w", host, errors.Join(errs...))
}

// wgResolveWithResolver tries the preferred family, then the
// other, against one configured resolver. An unconfigured
// resolver is skipped outright: the resolver package would
// otherwise fall through to the system resolver, a direct leak
// this path must not introduce for chained exits.
func wgResolveWithResolver(ctx context.Context, host string, families []int, r resolver.Resolver) (netip.Addr, error) {
	if r == nil || !r.Invalid() {
		return netip.Addr{}, errors.New("resolver not configured")
	}
	// One budget for the whole stage, both families: sequential
	// per-family budgets let a slow A lookup starve the AAAA
	// lookup (and the next stage) inside the caller's deadline.
	stageCtx, stageCancel := context.WithTimeout(ctx, wgResolverStageTime)
	defer stageCancel()
	var errs []error
	for _, fam := range families {
		// Ungated: the endpoint's family is independent of the
		// local IPv6 switch and of the tunnel's local family.
		// LookupIPv6WithResolver returns ErrIPv6Disabled when
		// global IPv6 is off, which killed AAAA-only endpoints
		// in every fallback stage even though the entry relays
		// UDP to either family.
		ips, err := resolver.LookupIPFamilyUngated(stageCtx, host, fam == 6, r)
		if err != nil {
			errs = append(errs, err)
			continue
		}
		for _, ip := range ips {
			ip = ip.Unmap()
			if ip.IsValid() && ip.Is4() == (fam == 4) {
				return ip, nil
			}
		}
		errs = append(errs, fmt.Errorf("%w: %s (ipv%d)", resolver.ErrIPNotFound, host, fam))
		if ctx.Err() != nil {
			break
		}
	}
	return netip.Addr{}, errors.Join(errs...)
}

// resolveViaEntry sends plain DNS queries for the endpoint host
// through the entry dialer (the same UDP relay the tunnel itself
// will use), preferred family first. The resolvers of one family
// race concurrently: sequential tries cost one full timeout per
// dead resolver (eight timeouts worst case), which outlived the
// caller's budget and surfaced as "operation was canceled"
// instead of a DNS answer. A transport-closed error (the entry
// server refusing the UDP stream, e.g. ws closed / xhttp 400)
// fails the round fast and retries once: the entry group learns
// that member cannot relay UDP and the retry dials the next
// entry instead of repeating the same dead one.
func (w *WireGuard) resolveViaEntry(ctx context.Context, host string, families []int) (netip.Addr, error) {
	if w.dialer == nil {
		return netip.Addr{}, errors.New("no entry dialer")
	}
	var errs []error
	seen := make(map[string]bool)
	addErr := func(err error) {
		if err != nil && !seen[err.Error()] {
			seen[err.Error()] = true
			errs = append(errs, err)
		}
	}
	for _, fam := range families {
		for round := 0; round < 2; round++ {
			ip, err, transportClosed := w.raceEntryDNS(ctx, host, fam)
			if err == nil {
				return ip, nil
			}
			addErr(err)
			if ctx.Err() != nil {
				return netip.Addr{}, errors.Join(errs...)
			}
			if !transportClosed {
				break
			}
			// The entry group has marked that member UDP-dead;
			// one retry lands on the next entry.
		}
	}
	return netip.Addr{}, errors.Join(errs...)
}

type entryDNSResult struct {
	ip  netip.Addr
	err error
}

// raceEntryDNS queries every entry resolver for one family at
// once and returns the first success. It reports whether the
// failures were transport-closed, so the caller can retry on
// the next entry member.
func (w *WireGuard) raceEntryDNS(ctx context.Context, host string, fam int) (netip.Addr, error, bool) {
	rctx, cancel := context.WithCancel(ctx)
	defer cancel()
	results := make(chan entryDNSResult, len(wgEntryDNSResolvers))
	for _, server := range wgEntryDNSResolvers {
		go func(server netip.Addr) {
			ip, err := w.queryEntryDNS(rctx, server, host, fam, 0)
			results <- entryDNSResult{ip: ip, err: err}
		}(server)
	}
	var errs []error
	seen := make(map[string]bool)
	transportClosed := false
	for range wgEntryDNSResolvers {
		r := <-results
		if r.err == nil {
			return r.ip, nil, false
		}
		if wgEntryTransportClosed(r.err) {
			transportClosed = true
		}
		if !seen[r.err.Error()] {
			seen[r.err.Error()] = true
			errs = append(errs, r.err)
		}
		// Every resolver refused the stream the same way:
		// waiting for the stragglers only burns the budget.
		if transportClosed && len(errs) >= 2 {
			return netip.Addr{}, errors.Join(errs...), true
		}
	}
	return netip.Addr{}, errors.Join(errs...), transportClosed
}

// wgEntryTransportClosed mirrors the entry group's UDP-dead
// classification (adapter/outboundgroup patch_udp.go): the
// entry server closed/refused the UDP stream, as opposed to a
// silent endpoint (timeout) or our own cancellation.
func wgEntryTransportClosed(err error) bool {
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
		// Any xhttp mode rejection (upload/download/stream-one
		// all report "… bad status: <code>").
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

// wgEntryBackoffDialer caps the WG bind's redial rate when the
// entry transport keeps dying on the first packet.
//
// The bind's receive loop redials immediately after a read
// error, and a ws/xhttp entry that refuses UDP accepts the
// stream and closes it after the first handshake packet
// ("ws closed: 1005", xhttp bad status). ListenPacket itself
// succeeds, so the slowdown dialer (which only counts dial
// errors) resets every iteration and the loop spins at
// dial-RTT rate: a fresh TLS+ws dial, a log line and a failure
// toast per iteration, for as long as every entry refuses UDP
// (measured 294 dials in 6s against an instant-refusing entry).
//
// The first transport death redials immediately — the entry
// group has learned that member UDP-dead and the retry must
// land on the next entry without delay. Repeated consecutive
// deaths back off exponentially to a 5s cap; a successful
// first read resets the count. The wait honours the dial
// context, and traffic still never bypasses the chain: the
// failure stays honest, just not a storm.
type wgEntryBackoffDialer struct {
	C.Dialer
	mu          sync.Mutex
	deaths      int
	nextAllowed time.Time
}

func (d *wgEntryBackoffDialer) wait(ctx context.Context) error {
	d.mu.Lock()
	wait := time.Until(d.nextAllowed)
	d.mu.Unlock()
	if wait <= 0 {
		return nil
	}
	timer := time.NewTimer(wait)
	defer timer.Stop()
	select {
	case <-timer.C:
		return nil
	case <-ctx.Done():
		return ctx.Err()
	}
}

func (d *wgEntryBackoffDialer) onDeath() {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.deaths++
	if d.deaths < 2 {
		return // first death: switch entry immediately
	}
	backoff := 500 * time.Millisecond << (d.deaths - 2)
	if backoff > 5*time.Second || backoff <= 0 {
		backoff = 5 * time.Second
	}
	d.nextAllowed = time.Now().Add(backoff)
}

func (d *wgEntryBackoffDialer) onAlive() {
	d.mu.Lock()
	defer d.mu.Unlock()
	d.deaths = 0
	d.nextAllowed = time.Time{}
}

// observeFirstRead reports the first read outcome exactly once:
// transport-closed counts as a death, success resets.
func (d *wgEntryBackoffDialer) observeFirstRead(once *sync.Once, err error) {
	once.Do(func() {
		if err == nil {
			d.onAlive()
		} else if wgEntryTransportClosed(err) {
			d.onDeath()
		}
	})
}

type wgBackoffConn struct {
	net.Conn
	dialer *wgEntryBackoffDialer
	once   sync.Once
}

func (c *wgBackoffConn) Read(p []byte) (int, error) {
	n, err := c.Conn.Read(p)
	if err == nil || wgEntryTransportClosed(err) {
		c.dialer.observeFirstRead(&c.once, err)
	}
	return n, err
}

func (c *wgBackoffConn) Upstream() any { return c.Conn }

type wgBackoffPacketConn struct {
	net.PacketConn
	dialer *wgEntryBackoffDialer
	once   sync.Once
}

func (c *wgBackoffPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	n, addr, err := c.PacketConn.ReadFrom(p)
	if err == nil || wgEntryTransportClosed(err) {
		c.dialer.observeFirstRead(&c.once, err)
	}
	return n, addr, err
}

func (c *wgBackoffPacketConn) Upstream() any { return c.PacketConn }

func (d *wgEntryBackoffDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	if err := d.wait(ctx); err != nil {
		return nil, err
	}
	conn, err := d.Dialer.DialContext(ctx, network, address)
	if err != nil {
		if wgEntryTransportClosed(err) {
			d.onDeath()
		}
		return nil, err
	}
	return &wgBackoffConn{Conn: conn, dialer: d}, nil
}

func (d *wgEntryBackoffDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	if err := d.wait(ctx); err != nil {
		return nil, err
	}
	pc, err := d.Dialer.ListenPacket(ctx, network, address, rAddrPort)
	if err != nil {
		if wgEntryTransportClosed(err) {
			d.onDeath()
		}
		return nil, err
	}
	return &wgBackoffPacketConn{PacketConn: pc, dialer: d}, nil
}

func (w *WireGuard) queryEntryDNS(ctx context.Context, server netip.Addr, host string, fam int, depth int) (netip.Addr, error) {
	qtype := uint16(mdns.TypeA)
	if fam == 6 {
		qtype = mdns.TypeAAAA
	}
	msg := new(mdns.Msg)
	msg.SetQuestion(mdns.Fqdn(host), qtype)
	msg.RecursionDesired = true
	packed, err := msg.Pack()
	if err != nil {
		return netip.Addr{}, err
	}
	qctx, cancel := context.WithTimeout(ctx, wgEntryDNSTimeout)
	defer cancel()
	pc, err := w.dialer.ListenPacket(qctx, "udp", "", netip.AddrPortFrom(server, 53))
	if err != nil {
		return netip.Addr{}, err
	}
	defer pc.Close()
	if deadline, ok := qctx.Deadline(); ok {
		_ = pc.SetDeadline(deadline)
	}
	dst := &net.UDPAddr{IP: server.AsSlice(), Port: 53}
	if _, err := pc.WriteTo(packed, dst); err != nil {
		return netip.Addr{}, err
	}
	buf := make([]byte, 2048)
	for {
		n, _, err := pc.ReadFrom(buf)
		if err != nil {
			return netip.Addr{}, err
		}
		resp := new(mdns.Msg)
		if err := resp.Unpack(buf[:n]); err != nil {
			continue
		}
		if resp.Id != msg.Id {
			continue
		}
		if resp.Rcode != mdns.RcodeSuccess {
			return netip.Addr{}, fmt.Errorf("dns rcode %d for %s", resp.Rcode, host)
		}
		var cname string
		for _, rr := range resp.Answer {
			switch rec := rr.(type) {
			case *mdns.A:
				if fam == 4 {
					if ip, ok := netip.AddrFromSlice(rec.A); ok {
						return ip.Unmap(), nil
					}
				}
			case *mdns.AAAA:
				if fam == 6 {
					if ip, ok := netip.AddrFromSlice(rec.AAAA); ok {
						return ip.Unmap(), nil
					}
				}
			case *mdns.CNAME:
				cname = strings.TrimSuffix(rec.Target, ".")
			}
		}
		// A CNAME-only answer (some resolvers do not chase it)
		// is not "couldn't find ip": follow it once through the
		// same entry resolver.
		if cname != "" && depth < 3 {
			return w.queryEntryDNS(ctx, server, cname, fam, depth+1)
		}
		return netip.Addr{}, fmt.Errorf("%w: %s (ipv%d via entry)", resolver.ErrIPNotFound, host, fam)
	}
}

func (w *WireGuard) init(ctx context.Context) error {
	err := w.init0(ctx)
	if err != nil {
		return err
	}
	w.updateServerAddr(ctx)
	return nil
}

func (w *WireGuard) init0(ctx context.Context) (err error) {
	if w.initOk.Load() {
		return nil
	}
	w.initMutex.Lock()
	defer w.initMutex.Unlock()
	// double check like sync.Once
	if w.initOk.Load() {
		return nil
	}
	if w.initErr != nil {
		return w.initErr
	}

	w.bind.ResetReservedForEndpoint()
	// Keep last-known endpoint addresses across init retries:
	// resolve() falls back to them when every DNS stage fails,
	// instead of the tunnel dying on a transient lookup failure.
	if w.serverAddrMap == nil {
		w.serverAddrMap = make(map[M.Socksaddr]netip.AddrPort)
	}
	ipcConf, err := w.genIpcConf(ctx, false)
	if err != nil {
		// !!! do not set initErr here !!!
		// let us can retry domain resolve in next time
		return err
	}
	if err = ctx.Err(); err != nil {
		return err
	}

	stack, err := newIPStack(w.option.IPStack, w.localPrefixes, uint32(w.option.MTU))
	if err != nil {
		w.initErr = E.Cause(err, "create WireGuard stack")
		return w.initErr
	}
	tunDevice, err := newWireguardDevice(stack)
	if err != nil {
		_ = stack.Close()
		w.initErr = E.Cause(err, "create WireGuard device")
		return w.initErr
	}

	logger := &device.Logger{
		Verbosef: func(format string, args ...interface{}) {
			log.SingLogger.Debug(fmt.Sprintf("[WG](%s) %s", w.option.Name, fmt.Sprintf(format, args...)))
		},
		Errorf: func(format string, args ...interface{}) {
			log.SingLogger.Error(fmt.Sprintf("[WG](%s) %s", w.option.Name, fmt.Sprintf(format, args...)))
		},
	}
	var wgDevice wireguardGoDevice
	if w.option.AmneziaWGOption != nil {
		if w.option.AmneziaWGOption.Version == 3 {
			wgDevice = amneziav3.NewDevice(tunDevice, w.bind, logger, w.option.Workers)
		} else {
			wgDevice = amnezia.NewDevice(tunDevice, w.bind, logger, w.option.Workers)
		}
	} else {
		wgDevice = device.NewDevice(tunDevice, w.bind, logger, w.option.Workers)
	}
	defer func() {
		if err != nil {
			wgDevice.Close()
		}
	}()

	if debug.Enabled {
		log.SingLogger.Trace(fmt.Sprintf("[WG](%s) created wireguard ipc conf: \n %s", w.option.Name, ipcConf))
	}
	err = wgDevice.IpcSet(ipcConf)
	if err != nil {
		w.initErr = E.Cause(err, "setup wireguard")
		return w.initErr
	}
	w.serverAddrTime.Store(time.Now())

	err = tunDevice.Start()
	if err != nil {
		w.initErr = err
		return w.initErr
	}

	w.deviceMutex.Lock()
	defer w.deviceMutex.Unlock()
	err = w.runCtx.Err()
	if err != nil {
		return err
	}
	w.device, w.tunDevice = wgDevice, tunDevice
	w.initOk.Store(true)
	return nil
}

func (w *WireGuard) updateServerAddr(ctx context.Context) {
	if w.option.RefreshServerIPInterval != 0 && time.Since(w.serverAddrTime.Load()) > time.Second*time.Duration(w.option.RefreshServerIPInterval) {
		if w.serverAddrMutex.TryLock() {
			defer w.serverAddrMutex.Unlock()
			ipcConf, err := w.genIpcConf(ctx, true)
			if err != nil {
				log.Warnln("[WG](%s)UpdateServerAddr failed to generate wireguard ipc conf: %s", w.option.Name, err)
				return
			}
			err = w.device.IpcSet(ipcConf)
			if err != nil {
				log.Warnln("[WG](%s)UpdateServerAddr failed to update wireguard ipc conf: %s", w.option.Name, err)
				return
			}
			w.serverAddrTime.Store(time.Now())
		}
	}
}

func (w *WireGuard) genIpcConf(ctx context.Context, updateOnly bool) (string, error) {
	ipcConf := ""
	if !updateOnly {
		ipcConf += "private_key=" + w.option.PrivateKey + "\n"
		if w.option.AmneziaWGOption != nil {
			if w.option.AmneziaWGOption.JC != 0 {
				ipcConf += "jc=" + strconv.Itoa(w.option.AmneziaWGOption.JC) + "\n"
			}
			if w.option.AmneziaWGOption.JMin != 0 {
				ipcConf += "jmin=" + strconv.Itoa(w.option.AmneziaWGOption.JMin) + "\n"
			}
			if w.option.AmneziaWGOption.JMax != 0 {
				ipcConf += "jmax=" + strconv.Itoa(w.option.AmneziaWGOption.JMax) + "\n"
			}
			if w.option.AmneziaWGOption.S1 != 0 {
				ipcConf += "s1=" + strconv.Itoa(w.option.AmneziaWGOption.S1) + "\n"
			}
			if w.option.AmneziaWGOption.S2 != 0 {
				ipcConf += "s2=" + strconv.Itoa(w.option.AmneziaWGOption.S2) + "\n"
			}
			if w.option.AmneziaWGOption.S3 != 0 {
				ipcConf += "s3=" + strconv.Itoa(w.option.AmneziaWGOption.S3) + "\n"
			}
			if w.option.AmneziaWGOption.S4 != 0 {
				ipcConf += "s4=" + strconv.Itoa(w.option.AmneziaWGOption.S4) + "\n"
			}
			if w.option.AmneziaWGOption.H1 != "" {
				ipcConf += "h1=" + w.option.AmneziaWGOption.H1 + "\n"
			}
			if w.option.AmneziaWGOption.H2 != "" {
				ipcConf += "h2=" + w.option.AmneziaWGOption.H2 + "\n"
			}
			if w.option.AmneziaWGOption.H3 != "" {
				ipcConf += "h3=" + w.option.AmneziaWGOption.H3 + "\n"
			}
			if w.option.AmneziaWGOption.H4 != "" {
				ipcConf += "h4=" + w.option.AmneziaWGOption.H4 + "\n"
			}
			if w.option.AmneziaWGOption.I1 != "" {
				ipcConf += "i1=" + w.option.AmneziaWGOption.I1 + "\n"
			}
			if w.option.AmneziaWGOption.I2 != "" {
				ipcConf += "i2=" + w.option.AmneziaWGOption.I2 + "\n"
			}
			if w.option.AmneziaWGOption.I3 != "" {
				ipcConf += "i3=" + w.option.AmneziaWGOption.I3 + "\n"
			}
			if w.option.AmneziaWGOption.I4 != "" {
				ipcConf += "i4=" + w.option.AmneziaWGOption.I4 + "\n"
			}
			if w.option.AmneziaWGOption.I5 != "" {
				ipcConf += "i5=" + w.option.AmneziaWGOption.I5 + "\n"
			}
			if w.option.AmneziaWGOption.J1 != "" {
				ipcConf += "j1=" + w.option.AmneziaWGOption.J1 + "\n"
			}
			if w.option.AmneziaWGOption.J2 != "" {
				ipcConf += "j2=" + w.option.AmneziaWGOption.J2 + "\n"
			}
			if w.option.AmneziaWGOption.J3 != "" {
				ipcConf += "j3=" + w.option.AmneziaWGOption.J3 + "\n"
			}
			if w.option.AmneziaWGOption.Itime != 0 {
				ipcConf += "itime=" + strconv.FormatInt(int64(w.option.AmneziaWGOption.Itime), 10) + "\n"
			}
			if w.option.AmneziaWGOption.HeaderProtectionKey != "" {
				ipcConf += "header_protection_key=" + w.option.AmneziaWGOption.HeaderProtectionKey + "\n"
			}
			if w.option.AmneziaWGOption.ContentPaddingAddition != "" {
				ipcConf += "content_padding_addition=" + w.option.AmneziaWGOption.ContentPaddingAddition + "\n"
			}
			if w.option.AmneziaWGOption.RekeyAfterTime != "" {
				ipcConf += "rekey_after_time=" + w.option.AmneziaWGOption.RekeyAfterTime + "\n"
			}
			if w.option.AmneziaWGOption.RekeyTimeout != "" {
				ipcConf += "rekey_timeout=" + w.option.AmneziaWGOption.RekeyTimeout + "\n"
			}
			if w.option.AmneziaWGOption.RejectAfterTime != "" {
				ipcConf += "reject_after_time=" + w.option.AmneziaWGOption.RejectAfterTime + "\n"
			}
			if w.option.AmneziaWGOption.KeepaliveTimeout != "" {
				ipcConf += "keepalive_timeout=" + w.option.AmneziaWGOption.KeepaliveTimeout + "\n"
			}
			if w.option.AmneziaWGOption.MaxHandshakeAttempts != "" {
				ipcConf += "max_handshake_attempts=" + w.option.AmneziaWGOption.MaxHandshakeAttempts + "\n"
			}
			if w.option.AmneziaWGOption.RandomTrailers {
				ipcConf += "random_trailers=1\n"
			}
			if w.option.AmneziaWGOption.DisableCookies {
				ipcConf += "disable_cookies=1\n"
			}
		}
	}
	if len(w.option.Peers) > 0 {
		for i, peer := range w.option.Peers {
			peerAddr := peer.Addr()
			destination, err := w.resolve(ctx, peerAddr)
			if err != nil {
				return "", E.Cause(err, "resolve endpoint domain for peer ", i)
			}
			if w.serverAddrMap[peerAddr] != destination {
				w.serverAddrMap[peerAddr] = destination
			} else if updateOnly {
				continue
			}

			if len(w.option.Peers) == 1 { // must call SetConnectAddr if isConnect == true
				w.bind.SetConnectAddr(destination)
			}
			ipcConf += "public_key=" + peer.PublicKey + "\n"
			if updateOnly {
				ipcConf += "update_only=true\n"
			}
			ipcConf += "endpoint=" + destination.String() + "\n"
			if len(peer.Reserved) > 0 {
				var reserved [3]uint8
				copy(reserved[:], peer.Reserved)
				w.bind.SetReservedForEndpoint(destination, reserved)
			}
			if updateOnly {
				continue
			}
			if peer.PreSharedKey != "" {
				ipcConf += "preshared_key=" + peer.PreSharedKey + "\n"
			}
			for _, allowedIP := range peer.AllowedIPs {
				ipcConf += "allowed_ip=" + allowedIP + "\n"
			}
			if w.option.PersistentKeepalive != 0 {
				ipcConf += fmt.Sprintf("persistent_keepalive_interval=%d\n", w.option.PersistentKeepalive)
			}
		}
	} else {
		destination, err := w.resolve(ctx, w.connectAddr)
		if err != nil {
			return "", E.Cause(err, "resolve endpoint domain")
		}
		if w.serverAddrMap[w.connectAddr] != destination {
			w.serverAddrMap[w.connectAddr] = destination
		} else if updateOnly {
			return "", nil
		}
		w.bind.SetConnectAddr(destination) // must call SetConnectAddr if isConnect == true
		ipcConf += "public_key=" + w.option.PublicKey + "\n"
		if updateOnly {
			ipcConf += "update_only=true\n"
		}
		ipcConf += "endpoint=" + destination.String() + "\n"
		if updateOnly {
			return ipcConf, nil
		}
		if w.option.PreSharedKey != "" {
			ipcConf += "preshared_key=" + w.option.PreSharedKey + "\n"
		}
		var has4, has6 bool
		for _, address := range w.localPrefixes {
			if address.Addr().Is4() {
				has4 = true
			} else {
				has6 = true
			}
		}
		if has4 {
			ipcConf += "allowed_ip=0.0.0.0/0\n"
		}
		if has6 {
			ipcConf += "allowed_ip=::/0\n"
		}

		if w.option.PersistentKeepalive != 0 {
			ipcConf += fmt.Sprintf("persistent_keepalive_interval=%d\n", w.option.PersistentKeepalive)
		}
	}
	return ipcConf, nil
}

// Close implements C.ProxyAdapter
func (w *WireGuard) Close() error {
	w.runCancel()
	w.deviceMutex.Lock()
	wgDevice := w.device
	w.deviceMutex.Unlock()
	if wgDevice != nil {
		wgDevice.Close()
	}
	return nil
}

// Chained single-family WireGuard exit routing (e.g. a pure-IPv6
// exit such as Route64 behind an entry proxy).
//
// True-chain rule (user ruling 2026-12-15): once a chain exit is
// selected, every destination must leave through the exit. No
// protocol family may bypass the exit via the entry proxy or a
// direct dial — that is split routing wearing a chain's name.
//
//   - Pure-IPv6 exit, IPv6 destination: native through the tunnel.
//   - Pure-IPv6 exit, IPv4 destination: wrapped into the NAT64
//     well-known prefix 64:ff9b::/96 (RFC 6052) and dialed through
//     the tunnel, so translation happens on the exit side. If the
//     exit network offers no NAT64 gateway the dial simply fails;
//     it never falls back to the entry.
//   - Dual-stack domain behind a pure-IPv6 exit: native AAAA first
//     with a short cap (a slow/broken IPv6 path previously pinned
//     some sites until the browser gave up), then the NAT64-wrapped
//     A record. Both attempts stay inside the chain.
//   - Pure-IPv4 exit, IPv6 destination: no reverse translation
//     exists, so the dial fails explicitly instead of leaking via
//     the entry. Dual-stack domains use their A record.
//
// Domain classification uses a short lookup timeout; if the lookup
// itself fails, the original in-tunnel resolver path is used, which
// still leaves through the exit only.
const (
	wgExitDialTimeout  = 4 * time.Second
	wgClassifyTimeout  = 4 * time.Second
	wgNAT64DialTimeout = 1500 * time.Millisecond
)

// nat64Prefix is a /96 NAT64 prefix; the IPv4 destination occupies
// the last 32 bits (RFC 6052).
type nat64Prefix struct {
	name string
	base [12]byte
}

func prefixOf(name, addr string) nat64Prefix {
	b := netip.MustParseAddr(addr).As16()
	var base [12]byte
	copy(base[:], b[:12])
	return nat64Prefix{name: name, base: base}
}

// Exit-network own gateway (well-known prefix). Always tried; it
// reveals nothing to any third party beyond the exit itself.
var nat64OwnPrefix = prefixOf("exit", "64:ff9b::")

func (p nat64Prefix) wrap(ip netip.Addr) netip.Addr {
	v4 := ip.Unmap().As4()
	var b [16]byte
	copy(b[:12], p.base[:])
	copy(b[12:], v4[:])
	return netip.AddrFrom16(b)
}

func (p nat64Prefix) contains(ip netip.Addr) bool {
	b := ip.As16()
	for i := 0; i < 12; i++ {
		if b[i] != p.base[i] {
			return false
		}
	}
	return true
}

// nat64Wrap embeds an IPv4 address in 64:ff9b::/96.
func nat64Wrap(ip netip.Addr) netip.Addr { return nat64OwnPrefix.wrap(ip) }

func isNAT64Wrapped(ip netip.Addr) bool {
	return nat64OwnPrefix.contains(ip)
}

func (w *WireGuard) singleFamily() (has4, has6, single bool) {
	for _, prefix := range w.localPrefixes {
		if prefix.Addr().Unmap().Is4() {
			has4 = true
		} else {
			has6 = true
		}
	}
	return has4, has6, has4 != has6
}

// chainedSingleFamily reports whether this exit is chained behind an
// entry proxy and its tunnel carries exactly one address family.
func (w *WireGuard) chainedSingleFamily() (has4, has6, ok bool) {
	if w.option.DialerProxy == "" {
		return false, false, false
	}
	has4, has6, single := w.singleFamily()
	return has4, has6, single
}

func (w *WireGuard) lookupHost(ctx context.Context, host string) ([]netip.Addr, error) {
	r := resolver.DefaultResolver
	if w.resolver != nil {
		r = w.resolver
	}
	if r == nil {
		return nil, E.New("no resolver available for wireguard target planning")
	}
	lookupCtx, cancel := context.WithTimeout(ctx, wgClassifyTimeout)
	defer cancel()
	// Query both families concurrently and wait for both to
	// settle. Resolver.LookupIP returns as soon as A answers,
	// granting AAAA only a 100ms grace; over a proxied DNS
	// transport AAAA routinely loses that race, so a dual-stack
	// target was misclassified as IPv4-only and sent to the
	// NAT64 wrap even though a native AAAA path existed
	// (combined17 real-subscription evidence 2026-12-22).
	type familyResult struct {
		ips []netip.Addr
		err error
	}
	results := make(chan familyResult, 2)
	for _, ipv6 := range []bool{false, true} {
		go func(ipv6 bool) {
			ips, err := resolver.LookupIPFamilyUngated(lookupCtx, host, ipv6, r)
			results <- familyResult{ips, err}
		}(ipv6)
	}
	var combined []netip.Addr
	var lastErr error
	for range 2 {
		res := <-results
		if res.err != nil {
			lastErr = res.err
			continue
		}
		combined = append(combined, res.ips...)
	}
	if len(combined) == 0 {
		if lastErr != nil {
			return nil, lastErr
		}
		return nil, E.New("no addresses for wireguard target planning")
	}
	return combined, nil
}

// planTargets returns the ordered in-tunnel dial targets for a
// chained single-family exit. handled=false means the original
// dial path applies (unchained, dual-stack tunnel, or the domain
// lookup failed and the in-tunnel resolver should take over).
func (w *WireGuard) planTargets(ctx context.Context, metadata *C.Metadata) (targets []netip.Addr, handled bool, err error) {
	has4, has6, ok := w.chainedSingleFamily()
	if !ok {
		return nil, false, nil
	}
	_ = has4
	if metadata.Host == "" {
		if !metadata.DstIP.IsValid() {
			return nil, false, nil
		}
		dst := metadata.DstIP.Unmap()
		switch {
		case has6 && dst.Is4():
			return []netip.Addr{nat64Wrap(dst)}, true, nil
		case has6:
			return []netip.Addr{dst}, true, nil
		case dst.Is4():
			return []netip.Addr{dst}, true, nil
		default:
			return nil, true, E.New("pure IPv4 chain exit cannot carry an IPv6 destination")
		}
	}
	ips, lookupErr := w.lookupHost(ctx, metadata.Host)
	if lookupErr != nil || len(ips) == 0 {
		return nil, false, nil
	}
	var first4, first6 netip.Addr
	for _, ip := range ips {
		ip = ip.Unmap()
		if ip.Is4() {
			if !first4.IsValid() {
				first4 = ip
			}
		} else if !first6.IsValid() {
			first6 = ip
		}
	}
	if has6 {
		if first6.IsValid() {
			targets = append(targets, first6)
		}
		if first4.IsValid() {
			targets = append(targets, nat64Wrap(first4))
		}
		return targets, true, nil
	}
	if first4.IsValid() {
		return []netip.Addr{first4}, true, nil
	}
	return nil, true, E.New("pure IPv4 chain exit cannot carry an IPv6-only destination")
}

func (w *WireGuard) DialContext(ctx context.Context, metadata *C.Metadata) (_ C.Conn, err error) {
	targets, handled, planErr := w.planTargets(ctx, metadata)
	if planErr != nil {
		return nil, planErr
	}
	if err = w.init(ctx); err != nil {
		return nil, err
	}
	if handled {
		var lastErr error
		for i, target := range targets {
			dialCtx := ctx
			var cancel context.CancelFunc
			if i < len(targets)-1 {
				cap := wgExitDialTimeout
				if isNAT64Wrapped(target) {
					cap = wgNAT64DialTimeout
				}
				dialCtx, cancel = context.WithTimeout(ctx, cap)
			}
			conn, dialErr := w.tunDevice.DialTCP(dialCtx, "tcp", netip.AddrPort{},
				netip.AddrPortFrom(target, metadata.DstPort))
			if cancel != nil {
				cancel()
			}
			if dialErr == nil && conn != nil {
				return NewConn(conn, w), nil
			}
			if dialErr == nil {
				dialErr = E.New("conn is nil")
			}
			if isNAT64Wrapped(target) {
				dialErr = fmt.Errorf("NAT64 via chain exit failed (%s): %w", target, dialErr)
			}
			lastErr = dialErr
			if ctx.Err() != nil {
				break
			}
		}
		return nil, lastErr
	}
	var conn net.Conn
	if !metadata.Resolved() || w.resolver != nil {
		r := resolver.DefaultResolver
		if w.resolver != nil {
			r = w.resolver
		}
		options := w.DialOptions()
		options = append(options, dialer.WithResolver(r))
		options = append(options, dialer.WithNetDialer(ipStackNetDialer{stack: w.tunDevice}))
		conn, err = dialer.NewDialer(options...).DialContext(ctx, "tcp", metadata.RemoteAddress())
	} else {
		conn, err = w.tunDevice.DialTCP(ctx, "tcp", netip.AddrPort{}, metadata.AddrPort())
	}
	if err != nil {
		return nil, err
	}
	if conn == nil {
		return nil, E.New("conn is nil")
	}
	return NewConn(conn, w), nil
}

func (w *WireGuard) ListenPacketContext(ctx context.Context, metadata *C.Metadata) (_ C.PacketConn, err error) {
	if _, has6, ok := w.chainedSingleFamily(); ok {
		// Pin the packet destination inside the tunnel family:
		// pure-IPv6 exit wraps IPv4 destinations for NAT64, pure-IPv4
		// exit refuses IPv6 destinations. Mutating DstIP is safe —
		// the tunnel layer maps replies from the dial address back
		// to the original destination.
		if metadata.Host != "" {
			if ips, lookupErr := w.lookupHost(ctx, metadata.Host); lookupErr == nil && len(ips) > 0 {
				var first4, first6 netip.Addr
				for _, ip := range ips {
					ip = ip.Unmap()
					if ip.Is4() {
						if !first4.IsValid() {
							first4 = ip
						}
					} else if !first6.IsValid() {
						first6 = ip
					}
				}
				switch {
				case has6 && first6.IsValid():
					metadata.DstIP = first6
				case has6 && first4.IsValid():
					metadata.DstIP = nat64Wrap(first4)
				case !has6 && first4.IsValid():
					metadata.DstIP = first4
				case !has6:
					return nil, E.New("pure IPv4 chain exit cannot carry an IPv6-only destination")
				}
			}
		}
		if metadata.DstIP.IsValid() {
			dst := metadata.DstIP.Unmap()
			switch {
			case has6 && dst.Is4() && metadata.Host == "":
				metadata.DstIP = nat64Wrap(dst)
			case !has6 && !dst.Is4() && metadata.Host == "":
				return nil, E.New("pure IPv4 chain exit cannot carry an IPv6 destination")
			}
		}
	}
	if err = w.init(ctx); err != nil {
		return nil, err
	}
	if err = w.ResolveUDP(ctx, metadata); err != nil {
		return nil, err
	}
	// ResolveUDP may have filled an other-family address when the
	// classification lookup failed; wrap/refuse it the same way.
	if _, has6, ok := w.chainedSingleFamily(); ok && metadata.DstIP.IsValid() {
		dst := metadata.DstIP.Unmap()
		switch {
		case has6 && dst.Is4():
			metadata.DstIP = nat64Wrap(dst)
		case !has6 && !dst.Is4():
			return nil, E.New("pure IPv4 chain exit cannot carry an IPv6 destination")
		}
	}
	// The ipStack contract guarantees that a generic UDP wildcard supports both address families.
	pc, err := w.tunDevice.ListenUDP(ctx, "udp", netip.AddrPort{})
	if err != nil {
		return nil, err
	}
	if pc == nil {
		return nil, E.New("packetConn is nil")
	}
	return NewPacketConn(pc, w), nil
}

func (w *WireGuard) ResolveUDP(ctx context.Context, metadata *C.Metadata) error {
	if (!metadata.Resolved() || w.resolver != nil) && metadata.Host != "" {
		r := resolver.DefaultResolver
		if w.resolver != nil {
			r = w.resolver
		}
		ip, err := resolveIPWithResolver(ctx, metadata.Host, w.prefer, r)
		if err != nil {
			return fmt.Errorf("can't resolve ip: %w", err)
		}
		metadata.DstIP = ip
	}
	return nil
}

// ProxyInfo implements C.ProxyAdapter
func (w *WireGuard) ProxyInfo() C.ProxyInfo {
	info := w.Base.ProxyInfo()
	info.DialerProxy = w.option.DialerProxy
	return info
}

// IsL3Protocol implements C.ProxyAdapter
func (w *WireGuard) IsL3Protocol(metadata *C.Metadata) bool {
	return true
}
