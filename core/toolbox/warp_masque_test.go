package toolbox

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/tls"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"errors"
	"io"
	"net"
	"net/http"
	"net/http/httptest"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

// The MASQUE enrolment shape: a throwaway curve25519 registration,
// then a Bearer PATCH swapping in a P-256 key with tunnel_type
// masque. The mock never talks to Cloudflare.
func TestRegisterWarpMasqueEnrolmentShape(t *testing.T) {
	peerKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	peerDER, err := x509.MarshalPKIXPublicKey(&peerKey.PublicKey)
	if err != nil {
		t.Fatal(err)
	}
	peerPEM := string(pem.EncodeToMemory(&pem.Block{Type: "PUBLIC KEY", Bytes: peerDER}))

	type captured struct {
		method string
		path   string
		auth   string
		body   map[string]any
	}
	var requests []captured
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		data, _ := io.ReadAll(r.Body)
		body := map[string]any{}
		_ = json.Unmarshal(data, &body)
		requests = append(requests, captured{r.Method, r.URL.Path, r.Header.Get("Authorization"), body})
		w.Header().Set("Content-Type", "application/json")
		switch r.Method {
		case http.MethodPost:
			_, _ = w.Write([]byte(`{"id":"device-1","token":"token-1","config":{"peers":[{"public_key":"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="}],"interface":{"addresses":{"v4":"172.16.0.2","v6":"fd00::2"}}}}`))
		case http.MethodPatch:
			resp := map[string]any{
				"id":    "device-1",
				"token": "token-1",
				"config": map[string]any{
					"peers": []any{map[string]any{
						"public_key": peerPEM,
						// The enrolled endpoint is the WireGuard
						// anycast endpoint; it must never become
						// the MASQUE dial target (combined21 Bug 2).
						"endpoint": map[string]any{"v4": "203.0.113.9:2408", "host": "engage.cloudflareclient.com:2408", "ports": []any{2408}},
					}},
					"interface": map[string]any{"addresses": map[string]any{"v4": "172.16.0.2", "v6": "fd00::2"}},
				},
			}
			_ = json.NewEncoder(w).Encode(resp)
		default:
			w.WriteHeader(http.StatusMethodNotAllowed)
		}
	}))
	defer server.Close()
	old := warpApiUrl
	warpApiUrl = server.URL + "/reg"
	defer func() { warpApiUrl = old }()

	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if len(requests) != 2 {
		t.Fatalf("requests = %d, want POST then PATCH", len(requests))
	}
	post, patch := requests[0], requests[1]
	if post.method != http.MethodPost || post.path != "/reg" {
		t.Fatalf("first request = %s %s", post.method, post.path)
	}
	if post.body["key_type"] != "curve25519" || post.body["tunnel_type"] != "wireguard" {
		t.Fatalf("registration body = %v", post.body)
	}
	if patch.method != http.MethodPatch || patch.path != "/reg/device-1" {
		t.Fatalf("second request = %s %s", patch.method, patch.path)
	}
	if patch.auth != "Bearer token-1" {
		t.Fatalf("patch auth = %q", patch.auth)
	}
	if patch.body["key_type"] != "secp256r1" || patch.body["tunnel_type"] != "masque" {
		t.Fatalf("patch body = %v", patch.body)
	}
	// The enrolled key must be a P-256 SPKI DER, base64 without PEM.
	enrolledDER, err := base64.StdEncoding.DecodeString(patch.body["key"].(string))
	if err != nil {
		t.Fatalf("enrolled key not base64: %v", err)
	}
	enrolled, err := x509.ParsePKIXPublicKey(enrolledDER)
	if err != nil {
		t.Fatalf("enrolled key not SPKI: %v", err)
	}
	if ec, ok := enrolled.(*ecdsa.PublicKey); !ok || ec.Curve != elliptic.P256() {
		t.Fatalf("enrolled key is not P-256: %T", enrolled)
	}

	if result.ID != "device-1" || result.Token != "token-1" {
		t.Fatalf("result id/token = %q/%q", result.ID, result.Token)
	}
	proxy := result.Proxy
	want := map[string]any{
		"name":    WarpRelayName,
		"type":    "masque",
		"server":  "162.159.198.2",
		"port":    443,
		"network": "h2",
		"sni":     "www.cloudflare.com",
		"mtu":     1280,
		"udp":     true,
		"ip":      "172.16.0.2",
		"ipv6":    "fd00::2",
	}
	for key, value := range want {
		if proxy[key] != value {
			t.Errorf("proxy[%q] = %v, want %v", key, proxy[key], value)
		}
	}
	// PEM armour from the API response is stripped to bare DER.
	if proxy["public-key"] != base64.StdEncoding.EncodeToString(peerDER) {
		t.Errorf("public-key = %v, want bare SPKI base64", proxy["public-key"])
	}
	// private-key is SEC1 DER whose public half is the enrolled key.
	privateDER, err := base64.StdEncoding.DecodeString(proxy["private-key"].(string))
	if err != nil {
		t.Fatalf("private-key not base64: %v", err)
	}
	privateKey, err := x509.ParseECPrivateKey(privateDER)
	if err != nil {
		t.Fatalf("private-key not SEC1 DER: %v", err)
	}
	if !privateKey.PublicKey.Equal(enrolled) {
		t.Error("private-key does not match the enrolled public key")
	}
}

