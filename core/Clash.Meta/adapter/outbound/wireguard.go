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

	// Nat64Public is an explicit user opt-in (privacy gate): only when
	// true may IPv4 destinations of a pure-IPv6 chained exit be sent
	// through third-party public NAT64 gateways. Default false keeps
	// translation on the exit network's own 64:ff9b::/96 only.
	Nat64Public bool `proxy:"nat64-public,omitempty"`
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
	singDialer := proxydialer.NewSingDialer(proxydialer.NewSlowDownDialer(outbound.dialer, slowdown.New()))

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

func (w *WireGuard) resolve(ctx context.Context, address M.Socksaddr) (netip.AddrPort, error) {
	if address.Addr.IsValid() {
		return address.AddrPort(), nil
	}
	udpAddr, err := resolveUDPAddr(ctx, "udp", address.String(), w.prefer)
	if err != nil {
		return netip.AddrPort{}, err
	}
	// net.ResolveUDPAddr maybe return 4in6 address, so unmap at here
	addrPort := udpAddr.AddrPort()
	return netip.AddrPortFrom(addrPort.Addr().Unmap(), addrPort.Port()), nil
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
	w.serverAddrMap = make(map[M.Socksaddr]netip.AddrPort)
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
	wgClassifyTimeout  = 1500 * time.Millisecond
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

// Third-party public gateways, used ONLY under explicit opt-in
// (option.Nat64Public). Order: US gateways first (closest to typical
// exits), then nat64.net multi-site, level66, Trex.
var nat64PublicPrefixes = []nat64Prefix{
	prefixOf("ztvi-chicago", "2602:fc59:11:64::"),
	prefixOf("ztvi-fremont", "2602:fc59:b0:64::"),
	prefixOf("nat64.net-ashburn", "2a01:4ff:f0:9876::"),
	prefixOf("nat64.net-amsterdam", "2a00:1098:2b:0:0:1::"),
	prefixOf("nat64.net-london", "2a00:1098:2c:0:0:5::"),
	prefixOf("nat64.net-nuremberg", "2a01:4f8:c2c:123f:64:5::"),
	prefixOf("level66", "2001:67c:2960:6464::"),
	prefixOf("trex", "2001:67c:2b0:db32:0:1::"),
}

// DNS64 servers (nat64.net) queried through the tunnel under opt-in;
// their synthesized AAAA records carry the gateway assignment.
var nat64DNS64Servers = []netip.Addr{
	netip.MustParseAddr("2a01:4ff:f0:9876::1"), // Ashburn
	netip.MustParseAddr("2a00:1098:2b::1"),     // Amsterdam
	netip.MustParseAddr("2a00:1098:2c::1"),     // London
	netip.MustParseAddr("2a01:4f8:c2c:123f::1"),
}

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
	if nat64OwnPrefix.contains(ip) {
		return true
	}
	for _, p := range nat64PublicPrefixes {
		if p.contains(ip) {
			return true
		}
	}
	return false
}

// publicIPv4 reports whether ip may be sent to a third-party public
// NAT64 gateway: only globally routable unicast. Private, loopback,
// link-local, multicast, CGNAT and documentation/reserved space stay
// on the exit's own prefix only.
func publicIPv4(ip netip.Addr) bool {
	ip = ip.Unmap()
	if !ip.Is4() || ip.IsPrivate() || ip.IsLoopback() ||
		ip.IsLinkLocalUnicast() || ip.IsMulticast() || ip.IsUnspecified() {
		return false
	}
	b := ip.As4()
	switch {
	case b[0] == 100 && b[1]&0xc0 == 64: // 100.64.0.0/10 CGNAT
		return false
	case b[0] == 192 && b[1] == 0 && b[2] == 0: // 192.0.0.0/24
		return false
	case b[0] == 192 && b[1] == 0 && b[2] == 2: // TEST-NET-1
		return false
	case b[0] == 198 && b[1] == 51 && b[2] == 100: // TEST-NET-2
		return false
	case b[0] == 203 && b[1] == 0 && b[2] == 113: // TEST-NET-3
		return false
	case b[0] == 198 && b[1]&0xfe == 18: // 198.18.0.0/15 benchmarking
		return false
	case b[0] >= 240: // reserved / broadcast
		return false
	}
	return true
}

// Winner cache: the first gateway prefix that carried a connection
// for this exit, tried first next time (efficiency + stability).
var nat64Winner sync.Map // exit name -> nat64Prefix

func (w *WireGuard) nat64Candidates(v4 netip.Addr) []netip.Addr {
	candidates := []netip.Addr{nat64OwnPrefix.wrap(v4)}
	if !w.option.Nat64Public || !publicIPv4(v4) {
		return candidates
	}
	ordered := nat64PublicPrefixes
	if cached, ok := nat64Winner.Load(w.option.Name); ok {
		if winner, ok := cached.(nat64Prefix); ok {
			ordered = append([]nat64Prefix{winner}, nat64PublicPrefixes...)
		}
	}
	seen := map[netip.Addr]bool{candidates[0]: true}
	for _, p := range ordered {
		addr := p.wrap(v4)
		if !seen[addr] {
			seen[addr] = true
			candidates = append(candidates, addr)
		}
	}
	return candidates
}

func (w *WireGuard) rememberNAT64Winner(target netip.Addr) {
	for _, p := range nat64PublicPrefixes {
		if p.contains(target) {
			nat64Winner.Store(w.option.Name, p)
			return
		}
	}
}

