package toolbox

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/base64"
	"encoding/json"
	"errors"
	"net/http"
	"strings"
	"time"

	"github.com/metacubex/mihomo/log"
)

// WARP MASQUE relay registration (combined19): the chain's middle hop
// when a TCP-stream entry (ws/xhttp/gRPC, e.g. a Cloudflare-Workers
// front) cannot carry the UDP a WireGuard exit needs. The relay is a
// MASQUE (CONNECT-IP) outbound over h2, so its own traffic rides the
// entry's TCP stream while it carries the exit's UDP datagrams.
//
// Enrolment is two steps against the same registration API the
// WireGuard WARP node uses: a throwaway curve25519 registration to
// obtain an id/token, then a PATCH that swaps the device key for a
// P-256 key and the tunnel type to masque. The private key is
// generated here and never leaves the device except inside the
// runtime config the app assembles locally.
const (
	// The h2 (TCP) MASQUE endpoint. engage.cloudflareclient.com is
	// the WireGuard anycast name: it lands on a node whose TLS
	// certificate key is not the pinned peer key from enrolment,
	// so every relay connection died with "x509: no valid chains
	// built: remote endpoint has a different public key"
	// (combined19 spare-device evidence). The MASQUE endpoints
	// are 162.159.198.1 (h3/UDP) and 162.159.198.2 (h2/TCP);
	// the relay rides the entry's TCP stream, so it uses .2.
	warpMasqueServer = "162.159.198.2"
	warpMasquePort   = 443
	// The pinned peer key, not the SNI, authenticates the endpoint
	// (PrepareTlsConfig skips name verification), so the SNI can be
	// a benign Cloudflare name. The consumer-masque name is a known
	// WARP fingerprint: entry nodes that DPI it close the ws stream
	// (ws closed 1000 on every relay dial, combined19 spare-device
	// evidence), while www.cloudflare.com passes.
	warpMasqueSNI    = "www.cloudflare.com"
	// WarpRelayName is the relay node's display name; it carries the
	// 中转 marker so the connections page shows the three-hop shape
	// honestly instead of hiding the middle hop.
	WarpRelayName = "WARP中转"
)

// registerWarpMasque enrols the relay, trying the chain entry
// node itself first (via = entry proxy/group name in the running
// config) and DIRECT second — never the rules-selected chain,
// which is the unassembled hop this relay exists to fix and
// deadlocks registration on a TLS handshake (combined19: the
// relay silently never assembled and the chain stayed dead).
// Each attempt gets its own timeout so a hung first route cannot
// starve the fallback. Attempts and outcome are logged
// desensitized (route label + failure class only).
func registerWarpMasque(ctx context.Context, via string) (*warpResult, error) {
	// No DIRECT fallback when an entry is named: the pinned peer
	// key is bound to the registration egress region, so a
	// credential enrolled over DIRECT and then dialled through a
	// Cloudflare entry in another region dies on every connection
	// with x509 pin mismatch (user device, combined20). Failing
	// here surfaces and retries on the next apply instead.
	routes := []string{}
	if strings.TrimSpace(via) != "" {
		routes = append(routes, via, via)
	} else {
		routes = append(routes, "DIRECT")
	}
	var lastErr error
	for _, route := range routes {
		attemptCtx, cancel := context.WithTimeout(ctx, 25*time.Second)
		result, err := registerWarpMasqueVia(attemptCtx, route)
		cancel()
		if err == nil {
			log.Infoln("[Chain] WARP translation relay registered via %s", warpViaLabel(route))
			return result, nil
		}
		lastErr = err
		log.Warnln("[Chain] WARP translation relay registration via %s failed: %s", warpViaLabel(route), warpErrClass(err))
	}
	return nil, lastErr
}

