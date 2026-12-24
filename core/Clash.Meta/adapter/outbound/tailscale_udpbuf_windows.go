//go:build windows

package outbound

import "net"

// tailscaleUDPBufferSizes has no portable readback on
// Windows; zero means unreadable, the caller only logs
// the shape.
func tailscaleUDPBufferSizes(uc *net.UDPConn) (rcv, snd int) {
	return 0, 0
}
