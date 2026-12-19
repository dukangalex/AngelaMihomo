//go:build !rustshadow || !cgo

package main

// Rust engine not linked in this build (Windows core — Go cgo
// needs a mingw toolchain and the Rust MSVC staticlib cannot
// link into it — lite builds, ANGELA_RUST_SHADOW_BUILD=0, or
// CGO disabled). The engine reports unavailable, the fallback
// is logged whole-set, and the Go engine carries everything.
func rustShadowLoad(configJSON string) (rustShadowEngine, string) {
	return nil, "rust engine not linked (build without rustshadow tag)"
}
