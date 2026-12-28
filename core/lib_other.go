//go:build !android && cgo && !coreexec

package main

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

func purgeNativeMemory() {}
