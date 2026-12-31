package listener

import (
	"fmt"
	"net"
	"testing"

	C "github.com/metacubex/mihomo/constant"
)

// T712 #799: a listener that cannot bind must report the
// failure to its caller. Swallowing it left PATCH /configs and
// config reloads answering success with nothing listening.
func TestReCreateListenersReportBindFailure(t *testing.T) {
	StopListener()
	t.Cleanup(StopListener)
	block, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer block.Close()
	port := block.Addr().(*net.TCPAddr).Port

	recreates := map[string]func(int, C.Tunnel) error{
		"http":   ReCreateHTTP,
		"socks":  ReCreateSocks,
		"redir":  ReCreateRedir,
		"tproxy": ReCreateTProxy,
		"mixed":  ReCreateMixed,
	}
	for name, recreate := range recreates {
		if err := recreate(port, nil); err == nil {
			t.Errorf("%s recreate on occupied port %d returned nil error", name, port)
		}
		if err := recreate(0, nil); err != nil {
			t.Errorf("%s recreate to port 0 returned %v", name, err)
		}
	}
}

// The mixed pair is atomic: when the UDP half cannot bind, the
// TCP half closes too, whether it was just created or was
// already running on that address from before.
func TestReCreateMixedUDPBindFailureClosesTCP(t *testing.T) {
	StopListener()
	t.Cleanup(StopListener)

	// Fresh pair: UDP occupied, TCP free.
	udpBlock, err := net.ListenPacket("udp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	port := udpBlock.LocalAddr().(*net.UDPAddr).Port
	if err := ReCreateMixed(port, nil); err == nil {
		t.Fatal("mixed recreate with occupied UDP returned nil error")
	}
	assertTCPPortFree(t, port)
	udpBlock.Close()

	// Pre-existing TCP: bring the pair up, drop only the UDP
	// half, occupy UDP, and recreate on the same address.
	if err := ReCreateMixed(port, nil); err != nil {
		t.Fatalf("mixed recreate on free port: %v", err)
	}
	mixedMux.Lock()
	mixedUDPLister.Close()
	mixedUDPLister = nil
	mixedMux.Unlock()
	udpBlock, err = net.ListenPacket("udp", fmt.Sprintf("127.0.0.1:%d", port))
	if err != nil {
		t.Fatal(err)
	}
	defer udpBlock.Close()
	if err := ReCreateMixed(port, nil); err == nil {
		t.Fatal("mixed recreate with occupied UDP (pre-existing TCP) returned nil error")
	}
	if mixedListener != nil {
		t.Fatal("pre-existing mixed TCP listener survived a UDP bind failure")
	}
	assertTCPPortFree(t, port)
}

func assertTCPPortFree(t *testing.T, port int) {
	t.Helper()
	l, err := net.Listen("tcp", fmt.Sprintf("127.0.0.1:%d", port))
	if err != nil {
		t.Fatalf("TCP port %d still bound after failed recreate: %v", port, err)
	}
	l.Close()
}
