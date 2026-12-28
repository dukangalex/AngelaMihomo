package main

import (
	"github.com/metacubex/mihomo/config"
	"github.com/metacubex/mihomo/listener"
	"net"
	"strconv"
	"testing"
)

func TestStartListenerReportsMixedConflictAndRecovers(t *testing.T) {
	savedConfig, savedRunning := currentConfig, isRunning.Load()
	handleStopListener()
	t.Cleanup(func() { handleStopListener(); currentConfig = savedConfig; isRunning.Store(savedRunning) })
	block, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer block.Close()
	port := block.Addr().(*net.TCPAddr).Port
	currentConfig = &config.Config{General: &config.General{}}
	currentConfig.General.MixedPort = port
	currentConfig.General.BindAddress = "127.0.0.1"
	if handleStartListener() {
		t.Fatal("conflicting mixed listener returned success")
	}
	if isRunning.Load() {
		t.Fatal("failed start left running flag true")
	}
	block.Close()
	if !handleStartListener() {
		t.Fatal("start failed after port released")
	}
	if !isRunning.Load() {
		t.Fatal("successful start left running flag false")
	}
	handleStopListener()
	tcp, err := net.Listen("tcp", net.JoinHostPort("127.0.0.1", strconv.Itoa(port)))
	if err != nil {
		t.Fatal(err)
	}
	tcp.Close()
	listener.StopListener()
}
func TestStartListenerWithoutConfigFails(t *testing.T) {
	savedConfig, savedRunning := currentConfig, isRunning.Load()
	handleStopListener()
	currentConfig = nil
	t.Cleanup(func() { handleStopListener(); currentConfig = savedConfig; isRunning.Store(savedRunning) })
	if handleStartListener() || isRunning.Load() {
		t.Fatal("no configuration reported running")
	}
}

// Desktop getRunTime reads the listener start; stopped reads
// empty so the app sync cannot resurrect a stopped core.
func TestListenerRunTime(t *testing.T) {
	savedRunning := isRunning.Load()
	savedStart := listenerStartUnixMilli.Load()
	defer func() {
		isRunning.Store(savedRunning)
		listenerStartUnixMilli.Store(savedStart)
	}()
	isRunning.Store(true)
	listenerStartUnixMilli.Store(123456789)
	if got := handleGetListenerRunTime(); got != "123456789" {
		t.Fatalf("running runTime = %q", got)
	}
	isRunning.Store(false)
	if got := handleGetListenerRunTime(); got != "" {
		t.Fatalf("stopped runTime = %q, want empty", got)
	}
}
