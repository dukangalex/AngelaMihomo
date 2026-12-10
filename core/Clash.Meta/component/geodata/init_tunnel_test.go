package geodata

// Test binaries have no tunnel in the process, so the T612 download
// tests (which fetch from a local httptest server) opt out of the T614
// tunnel-required policy here. The policy's transport behavior is
// covered by the WithTunnelRequired tests in component/http.
func init() {
	downloadTunnelRequired = false
}
