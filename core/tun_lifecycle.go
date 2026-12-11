package main

import (
	"sync"
	"time"
)

type tunLifecyclePhase uint8

const (
	tunLifecycleStopped tunLifecyclePhase = iota
	tunLifecycleTransition
	tunLifecycleRunning
)

// tunLifecycleState serializes epoch changes independently from listener
// construction. Transitioning closes the socket-protection gate immediately;
// an in-flight start can only reopen it if its epoch is still current.
type tunLifecycleState struct {
	mu    sync.Mutex
	epoch uint64
	phase tunLifecyclePhase
	// changed is closed (and replaced) on every phase change so
	// dials parked in waitRunning wake up and re-check the gate.
	changed chan struct{}
	// restartExpectedUntil marks a stop that is one half of a
	// rebuild/restart (T641): the app stops the VPN only to start
	// it again moments later. While the mark is fresh, dials park
	// through the Stopped phase exactly as through a transition;
	// a plain user stop carries no mark and fails immediately.
	restartExpectedUntil time.Time
}

func (s *tunLifecycleState) broadcastLocked() {
	if s.changed != nil {
		close(s.changed)
	}
	s.changed = make(chan struct{})
}

func (s *tunLifecycleState) begin() uint64 {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.epoch++
	if s.epoch == 0 { // reserve zero as an invalid/default epoch
		s.epoch++
	}
	s.phase = tunLifecycleTransition
	s.broadcastLocked()
	return s.epoch
}

func (s *tunLifecycleState) canStart(epoch uint64) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return epoch != 0 && epoch == s.epoch && s.phase == tunLifecycleTransition
}

func (s *tunLifecycleState) activate(epoch uint64) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if epoch == 0 || epoch != s.epoch || s.phase != tunLifecycleTransition {
		return false
	}
	s.phase = tunLifecycleRunning
	s.restartExpectedUntil = time.Time{}
	s.broadcastLocked()
	return true
}

// expectRestart marks the coming stop as half of a rebuild: the
// caller stops the VPN only to start it again within window.
// Dials arriving while Stopped park for the gate instead of
// mass-failing (T641: a subscription-switch full rebuild burst
// 83 transitioning errors in 0.66 s because waitRunning treated
// the rebuild's Stopped phase as a settled user stop).
func (s *tunLifecycleState) expectRestart(window time.Duration) {
	s.mu.Lock()
	defer s.mu.Unlock()
	s.restartExpectedUntil = time.Now().Add(window)
}

func (s *tunLifecycleState) stop(epoch uint64) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if epoch == 0 || epoch != s.epoch {
		return false
	}
	s.phase = tunLifecycleStopped
	s.broadcastLocked()
	return true
}

func (s *tunLifecycleState) current(epoch uint64) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return epoch != 0 && epoch == s.epoch
}

// withRunning runs operation (a JNI protect callback) only while
// the gate is Running, without holding mu across it (T647 C6):
// holding the lifecycle mutex across a platform callback
// serialised every dial's protect behind one slow callback and
// let a single hung JNI call wedge begin/stop/activate — and the
// Kotlin binder thread calling them — into an ANR. The epoch is
// captured before the callback and re-checked after: if a
// transition retired this epoch while protect was in flight, the
// result is discarded and the dial fails closed instead of using
// a socket protected against the old VpnService.
func (s *tunLifecycleState) withRunning(operation func() bool) bool {
	s.mu.Lock()
	if s.phase != tunLifecycleRunning {
		s.mu.Unlock()
		return false
	}
	epoch := s.epoch
	s.mu.Unlock()
	if !operation() {
		return false
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.phase == tunLifecycleRunning && s.epoch == epoch
}

func (s *tunLifecycleState) running() bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	return s.phase == tunLifecycleRunning
}

// waitRunning parks a dial that arrived while a TUN transition is in
// flight (T628). Before this, every provider health check, latency
// probe and WireGuard reconnect that fired during the sub-second
// window between config apply and TUN activation was rejected
// immediately with "tun lifecycle is transitioning" — hundreds of
// raw errors per apply, and the failures poisoned health state.
// A transition is expected to settle in well under a second, so
// waiting for the gate is strictly better than failing: the dial
// proceeds protected once Running, exactly as if it had been
// issued a moment later. Stopped fails immediately — there is
// nothing to wait for, and parking would only delay the
// inevitable error — unless the stop was marked as half of a
// rebuild (expectRestart, T641), in which case the Stopped
// phase is just the middle of the switch and dials park through
// it. The wait is bounded so a wedged transition or a restart
// that never comes still fails closed.
func (s *tunLifecycleState) waitRunning(timeout time.Duration) bool {
	deadline := time.Now().Add(timeout)
	for {
		s.mu.Lock()
		switch s.phase {
		case tunLifecycleRunning:
			s.mu.Unlock()
			return true
		case tunLifecycleStopped:
			if !time.Now().Before(s.restartExpectedUntil) {
				s.mu.Unlock()
				return false
			}
		}
		if s.changed == nil {
			s.changed = make(chan struct{})
		}
		changed := s.changed
		s.mu.Unlock()
		remaining := time.Until(deadline)
		if remaining <= 0 {
			return false
		}
		timer := time.NewTimer(remaining)
		select {
		case <-changed:
			timer.Stop()
		case <-timer.C:
			return s.running()
		}
	}
}
