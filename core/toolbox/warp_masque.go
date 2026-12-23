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
	"errors"
	"math/big"
	"net"
	"net/http"
	"net/netip"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/dialer"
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
	warpMasqueSNI = "www.cloudflare.com"
	// WarpRelayName is the relay node's display name; it carries the
	// 中转 marker so the connections page shows the three-hop shape
	// honestly instead of hiding the middle hop.
	WarpRelayName = "WARP中转"
)

// warpMasqueEnrolment is one registered relay credential plus the
// material the pin probe needs. enrolledEndpointIP is the peer
// endpoint enrolment returned — a WireGuard anycast address
// (…:2408), never a MASQUE dial target by itself (combined21
// Bug 2); it only hints which shard issued the pinned key, so the
// probe may try it on :443 and adopt it solely if the pin matches.
type warpMasqueEnrolment struct {
	result             *warpResult
	privateKey         *ecdsa.PrivateKey
	peerPublicKey      *ecdsa.PublicKey
	enrolledEndpointIP string
}

// registerWarpMasque enrols the relay through the chain entry
// node itself (via = entry proxy/group name in the running
// config), or DIRECT when no entry is named — never the
// rules-selected chain, which is the unassembled hop this relay
// exists to fix and deadlocks registration on a TLS handshake
// (combined19).
//
// Registration success does not imply the relay can dial: the
// pinned peer key belongs to the shard enrolment landed on, while
// the MASQUE anycast endpoint dialled through a ws entry lands
// wherever that entry's egress routes — local simulation
// (2026-12-23) showed the two disagreeing through both CF-Workers
// and airport ws entries even when enrolment rode the same entry,
// while the same credential dialled from another egress pinned
// fine. So each enrolment is probe-dialled through the entry
// before it is handed out: candidate endpoints are TLS-dialled
// and the presented key compared with the pin. A candidate that
// pins wins; definitive pin mismatch on every candidate discards
// the credential and re-enrols (a fresh registration may land on
// the shard the entry egress reaches), up to
// warpMasqueMaxEnrolments. If the probe itself cannot dial
// (entry not in the running config, timeouts), the credential is
// handed out unprobed at the default endpoint rather than
// blocking the chain on probe infrastructure. Definitive
// mismatch after every enrolment is an error, so the app does
// not persist a dead credential bound to this entry and the next
// apply retries fresh.
const warpMasqueMaxEnrolments = 3

var errWarpPinMismatch = errors.New("warp relay endpoint pin mismatch through entry")

func registerWarpMasque(ctx context.Context, via string) (*warpResult, error) {
	route := via
	if strings.TrimSpace(route) == "" {
		route = "DIRECT"
	}
	var lastErr error
	for attempt := 1; attempt <= warpMasqueMaxEnrolments; attempt++ {
		if err := ctx.Err(); err != nil {
			return nil, err
		}
		attemptCtx, cancel := context.WithTimeout(ctx, 20*time.Second)
		enrolment, err := registerWarpMasqueVia(attemptCtx, route)
		cancel()
		if err != nil {
			lastErr = err
			log.Warnln("[Chain] WARP translation relay registration via %s failed: %s", warpViaLabel(route), warpErrClass(err))
			continue
		}
		server, outcome := probeWarpMasquePin(ctx, route, enrolment)
		switch outcome {
		case warpPinOK:
			enrolment.result.Proxy["server"] = server
			enrolment.result.Proxy["port"] = warpMasquePort
			log.Infoln("[Chain] WARP translation relay registered via %s, endpoint pin verified through entry (attempt %d)", warpViaLabel(route), attempt)
			return enrolment.result, nil
		case warpPinInconclusive:
			log.Infoln("[Chain] WARP translation relay registered via %s, endpoint pin probe inconclusive; using default endpoint", warpViaLabel(route))
			return enrolment.result, nil
		default: // warpPinMismatch
			lastErr = errWarpPinMismatch
			log.Warnln("[Chain] WARP translation relay endpoint pin mismatch through %s (attempt %d/%d); re-enrolling", warpViaLabel(route), attempt, warpMasqueMaxEnrolments)
		}
	}
	return nil, lastErr
}

