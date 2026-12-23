package toolbox

import (
	"bytes"
	"context"
	"crypto/ecdh"
	"crypto/rand"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/http"
	"net/netip"
	"strconv"
	"strings"
	"time"

	mihomoHttp "github.com/metacubex/mihomo/component/http"
	"github.com/metacubex/mihomo/log"
)

// warpApiUrl is a var so tests can point registration at a local
// httptest server; production always uses the Cloudflare endpoint.
var warpApiUrl = "https://api.cloudflareclient.com/v0a4471/reg"

const (
	warpDefaultHost = "engage.cloudflareclient.com"
	warpDefaultPort = 2408
	warpTimeout     = 30 * time.Second
)

var warpHeaders = map[string][]string{
	"User-Agent":        {"WARP for Android"},
	"CF-Client-Version": {"a-6.35-4471"},
	"Content-Type":      {"application/json; charset=UTF-8"},
}

type warpAccount struct {
	ID     string `json:"id"`
	Token  string `json:"token"`
	Config struct {
		ClientID string `json:"client_id"`
		Peers    []struct {
			PublicKey string `json:"public_key"`
			Endpoint  struct {
				V4    string `json:"v4"`
				Host  string `json:"host"`
				Ports []int  `json:"ports"`
			} `json:"endpoint"`
		} `json:"peers"`
		Interface struct {
			Addresses struct {
				V4 string `json:"v4"`
				V6 string `json:"v6"`
			} `json:"addresses"`
		} `json:"interface"`
	} `json:"config"`
}

type warpResult struct {
	Proxy map[string]any `json:"proxy"`
	ID    string         `json:"id"`
	Token string         `json:"token"`
	Error string         `json:"error"`
	// PinVerified is set only by MASQUE relay registration when
	// the pin probe through the entry matched (combined22). The
	// app persists the credential only when this is true: an
	// inconclusive probe hands the credential out for the session
	// but must never write an unverified credential to disk,
	// where it would pin-mismatch on every later launch.
	PinVerified bool `json:"pin-verified,omitempty"`
}

// warpViaOptions pins a registration request to one outbound:
// "DIRECT" is the direct outbound, any other non-empty value is a
// proxy/group name in the running config (the chain entry itself),
// and "" keeps the historical rules-based routing. Registration
// must never ride the not-yet-assembled chain it exists to enable:
// that chain is exactly the broken ws-entry -> WireGuard-exit hop,
// so the request deadlocks on a TLS handshake that can never
// complete (combined19). Callers therefore try the entry node
// itself first and DIRECT second.
func warpViaOptions(via string) []mihomoHttp.Option {
	if via == "" {
		return nil
	}
	return []mihomoHttp.Option{
		mihomoHttp.WithSpecialProxy(via),
		mihomoHttp.WithPurpose("warp-register"),
		mihomoHttp.WithManual(),
	}
}

func warpRequest(ctx context.Context, method, url, token string, payload any, via string) (*warpAccount, error) {
	body, err := json.Marshal(payload)
	if err != nil {
		return nil, err
	}
	header := make(map[string][]string, len(warpHeaders)+1)
	for key, value := range warpHeaders {
		header[key] = value
	}
	if token != "" {
		header["Authorization"] = []string{"Bearer " + token}
	}
	resp, err := mihomoHttp.HttpRequest(ctx, url, method, header, bytes.NewReader(body), warpViaOptions(via)...)
	if err != nil {
		return nil, err
	}
	defer func() { _ = resp.Body.Close() }()
	data, err := io.ReadAll(io.LimitReader(resp.Body, 1<<20))
	if err != nil {
		return nil, err
	}
	if resp.StatusCode != http.StatusOK {
		return nil, fmt.Errorf("cloudflare api: %s %s", resp.Status, bytes.TrimSpace(data))
	}
	account := &warpAccount{}
	if err := json.Unmarshal(data, account); err != nil {
		return nil, err
	}
	return account, nil
}

func createWarpDevice(ctx context.Context, via string) (*warpAccount, *ecdh.PrivateKey, error) {
	privateKey, err := ecdh.X25519().GenerateKey(rand.Reader)
	if err != nil {
		return nil, nil, err
	}
	serial := make([]byte, 8)
	if _, err := rand.Read(serial); err != nil {
		return nil, nil, err
	}
	account, err := warpRequest(ctx, http.MethodPost, warpApiUrl, "", map[string]string{
		"key":           base64.StdEncoding.EncodeToString(privateKey.PublicKey().Bytes()),
		"install_id":    "",
		"fcm_token":     "",
		"tos":           time.Now().Format("2006-01-02T15:04:05.000-07:00"),
		"model":         "PC",
		"serial_number": hex.EncodeToString(serial),
		"os_version":    "",
		"key_type":      "curve25519",
		"tunnel_type":   "wireguard",
		"locale":        "en_US",
	}, via)
	if err != nil {
		return nil, nil, err
	}
	if account.ID == "" || account.Token == "" {
		return nil, nil, errors.New("cloudflare api: incomplete registration")
	}
	return account, privateKey, nil
}

