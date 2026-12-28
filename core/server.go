//go:build !cgo || coreexec

package main

// Socket glue for the standalone core executable: results go
// back over the action socket (server_impl.go), never through
// the Dart port. This must cover every coreexec build —
// including the Linux/macOS desktop core, which is cgo for the
// Rust static library. Before combined21 this file was !cgo
// only, so the cgo+coreexec desktop core fell through to
// lib.go's Dart-port send() with the Dart API never
// initialised and SIGSEGV'd on the first action result.
// lib.go (Dart port) is therefore cgo && !coreexec, and
// lib_other.go/lib_android.go nextHandle likewise; the shared
// server implementation is in server_impl.go.

func (result ActionResult) send() {
	data, err := result.Json()
	if err != nil {
		return
	}
	send(data)
}

func sendMessage(message Message) {
	result := ActionResult{
		Method: messageMethod,
		Data:   message,
	}
	result.send()
}

func nextHandle(action *Action, result ActionResult) bool {
	// Desktop has no TUN runTime (that is the Android path);
	// answer from the listener start so a core restart does
	// not read as stopped in the app's runtime sync.
	if action.Method == getRunTimeMethod {
		result.success(handleGetListenerRunTime())
		return true
	}
	return false
}