func TestStripPemKey(t *testing.T) {
	der := []byte{1, 2, 3, 4, 5}
	encoded := base64.StdEncoding.EncodeToString(der)
	cases := map[string]string{
		encoded: encoded,
		"-----BEGIN PUBLIC KEY-----\n" + encoded + "\n-----END PUBLIC KEY-----\n": encoded,
		"  " + encoded + "  ": encoded,
		"":                    "",
	}
	for input, want := range cases {
		if got := stripPemKey(input); got != want {
			t.Errorf("stripPemKey(%q) = %q, want %q", input, got, want)
		}
	}
	if strings.Contains(stripPemKey("-----BEGIN PUBLIC KEY-----\n"+encoded), "-") {
		t.Error("PEM armour survived stripping")
	}
}

func TestWarpMasqueProxyRejectsBadPeer(t *testing.T) {
	privateKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	privateDER, err := x509.MarshalECPrivateKey(privateKey)
	if err != nil {
		t.Fatal(err)
	}
	if _, _, err := warpMasqueProxy(privateDER, "not-base64!!", "172.16.0.2", ""); err == nil {
		t.Error("garbage peer key accepted")
	}
	if _, _, err := warpMasqueProxy(privateDER, base64.StdEncoding.EncodeToString([]byte{9, 9}), "172.16.0.2", ""); err == nil {
		t.Error("non-SPKI peer key accepted")
	}
	peerDER, _ := x509.MarshalPKIXPublicKey(&privateKey.PublicKey)
	if _, _, err := warpMasqueProxy(privateDER, base64.StdEncoding.EncodeToString(peerDER), "", ""); err == nil {
		t.Error("missing interface address accepted")
	}
}

// --- combined21 pin probe (synthetic local simulation) ---
//
// The probe dial is pointed at local TLS servers presenting a
// chosen key, standing in for MASQUE endpoints reached through a
// ws entry: matching key = the shard the entry egress reaches,
// other key = pin mismatch (the 2026-12-23 simulation shape).

func warpProbeTestServer(t *testing.T, key *ecdsa.PrivateKey) string {
	t.Helper()
	cert, err := warpProbeClientCert(key)
	if err != nil {
		t.Fatal(err)
	}
	listener, err := tls.Listen("tcp", "127.0.0.1:0", &tls.Config{
		Certificates: []tls.Certificate{cert},
		NextProtos:   []string{"h2"},
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = listener.Close() })
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			go func() {
				defer func() { _ = conn.Close() }()
				_ = conn.(*tls.Conn).Handshake()
			}()
		}
	}()
	return listener.Addr().String()
}

func warpProbeDialTo(targets map[string]string) func(context.Context, string, string) (net.Conn, error) {
	return func(ctx context.Context, via, address string) (net.Conn, error) {
		host, _, _ := net.SplitHostPort(address)
		target, ok := targets[host]
		if !ok {
			target = targets["*"]
		}
		if target == "" {
			return nil, errors.New("no synthetic endpoint")
		}
		var dialer net.Dialer
		return dialer.DialContext(ctx, "tcp", target)
	}
}

// warpMasqueMockAPI serves enrolment; peerKeyForPATCH picks the
// pinned key each PATCH returns (call index starting at 0).
func warpMasqueMockAPI(t *testing.T, peerKeyForPATCH func(int) *ecdsa.PrivateKey) *int {
	t.Helper()
	patches := 0
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		switch r.Method {
		case http.MethodPost:
			_, _ = w.Write([]byte(`{"id":"device-1","token":"token-1","config":{"peers":[{"public_key":"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="}],"interface":{"addresses":{"v4":"172.16.0.2","v6":"fd00::2"}}}}`))
		case http.MethodPatch:
			peerDER, err := x509.MarshalPKIXPublicKey(&peerKeyForPATCH(patches).PublicKey)
			patches++
			if err != nil {
				t.Error(err)
				return
			}
			resp := map[string]any{
				"id":    "device-1",
				"token": "token-1",
				"config": map[string]any{
					"peers": []any{map[string]any{
						"public_key": base64.StdEncoding.EncodeToString(peerDER),
						"endpoint":   map[string]any{"v4": "203.0.113.9:2408", "host": "engage.cloudflareclient.com:2408", "ports": []any{2408}},
					}},
					"interface": map[string]any{"addresses": map[string]any{"v4": "172.16.0.2", "v6": "fd00::2"}},
				},
			}
			_ = json.NewEncoder(w).Encode(resp)
		default:
			w.WriteHeader(http.StatusMethodNotAllowed)
		}
	}))
	t.Cleanup(server.Close)
	oldURL, oldDial := warpApiUrl, warpProbeDial
	warpApiUrl = server.URL + "/reg"
	t.Cleanup(func() { warpApiUrl, warpProbeDial = oldURL, oldDial })
	return &patches
}