func registerWarp(ctx context.Context) (*warpResult, error) {
	// Manual registration keeps rules-based routing first (the
	// user's selected proxy), but a broken chain selection must
	// not deadlock it: on failure retry DIRECT (combined19 —
	// the first manual attempt died on the unassembled chain's
	// TLS handshake and only succeeded after reselection).
	var lastErr error
	for _, via := range []string{"", "DIRECT"} {
		result, err := registerWarpVia(ctx, via)
		if err == nil {
			return result, nil
		}
		lastErr = err
		log.Warnln("[WARP] registration via %s failed: %s", warpViaLabel(via), warpErrClass(err))
	}
	return nil, lastErr
}

// warpViaLabel names a registration route without leaking the
// entry node's name into logs.
func warpViaLabel(via string) string {
	switch via {
	case "":
		return "rules"
	case "DIRECT":
		return "direct"
	default:
		return "entry"
	}
}

// warpErrClass keeps only the failure class for logs: API error
// bodies and node names never enter the log.
func warpErrClass(err error) string {
	msg := err.Error()
	if i := strings.Index(msg, ":"); i > 0 && i < 40 {
		return msg[:i]
	}
	if len(msg) > 60 {
		return msg[:60]
	}
	return msg
}

func registerWarpVia(ctx context.Context, via string) (*warpResult, error) {
	account, privateKey, err := createWarpDevice(ctx, via)
	if err != nil {
		return nil, err
	}
	if len(account.Config.Peers) == 0 {
		return nil, errors.New("cloudflare api: missing endpoint")
	}
	peer := account.Config.Peers[0]
	server, port := warpEndpoint(peer.Endpoint.V4, peer.Endpoint.Host, peer.Endpoint.Ports)
	addresses := account.Config.Interface.Addresses
	proxy, err := warpProxy(
		privateKey.Bytes(),
		peer.PublicKey,
		account.Config.ClientID,
		server,
		port,
		addresses.V4,
		addresses.V6,
	)
	if err != nil {
		return nil, err
	}
	return &warpResult{Proxy: proxy, ID: account.ID, Token: account.Token}, nil
}

func warpEndpoint(v4, host string, ports []int) (string, int) {
	server := ""
	if ip := splitHost(v4); ip != "" {
		if addr, err := netip.ParseAddr(ip); err == nil {
			server = addr.String()
		}
	}
	hostName, hostPort := splitHostPort(host)
	if server == "" {
		server = hostName
	}
	if server == "" {
		server = warpDefaultHost
	}
	port := hostPort
	if port <= 0 && len(ports) > 0 && ports[0] > 0 {
		port = ports[0]
	}
	if port <= 0 {
		port = warpDefaultPort
	}
	return server, port
}

func splitHost(value string) string {
	host, _ := splitHostPort(value)
	return host
}

func splitHostPort(value string) (string, int) {
	trimmed := strings.TrimSpace(value)
	if trimmed == "" {
		return "", 0
	}
	host, portText, err := net.SplitHostPort(trimmed)
	if err != nil {
		return trimmed, 0
	}
	port, _ := strconv.Atoi(portText)
	return host, port
}

func warpReserved(clientID string) []int {
	raw, err := base64.StdEncoding.DecodeString(strings.TrimSpace(clientID))
	if err != nil || len(raw) != 3 {
		return nil
	}
	return []int{int(raw[0]), int(raw[1]), int(raw[2])}
}

func warpProxy(privateKey []byte, peerPublicKey, clientID, server string, port int, v4, v6 string) (map[string]any, error) {
	if len(privateKey) != 32 {
		return nil, errors.New("cloudflare api: invalid private key")
	}
	peerKey, err := base64.StdEncoding.DecodeString(strings.TrimSpace(peerPublicKey))
	if err != nil || len(peerKey) != 32 {
		return nil, errors.New("cloudflare api: invalid peer public key")
	}
	if v4 == "" && v6 == "" {
		return nil, errors.New("cloudflare api: missing interface address")
	}
	if server == "" {
		server = warpDefaultHost
	}
	if port <= 0 {
		port = warpDefaultPort
	}
	proxy := map[string]any{
		"name":               "Cloudflare WARP",
		"type":               "wireguard",
		"server":             server,
		"port":               port,
		"private-key":        base64.StdEncoding.EncodeToString(privateKey),
		"public-key":         base64.StdEncoding.EncodeToString(peerKey),
		"mtu":                1280,
		"udp":                true,
		"remote-dns-resolve": true,
		"dns":                []string{"1.1.1.1", "1.0.0.1"},
	}
	if reserved := warpReserved(clientID); reserved != nil {
		proxy["reserved"] = reserved
	}
	if v4 != "" {
		proxy["ip"] = v4
	}
	if v6 != "" {
		proxy["ipv6"] = v6
	}
	return proxy, nil
}

func HandleRegisterWarp() string {
	ctx, cancel := context.WithTimeout(context.Background(), warpTimeout)
	defer cancel()
	result, err := registerWarp(ctx)
	if err != nil {
		result = &warpResult{Error: err.Error()}
	}
	data, _ := json.Marshal(result)
	return string(data)
}
