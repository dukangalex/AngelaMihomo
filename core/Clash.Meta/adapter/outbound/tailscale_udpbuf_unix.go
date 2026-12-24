//go:build !windows

package outbound

import (
	"net"

	"golang.org/x/sys/unix"
)

// tailscaleUDPBufferSizes reads back the kernel-granted
// SO_RCVBUF/SO_SNDBUF values (the kernel reports double the
// usable payload capacity on Linux/Android). Zero means
// unreadable; the caller only logs the shape.
func tailscaleUDPBufferSizes(uc *net.UDPConn) (rcv, snd int) {
	raw, err := uc.SyscallConn()
	if err != nil {
		return 0, 0
	}
	_ = raw.Control(func(fd uintptr) {
		rcv, _ = unix.GetsockoptInt(int(fd), unix.SOL_SOCKET, unix.SO_RCVBUF)
		snd, _ = unix.GetsockoptInt(int(fd), unix.SOL_SOCKET, unix.SO_SNDBUF)
	})
	return rcv, snd
}
