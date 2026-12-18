//go:build !rustshadow

package main

// Default build: Rust engine not linked. The shadow reports
// unavailable and the Go engine carries everything, exactly as
// before this bypass existed.
func rustShadowLoad(configJSON string) (rustShadowEngine, string) {
	return nil, "rust engine not linked (build without rustshadow tag)"
}
