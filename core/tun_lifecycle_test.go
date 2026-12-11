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

// T647 C6: a transition no longer waits for an in-flight protect
// callback (that coupling wedged the whole lifecycle behind one
// hung JNI call); instead the callback's result is discarded
// when its epoch was retired underneath it, so the dial fails
// closed.
func TestTunLifecycleTransitionRetiresInFlightProtection(t *testing.T) {
	var state tunLifecycleState
	epoch := state.begin()
	if !state.activate(epoch) {
		t.Fatal("could not activate test epoch")
	}
	entered := make(chan struct{})
	release := make(chan struct{})
	result := make(chan bool, 1)
	go func() {
		result <- state.withRunning(func() bool {
			close(entered)
			<-release
			return true
		})
	}()
	<-entered
	// The transition must complete while protect is still hung.
	newEpoch := state.begin()
	if newEpoch == epoch || state.running() {
		t.Fatal("transition did not retire the prior epoch")
	}
	close(release)
	if <-result {
		t.Fatal("protect result from a retired epoch must be discarded")
	}
}

func TestTunLifecycleProtectCallbacksRunConcurrently(t *testing.T) {
	var state tunLifecycleState
	epoch := state.begin()
	if !state.activate(epoch) {
		t.Fatal("could not activate test epoch")
	}
	entered := make(chan struct{}, 2)
	release := make(chan struct{})
	done := make(chan bool, 2)
	for range 2 {
		go func() {
			done <- state.withRunning(func() bool {
				entered <- struct{}{}
				<-release
				return true
			})
		}()
	}
	// Both callbacks must be inside at once: the lifecycle mutex
	// is not held across protect (T647 C6).
	for range 2 {
		select {
		case <-entered:
		case <-time.After(2 * time.Second):
			t.Fatal("protect callbacks were serialised by the lifecycle mutex")
		}
	}
	close(release)
	for range 2 {
		if !<-done {
			t.Fatal("concurrent protect in the running epoch must succeed")
		}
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
