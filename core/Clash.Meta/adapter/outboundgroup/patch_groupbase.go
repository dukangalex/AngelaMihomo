package outboundgroup

import "time"

// dialFailureWindow bounds how far apart dial failures may land and
// still count toward one health-check trigger. A dead pick fails
// sequential dials at the dial timeout (5s), which is at or above
// testTimeout, so a window of exactly testTimeout expired the count
// on every failure and the group never re-checked until core restart.
// The window must fit maxFailedTimes sequential dial timeouts.
func (gb *GroupBase) dialFailureWindow() time.Duration {
	return time.Duration(gb.maxFailedTimes+1) * time.Duration(gb.testTimeout) * time.Millisecond
}

// recordDialFailure counts one dial failure at now and reports whether
// a health check should run. The caller must hold failedTestMux. A
// failure landing after the window starts a fresh count instead of
// being discarded.
func (gb *GroupBase) recordDialFailure(now time.Time) bool {
	if gb.failedTimes == 0 || now.Sub(gb.failedTime) > gb.dialFailureWindow() {
		gb.failedTimes = 1
		gb.failedTime = now
		return gb.maxFailedTimes <= 1
	}
	gb.failedTimes++
	if gb.failedTimes >= gb.maxFailedTimes {
		gb.failedTimes = 0
		gb.failedTime = now
		return true
	}
	return false
}
