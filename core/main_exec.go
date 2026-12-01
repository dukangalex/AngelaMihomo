//go:build cgo && coreexec

package main

import (
	"fmt"
	"os"
)

// T441: entry point of the Android root-mode core
// executable (libcoreexec.so). android/amd64 and android/arm
// require external (cgo) linking, so this executable builds
// with cgo + the `coreexec` tag instead of the !cgo main.go
// used on desktop. It serves the exact same standalone-core
// protocol (see server_impl.go): the Dart side listens, this
// process dials in, started as root by RootModeService.
func main() {
	args := os.Args
	if len(args) <= 1 {
		fmt.Println("Arguments error")
		os.Exit(1)
	}
	startServer(args[1])
}