func warpTestKey(t *testing.T) *ecdsa.PrivateKey {
	t.Helper()
	key, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	return key
}

func TestWarpMasquePinProbeAdoptsMatchingCandidate(t *testing.T) {
	pinned := warpTestKey(t)
	other := warpTestKey(t)
	matchAddr := warpProbeTestServer(t, pinned)
	mismatchAddr := warpProbeTestServer(t, other)
	warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	// Default endpoint lands on the wrong shard; the enrolled
	// shard address pins and is adopted on :443.
	warpProbeDial = warpProbeDialTo(map[string]string{
		"162.159.198.2": mismatchAddr,
		"203.0.113.9":   matchAddr,
		"*":             mismatchAddr,
	})
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if result.Proxy["server"] != "203.0.113.9" || result.Proxy["port"] != 443 {
		t.Fatalf("server/port = %v/%v, want pin-verified candidate on 443", result.Proxy["server"], result.Proxy["port"])
	}
	if !result.PinVerified {
		t.Fatal("PinVerified = false after a matching probe; the app would not persist a verified credential")
	}
}

func TestWarpMasquePinMismatchReenrols(t *testing.T) {
	wrongShard := warpTestKey(t)
	reachable := warpTestKey(t)
	addr := warpProbeTestServer(t, reachable)
	patches := warpMasqueMockAPI(t, func(i int) *ecdsa.PrivateKey {
		if i == 0 {
			return wrongShard
		}
		return reachable
	})
	warpProbeDial = warpProbeDialTo(map[string]string{"*": addr})
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if *patches != 2 {
		t.Fatalf("enrolments = %d, want 2 (mismatch then re-enrol)", *patches)
	}
	if result.Proxy["server"] != "162.159.198.2" || result.Proxy["port"] != 443 {
		t.Fatalf("server/port = %v/%v", result.Proxy["server"], result.Proxy["port"])
	}
}

func TestWarpMasquePinMismatchAllAttemptsFails(t *testing.T) {
	wrongShard := warpTestKey(t)
	reachable := warpTestKey(t)
	addr := warpProbeTestServer(t, reachable)
	patches := warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return wrongShard })
	warpProbeDial = warpProbeDialTo(map[string]string{"*": addr})
	_, err := registerWarpMasque(context.Background(), "entry-node")
	if !errors.Is(err, errWarpPinMismatch) {
		t.Fatalf("err = %v, want pin mismatch (dead credential must not persist)", err)
	}
	if *patches != warpMasqueMaxEnrolments {
		t.Fatalf("enrolments = %d, want %d", *patches, warpMasqueMaxEnrolments)
	}
}

func TestWarpMasquePinProbeInconclusiveKeepsDefault(t *testing.T) {
	pinned := warpTestKey(t)
	patches := warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	warpProbeDial = func(context.Context, string, string) (net.Conn, error) {
		return nil, errors.New("entry not in running config")
	}
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if *patches != 1 {
		t.Fatalf("enrolments = %d, want 1", *patches)
	}
	if result.Proxy["server"] != "162.159.198.2" || result.Proxy["port"] != 443 {
		t.Fatalf("server/port = %v/%v, want default MASQUE endpoint", result.Proxy["server"], result.Proxy["port"])
	}
	if result.PinVerified {
		t.Fatal("PinVerified = true after an inconclusive probe; the app would persist an unverified credential")
	}
}

func TestWarpMasqueCandidates(t *testing.T) {
	got := warpMasquePrimaryCandidates("203.0.113.9")
	want := []string{"162.159.198.2", "203.0.113.9", "162.159.198.1", "162.159.192.1", "2606:4700:103::2"}
	if strings.Join(got, ",") != strings.Join(want, ",") {
		t.Fatalf("primary candidates = %v, want %v", got, want)
	}
	if got := warpMasquePrimaryCandidates("not-an-ip"); len(got) != 4 || got[0] != "162.159.198.2" {
		t.Fatalf("primary candidates with garbage enrolled endpoint = %v", got)
	}
	if got := warpMasquePrimaryCandidates("162.159.198.2"); len(got) != 4 {
		t.Fatalf("primary candidates not deduped: %v", got)
	}
	sampled := warpMasqueSampledCandidates()
	if len(sampled) != 18 {
		t.Fatalf("sampled candidates = %d, want bounded 18", len(sampled))
	}
	for _, candidate := range sampled {
		if !strings.HasPrefix(candidate, "162.159.198.") {
			t.Fatalf("sampled candidate %q outside 162.159.198.0/24", candidate)
		}
		if candidate == "162.159.198.1" || candidate == "162.159.198.2" {
			t.Fatalf("sampled candidate %q duplicates a primary", candidate)
		}
	}
}

