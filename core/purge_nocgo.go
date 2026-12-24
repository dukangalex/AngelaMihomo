//go:build !cgo || coreexec

package main

// purgeNativeMemory is defined by lib_other.go / android_bride.go
// in the cgo library builds; this covers !cgo and every coreexec
// executable build (combined21: lib_other.go is !coreexec now).
func purgeNativeMemory() {}
