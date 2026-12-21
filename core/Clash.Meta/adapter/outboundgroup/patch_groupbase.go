package outboundgroup

import (
	"context"
	"time"

	"github.com/metacubex/mihomo/common/utils"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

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

// Fast redial (T672): a dial failure through an auto group used
// to wait for maxFailedTimes failures (three sequential 5 s
// dial timeouts on a dead pick) before any re-check, so traffic
// kept hitting the dead node for ~15 s. Now the first failure
// immediately retests just the failing node once: URLTest
// records the result into the node's health history, so a
// confirmed-dead node reads not-alive and the very next dial
// lands elsewhere, while a transient jitter failure that
// passes the retest changes nothing. Guards: single-flight per
// group, at most one retest per 20 s per group, never for a
// manually fixed selection (manual choice is not overridden),
// never for direct-family leaves. The existing failure counter
// and full health check remain as the backstop.
const fastRetestCooldown = 20 * time.Second

func (gb *GroupBase) maybeFastRetest(proxy C.Proxy, testUrl, expectedStatus string, fixed bool, after func()) {
	if fixed || testUrl == "" || proxy == nil {
		return
	}
	switch proxy.Type() {
	case C.Direct, C.Compatible, C.Reject, C.Pass, C.RejectDrop:
		return
	}
	gb.failedTestMux.Lock()
	if gb.retesting || time.Since(gb.retestTime) < fastRetestCooldown {
		gb.failedTestMux.Unlock()
		return
	}
	gb.retesting = true
	gb.retestTime = time.Now()
	gb.failedTestMux.Unlock()

	go func() {
		defer func() {
			gb.failedTestMux.Lock()
			gb.retesting = false
			gb.failedTestMux.Unlock()
		}()
		status, _ := utils.NewUnsignedRanges[uint16](expectedStatus)
		ctx, cancel := context.WithTimeout(context.Background(),
			time.Duration(gb.testTimeout)*time.Millisecond)
		defer cancel()
		if _, err := proxy.URLTest(ctx, testUrl, status); err != nil {
			log.Warnln("ProxyGroup: %s fast retest of %s failed, switching away", gb.Name(), proxy.Name())
			if after != nil {
				after()
			}
		}
	}()
}
