//go:build !rustshadow || (!cgo && !windows)

package main

// Rust engine not linked in this build
// (ANGELA_RUST_SHADOW_BUILD=0, or CGO disabled on a non-Windows
// target). Windows loads the Rust cdylib via LazyDLL instead
// (rust_rule_shadow_windows.go). The engine reports unavailable,
// the fallback is logged whole-set, and the Go engine carries
// everything.
func rustShadowLoad(configJSON string) (rustShadowEngine, string) {
	return nil, "rust engine not linked (build without rustshadow tag)"
}
