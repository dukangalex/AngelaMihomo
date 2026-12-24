//go:build !android && cgo && !coreexec

package main

func nextHandle(action *Action, result ActionResult) bool {
	return false
}

func purgeNativeMemory() {}
