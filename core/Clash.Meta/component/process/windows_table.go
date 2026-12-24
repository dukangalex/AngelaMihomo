package process

// Windows IP Helper transport-table parsing, split out of
// process_windows.go (which keeps the Win32 calls) so the row
// matching can be unit-tested on any platform. The table layout
// is little-endian (every supported Windows architecture is),
// and dwLocalPort carries the port in network byte order in
// its first two bytes.

import (
	"encoding/binary"
	"net/netip"
)

// MIB_TCP_STATE values (tcpmib.h) relevant to process lookup.
const (
	mibTCPStateSynSent = 3
	mibTCPStateSynRcvd = 4
	mibTCPStateEstab   = 5
)

type searcher struct {
	itemSize int
	port     int
	ip       int
	ipSize   int
	pid      int
	tcpState int
}

// Search finds the PID owning the socket with the given local
// address/port. For TCP it prefers an ESTABLISHED row (the
// system-proxy shape: the app socket to the mixed port is
// already established when rules match) and otherwise accepts
// SYN-SENT/SYN-RECEIVED: under TUN the app socket is still
// SYN-SENT at rule-match time — the stack has not answered the
// SYN yet because the routing decision is what is being made —
// so an ESTABLISHED-only search misses the originating process
// for nearly every TUN connection and PROCESS rules silently
// never match (and the Rust hot path counted those connections
// as unknown-identity fallbacks). LISTEN/TIME-WAIT and other
// states stay excluded: they are not the originating socket of
// a new connection and a recycled local port could otherwise
// attribute the connection to a stale owner.
func (s *searcher) Search(b []byte, ip netip.Addr, port uint16) (uint32, error) {
	if s.tcpState >= 0 {
		if pid, err := s.search(b, ip, port, func(state uint32) bool {
			return state == mibTCPStateEstab
		}); err == nil {
			return pid, nil
		}
		return s.search(b, ip, port, func(state uint32) bool {
			return state == mibTCPStateSynSent || state == mibTCPStateSynRcvd
		})
	}
	return s.search(b, ip, port, nil)
}

func (s *searcher) search(b []byte, ip netip.Addr, port uint16, stateOK func(uint32) bool) (uint32, error) {
	n := int(binary.LittleEndian.Uint32(b[:4]))
	itemSize := s.itemSize
	for i := 0; i < n; i++ {
		row := b[4+itemSize*i : 4+itemSize*(i+1)]

		if s.tcpState >= 0 && stateOK != nil {
			tcpState := binary.LittleEndian.Uint32(row[s.tcpState : s.tcpState+4])
			if !stateOK(tcpState) {
				continue
			}
		}

		// dwLocalPort: only the first two bytes are used and
		// the port number is in network byte order there.
		srcPort := binary.BigEndian.Uint16(row[s.port : s.port+2])
		if srcPort != port {
			continue
		}

		srcIP, _ := netip.AddrFromSlice(row[s.ip : s.ip+s.ipSize])
		srcIP = srcIP.Unmap()
		// windows binds an unbound udp socket to 0.0.0.0/[::] while first sendto
		if ip != srcIP && (!srcIP.IsUnspecified() || s.tcpState != -1) {
			continue
		}

		pid := binary.LittleEndian.Uint32(row[s.pid : s.pid+4])
		return pid, nil
	}
	return 0, ErrNotFound
}

func newSearcher(isV4, isTCP bool) *searcher {
	var itemSize, port, ip, ipSize, pid int
	tcpState := -1
	switch {
	case isV4 && isTCP:
		// struct MIB_TCPROW_OWNER_PID
		itemSize, port, ip, ipSize, pid, tcpState = 24, 8, 4, 4, 20, 0
	case isV4 && !isTCP:
		// struct MIB_UDPROW_OWNER_PID
		itemSize, port, ip, ipSize, pid = 12, 4, 0, 4, 8
	case !isV4 && isTCP:
		// struct MIB_TCP6ROW_OWNER_PID
		itemSize, port, ip, ipSize, pid, tcpState = 56, 20, 0, 16, 52, 48
	case !isV4 && !isTCP:
		// struct MIB_UDP6ROW_OWNER_PID
		itemSize, port, ip, ipSize, pid = 28, 20, 0, 16, 24
	}

	return &searcher{
		itemSize: itemSize,
		port:     port,
		ip:       ip,
		ipSize:   ipSize,
		pid:      pid,
		tcpState: tcpState,
	}
}
