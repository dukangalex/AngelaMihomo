package resource

import (
	"errors"
	"fmt"
	"io"
	"testing"
)

// Geo/provider vehicle fetches share the manual-sync EOF
// failure (2026-12-19): only transient transport failures and
// retryable HTTP statuses may retry.
func TestIsTransientReadError(t *testing.T) {
	cases := []struct {
		err  error
		want bool
	}{
		{io.EOF, true},
		{fmt.Errorf("Get x: EOF"), true},
		{errors.New("read: connection reset by peer"), true},
		{errors.New("503 Service Unavailable"), true},
		{errors.New("429 Too Many Requests"), true},
		{errors.New("dial tcp: i/o timeout"), false}, // timeout already waited; pull-loop backoff owns next attempt
		{errors.New("404 Not Found"), false},
		{errors.New("invalid format"), false},
		{nil, false},
	}
	for _, c := range cases {
		if got := isTransientReadError(c.err); got != c.want {
			t.Errorf("isTransientReadError(%v)=%v want %v", c.err, got, c.want)
		}
	}
}
