//go:build !cgo

package main

// purgeNativeMemory is defined by lib_other.go (!android && cgo)
// and android_bride.go (android && cgo); this covers !cgo builds.
func purgeNativeMemory() {}
