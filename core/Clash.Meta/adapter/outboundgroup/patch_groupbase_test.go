package outboundgroup

import (
	"context"
	"errors"
	"testing"
	"time"

	"github.com/metacubex/mihomo/common/utils"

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

type fastRetestFakeProxy struct {
	C.Proxy
	calls  int
	failed bool
}

func (f *fastRetestFakeProxy) Name() string        { return "node" }
func (f *fastRetestFakeProxy) Type() C.AdapterType { return C.Trojan }
func (f *fastRetestFakeProxy) URLTest(ctx context.Context, url string, expectedStatus utils.IntRanges[uint16]) (uint16, error) {
	f.calls++
	if f.failed {
		return 0, errors.New("dial timeout")
	}
	return 42, nil
}

// Fast redial: first dial failure retests the failing node at
// once; a confirmed failure runs the switch callback; the
// cooldown and a manual fixed selection both suppress retests.
func TestMaybeFastRetest(t *testing.T) {
	gb := dialFailureGroup()
	proxy := &fastRetestFakeProxy{failed: true}
	switched := make(chan struct{}, 1)
	gb.maybeFastRetest(proxy, "https://example.com/generate_204", "", false, func() {
		switched <- struct{}{}
	})
	select {
	case <-switched:
	case <-time.After(2 * time.Second):
		t.Fatal("fast retest did not run the switch callback")
	}
	require.Equal(t, 1, proxy.calls)

	// Cooldown: an immediate second failure does not retest.
	gb.maybeFastRetest(proxy, "https://example.com/generate_204", "", false, nil)
	time.Sleep(50 * time.Millisecond)
	require.Equal(t, 1, proxy.calls)

	// Manual fixed selection is never overridden.
	gb2 := dialFailureGroup()
	gb2.maybeFastRetest(proxy, "https://example.com/generate_204", "", true, nil)
	time.Sleep(50 * time.Millisecond)
	require.Equal(t, 1, proxy.calls)

	// A passing retest (transient jitter) does not switch.
	gb3 := dialFailureGroup()
	okProxy := &fastRetestFakeProxy{}
	gb3.maybeFastRetest(okProxy, "https://example.com/generate_204", "", false, func() {
		switched <- struct{}{}
	})
	time.Sleep(100 * time.Millisecond)
	require.Equal(t, 1, okProxy.calls)
	select {
	case <-switched:
		t.Fatal("passing retest must not switch")
	default:
	}
}
