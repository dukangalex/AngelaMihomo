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
	s.broadcastLocked()
	return true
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

func (s *tunLifecycleState) withRunning(operation func() bool) bool {
	s.mu.Lock()
	defer s.mu.Unlock()
	if s.phase != tunLifecycleRunning {
		return false
	}
	return operation()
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
// issued a moment later. Stopped (the user turned the VPN off, or
// a stop settled) fails immediately — there is nothing to wait
// for, and parking would only delay the inevitable error. The
// wait is bounded so a wedged transition still fails closed.
func (s *tunLifecycleState) waitRunning(timeout time.Duration) bool {
	deadline := time.Now().Add(timeout)
	for {
		s.mu.Lock()
		switch s.phase {
		case tunLifecycleRunning:
			s.mu.Unlock()
			return true
		case tunLifecycleStopped:
			s.mu.Unlock()
			return false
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
