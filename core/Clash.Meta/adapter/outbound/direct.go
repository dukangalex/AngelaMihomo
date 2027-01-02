package outbound

import (
	"context"
	"fmt"
	"net"
	"net/netip"
	"runtime"
	"strconv"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/loopback"
	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
)

type Direct struct {
	*Base
	loopBack *loopback.Detector
}

type DirectOption struct {
	BasicOption
	Name string `proxy:"name"`
}

// DialContext implements C.ProxyAdapter
func (d *Direct) DialContext(ctx context.Context, metadata *C.Metadata) (C.Conn, error) {
	if err := d.loopBack.CheckConn(metadata); err != nil {
		return nil, err
	}
	opts := d.DialOptions()
	opts = append(opts, dialer.WithResolver(resolver.DirectHostResolver))
	c, err := dialDirectWithFamilyFallback(ctx, metadata, opts)
	if err != nil {
		return nil, err
	}
	return d.loopBack.NewConn(NewConn(c, d)), nil
}

// Direct family fallback (2027-01-02 device log): a GeoIP(cn)
// destination resolved to a single IPv6 literal whose dial timed
// out (102 such timeouts in a day) waited the full dial timeout
// before anything else could be tried, even though the same host
// had a working IPv4 address — rule matching had pinned DstIP, so
// the dialer never saw the other family. When the host is known,
// race the pinned literal against the host's other-family
// addresses, starting the fallback after a short head start (or
// immediately when the pinned dial fails fast). The pinned
// address keeps its head start, so a healthy destination is
// reached exactly as before; only a stalled one falls back in
// well under the dial timeout.
var directFallbackHeadStart = 800 * time.Millisecond

func dialDirectWithFamilyFallback(ctx context.Context, metadata *C.Metadata, opts []dialer.Option) (net.Conn, error) {
	primary := metadata.RemoteAddress()
	if metadata.Host == "" || !metadata.DstIP.IsValid() {
		return dialer.DialContext(ctx, "tcp", primary, opts...)
	}
	if _, err := netip.ParseAddr(metadata.Host); err == nil {
		return dialer.DialContext(ctx, "tcp", primary, opts...)
	}

	type result struct {
		conn net.Conn
		err  error
	}
	primaryCtx, cancelPrimary := context.WithCancel(ctx)
	defer cancelPrimary()
	primaryCh := make(chan result, 1)
	go func() {
		conn, err := dialer.DialContext(primaryCtx, "tcp", primary, opts...)
		primaryCh <- result{conn, err}
	}()

	fallbackCh := make(chan result, 1)
	startFallback := func() {
		go func() {
			conn, err := dialDirectOtherFamily(ctx, metadata, opts)
			fallbackCh <- result{conn, err}
		}()
	}
	timer := time.NewTimer(directFallbackHeadStart)
	defer timer.Stop()
	fallbackStarted := false
	var primaryErr, fallbackErr error
	for {
		select {
		case res := <-primaryCh:
			if res.err == nil {
				if fallbackStarted {
					go func() {
						if fb := <-fallbackCh; fb.conn != nil {
							_ = fb.conn.Close()
						}
					}()
				}
				return res.conn, nil
			}
			primaryErr = res.err
			if fallbackErr != nil {
				return nil, primaryErr
			}
			if !fallbackStarted {
				fallbackStarted = true
				startFallback()
			}
		case <-timer.C:
			if !fallbackStarted {
				fallbackStarted = true
				startFallback()
			}
		case res := <-fallbackCh:
			if res.err == nil {
				cancelPrimary()
				go func() {
					if pr := <-primaryCh; pr.conn != nil {
						_ = pr.conn.Close()
					}
				}()
				return res.conn, nil
			}
			fallbackErr = res.err
			if primaryErr != nil {
				return nil, primaryErr
			}
		case <-ctx.Done():
			return nil, ctx.Err()
		}
	}
}

