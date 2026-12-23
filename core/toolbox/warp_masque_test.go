package toolbox

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"encoding/pem"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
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
					"peers":     []any{map[string]any{"public_key": peerPEM}},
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
	if _, err := warpMasqueProxy(privateDER, "not-base64!!", "172.16.0.2", "", "", "", nil); err == nil {
		t.Error("garbage peer key accepted")
	}
	if _, err := warpMasqueProxy(privateDER, base64.StdEncoding.EncodeToString([]byte{9, 9}), "172.16.0.2", "", "", "", nil); err == nil {
		t.Error("non-SPKI peer key accepted")
	}
	peerDER, _ := x509.MarshalPKIXPublicKey(&privateKey.PublicKey)
	if _, err := warpMasqueProxy(privateDER, base64.StdEncoding.EncodeToString(peerDER), "", "", "", "", nil); err == nil {
		t.Error("missing interface address accepted")
	}
}
