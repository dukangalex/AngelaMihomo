//go:build rustshadow && cgo && !windows

package main

/*
#cgo CFLAGS: -I${SRCDIR}/rust-rule-match/include
#cgo android,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-linux-android/release -langelaclash_rule_match -lm -ldl
#cgo android,arm LDFLAGS: -L${SRCDIR}/rust-rule-match/target/armv7-linux-androideabi/release -langelaclash_rule_match -lm -ldl
#cgo android,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-linux-android/release -langelaclash_rule_match -lm -ldl
#cgo linux,!android,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-unknown-linux-gnu/release -langelaclash_rule_match -lm -ldl -lpthread
#cgo linux,!android,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-unknown-linux-gnu/release -langelaclash_rule_match -lm -ldl -lpthread
#cgo darwin,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-apple-darwin/release -langelaclash_rule_match -lm -ldl
#cgo darwin,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-apple-darwin/release -langelaclash_rule_match -lm -ldl
#include <stdlib.h>
#include "angelaclash_rule_match.h"
*/
import "C"

import (
	"fmt"
	"sync"
	"unsafe"
)

// rustFFIEngine guards the handle with an RWMutex: queries hold
// the read lock, close takes the write lock. Clearing the hot
// engine (config change, provider update, validation mismatch)
// can therefore never free the handle under an in-flight query.
type rustFFIEngine struct {
	mu     sync.RWMutex
	handle *C.acrm_rule_set
}

func rustShadowLoad(configJSON string) (rustShadowEngine, string) {
	cJSON := C.CString(configJSON)
	defer C.free(unsafe.Pointer(cJSON))
	handle := C.acrm_load(cJSON)
	if handle == nil {
		return nil, C.GoString(C.acrm_last_error())
	}
	return &rustFFIEngine{handle: handle}, ""
}

func rustCStringOrNil(s string) *C.char {
	if s == "" {
		return nil
	}
	return C.CString(s)
}

func rustFreeCString(p *C.char) {
	if p != nil {
		C.free(unsafe.Pointer(p))
	}
}

// matchFields is the per-connection path: field-wise FFI, no
// JSON marshal/parse on either side.
func (e *rustFFIEngine) matchFields(q rustQuery) (int, string, error) {
	e.mu.RLock()
	defer e.mu.RUnlock()
	if e.handle == nil {
		return -1, "", fmt.Errorf("rust engine closed")
	}
	host := rustCStringOrNil(q.Host)
	defer rustFreeCString(host)
	process := rustCStringOrNil(q.Process)
	defer rustFreeCString(process)
	processPath := rustCStringOrNil(q.ProcessPath)
	defer rustFreeCString(processPath)
	inName := rustCStringOrNil(q.InName)
	defer rustFreeCString(inName)
	inUser := rustCStringOrNil(q.InUser)
	defer rustFreeCString(inUser)
	rematchName := rustCStringOrNil(q.RematchName)
	defer rustFreeCString(rematchName)
	dstIP := rustCStringOrNil(q.DstIP)
	defer rustFreeCString(dstIP)
	srcIP := rustCStringOrNil(q.SrcIP)
	defer rustFreeCString(srcIP)

	udp := C.uint8_t(0)
	if q.UDP {
		udp = 1
	}
	cq := C.acrm_query{
		host:         host,
		process:      process,
		process_path: processPath,
		in_name:      inName,
		in_user:      inUser,
		rematch_name: rematchName,
		dst_ip:       dstIP,
		src_ip:       srcIP,
		dst_port:     C.uint16_t(q.DstPort),
		src_port:     C.uint16_t(q.SrcPort),
		in_port:      C.uint16_t(q.InPort),
		dscp:         C.uint8_t(q.DSCP),
		udp:          udp,
		in_type:      C.uint8_t(q.InType),
		uid:          C.uint32_t(q.UID),
	}
	buf := make([]byte, 512)
	idx := C.acrm_match_fields(e.handle, &cq, (*C.char)(unsafe.Pointer(&buf[0])), C.size_t(len(buf)))
	if idx == -2 {
		return -1, "", fmt.Errorf("%s", C.GoString(C.acrm_last_error()))
	}
	target := ""
	if idx >= 0 {
		target = C.GoString((*C.char)(unsafe.Pointer(&buf[0])))
	}
	return int(idx), target, nil
}

func (e *rustFFIEngine) firstResolveIndex() int {
	e.mu.RLock()
	defer e.mu.RUnlock()
	if e.handle == nil {
		return -1
	}
	return int(C.acrm_first_resolve_index(e.handle))
}

func (e *rustFFIEngine) ruleCount() int {
	e.mu.RLock()
	defer e.mu.RUnlock()
	if e.handle == nil {
		return 0
	}
	return int(C.acrm_rule_count(e.handle))
}

func (e *rustFFIEngine) close() {
	e.mu.Lock()
	defer e.mu.Unlock()
	if e.handle != nil {
		C.acrm_free(e.handle)
		e.handle = nil
	}
}
