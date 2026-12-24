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
	// The pinned peer key authenticates the endpoint
	// (PrepareTlsConfig skips name verification), but the SNI
	// still decides WHERE the dial lands when the entry is a
	// Cloudflare-Workers front: the edge routes by SNI to the
	// matching zone, so www.cloudflare.com presented the www
	// zone certificate and consumer-masque presented the
	// *.cloudflareclient.com zone certificate — never the
	// MASQUE door — and the pin mismatched on every dial
	// (combined23 local simulation through a real CF front,
	// 2026-12-23: door SPKI eb591b36… direct, www zone cert
	// with www SNI, cloudflareclient zone cert with consumer
	// SNI, handshake failure with no SNI). Only the door
	// certificate's own SAN, masque.cloudflareclient.com,
	// lands on the door through a CF front. Through a
	// non-CF ws entry the same name is DPI-closed and no SNI
	// reaches the door, so the probe tries both shapes and
	// the winning (endpoint, SNI) pair is what the relay
	// dials with — path memory, not one fixed SNI.
	warpMasqueSNI = "masque.cloudflareclient.com"
	// warpMasqueNoSNI is the explicit no-SNI sentinel written
	// into the relay proxy map; the masque outbound maps it
	// to an empty ServerName (an empty sni field would fall
	// back to the consumer-masque default instead).
	warpMasqueNoSNI = "-"
	// WarpRelayName is the relay node's display name; it carries the
	// 中转 marker so the connections page shows the three-hop shape
	// honestly instead of hiding the middle hop.
	WarpRelayName = "WARP中转"
)

