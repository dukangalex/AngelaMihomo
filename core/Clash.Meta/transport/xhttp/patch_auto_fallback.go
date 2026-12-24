package xhttp

import (
	"context"
	"errors"
	"net"
	"strings"
	"sync"
	"time"
)

// Auto-mode fallback (AngelaMihomo patch).
//
// EffectiveMode guesses packet-up for mode=auto without
// Reality/download settings. Plenty of real endpoints are
// configured stream-up/stream-one only while their share link
// still says auto (or omits mode): the packet-up upload POST
// is answered 400/404 ("xhttp packet-up bad status") and the
// download stream dies ("read packet: http2: response body
// closed"), so every retry through that entry failed the
// same way and a chained WireGuard exit never came up.
//
// When the configured mode is auto the guess is ours, not
// the node's contract, so a rejected guess now retries the
// same node in the next mode inside the same connection:
// packet-up -> stream-up -> stream-one. Bytes written before
// the connection is proven (first read) are replayed on the
// new mode; a mode-mismatched endpoint never delivered them
// to its handler, so replay cannot duplicate stream data.
// The one exception is a packet-up upload the server
// accepted (POST 200): those bytes were delivered, so a
// later download failure is reported honestly instead of
// replaying. The accepted mode is remembered per client for
// autoFallbackLearnTTL so later dials start there. An
// explicitly configured mode is never second-guessed.
const autoFallbackLearnTTL = 30 * time.Minute

// Cap on unproven bytes kept for replay. Handshakes are far
// below this; beyond it the connection is treated as proven
// and failures surface as-is.
const autoFallbackReplayCap = 256 * 1024

var autoFallbackStages = []string{"packet-up", "stream-up", "stream-one"}

func (c *Client) learnMode(mode string) {
	c.learnMu.Lock()
	defer c.learnMu.Unlock()
	c.learnedMode = mode
	c.learnedUntil = time.Now().Add(autoFallbackLearnTTL)
}

func (c *Client) learnedStage() int {
	c.learnMu.Lock()
	defer c.learnMu.Unlock()
	if c.learnedMode == "" || time.Now().After(c.learnedUntil) {
		return 0
	}
	for i, mode := range autoFallbackStages {
		if mode == c.learnedMode {
			return i
		}
	}
	return 0
}

func (c *Client) dialStage(ctx context.Context, stage int) (net.Conn, error) {
	switch autoFallbackStages[stage] {
	case "stream-up":
		return c.DialStreamUp(ctx)
	case "stream-one":
		return c.DialStreamOne(ctx)
	default:
		return c.DialPacketUp(ctx)
	}
}

func (c *Client) dialAutoPacketUp(ctx context.Context) (net.Conn, error) {
	stage := c.learnedStage()
	conn, err := c.dialStage(ctx, stage)
	if err != nil {
		return nil, err
	}
	// Wrap even the last stage so a learned mode that stops
	// working is forgotten instead of pinning every dial.
	return &autoFallbackConn{client: c, conn: conn, stage: stage}, nil
}

// isXhttpModeRejected reports whether err is the endpoint
// refusing this mode's upload/download shape, as opposed to
// a timeout or cancellation that says nothing about mode.
func isXhttpModeRejected(err error) bool {
	if err == nil {
		return false
	}
	text := strings.ToLower(err.Error())
	if strings.Contains(text, "timeout") ||
		strings.Contains(text, "deadline exceeded") ||
		strings.Contains(text, "context canceled") ||
		strings.Contains(text, "context cancelled") {
		return false
	}
	return strings.Contains(text, "bad status") ||
		strings.Contains(text, "response body closed")
}

type autoFallbackConn struct {
	client *Client

	writeMu    sync.Mutex
	fallbackMu sync.Mutex

	mu        sync.Mutex
	conn      net.Conn
	stage     int
	proven    bool // first read succeeded: mode works
	delivered bool // packet-up upload accepted: replay unsafe
	closed    bool
	deadline  time.Time
	replay    []byte
}

func (c *autoFallbackConn) current() net.Conn {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.conn
}

func (c *autoFallbackConn) canAdvance() bool {
	c.mu.Lock()
	defer c.mu.Unlock()
	return !c.closed && !c.proven && !c.delivered &&
		c.stage < len(autoFallbackStages)-1
}

func (c *Client) forgetLearnedMode() {
	c.learnMu.Lock()
	defer c.learnMu.Unlock()
	c.learnedMode = ""
	c.learnedUntil = time.Time{}
}

