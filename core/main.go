//go:build !cgo || coreexec

// Desktop core executable entry point. The `coreexec` tag marks
// executable builds (setup.dart Mode.core): with cgo enabled for
// the Rust static library, the empty c-shared main in
// main_cgo.go must not win, or the desktop core exits silently
// on startup. Android c-shared builds carry neither coreexec
// nor this file.

package main

import (
	"fmt"
	"os"
)

func main() {
	args := os.Args
	if len(args) <= 1 {
		fmt.Println("Arguments error")
		os.Exit(1)
	}
	startServer(args[1])
}

