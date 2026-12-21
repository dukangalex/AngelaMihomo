package outbound

import (
	"bytes"
	"context"
	"errors"
	"net"
	"net/netip"
	"strconv"

	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/transport/socks5"
)

func serializesSocksAddr(metadata *C.Metadata) []byte {
	var buf [][]byte
	addrType := metadata.AddrType()
	p := uint(metadata.DstPort)
	port := []byte{uint8(p >> 8), uint8(p & 0xff)}
	switch addrType {
	case C.AtypDomainName:
		lenM := uint8(len(metadata.Host))
		host := []byte(metadata.Host)
		buf = [][]byte{{socks5.AtypDomainName, lenM}, host, port}
	case C.AtypIPv4:
		host := metadata.DstIP.AsSlice()
		buf = [][]byte{{socks5.AtypIPv4}, host, port}
	case C.AtypIPv6:
		host := metadata.DstIP.AsSlice()
		buf = [][]byte{{socks5.AtypIPv6}, host, port}
	}
	return bytes.Join(buf, nil)
}

func resolveIPWithResolver(ctx context.Context, host string, prefer C.DNSPrefer, r resolver.Resolver) (netip.Addr, error) {
	// A literal address is already resolved; an ip-version
	// preference must not turn it into an "ip version error".
	if ip, err := netip.ParseAddr(host); err == nil {
		return ip.Unmap(), nil
	}
	switch prefer {
	case C.IPv4Only:
		ip, err := resolver.ResolveIPv4WithResolver(ctx, host, r)
		if err != nil && isFamilyMismatch(err) {
			// Dual-stack fallback: the host only has AAAA;
			// retry in the other family instead of failing.
			if fallbackIP, fallbackErr := resolver.ResolveIPv6WithResolver(ctx, host, r); fallbackErr == nil {
				return fallbackIP, nil
			}
		}
		return ip, err
	case C.IPv6Only:
		ip, err := resolver.ResolveIPv6WithResolver(ctx, host, r)
		if err != nil && isFamilyMismatch(err) {
			if fallbackIP, fallbackErr := resolver.ResolveIPv4WithResolver(ctx, host, r); fallbackErr == nil {
				return fallbackIP, nil
			}
		}
		return ip, err
	case C.IPv6Prefer:
		return resolver.ResolveIPPrefer6WithResolver(ctx, host, r)
	default:
		return resolver.ResolveIPWithResolver(ctx, host, r)
	}
}

func isFamilyMismatch(err error) bool {
	return errors.Is(err, resolver.ErrIPVersion) ||
		errors.Is(err, resolver.ErrIPNotFound) ||
		errors.Is(err, resolver.ErrIPv6Disabled)
}

func resolveUDPAddr(ctx context.Context, network, address string, prefer C.DNSPrefer) (*net.UDPAddr, error) {
	host, port, err := net.SplitHostPort(address)
	if err != nil {
		return nil, err
	}

	ip, err := resolveIPWithResolver(ctx, host, prefer, resolver.ProxyServerHostResolver)

	if err != nil {
		return nil, err
	}

	ip, port = resolver.LookupIP4P(ip, port)

	var uint16Port uint16
	if port, err := strconv.ParseUint(port, 10, 16); err == nil {
		uint16Port = uint16(port)
	} else {
		return nil, err
	}
	// our resolver always unmap before return, so unneeded unmap at here
	// which is different with net.ResolveUDPAddr maybe return 4in6 address
	// 4in6 addresses can cause some strange effects on sing-based code
	return net.UDPAddrFromAddrPort(netip.AddrPortFrom(ip, uint16Port)), nil
}

func safeConnClose(c net.Conn, err error) {
	if err != nil && c != nil {
		_ = c.Close()
	}
}