func registerWarpMasqueVia(ctx context.Context, via string) (*warpMasqueEnrolment, error) {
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
	proxy, peerPublicKey, err := warpMasqueProxy(
		privateDER,
		peer.PublicKey,
		addresses.V4,
		addresses.V6,
	)
	if err != nil {
		return nil, err
	}
	// The PATCH response may omit id/token; the registration's own
	// pair stays authoritative either way.
	return &warpMasqueEnrolment{
		result:             &warpResult{Proxy: proxy, ID: account.ID, Token: account.Token},
		privateKey:         privateKey,
		peerPublicKey:      peerPublicKey,
		enrolledEndpointIP: splitHost(peer.Endpoint.V4),
	}, nil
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

// warpMasqueProxy builds the relay proxy map at the default h2
// MASQUE endpoint. The endpoint enrolment returns is the
// WireGuard anycast endpoint (…:2408) and must never become the
// MASQUE dial target: combined20 preferred it and the relay
// dialled a WireGuard port over TCP, pin-mismatching every time
// (combined21 Bug 2). Only the pin probe may move the server, and
// only to a candidate whose presented key matched the pin.
func warpMasqueProxy(privateDER []byte, peerPublicKey, v4, v6 string) (map[string]any, *ecdsa.PublicKey, error) {
	if _, err := x509.ParseECPrivateKey(privateDER); err != nil {
		return nil, nil, errors.New("cloudflare api: invalid masque private key")
	}
	peerKey, err := base64.StdEncoding.DecodeString(stripPemKey(peerPublicKey))
	if err != nil {
		return nil, nil, errors.New("cloudflare api: invalid masque peer public key")
	}
	parsed, err := x509.ParsePKIXPublicKey(peerKey)
	if err != nil {
		return nil, nil, errors.New("cloudflare api: invalid masque peer public key")
	}
	peerECDSA, ok := parsed.(*ecdsa.PublicKey)
	if !ok || peerECDSA.Curve != elliptic.P256() {
		return nil, nil, errors.New("cloudflare api: masque peer key is not P-256")
	}
	if v4 == "" && v6 == "" {
		return nil, nil, errors.New("cloudflare api: missing interface address")
	}
	proxy := map[string]any{
		"name":        WarpRelayName,
		"type":        "masque",
		"server":      warpMasqueServer,
		"port":        warpMasquePort,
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
	return proxy, peerECDSA, nil
}

type warpPinOutcome int

const (
	warpPinOK warpPinOutcome = iota
	warpPinMismatch
	warpPinInconclusive
)

// warpMasqueCandidates lists the endpoints the pin probe tries, in
// order: the known h2 endpoint first, then the enrolment shard's
// own address on :443, then the sibling anycast addresses the
// 2026-12-23 simulation also exercised. A candidate is adopted
// only when its presented key equals the pin, so listing an
// address that turns out not to serve MASQUE h2 is harmless —
// its key simply will not match.
func warpMasqueCandidates(enrolledEndpointIP string) []string {
	candidates := []string{warpMasqueServer}
	if ip := strings.TrimSpace(enrolledEndpointIP); ip != "" {
		if _, err := netip.ParseAddr(ip); err == nil {
			candidates = append(candidates, ip)
		}
	}
	candidates = append(candidates, "162.159.198.1", "162.159.192.1")
	seen := map[string]bool{}
	unique := candidates[:0]
	for _, candidate := range candidates {
		if !seen[candidate] {
			seen[candidate] = true
			unique = append(unique, candidate)
		}
	}
	return unique
}

// warpProbeDial dials address through the named entry proxy (or
// DIRECT). A var so tests can point the probe at local TLS
// servers; production dials through the running config exactly
// like the relay itself will.
var warpProbeDial = func(ctx context.Context, via, address string) (net.Conn, error) {
	if via == "" || via == "DIRECT" {
		return dialer.DialContext(ctx, "tcp", address)
	}
	return toolProxyDial(ctx, via, address)
}

// probeWarpMasquePin TLS-dials each candidate through the entry
// and compares the presented certificate key with the pinned peer
// key — the same check the masque outbound performs on every
// relay connection, done once at registration so a credential
// that cannot pin through this entry is never persisted.
func probeWarpMasquePin(ctx context.Context, via string, enrolment *warpMasqueEnrolment) (string, warpPinOutcome) {
	cert, err := warpProbeClientCert(enrolment.privateKey)
	if err != nil {
		return "", warpPinInconclusive
	}
	sawMismatch := false
	for _, candidate := range warpMasqueCandidates(enrolment.enrolledEndpointIP) {
		if ctx.Err() != nil {
			break
		}
		matched, definitive := probeWarpCandidate(ctx, via, candidate, cert, enrolment.peerPublicKey)
		if matched {
			return candidate, warpPinOK
		}
		if definitive {
			sawMismatch = true
		}
	}
	if sawMismatch {
		return "", warpPinMismatch
	}
	return "", warpPinInconclusive
}

// probeWarpCandidate reports (pinMatched, definitive): definitive
// means the endpoint presented a certificate whose key is not the
// pin — proof this candidate cannot serve this credential.
// Dial/TLS failures without a presented key are inconclusive.
func probeWarpCandidate(ctx context.Context, via, server string, cert tls.Certificate, peerPublicKey *ecdsa.PublicKey) (bool, bool) {
	probeCtx, cancel := context.WithTimeout(ctx, 5*time.Second)
	defer cancel()
	conn, err := warpProbeDial(probeCtx, via, net.JoinHostPort(server, "443"))
	if err != nil {
		return false, false
	}
	defer func() { _ = conn.Close() }()
	var presented *ecdsa.PublicKey
	tlsConfig := &tls.Config{
		Certificates:       []tls.Certificate{cert},
		ServerName:         warpMasqueSNI,
		NextProtos:         []string{"h2"},
		InsecureSkipVerify: true, // the pin below is the authentication
		VerifyPeerCertificate: func(rawCerts [][]byte, _ [][]*x509.Certificate) error {
			if len(rawCerts) == 0 {
				return nil
			}
			if leaf, err := x509.ParseCertificate(rawCerts[0]); err == nil {
				if key, ok := leaf.PublicKey.(*ecdsa.PublicKey); ok {
					presented = key
				}
			}
			return nil
		},
	}
	tlsConn := tls.Client(conn, tlsConfig)
	if err := tlsConn.HandshakeContext(probeCtx); err != nil {
		// The endpoint may abort after seeing our client
		// certificate; a presented key still decides the pin.
		if presented != nil {
			return presented.Equal(peerPublicKey), true
		}
		return false, false
	}
	_ = tlsConn.Close()
	if presented == nil {
		return false, false
	}
	return presented.Equal(peerPublicKey), true
}

// warpProbeClientCert self-signs the enrolled key the way the
// masque outbound does (transport/masque.GenerateCert), so the
// probe presents the same client identity as the real relay.
func warpProbeClientCert(privateKey *ecdsa.PrivateKey) (tls.Certificate, error) {
	der, err := x509.CreateCertificate(rand.Reader, &x509.Certificate{
		SerialNumber: big.NewInt(0),
		NotBefore:    time.Now(),
		NotAfter:     time.Now().Add(24 * time.Hour),
	}, &x509.Certificate{}, &privateKey.PublicKey, privateKey)
	if err != nil {
		return tls.Certificate{}, err
	}
	return tls.Certificate{
		Certificate: [][]byte{der},
		PrivateKey:  privateKey,
	}, nil
}

func HandleRegisterWarpMasque(via string) string {
	// Up to warpMasqueMaxEnrolments enrolments, each followed by
	// a pin probe through the entry.
	ctx, cancel := context.WithTimeout(context.Background(), 100*time.Second)
	defer cancel()
	result, err := registerWarpMasque(ctx, via)
	if err != nil {
		result = &warpResult{Error: err.Error()}
	}
	data, _ := json.Marshal(result)
	return string(data)
}
