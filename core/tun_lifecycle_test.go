package main

import (
	"testing"
	"time"
)

func TestTunLifecycleEpochGate(t *testing.T) {
	var state tunLifecycleState
	first := state.begin()
	if !state.canStart(first) {
		t.Fatal("new transition must accept its start")
	}
	if state.running() {
		t.Fatal("transition must keep the gate closed")
	}
	if !state.activate(first) || !state.running() {
		t.Fatal("current successful start must open the gate")
	}

	second := state.begin()
	if second == first || state.running() {
		t.Fatal("new transition must retire the prior running epoch")
	}
	if state.activate(first) || state.stop(first) {
		t.Fatal("stale start/stop must not affect the current epoch")
	}
	if !state.canStart(second) || !state.activate(second) {
		t.Fatal("current epoch must be startable")
	}
	if !state.stop(second) || state.running() || state.canStart(second) {
		t.Fatal("stopped epoch must remain closed and not restart")
	}
}

func TestTunLifecycleStartInvalidatedDuringConstruction(t *testing.T) {
	var state tunLifecycleState
	startEpoch := state.begin()
	if !state.canStart(startEpoch) {
		t.Fatal("start should begin in transition phase")
	}
	stopEpoch := state.begin()
	if state.activate(startEpoch) {
		t.Fatal("retired in-flight start reopened the gate")
	}
	if !state.canStart(stopEpoch) || !state.activate(stopEpoch) {
		t.Fatal("newer epoch should remain independently startable")
	}
}

func TestTunLifecycleTransitionWaitsForInFlightProtection(t *testing.T) {
	var state tunLifecycleState
	epoch := state.begin()
	if !state.activate(epoch) {
		t.Fatal("could not activate test epoch")
	}
	entered := make(chan struct{})
	release := make(chan struct{})
	callbackDone := make(chan struct{})
	go func() {
		state.withRunning(func() bool {
			close(entered)
			<-release
			return true
		})
		close(callbackDone)
	}()
	<-entered
	transitionDone := make(chan uint64, 1)
	go func() { transitionDone <- state.begin() }()
	select {
	case <-transitionDone:
		t.Fatal("transition returned before the admitted protection callback finished")
	default:
	}
	close(release)
	<-callbackDone
	newEpoch := <-transitionDone
	if newEpoch == epoch || state.running() {
		t.Fatal("transition did not retire the prior epoch after callback completion")
	}
}

// T641: a subscription-switch full rebuild stops the VPN only to
// start it again. Dials arriving during that Stopped phase must
// park for the gate (like a transition), not mass-fail; a plain
// settled stop keeps failing immediately (T628 semantics).
func TestTunLifecycleRebuildStopParksDials(t *testing.T) {
	var state tunLifecycleState
	epoch := state.begin()
	if !state.activate(epoch) {
		t.Fatal("could not activate initial epoch")
	}

	// Rebuild: mark, retire, stop settles.
	state.expectRestart(5 * time.Second)
	stopEpoch := state.begin()
	if !state.stop(stopEpoch) {
		t.Fatal("rebuild stop failed")
	}

	done := make(chan bool, 1)
	go func() { done <- state.waitRunning(5 * time.Second) }()
	select {
	case <-done:
		t.Fatal("waitRunning returned during rebuild stopped phase")
	case <-time.After(50 * time.Millisecond):
	}

	// Restart half: new transition, activation opens the gate.
	startEpoch := state.begin()
	if !state.activate(startEpoch) {
		t.Fatal("restart activation failed")
	}
	select {
	case ok := <-done:
		if !ok {
			t.Fatal("waitRunning reported closed after rebuild restart")
		}
	case <-time.After(2 * time.Second):
		t.Fatal("waitRunning did not wake after rebuild restart")
	}

	// Expired mark: a restart that never came fails closed fast.
	state.expectRestart(30 * time.Millisecond)
	lateStop := state.begin()
	if !state.stop(lateStop) {
		t.Fatal("late stop failed")
	}
	time.Sleep(60 * time.Millisecond)
	start := time.Now()
	if state.waitRunning(5 * time.Second) {
		t.Fatal("waitRunning reported open after expired restart mark")
	}
	if elapsed := time.Since(start); elapsed > time.Second {
		t.Fatalf("waitRunning parked %v after expired restart mark", elapsed)
	}
}