func registerWarpMasqueVia(ctx context.Context, via string) (*warpResult, error) {
	account, _, err := createWarpDevice(ctx, via)
	if err != nil {
		return nil, err
	}
	privateKey, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		return nil, err
	}
	publicDER, err := x509.MarshalPKIXPublicKey(&privateKey.PublicKey)
	if err != nil {
		return nil, err
	}
	enrolled, err := warpRequest(ctx, http.MethodPatch, warpApiUrl+"/"+account.ID, account.Token, map[string]string{
		"key":         base64.StdEncoding.EncodeToString(publicDER),
		"key_type":    "secp256r1",
		"tunnel_type": "masque",
	}, via)
	if err != nil {
		return nil, err
	}
	if len(enrolled.Config.Peers) == 0 {
		return nil, errors.New("cloudflare api: missing masque peer")
	}
	privateDER, err := x509.MarshalECPrivateKey(privateKey)
	if err != nil {
		return nil, err
	}
	addresses := enrolled.Config.Interface.Addresses
	peer := enrolled.Config.Peers[0]
	proxy, err := warpMasqueProxy(
		privateDER,
		peer.PublicKey,
		addresses.V4,
		addresses.V6,
		peer.Endpoint.V4,
		peer.Endpoint.Host,
		peer.Endpoint.Ports,
	)
	if err != nil {
		return nil, err
	}
	// The PATCH response may omit id/token; the registration's own
	// pair stays authoritative either way.
	return &warpResult{Proxy: proxy, ID: account.ID, Token: account.Token}, nil
}

// stripPemKey removes PEM armour and whitespace from a key the API
// returned, leaving bare base64 DER — the form the kernel's masque
// outbound parses for both private-key (SEC1) and public-key (SPKI).
func stripPemKey(value string) string {
	var builder strings.Builder
	for _, line := range strings.Split(value, "\n") {
		line = strings.TrimSpace(line)
		if line == "" || strings.HasPrefix(line, "-----") {
			continue
		}
		builder.WriteString(line)
	}
	return builder.String()
}

func warpMasqueProxy(privateDER []byte, peerPublicKey, v4, v6, endpointV4, endpointHost string, endpointPorts []int) (map[string]any, error) {
	if _, err := x509.ParseECPrivateKey(privateDER); err != nil {
		return nil, errors.New("cloudflare api: invalid masque private key")
	}
	peerKey, err := base64.StdEncoding.DecodeString(stripPemKey(peerPublicKey))
	if err != nil {
		return nil, errors.New("cloudflare api: invalid masque peer public key")
	}
	parsed, err := x509.ParsePKIXPublicKey(peerKey)
	if err != nil {
		return nil, errors.New("cloudflare api: invalid masque peer public key")
	}
	peerECDSA, ok := parsed.(*ecdsa.PublicKey)
	if !ok || peerECDSA.Curve != elliptic.P256() {
		return nil, errors.New("cloudflare api: masque peer key is not P-256")
	}
	if v4 == "" && v6 == "" {
		return nil, errors.New("cloudflare api: missing interface address")
	}
	// Prefer the endpoint enrolment itself returned: it is the
	// region whose key was pinned. The fixed anycast address
	// lands wherever the entry egress routes, which may be a
	// different region with a different key (combined20).
	server, port := warpEndpoint(endpointV4, endpointHost, endpointPorts)
	if server == "" || server == warpDefaultHost {
		server, port = warpMasqueServer, warpMasquePort
	}
	if port <= 0 {
		port = warpMasquePort
	}
	proxy := map[string]any{
		"name":        WarpRelayName,
		"type":        "masque",
		"server":      server,
		"port":        port,
		"network":     "h2",
		"sni":         warpMasqueSNI,
		"private-key": base64.StdEncoding.EncodeToString(privateDER),
		"public-key":  base64.StdEncoding.EncodeToString(peerKey),
		"mtu":         1280,
		"udp":         true,
	}
	if v4 != "" {
		proxy["ip"] = v4
	}
	if v6 != "" {
		proxy["ipv6"] = v6
	}
	return proxy, nil
}

func HandleRegisterWarpMasque(via string) string {
	// Two routes (entry, then DIRECT) at up to 25s each.
	ctx, cancel := context.WithTimeout(context.Background(), 55*time.Second)
	defer cancel()
	result, err := registerWarpMasque(ctx, via)
	if err != nil {
		result = &warpResult{Error: err.Error()}
	}
	data, _ := json.Marshal(result)
	return string(data)
}
