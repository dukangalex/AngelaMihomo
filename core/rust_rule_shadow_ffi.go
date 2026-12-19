//go:build rustshadow && cgo

package main

/*
#cgo CFLAGS: -I${SRCDIR}/rust-rule-match/include
#cgo android,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-linux-android/release -l:libangelaclash_rule_match.a -lm -ldl
#cgo android,arm LDFLAGS: -L${SRCDIR}/rust-rule-match/target/armv7-linux-androideabi/release -l:libangelaclash_rule_match.a -lm -ldl
#cgo android,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-linux-android/release -l:libangelaclash_rule_match.a -lm -ldl
#cgo linux,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-unknown-linux-gnu/release -l:libangelaclash_rule_match.a -lm -ldl -lpthread
#cgo linux,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-unknown-linux-gnu/release -l:libangelaclash_rule_match.a -lm -ldl -lpthread
#cgo darwin,arm64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/aarch64-apple-darwin/release -l:libangelaclash_rule_match.a -lm -ldl
#cgo darwin,amd64 LDFLAGS: -L${SRCDIR}/rust-rule-match/target/x86_64-apple-darwin/release -l:libangelaclash_rule_match.a -lm -ldl
#include <stdlib.h>
#include "angelaclash_rule_match.h"
*/
import "C"

import (
	"fmt"
	"unsafe"
)

type rustFFIEngine struct {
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

func (e *rustFFIEngine) match(queryJSON string) (int, string, error) {
	cQuery := C.CString(queryJSON)
	defer C.free(unsafe.Pointer(cQuery))
	buf := make([]byte, 512)
	idx := C.acrm_match(e.handle, cQuery, (*C.char)(unsafe.Pointer(&buf[0])), C.size_t(len(buf)))
	if idx == -2 {
		return -1, "", fmt.Errorf("%s", C.GoString(C.acrm_last_error()))
	}
	target := ""
	if idx >= 0 {
		target = C.GoString((*C.char)(unsafe.Pointer(&buf[0])))
	}
	return int(idx), target, nil
}

func (e *rustFFIEngine) ruleCount() int {
	return int(C.acrm_rule_count(e.handle))
}

func (e *rustFFIEngine) close() {
	if e.handle != nil {
		C.acrm_free(e.handle)
		e.handle = nil
	}
}
