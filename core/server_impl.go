package main

import (
	"encoding/binary"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net"
	"os"
	"strconv"
	"sync"
	"time"
)

// Shared standalone-core server implementation: the core
// dials back into the host (TCP port or unix socket) and
// serves the action protocol over length-prefixed frames.
// Used by the !cgo desktop executable (main.go) and by the
// cgo Android root-mode executable (main_exec.go, T441):
// android/amd64 and android/arm require external (cgo)
// linking, so the root-mode core cannot use the !cgo build.
// The lib (c-shared) build also compiles this file; its
// symbols do not collide with lib.go, which only adds the
// ActionResult.send/sendMessage pair on top of send() here.

var (
	conn   net.Conn
	connMu sync.Mutex
)

func writeFrame(w io.Writer, data []byte) error {
	frame := make([]byte, 4+len(data))
	binary.LittleEndian.PutUint32(frame, uint32(len(data)))
	copy(frame[4:], data)
	_, err := w.Write(frame)
	return err
}

// maxFrameLength bounds a single frame read from the app. The largest
// legitimate payloads are full config texts carried inline by actions such
// as validateConfig and decryptAgeConfig; real-world profiles sit far
// below this bound (the 64MiB decompressed-profile cap applies to the
// on-disk import path, whose bytes never traverse a frame). 32MiB keeps
// generous headroom while capping the allocation a broken or hostile peer
// can force through readFrame (AM-07/T283).
const maxFrameLength = 32 * 1024 * 1024

func readFrame(r io.Reader) ([]byte, error) {
	lenBuf := make([]byte, 4)
	if _, err := io.ReadFull(r, lenBuf); err != nil {
		return nil, err
	}
	length := binary.LittleEndian.Uint32(lenBuf)

	if length > maxFrameLength {
		return nil, fmt.Errorf("frame too large: %d", length)
	}

	data := make([]byte, length)
	if _, err := io.ReadFull(r, data); err != nil {
		return nil, err
	}
	return data, nil
}

func send(data []byte) {
	connMu.Lock()
	defer connMu.Unlock()
	if conn == nil {
		return
	}
	// A wedged write must not hold connMu (and every result
	// and log line behind it) forever (T647 slice3 M10).
	_ = conn.SetWriteDeadline(time.Now().Add(10 * time.Second))
	if err := writeFrame(conn, data); err != nil {
		logError("send error: %v", err)
		// A partial frame desynchronises the stream; closing
		// forces a clean reconnect instead of corrupt frames.
		_ = conn.Close()
	}
	_ = conn.SetWriteDeadline(time.Time{})
}

func startServer(arg string) {
	_, err := strconv.Atoi(arg)

	if err != nil {
		conn, err = net.Dial("unix", arg)
	} else {
		conn, err = net.Dial("tcp", fmt.Sprintf("127.0.0.1:%s", arg))
	}
	if err != nil {
		panic(err.Error())
	}

	defer func() {
		_ = conn.Close()
	}()

	// Socket authentication (T647 slice3 M11): the app mints a
	// per-start token and delivers it via the environment
	// (never argv, which other local processes can read). The
	// first frame proves it; the app drops any connection
	// whose first frame does not, so a local impostor that
	// connects first receives no actions and cannot forge
	// results. No token in the environment means the app will
	// reject this connection — fail closed, never silently
	// unauthenticated.
	if token := os.Getenv("CORE_SOCKET_TOKEN"); token != "" {
		auth, _ := json.Marshal(map[string]string{"coreSocketAuth": token})
		_ = conn.SetWriteDeadline(time.Now().Add(5 * time.Second))
		if err := writeFrame(conn, auth); err != nil {
			logError("socket auth frame failed: %v", err)
			return
		}
		_ = conn.SetWriteDeadline(time.Time{})
	} else {
		logError("CORE_SOCKET_TOKEN not set; app will reject this core connection")
	}

	for {
		data, err := readFrame(conn)
		if err != nil {
			if err != io.EOF {
				logError("read error: %v", err)
			}
			return
		}

		var action = &Action{}
		if err = json.Unmarshal(data, action); err != nil {
			logError("unmarshal error: %v", err)
			continue
		}

		result := ActionResult{
			Id:     action.Id,
			Method: action.Method,
		}

		go handleAction(action, result)
	}
}

func logError(format string, v ...interface{}) {
	log.Printf(format, v...)
}
