//go:build windows && rustshadow

package main

// Windows Rust rule-match engine via the MSVC cdylib.
//
// Go cgo on Windows needs a mingw toolchain and cannot link the
// Rust MSVC static library, so the Windows core stays CGO-free
// and loads angelaclash_rule_match.dll at runtime instead. The
// DLL is loaded by absolute path from the core executable's own
// directory (never the DLL search path, so a same-named DLL
// planted in the working directory or PATH is ignored), and its
// SHA-256 must match the digest injected at build time via
// -ldflags -X main.rustRuleDLLHash=<hex> (setup.dart computes it
// from the cdylib it just built). Any mismatch, missing DLL, or
// missing export reports unavailable and the whole rule set
// falls back to the Go engine, logged — never partial.

import (
	"crypto/sha256"
	"encoding/hex"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sync"
	"syscall"
	"unsafe"

	"golang.org/x/sys/windows"
)

// rustRuleDLLHash is injected by setup.dart at build time.
var rustRuleDLLHash string

const rustRuleDLLName = "angelaclash_rule_match.dll"

type rustDLL struct {
	load       *windows.LazyProc
	match      *windows.LazyProc
	ruleCount  *windows.LazyProc
	free       *windows.LazyProc
	lastError  *windows.LazyProc
}

var (
	rustDLLOnce sync.Once
	rustDLLInst *rustDLL
	rustDLLErr  string
)

func loadRustDLL() (*rustDLL, string) {
	rustDLLOnce.Do(func() {
		rustDLLInst, rustDLLErr = openRustDLL()
	})
	return rustDLLInst, rustDLLErr
}

func openRustDLL() (*rustDLL, string) {
	if rustRuleDLLHash == "" {
		return nil, "rust dll hash not injected at build time"
	}
	exe, err := os.Executable()
	if err != nil {
		return nil, "rust dll: locate executable: " + err.Error()
	}
	dllPath := filepath.Join(filepath.Dir(exe), rustRuleDLLName)
	f, err := os.Open(dllPath)
	if err != nil {
		return nil, "rust dll missing beside core executable"
	}
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		f.Close()
		return nil, "rust dll hash read: " + err.Error()
	}
	f.Close()
	if got := hex.EncodeToString(h.Sum(nil)); got != rustRuleDLLHash {
		return nil, "rust dll sha256 mismatch (whole-set fallback to Go)"
	}
	dll := windows.NewLazyDLL(dllPath)
	if err := dll.Load(); err != nil {
		return nil, "rust dll load: " + err.Error()
	}
	d := &rustDLL{
		load:      dll.NewProc("acrm_load"),
		match:     dll.NewProc("acrm_match"),
		ruleCount: dll.NewProc("acrm_rule_count"),
		free:      dll.NewProc("acrm_free"),
		lastError: dll.NewProc("acrm_last_error"),
	}
	for name, proc := range map[string]*windows.LazyProc{
		"acrm_load": d.load, "acrm_match": d.match,
		"acrm_rule_count": d.ruleCount, "acrm_free": d.free,
		"acrm_last_error": d.lastError,
	} {
		if err := proc.Find(); err != nil {
			return nil, fmt.Sprintf("rust dll export %s missing", name)
		}
	}
	return d, ""
}

func (d *rustDLL) lastErrorText() string {
	r, _, _ := d.lastError.Call()
	if r == 0 {
		return "rust engine error"
	}
	return windows.BytePtrToString((*byte)(unsafe.Pointer(r)))
}

type rustDLLEngine struct {
	dll    *rustDLL
	handle uintptr
}

func rustShadowLoad(configJSON string) (rustShadowEngine, string) {
	d, errText := loadRustDLL()
	if d == nil {
		return nil, errText
	}
	cJSON, err := syscall.BytePtrFromString(configJSON)
	if err != nil {
		return nil, "rust dll config encode: " + err.Error()
	}
	handle, _, _ := d.load.Call(uintptr(unsafe.Pointer(cJSON)))
	if handle == 0 {
		return nil, d.lastErrorText()
	}
	return &rustDLLEngine{dll: d, handle: handle}, ""
}

func (e *rustDLLEngine) match(queryJSON string) (int, string, error) {
	cQuery, err := syscall.BytePtrFromString(queryJSON)
	if err != nil {
		return -1, "", err
	}
	buf := make([]byte, 512)
	r, _, _ := e.dll.match.Call(
		e.handle,
		uintptr(unsafe.Pointer(cQuery)),
		uintptr(unsafe.Pointer(&buf[0])),
		uintptr(len(buf)),
	)
	idx := int(int32(r))
	if idx == -2 {
		return -1, "", fmt.Errorf("%s", e.dll.lastErrorText())
	}
	target := ""
	if idx >= 0 {
		target = windows.ByteSliceToString(buf)
	}
	return idx, target, nil
}

func (e *rustDLLEngine) ruleCount() int {
	r, _, _ := e.dll.ruleCount.Call(e.handle)
	return int(r)
}

func (e *rustDLLEngine) close() {
	if e.handle != 0 {
		e.dll.free.Call(e.handle)
		e.handle = 0
	}
}