// advance redials the same node in the next mode and replays
// the unproven bytes. writeMu must be held (so no write can
// land on the old mode mid-swap); serialised by fallbackMu,
// and a concurrent advance that already moved the stage is
// a no-op success.
func (c *autoFallbackConn) advance(fromStage int) error {
	c.fallbackMu.Lock()
	defer c.fallbackMu.Unlock()

	c.mu.Lock()
	if c.stage != fromStage {
		c.mu.Unlock()
		return nil
	}
	if c.closed || c.proven || c.delivered ||
		c.stage >= len(autoFallbackStages)-1 {
		c.mu.Unlock()
		return errors.New("xhttp auto fallback unavailable")
	}
	next := c.stage + 1
	replay := append([]byte(nil), c.replay...)
	deadline := c.deadline
	c.mu.Unlock()

	ctx, cancel := context.WithTimeout(c.client.ctx, 15*time.Second)
	newConn, err := c.client.dialStage(ctx, next)
	cancel()
	if err != nil {
		return err
	}
	if !deadline.IsZero() {
		_ = newConn.SetDeadline(deadline)
	}
	if len(replay) > 0 {
		if _, err := newConn.Write(replay); err != nil {
			_ = newConn.Close()
			return err
		}
	}

	c.mu.Lock()
	old := c.conn
	c.conn = newConn
	c.stage = next
	c.mu.Unlock()
	_ = old.Close()
	c.client.learnMode(autoFallbackStages[next])
	return nil
}

func (c *autoFallbackConn) Write(b []byte) (int, error) {
	c.writeMu.Lock()
	defer c.writeMu.Unlock()

	for {
		c.mu.Lock()
		conn, stage := c.conn, c.stage
		c.mu.Unlock()

		n, err := conn.Write(b)
		if err == nil {
			c.mu.Lock()
			if stage == 0 && n > 0 {
				// Packet-up POST accepted: bytes delivered.
				c.delivered = true
			}
			if !c.proven && len(c.replay)+n <= autoFallbackReplayCap {
				c.replay = append(c.replay, b[:n]...)
			} else if !c.proven {
				c.proven = true // too much to replay; stop tracking
				c.replay = nil
			}
			c.mu.Unlock()
			return n, nil
		}
		if n == 0 && isXhttpModeRejected(err) && stage >= len(autoFallbackStages)-1 {
			c.client.forgetLearnedMode()
		}
		if n == 0 && isXhttpModeRejected(err) && c.canAdvance() {
			if advErr := c.advance(stage); advErr == nil {
				// The rejected bytes were not recorded yet;
				// write them on the new mode. advance()
				// already replayed earlier unproven bytes.
				continue
			}
		}
		return n, err
	}
}

func (c *autoFallbackConn) Read(b []byte) (int, error) {
	for {
		c.mu.Lock()
		conn, stage := c.conn, c.stage
		c.mu.Unlock()

		n, err := conn.Read(b)
		if n > 0 {
			c.mu.Lock()
			c.proven = true
			c.replay = nil
			c.mu.Unlock()
			return n, err
		}
		if err == nil {
			return n, err
		}
		if c.current() != conn {
			continue // swapped under us; read the new mode
		}
		if isXhttpModeRejected(err) && c.canAdvance() {
			c.writeMu.Lock()
			advErr := c.advance(stage)
			c.writeMu.Unlock()
			if advErr == nil {
				continue
			}
		}
		if isXhttpModeRejected(err) && stage >= len(autoFallbackStages)-1 {
			c.client.forgetLearnedMode()
		}
		return n, err
	}
}

func (c *autoFallbackConn) Close() error {
	c.mu.Lock()
	c.closed = true
	conn := c.conn
	c.mu.Unlock()
	return conn.Close()
}

func (c *autoFallbackConn) LocalAddr() net.Addr  { return c.current().LocalAddr() }
func (c *autoFallbackConn) RemoteAddr() net.Addr { return c.current().RemoteAddr() }

func (c *autoFallbackConn) SetDeadline(t time.Time) error {
	c.mu.Lock()
	c.deadline = t
	conn := c.conn
	c.mu.Unlock()
	return conn.SetDeadline(t)
}

func (c *autoFallbackConn) SetReadDeadline(t time.Time) error {
	return c.current().SetReadDeadline(t)
}

func (c *autoFallbackConn) SetWriteDeadline(t time.Time) error {
	return c.current().SetWriteDeadline(t)
}