// --- combined22 candidate expansion + any-cert rule ---

func TestWarpMasquePinProbeAdoptsSampledCandidate(t *testing.T) {
	pinned := warpTestKey(t)
	other := warpTestKey(t)
	matchAddr := warpProbeTestServer(t, pinned)
	mismatchAddr := warpProbeTestServer(t, other)
	warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	// Every primary lands on the wrong shard; one sampled
	// 162.159.198.0/24 neighbour lands on the pinned shard.
	warpProbeDial = warpProbeDialTo(map[string]string{
		"162.159.198.32": matchAddr,
		"*":              mismatchAddr,
	})
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if result.Proxy["server"] != "162.159.198.32" || !result.PinVerified {
		t.Fatalf("server = %v pinVerified = %v, want sampled candidate adopted verified", result.Proxy["server"], result.PinVerified)
	}
}

func TestWarpMasquePinProbeAdoptsIPv6Candidate(t *testing.T) {
	pinned := warpTestKey(t)
	other := warpTestKey(t)
	matchAddr := warpProbeTestServer(t, pinned)
	mismatchAddr := warpProbeTestServer(t, other)
	warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	warpProbeDial = warpProbeDialTo(map[string]string{
		"2606:4700:103::2": matchAddr,
		"*":                mismatchAddr,
	})
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if result.Proxy["server"] != "2606:4700:103::2" || !result.PinVerified {
		t.Fatalf("server = %v pinVerified = %v, want IPv6 candidate adopted verified", result.Proxy["server"], result.PinVerified)
	}
}

// The probe's match rule is leaf-or-any, identical to the
// kernel outbound's: a chain whose leaf is another key but
// whose intermediate carries the pin matches.
func TestWarpMasquePinProbeAnyCertificateMatches(t *testing.T) {
	pinned := warpTestKey(t)
	other := warpTestKey(t)
	leafCert, err := warpProbeClientCert(other)
	if err != nil {
		t.Fatal(err)
	}
	intermediateCert, err := warpProbeClientCert(pinned)
	if err != nil {
		t.Fatal(err)
	}
	chain := tls.Certificate{
		Certificate: [][]byte{leafCert.Certificate[0], intermediateCert.Certificate[0]},
		PrivateKey:  other,
	}
	listener, err := tls.Listen("tcp", "127.0.0.1:0", &tls.Config{
		Certificates: []tls.Certificate{chain},
		NextProtos:   []string{"h2"},
	})
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { _ = listener.Close() })
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			go func() {
				defer func() { _ = conn.Close() }()
				_ = conn.(*tls.Conn).Handshake()
			}()
		}
	}()
	warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	warpProbeDial = warpProbeDialTo(map[string]string{"*": listener.Addr().String()})
	result, err := registerWarpMasque(context.Background(), "entry-node")
	if err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if !result.PinVerified {
		t.Fatal("intermediate-carried pin did not match in probe; probe/kernel rules diverge")
	}
}

// Bounded concurrency: the expanded candidate set must not dial
// unboundedly through the entry.
func TestWarpMasquePinProbeBoundedConcurrency(t *testing.T) {
	pinned := warpTestKey(t)
	warpMasqueMockAPI(t, func(int) *ecdsa.PrivateKey { return pinned })
	var current, peak atomic.Int32
	warpProbeDial = func(ctx context.Context, via, address string) (net.Conn, error) {
		now := current.Add(1)
		for {
			old := peak.Load()
			if now <= old || peak.CompareAndSwap(old, now) {
				break
			}
		}
		defer current.Add(-1)
		select {
		case <-time.After(50 * time.Millisecond):
		case <-ctx.Done():
		}
		return nil, errors.New("synthetic dial failure")
	}
	if _, err := registerWarpMasque(context.Background(), "entry-node"); err != nil {
		t.Fatalf("registerWarpMasque: %v", err)
	}
	if peak.Load() > warpProbeConcurrency {
		t.Fatalf("peak concurrent probe dials = %d, want <= %d", peak.Load(), warpProbeConcurrency)
	}
	if peak.Load() < 2 {
		t.Fatalf("peak concurrent probe dials = %d, want concurrent probing", peak.Load())
	}
}
