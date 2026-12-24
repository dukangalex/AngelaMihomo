package masque

import (
	"crypto/ecdsa"
	"crypto/ed25519"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"testing"

	"github.com/metacubex/tls"
)

// Pin rule (combined22): leaf-or-any, identical to the
// registration probe. The previous implementation joined an
// error for every non-matching certificate, so leaf+intermediate
// chains failed at runtime even when the leaf matched, and an
// empty chain passed.
func TestPrepareTlsConfigPinRule(t *testing.T) {
	pinned, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	other, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	_, edKey, err := ed25519.GenerateKey(rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	config, err := PrepareTlsConfig(pinned, &pinned.PublicKey, "www.cloudflare.com", false)
	if err != nil {
		t.Fatal(err)
	}
	certWith := func(pub any) *x509.Certificate {
		return &x509.Certificate{PublicKey: pub}
	}
	cases := []struct {
		name  string
		certs []*x509.Certificate
		ok    bool
	}{
		{"leaf matches", []*x509.Certificate{certWith(&pinned.PublicKey)}, true},
		{"leaf matches with intermediate", []*x509.Certificate{certWith(&pinned.PublicKey), certWith(&other.PublicKey)}, true},
		{"intermediate matches", []*x509.Certificate{certWith(&other.PublicKey), certWith(&pinned.PublicKey)}, true},
		{"non-ECDSA leaf, matching intermediate", []*x509.Certificate{certWith(edKey.Public()), certWith(&pinned.PublicKey)}, true},
		{"no match", []*x509.Certificate{certWith(&other.PublicKey)}, false},
		{"no match in chain", []*x509.Certificate{certWith(&other.PublicKey), certWith(edKey.Public())}, false},
		{"empty chain", nil, false},
	}
	for _, tc := range cases {
		err := config.VerifyConnection(tls.ConnectionState{PeerCertificates: tc.certs})
		if tc.ok && err != nil {
			t.Errorf("%s: VerifyConnection = %v, want pass", tc.name, err)
		}
		if !tc.ok && err == nil {
			t.Errorf("%s: VerifyConnection = nil, want pin failure", tc.name)
		}
	}
}

// The anycast door intermittently 400s a well-formed plain
// CONNECT (2026-12-23 desktop rig: ~1 in 4 dials, fresh
// connection succeeds); only that and PROTOCOL_ERROR retry.
func TestIsRetryableH2ConnectError(t *testing.T) {
	for _, tc := range []struct {
		msg  string
		want bool
	}{
		{"connect-ip: server responded with 400", true},
		{"stream error: stream ID 1; PROTOCOL_ERROR; received from peer", true},
		{"connect-ip: server responded with 403", false},
		{"x509: no valid chains built", false},
		{"tls: access denied", false},
	} {
		if got := isRetryableH2ConnectError(errString(tc.msg)); got != tc.want {
			t.Errorf("isRetryableH2ConnectError(%q) = %v, want %v", tc.msg, got, tc.want)
		}
	}
}

type errString string

func (e errString) Error() string { return string(e) }
