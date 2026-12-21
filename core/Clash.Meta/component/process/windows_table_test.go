package process

import (
	"encoding/binary"
	"net/netip"
	"testing"
)

// Synthetic GetExtendedTcpTable/GetExtendedUdpTable buffers:
// 4-byte row count followed by fixed-size rows, little-endian
// DWORDs, dwLocalPort in network byte order in its first two
// bytes — exactly what process_windows.go hands to Search.

func tcp4Row(state uint32, ip string, port uint16, pid uint32) []byte {
	row := make([]byte, 24)
	binary.LittleEndian.PutUint32(row[0:4], state)
	copy(row[4:8], netip.MustParseAddr(ip).AsSlice())
	binary.BigEndian.PutUint16(row[8:10], port)
	binary.LittleEndian.PutUint32(row[20:24], pid)
	return row
}

func tcp6Row(state uint32, ip string, port uint16, pid uint32) []byte {
	row := make([]byte, 56)
	copy(row[0:16], netip.MustParseAddr(ip).AsSlice())
	binary.BigEndian.PutUint16(row[20:22], port)
	binary.LittleEndian.PutUint32(row[48:52], state)
	binary.LittleEndian.PutUint32(row[52:56], pid)
	return row
}

func udp4Row(ip string, port uint16, pid uint32) []byte {
	row := make([]byte, 12)
	copy(row[0:4], netip.MustParseAddr(ip).AsSlice())
	binary.BigEndian.PutUint16(row[4:6], port)
	binary.LittleEndian.PutUint32(row[8:12], pid)
	return row
}

func table(rows ...[]byte) []byte {
	buf := make([]byte, 4)
	binary.LittleEndian.PutUint32(buf, uint32(len(rows)))
	for _, r := range rows {
		buf = append(buf, r...)
	}
	return buf
}

// Desktop TUN shape: at rule-match time the app socket is
// SYN-SENT (the stack answers only after the routing
// decision). An ESTABLISHED-only search misses it, which is
// what made PROCESS identity unknown for most desktop
// connections. SYN-SENT/SYN-RECEIVED must resolve, stale
// states must not, and ESTABLISHED keeps precedence.
func TestWindowsTableSearchTCPStates(t *testing.T) {
	s := newSearcher(true, true)
	src := netip.MustParseAddr("198.18.0.1") // TUN local address

	cases := []struct {
		name string
		buf  []byte
		want uint32
		ok   bool
	}{
		{"established (system proxy)", table(tcp4Row(mibTCPStateEstab, "198.18.0.1", 51000, 4242)), 4242, true},
		{"syn-sent (TUN)", table(tcp4Row(mibTCPStateSynSent, "198.18.0.1", 51000, 4242)), 4242, true},
		{"syn-received", table(tcp4Row(mibTCPStateSynRcvd, "198.18.0.1", 51000, 4242)), 4242, true},
		{"listen excluded", table(tcp4Row(2, "198.18.0.1", 51000, 4242)), 0, false},
		{"time-wait excluded", table(tcp4Row(11, "198.18.0.1", 51000, 4242)), 0, false},
		{"fin-wait excluded", table(tcp4Row(6, "198.18.0.1", 51000, 4242)), 0, false},
		{"wrong port", table(tcp4Row(mibTCPStateSynSent, "198.18.0.1", 51001, 4242)), 0, false},
		{"wrong ip", table(tcp4Row(mibTCPStateSynSent, "192.168.1.2", 51000, 4242)), 0, false},
		{"established preferred over earlier syn-sent", table(
			tcp4Row(mibTCPStateSynSent, "198.18.0.1", 51000, 1111),
			tcp4Row(mibTCPStateEstab, "198.18.0.1", 51000, 2222),
		), 2222, true},
		{"syn-sent found among unrelated rows", table(
			tcp4Row(mibTCPStateEstab, "127.0.0.1", 7890, 9999),
			tcp4Row(mibTCPStateSynSent, "198.18.0.1", 51000, 4242),
		), 4242, true},
	}
	for _, tc := range cases {
		pid, err := s.Search(tc.buf, src, 51000)
		if tc.ok && (err != nil || pid != tc.want) {
			t.Errorf("%s: pid=%d err=%v, want %d", tc.name, pid, err, tc.want)
		}
		if !tc.ok && err == nil {
			t.Errorf("%s: pid=%d, want not found", tc.name, pid)
		}
	}
}

func TestWindowsTableSearchTCP6SynSent(t *testing.T) {
	s := newSearcher(false, true)
	src := netip.MustParseAddr("fdfe:dcba:9876::1")
	buf := table(tcp6Row(mibTCPStateSynSent, "fdfe:dcba:9876::1", 51000, 7777))
	pid, err := s.Search(buf, src, 51000)
	if err != nil || pid != 7777 {
		t.Fatalf("tcp6 syn-sent: pid=%d err=%v, want 7777", pid, err)
	}
}

func TestWindowsTableSearchUDP(t *testing.T) {
	s := newSearcher(true, false)
	src := netip.MustParseAddr("198.18.0.1")
	// Unbound UDP socket shows 0.0.0.0 locally.
	buf := table(udp4Row("0.0.0.0", 53000, 31337))
	pid, err := s.Search(buf, src, 53000)
	if err != nil || pid != 31337 {
		t.Fatalf("udp unspecified: pid=%d err=%v, want 31337", pid, err)
	}
	buf = table(udp4Row("198.18.0.1", 53000, 31337))
	pid, err = s.Search(buf, src, 53000)
	if err != nil || pid != 31337 {
		t.Fatalf("udp bound: pid=%d err=%v, want 31337", pid, err)
	}
}
