//go:build !cgo

package main

// !cgo-only glue for the standalone core: the cgo build gets
// the same two helpers from lib.go and its nextHandle from
// lib_android.go/lib_other.go, so these live here to avoid
// duplicate definitions. The shared server implementation
// is in server_impl.go.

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
	return false
}
