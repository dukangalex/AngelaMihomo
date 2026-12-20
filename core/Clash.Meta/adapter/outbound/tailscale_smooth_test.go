//go:build with_gvisor && !no_tailscale

package outbound

import (
	"net"
	"testing"

	"tailscale.com/ipn/ipnstate"
)

// Direct-vs-relay is the smoothness signal the status page
// needs: a relayed exit adds a full extra leg, and until
// now only a manual ping named it. Classification follows
// ipnstate: current endpoint means direct, else peer relay,
// else DERP relay, else no path yet. The endpoint address
// itself must never ride along.
func TestTailscalePeerPath(t *testing.T) {
	cases := []struct {
		name string
		peer ipnstate.PeerStatus
		want string
	}{
		{"direct", ipnstate.PeerStatus{CurAddr: "192.0.2.1:41641", Relay: "hkg"}, "direct"},
		{"peer-relay", ipnstate.PeerStatus{PeerRelay: "192.0.2.2:41641:1", Relay: "hkg"}, "peer-relay"},
		{"relay", ipnstate.PeerStatus{Relay: "hkg"}, "relay"},
		{"none", ipnstate.PeerStatus{}, ""},
	}
	for _, tc := range cases {
		if got := tailscalePeerPath(&tc.peer); got != tc.want {
			t.Errorf("%s: path = %q, want %q", tc.name, got, tc.want)
		}
		mapped := mapTailscalePeer(&tc.peer)
		if mapped.Path != tc.want {
			t.Errorf("%s: mapped path = %q, want %q", tc.name, mapped.Path, tc.want)
		}
		if mapped.RelayRegion != tc.peer.Relay {
			t.Errorf("%s: relay region = %q, want %q", tc.name, mapped.RelayRegion, tc.peer.Relay)
		}
	}
}

// The magicsock UDP buffer request matches the official
// client's 7MiB, and the granted size is read back so a
// real-device log can tell request from kernel cap.
func TestEnlargeTailscaleUDPBuffers(t *testing.T) {
	if tailscaleUDPBufferSize != 7<<20 {
		t.Fatalf("buffer request = %d, want official parity 7MiB", tailscaleUDPBufferSize)
	}
	pc, err := net.ListenPacket("udp4", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer pc.Close()
	rcv, snd := enlargeTailscaleUDPBuffers(pc)
	if rcv <= 0 || snd <= 0 {
		t.Fatalf("granted buffers rcv=%d snd=%d, want positive readback", rcv, snd)
	}
	// A non-UDP packet conn is a no-op, never a failure:
	// buffer sizing must not block connecting.
	if rcv, snd := enlargeTailscaleUDPBuffers(fakePacketConn{}); rcv != 0 || snd != 0 {
		t.Fatalf("non-UDP granted = %d/%d, want 0/0", rcv, snd)
	}
}

type fakePacketConn struct{ net.PacketConn }
