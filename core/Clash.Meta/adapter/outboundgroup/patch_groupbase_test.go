package outboundgroup

import (
	"testing"
	"time"

	C "github.com/metacubex/mihomo/constant"

	"github.com/stretchr/testify/require"
)

func dialFailureGroup() *GroupBase {
	// Defaults: testTimeout 5000ms, maxFailedTimes 5.
	return NewGroupBase(GroupBaseOption{Name: "auto", Type: C.URLTest})
}

// A dead pick fails every sequential dial at the 5s dial timeout, so
// failures land just over testTimeout apart. They must still accumulate
// to maxFailedTimes and trigger a health check; with a window of exactly
// testTimeout each failure expired the previous count and the group
// never recovered until the core restarted.
func TestRecordDialFailureSequentialTimeoutsTriggerHealthCheck(t *testing.T) {
	gb := dialFailureGroup()
	start := time.Unix(1_700_000_000, 0)
	for i := 0; i < gb.maxFailedTimes-1; i++ {
		at := start.Add(time.Duration(i) * 5020 * time.Millisecond)
		require.False(t, gb.recordDialFailure(at), "failure %d", i+1)
	}
	last := start.Add(time.Duration(gb.maxFailedTimes-1) * 5020 * time.Millisecond)
	require.True(t, gb.recordDialFailure(last))
}

func TestRecordDialFailureSparseFailuresDoNotTrigger(t *testing.T) {
	gb := dialFailureGroup()
	start := time.Unix(1_700_000_000, 0)
	// One failure per minute: each starts a fresh window, never triggers.
	for i := 0; i < gb.maxFailedTimes+2; i++ {
		at := start.Add(time.Duration(i) * time.Minute)
		require.False(t, gb.recordDialFailure(at), "failure %d", i+1)
		require.Equal(t, 1, gb.failedTimes)
	}
}

func TestRecordDialFailureBurstTriggersAndRearms(t *testing.T) {
	gb := dialFailureGroup()
	start := time.Unix(1_700_000_000, 0)
	for i := 0; i < gb.maxFailedTimes; i++ {
		at := start.Add(time.Duration(i) * 100 * time.Millisecond)
		require.Equal(t, i == gb.maxFailedTimes-1, gb.recordDialFailure(at), "failure %d", i+1)
	}
	// After triggering, the counter re-arms: a later burst triggers again.
	later := start.Add(time.Minute)
	for i := 0; i < gb.maxFailedTimes; i++ {
		at := later.Add(time.Duration(i) * 100 * time.Millisecond)
		require.Equal(t, i == gb.maxFailedTimes-1, gb.recordDialFailure(at), "re-armed failure %d", i+1)
	}
}