// warpMasqueEnrolment is one registered relay credential plus the
// material the pin probe needs. enrolledEndpointIP is the peer
// endpoint enrolment returned — a WireGuard anycast address
// (…:2408), never a MASQUE dial target (combined21 Bug 2; the
// probe no longer tries it on :443 either — it pin-matches but
// answers h2 CONNECT-IP with 400, 2026-12-23 rig evidence).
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
// blocking the chain on probe infrastructure — but flagged
// PinVerified=false, and the app must not persist it
// (combined22: an inconclusive credential written to disk
// pin-mismatched on every later launch with no feedback loop).
// Definitive mismatch after every enrolment is an error, so the
// app does not persist a dead credential bound to this entry and
// the next apply retries fresh.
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
		server, sni, outcome := probeWarpMasquePin(ctx, route, enrolment)
		switch outcome {
		case warpPinOK:
			enrolment.result.Proxy["server"] = server
			enrolment.result.Proxy["sni"] = sni
			enrolment.result.Proxy["port"] = warpMasquePort
			enrolment.result.PinVerified = true
			log.Infoln("[Chain] WARP translation relay registered via %s, endpoint pin verified through entry (attempt %d)", warpViaLabel(route), attempt)
			return enrolment.result, nil
		case warpPinInconclusive:
			// Session use only: PinVerified stays false so the
			// app does not persist an unverified credential.
			log.Infoln("[Chain] WARP translation relay registered via %s, endpoint pin probe inconclusive; using default endpoint for this session only, not persisted", warpViaLabel(route))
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

// warpMasquePrimaryCandidates is the known h2 endpoint only.
// The pin probe must never adopt an address that pin-matches
// but does not serve CONNECT-IP over h2: desktop-rig evidence
// (2026-12-23) showed 162.159.198.1 (the h3 endpoint),
// 162.159.192.1 and the enrolment-returned WireGuard address
// all present the pinned key yet answer every h2 CONNECT-IP
// with 400, and the IPv6 endpoint EOFs — adopting any of them
// hands out a relay that can never dial. The sampled /24
// neighbours below are the same anycast pool as .2 and do
// serve h2, so they stay as the shard-hunting fallback.
func warpMasquePrimaryCandidates() []string {
	return []string{warpMasqueServer}
}

// warpMasqueSampledCandidates spreads a bounded sample across
// 162.159.198.0/24 (combined22). The anycast shard a ws entry's
// egress lands on varies by destination address inside the
// prefix, so when every primary candidate pin-mismatches, a
// neighbouring address in the same /24 may land on the pinned
// shard. The sample is deterministic and bounded (18 addresses,
// probed with bounded concurrency); adoption still requires an
// exact pin match through the entry, so a sampled address that
// serves something else is simply never adopted.
func warpMasqueSampledCandidates() []string {
	hosts := []byte{3, 4, 5, 6, 7, 8, 9, 10, 12, 16, 24, 32, 48, 64, 96, 128, 192, 254}
	candidates := make([]string, 0, len(hosts))
	for _, host := range hosts {
		candidates = append(candidates, netip.AddrFrom4([4]byte{162, 159, 198, host}).String())
	}
	return candidates
}

func dedupeWarpCandidates(candidates []string) []string {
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

// Probe bounds (combined22): candidates are dialled with bounded
// concurrency under one overall budget per enrolment, so the
// expanded candidate set cannot stretch registration unboundedly
// (worst case ~18s of probing inside the 100s handler budget,
// across at most warpMasqueMaxEnrolments enrolments).
const (
	warpProbeConcurrency = 8
	warpProbeBudget      = 18 * time.Second
	warpProbeDialTimeout = 4 * time.Second
)

type warpProbeResult struct {
	candidate  string
	matched    bool
	definitive bool
}

// probeWarpMasquePin TLS-dials candidate endpoints through the
// entry and compares the presented certificate keys with the
// pinned peer key — the same check the masque outbound performs
// on every relay connection, done once at registration so a
// credential that cannot pin through this entry is never
// persisted. Primary candidates are probed first (preference
// order decides among matches); only when none matches does
// the bounded 162.159.198.0/24 sample run, first match wins.
// warpMasqueSNIVariants is the probe's SNI order: the door
// SAN first (the only shape that lands on the door through a
// CF front), then explicit no-SNI (the shape that reaches the
// door through a DPI-ing ws entry). www/consumer names are
// never probed: through a CF front they are rerouted to zone
// certificates by construction, and through other entries
// they are fingerprint-closed — neither can pin.
var warpMasqueSNIVariants = []string{warpMasqueSNI, warpMasqueNoSNI}

func probeWarpMasquePin(ctx context.Context, via string, enrolment *warpMasqueEnrolment) (string, string, warpPinOutcome) {
	cert, err := warpProbeClientCert(enrolment.privateKey)
	if err != nil {
		return "", "", warpPinInconclusive
	}
	probeCtx, cancel := context.WithTimeout(ctx, warpProbeBudget)
	defer cancel()
	primary := warpMasquePrimaryCandidates()
	sampled := warpMasqueSampledCandidates()
	definitive := false
	// Primary endpoints under each SNI shape first, then the
	// bounded /24 sample under each shape, all inside the one
	// budget. The first (endpoint, SNI) pair that pins wins
	// and is remembered in the relay proxy map.
	for _, round := range []struct {
		candidates     []string
		firstMatchWins bool
	}{
		{primary, false},
		{sampled, true},
	} {
		for _, sni := range warpMasqueSNIVariants {
			server, roundDefinitive := probeWarpCandidates(probeCtx, via, round.candidates, sni, cert, enrolment.peerPublicKey, round.firstMatchWins)
			if server != "" {
				return server, sni, warpPinOK
			}
			definitive = definitive || roundDefinitive
			if probeCtx.Err() != nil {
				break
			}
		}
	}
	if definitive {
		return "", "", warpPinMismatch
	}
	return "", "", warpPinInconclusive
}

// probeWarpCandidates dials candidates with bounded concurrency.
// With firstMatchWins=false every candidate is awaited and the
// earliest candidate in list order that matched is returned;
// with true the first match cancels the rest. The second return
// reports whether any candidate definitively pin-mismatched.
func probeWarpCandidates(ctx context.Context, via string, candidates []string, sni string, cert tls.Certificate, peerPublicKey *ecdsa.PublicKey, firstMatchWins bool) (string, bool) {
	probeCtx, cancel := context.WithCancel(ctx)
	defer cancel()
	// Capture the dial seam once, here: on an early match this
	// function returns while slower probe goroutines are still
	// unwinding under the cancelled context, and those goroutines
	// must not read the package var after the caller (or a test's
	// cleanup restoring the seam) has moved on — that read/write
	// pair raced under the race detector (PR #336 regression,
	// 2026-12-24).
	dial := warpProbeDial
	results := make(chan warpProbeResult, len(candidates))
	sem := make(chan struct{}, warpProbeConcurrency)
	for _, candidate := range candidates {
		go func(candidate string) {
			select {
			case sem <- struct{}{}:
			case <-probeCtx.Done():
				results <- warpProbeResult{candidate: candidate}
				return
			}
			defer func() { <-sem }()
			matched, definitive := probeWarpCandidate(probeCtx, dial, via, candidate, sni, cert, peerPublicKey)
			results <- warpProbeResult{candidate: candidate, matched: matched, definitive: definitive}
		}(candidate)
	}
	resolved := map[string]warpProbeResult{}
	sawDefinitive := false
	for range candidates {
		result := <-results
		if result.matched && firstMatchWins {
			return result.candidate, true
		}
		resolved[result.candidate] = result
		if result.definitive {
			sawDefinitive = true
		}
		// Preference order without waiting on blackholed
		// lower-preference candidates: once every candidate
		// ahead of a match has resolved, that match is final.
		for _, candidate := range candidates {
			probe, ok := resolved[candidate]
			if !ok {
				break
			}
			if probe.matched {
				return candidate, true
			}
		}
	}
	return "", sawDefinitive
}

// probeWarpCandidate reports (pinMatched, definitive): definitive
// means the endpoint presented certificates and none carried the
// pinned key — proof this candidate cannot serve this
// credential. Dial/TLS failures without presented certificates
// are inconclusive.
//
// The match rule is leaf-or-any: the pin matches when ANY
// presented certificate (leaf first) carries the pinned key.
// This is exactly the kernel masque outbound's rule
// (transport/masque PrepareTlsConfig, combined22) — probe and
// runtime must agree, or a credential the probe verified dies
// at runtime (and vice versa). With name/chain verification
// skipped, any-match is as strong as leaf-match: presenting
// the pinned key anywhere in the chain requires its private
// key to complete the handshake.
// warpPresentedClass classifies a presented leaf for pin
// diagnostics: the door's own certificate (SAN
// masque.cloudflareclient.com) with a different key is a
// shard/key mismatch; any other certificate means the dial
// was rerouted by SNI/edge routing and re-enrolling cannot
// fix it — only the SNI shape can. Counts only, never the
// certificate contents, reach the log.
func warpPresentedClass(leaf *x509.Certificate) string {
	if leaf == nil {
		return "none"
	}
	for _, name := range leaf.DNSNames {
		if name == warpMasqueSNI {
			return "door"
		}
	}
	return "rerouted"
}

func probeWarpCandidate(ctx context.Context, dial func(context.Context, string, string) (net.Conn, error), via, server, sni string, cert tls.Certificate, peerPublicKey *ecdsa.PublicKey) (bool, bool) {
	probeCtx, cancel := context.WithTimeout(ctx, warpProbeDialTimeout)
	defer cancel()
	conn, err := dial(probeCtx, via, net.JoinHostPort(server, "443"))
	if err != nil {
		return false, false
	}
	defer func() { _ = conn.Close() }()
	presentedAny := false
	presentedMatch := false
	presentedClass := "none"
	serverName := sni
	if sni == warpMasqueNoSNI {
		serverName = ""
	}
	tlsConfig := &tls.Config{
		Certificates:       []tls.Certificate{cert},
		ServerName:         serverName,
		NextProtos:         []string{"h2"},
		InsecureSkipVerify: true, // the pin below is the authentication
		VerifyPeerCertificate: func(rawCerts [][]byte, _ [][]*x509.Certificate) error {
			for i, raw := range rawCerts {
				presentedAny = true
				if presented, err := x509.ParseCertificate(raw); err == nil {
					if i == 0 {
						presentedClass = warpPresentedClass(presented)
					}
					if key, ok := presented.PublicKey.(*ecdsa.PublicKey); ok && key.Equal(peerPublicKey) {
						presentedMatch = true
					}
				}
			}
			return nil
		},
	}
	tlsConn := tls.Client(conn, tlsConfig)
	if err := tlsConn.HandshakeContext(probeCtx); err != nil {
		// The endpoint may abort after seeing our client
		// certificate; presented certificates still decide.
		if presentedAny {
			if !presentedMatch {
				log.Debugln("[Chain] WARP relay pin probe %s sni-shape=%s presented=%s (no pin match)", server, warpSNIShape(sni), presentedClass)
			}
			return presentedMatch, true
		}
		return false, false
	}
	_ = tlsConn.Close()
	if !presentedAny {
		return false, false
	}
	if !presentedMatch {
		log.Debugln("[Chain] WARP relay pin probe %s sni-shape=%s presented=%s (no pin match)", server, warpSNIShape(sni), presentedClass)
	}
	return presentedMatch, true
}

// warpProbeClientCert self-signs the enrolled key the way the
// masque outbound does (transport/masque.GenerateCert), so the
// probe presents the same client identity as the real relay.
// warpSNIShape names an SNI variant for logs without
// printing anything entry-specific.
func warpSNIShape(sni string) string {
	if sni == warpMasqueNoSNI {
		return "none"
	}
	return "door-san"
}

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
