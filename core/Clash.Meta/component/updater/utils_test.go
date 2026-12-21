package updater

import (
	"errors"
	"fmt"
	"io"
	"testing"
	"time"
)

// Manual geo sync 2026-12-19: MMDB, GeoSite and the ASN
// manifest signature each died with a bare EOF on a single
// attempt while neighbouring downloads succeeded. Transient
// transport failures must retry on a fresh connection.
func TestRetryDownloadRecoversFromEOF(t *testing.T) {
	attempts := 0
	data, err := retryDownload(func() ([]byte, error) {
		attempts++
		if attempts < 3 {
			return nil, fmt.Errorf("Get \"https://example.invalid/geo\": %w", io.EOF)
		}
		return []byte("payload"), nil
	}, []time.Duration{0, 0})
	if err != nil {
		t.Fatalf("expected recovery, got %v", err)
	}
	if string(data) != "payload" || attempts != 3 {
		t.Fatalf("data=%q attempts=%d", data, attempts)
	}
}

func TestRetryDownloadDoesNotRetryDeterministic(t *testing.T) {
	attempts := 0
	_, err := retryDownload(func() ([]byte, error) {
		attempts++
		return nil, &downloadHTTPError{url: "https://example.invalid/geo", code: 404}
	}, []time.Duration{0, 0})
	if err == nil || attempts != 1 {
		t.Fatalf("err=%v attempts=%d, want single attempt", err, attempts)
	}
}

func TestRetryDownloadExhaustsTransient(t *testing.T) {
	attempts := 0
	_, err := retryDownload(func() ([]byte, error) {
		attempts++
		return nil, errors.New("read: connection reset by peer")
	}, []time.Duration{0, 0})
	if err == nil || attempts != 3 {
		t.Fatalf("err=%v attempts=%d, want 3 attempts then error", err, attempts)
	}
}

func TestIsTransientDownloadError(t *testing.T) {
	cases := []struct {
		err  error
		want bool
	}{
		{io.EOF, true},
		{io.ErrUnexpectedEOF, true},
		{fmt.Errorf("Get x: EOF"), true},
		{errors.New("dial tcp: i/o timeout"), false}, // timeout already waited; no immediate re-dial storm
		{&downloadHTTPError{code: 503}, true},
		{&downloadHTTPError{code: 429}, true},
		{&downloadHTTPError{code: 404}, false},
		{errors.New("geo manifest signature verification failed"), false},
		{nil, false},
	}
	for _, c := range cases {
		if got := isTransientDownloadError(c.err); got != c.want {
			t.Errorf("isTransientDownloadError(%v)=%v want %v", c.err, got, c.want)
		}
	}
}