func dialDirectOtherFamily(ctx context.Context, metadata *C.Metadata, opts []dialer.Option) (net.Conn, error) {
	var ips []netip.Addr
	var err error
	if metadata.DstIP.Unmap().Is6() {
		ips, err = resolver.LookupIPv4WithResolver(ctx, metadata.Host, resolver.DirectHostResolver)
	} else {
		ips, err = resolver.LookupIPv6WithResolver(ctx, metadata.Host, resolver.DirectHostResolver)
	}
	if err != nil {
		return nil, err
	}
	port := strconv.FormatUint(uint64(metadata.DstPort), 10)
	var lastErr error
	for _, ip := range ips {
		if ip.Unmap() == metadata.DstIP.Unmap() {
			continue
		}
		conn, dialErr := dialer.DialContext(ctx, "tcp", net.JoinHostPort(ip.String(), port), opts...)
		if dialErr == nil {
			return conn, nil
		}
		lastErr = dialErr
	}
	if lastErr == nil {
		lastErr = fmt.Errorf("no other-family address for direct fallback")
	}
	return nil, lastErr
}

// ListenPacketContext implements C.ProxyAdapter
func (d *Direct) ListenPacketContext(ctx context.Context, metadata *C.Metadata) (C.PacketConn, error) {
	if err := d.loopBack.CheckPacketConn(metadata); err != nil {
		return nil, err
	}
	if err := d.ResolveUDP(ctx, metadata); err != nil {
		return nil, err
	}
	packetDialer := dialer.NewDialer(d.DialOptions()...)
	pc, err := packetDialer.ListenPacket(ctx, "udp", "", metadata.AddrPort())
	if err != nil {
		return nil, err
	}
	if runtime.GOOS == "darwin" || runtime.GOOS == "ios" {
		// The outbound socket listens on a wildcard address, so it also receives datagrams sent to
		// local addresses such as the TUN address. If it gets the session's source port (macOS picks
		// IPv6 ephemeral ports without checking IPv4 sockets), then once the client closes, packets
		// written back to it reach this socket and get relayed back forever (#3302, #3349).
		// Keep the colliding socket open while listening again, so the kernel cannot reuse the same port.
		if addr, ok := pc.LocalAddr().(interface{ AddrPort() netip.AddrPort }); ok && addr.AddrPort().Port() == metadata.SrcPort {
			conflict := pc
			defer conflict.Close()
			if pc, err = packetDialer.ListenPacket(ctx, "udp", "", metadata.AddrPort()); err != nil {
				return nil, err
			}
		}
	}
	return d.loopBack.NewPacketConn(NewPacketConn(pc, d)), nil
}

func (d *Direct) ResolveUDP(ctx context.Context, metadata *C.Metadata) error {
	if (!metadata.Resolved() || resolver.DirectHostResolver != resolver.DefaultResolver) && metadata.Host != "" {
		ip, err := resolveIPWithResolver(ctx, metadata.Host, d.prefer, resolver.DirectHostResolver)
		if err != nil {
			return fmt.Errorf("can't resolve ip: %w", err)
		}
		metadata.DstIP = ip
	}
	return nil
}

func (d *Direct) IsL3Protocol(metadata *C.Metadata) bool {
	return true // tell DNSDialer don't send domain to DialContext, avoid lookback to DefaultResolver
}

func NewDirectWithOption(option DirectOption) *Direct {
	return &Direct{
		Base: NewBase(BaseOption{
			Name:         option.Name,
			Type:         C.Direct,
			ProviderName: option.ProviderName,
			UDP:          true,
			TFO:          option.TFO,
			MPTCP:        option.MPTCP,
			Interface:    option.Interface,
			RoutingMark:  option.RoutingMark,
			Prefer:       option.IPVersion,
		}),
		loopBack: loopback.NewDetector(),
	}
}

func NewDirect() *Direct {
	return &Direct{
		Base: NewBase(BaseOption{
			Name:   "DIRECT",
			Type:   C.Direct,
			UDP:    true,
			Prefer: C.DualStack,
		}),
		loopBack: loopback.NewDetector(),
	}
}

func NewCompatible() *Direct {
	return &Direct{
		Base: NewBase(BaseOption{
			Name:   "COMPATIBLE",
			Type:   C.Compatible,
			UDP:    true,
			Prefer: C.DualStack,
		}),
		loopBack: loopback.NewDetector(),
	}
}