// nat64UDPAddr picks the UDP destination: cached winner under
// opt-in, otherwise the exit's own prefix. UDP has no handshake to
// race, so it never sprays datagrams at every gateway.
func (w *WireGuard) nat64UDPAddr(v4 netip.Addr) netip.Addr {
	if w.option.Nat64Public && publicIPv4(v4) {
		if cached, ok := nat64Winner.Load(w.option.Name); ok {
			if winner, ok := cached.(nat64Prefix); ok {
				return winner.wrap(v4)
			}
		}
	}
	return nat64Wrap(v4)
}

// dns64Synthesized queries public DNS64 servers through the tunnel
// (opt-in only) and returns synthesized AAAA addresses for host
// whose embedded IPv4 equals v4. Minimal data: only the hostname
// the user is already connecting to, only via the chain exit.
func (w *WireGuard) dns64Synthesized(ctx context.Context, host string, v4 netip.Addr) []netip.Addr {
	if !w.option.Nat64Public || host == "" || !publicIPv4(v4) || w.tunDevice == nil {
		return nil
	}
	query, err := buildDNS64Query(host)
	if err != nil {
		return nil
	}
	type result struct{ addrs []netip.Addr }
	results := make(chan result, len(nat64DNS64Servers))
	qctx, cancel := context.WithTimeout(ctx, wgClassifyTimeout)
	defer cancel()
	for _, server := range nat64DNS64Servers {
		go func(server netip.Addr) {
			pc, err := w.tunDevice.ListenUDP(qctx, "udp", netip.AddrPort{})
			if err != nil {
				results <- result{}
				return
			}
			defer pc.Close()
			dst := &net.UDPAddr{IP: server.AsSlice(), Port: 53}
			if _, err := pc.WriteTo(query, dst); err != nil {
				results <- result{}
				return
			}
			buf := make([]byte, 2048)
			for {
				_ = pc.SetReadDeadline(time.Now().Add(wgClassifyTimeout))
				n, _, err := pc.ReadFrom(buf)
				if err != nil {
					results <- result{}
					return
				}
				if addrs := parseDNS64AAAA(buf[:n], v4); len(addrs) > 0 {
					results <- result{addrs}
					return
				}
			}
		}(server)
	}
	for range nat64DNS64Servers {
		select {
		case r := <-results:
			if len(r.addrs) > 0 {
				return r.addrs
			}
		case <-qctx.Done():
			return nil
		}
	}
	return nil
}

func buildDNS64Query(host string) ([]byte, error) {
	host = strings.TrimSuffix(host, ".")
	if host == "" || len(host) > 253 {
		return nil, E.New("invalid host")
	}
	msg := []byte{0x4e, 0x36, 0x01, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00}
	for _, label := range strings.Split(host, ".") {
		if len(label) == 0 || len(label) > 63 {
			return nil, E.New("invalid host label")
		}
		msg = append(msg, byte(len(label)))
		msg = append(msg, label...)
	}
	msg = append(msg, 0x00, 0x00, 0x1c, 0x00, 0x01) // AAAA IN
	return msg, nil
}

func parseDNS64AAAA(msg []byte, v4 netip.Addr) []netip.Addr {
	if len(msg) < 12 {
		return nil
	}
	qd := int(msg[4])<<8 | int(msg[5])
	an := int(msg[6])<<8 | int(msg[7])
	off := 12
	skipName := func() bool {
		for off < len(msg) {
			l := int(msg[off])
			if l == 0 {
				off++
				return true
			}
			if l&0xc0 == 0xc0 {
				off += 2
				return off <= len(msg)
			}
			off += 1 + l
		}
		return false
	}
	for i := 0; i < qd; i++ {
		if !skipName() || off+4 > len(msg) {
			return nil
		}
		off += 4
	}
	var out []netip.Addr
	v4b := v4.Unmap().As4()
	for i := 0; i < an; i++ {
		if !skipName() || off+10 > len(msg) {
			break
		}
		typ := int(msg[off])<<8 | int(msg[off+1])
		rdlen := int(msg[off+8])<<8 | int(msg[off+9])
		off += 10
		if off+rdlen > len(msg) {
			break
		}
		if typ == 28 && rdlen == 16 {
			var b [16]byte
			copy(b[:], msg[off:off+16])
			addr := netip.AddrFrom16(b)
			// Only synthesized records embedding our IPv4 target.
			if b[12] == v4b[0] && b[13] == v4b[1] && b[14] == v4b[2] && b[15] == v4b[3] && isNAT64Wrapped(addr) {
				out = append(out, addr)
			}
		}
		off += rdlen
	}
	return out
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
	lookupCtx, cancel := context.WithTimeout(ctx, wgClassifyTimeout)
	defer cancel()
	return r.LookupIP(lookupCtx, host)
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
			return w.nat64Candidates(dst), true, nil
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
			targets = append(targets, w.nat64Candidates(first4)...)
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
	if handled && w.option.Nat64Public && metadata.Host != "" {
		// DNS64 assignment first (through the tunnel), hardcoded
		// prefixes remain as fallback candidates behind it.
		for _, target := range targets {
			if isNAT64Wrapped(target) {
				b := target.As16()
				v4 := netip.AddrFrom4([4]byte{b[12], b[13], b[14], b[15]})
				if synth := w.dns64Synthesized(ctx, metadata.Host, v4); len(synth) > 0 {
					merged := append([]netip.Addr{}, synth...)
					for _, t := range targets {
						dup := false
						for _, m := range merged {
							if m == t {
								dup = true
							}
						}
						if !dup {
							merged = append(merged, t)
						}
					}
					targets = merged
				}
				break
			}
		}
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
				w.rememberNAT64Winner(target)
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
					metadata.DstIP = w.nat64UDPAddr(first4)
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
				metadata.DstIP = w.nat64UDPAddr(dst)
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
			metadata.DstIP = w.nat64UDPAddr(dst)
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
