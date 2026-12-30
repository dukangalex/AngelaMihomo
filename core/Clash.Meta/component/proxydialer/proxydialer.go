package proxydialer

import (
	"context"
	"fmt"
	"net"
	"net/netip"
	"strings"

	N "github.com/metacubex/mihomo/common/net"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

// chainHopError marks a dialer-proxy (chain) hop failure with
// the hop it died on and the destination family, so the outer
// connection warning can be read as which hop has no route
// (PRE pre2: an unreachable chain hop surfaced only as the
// outer proxy name and the user destination). The server
// address itself is not repeated.
func chainHopError(proxyName string, metadata *C.Metadata, err error) error {
	if err == nil {
		return nil
	}
	family := "host"
	if metadata != nil && metadata.DstIP.IsValid() {
		if metadata.DstIP.Unmap().Is6() {
			family = "v6"
		} else {
			family = "v4"
		}
	}
	return fmt.Errorf("chain hop via %s (dst=%s): %w", proxyName, family, err)
}

type proxyDialer struct {
	proxy     C.ProxyAdapter
	statistic bool
}

func New(proxy C.ProxyAdapter, statistic bool) C.Dialer {
	return proxyDialer{proxy: proxy, statistic: statistic}
}

func (p proxyDialer) DialContext(ctx context.Context, network, address string) (net.Conn, error) {
	currentMeta := &C.Metadata{Type: C.INNER, InternalPurpose: "chain"}
	if err := currentMeta.SetRemoteAddress(address); err != nil {
		return nil, err
	}
	if strings.Contains(network, "udp") { // using in wireguard outbound
		pc, err := p.listenPacket(ctx, currentMeta)
		if err != nil {
			return nil, err // listenPacket already marked the hop
		}
		if !currentMeta.Resolved() { // should not happen, maybe by a wrongly implemented proxy, but we can handle this (:
			err = pc.ResolveUDP(ctx, currentMeta)
			if err != nil {
				_ = pc.Close()
				return nil, err
			}
		}
		return N.NewBindPacketConn(pc, currentMeta.UDPAddr()), nil
	}
	conn, err := p.proxy.DialContext(ctx, currentMeta)
	if err != nil {
		return nil, chainHopError(p.proxy.Name(), currentMeta, err)
	}
	if p.statistic {
		conn = statistic.NewTCPTracker(conn, statistic.DefaultManager, currentMeta, nil, 0, 0, false)
	}
	return conn, err
}

func (p proxyDialer) ListenPacket(ctx context.Context, network, address string, rAddrPort netip.AddrPort) (net.PacketConn, error) {
	if !strings.HasPrefix(network, "udp") {
		return nil, fmt.Errorf("proxyDialer only support udp network, but got: %s", network)
	}
	currentMeta := &C.Metadata{Type: C.INNER, InternalPurpose: "chain", DstIP: rAddrPort.Addr(), DstPort: rAddrPort.Port()}
	return p.listenPacket(ctx, currentMeta)
}

func (p proxyDialer) listenPacket(ctx context.Context, currentMeta *C.Metadata) (C.PacketConn, error) {
	currentMeta.NetWork = C.UDP
	pc, err := p.proxy.ListenPacketContext(ctx, currentMeta)
	if err != nil {
		return nil, chainHopError(p.proxy.Name(), currentMeta, err)
	}
	if p.statistic {
		pc = statistic.NewUDPTracker(pc, statistic.DefaultManager, currentMeta, nil, 0, 0, false)
	}
	return pc, nil
}
