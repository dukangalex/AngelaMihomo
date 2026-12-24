package main

import (
	"context"
	"encoding/json"
	"slices"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/mihomo/tunnel/statistic"
)

// tailscalePeerPayload is one peer in the status payload. The
// boolean and counter fields always serialize (false and 0 are
// real answers the device list renders), the rest omit when empty.
type tailscalePeerPayload struct {
	ID                string   `json:"id,omitempty"`
	Name              string   `json:"name,omitempty"`
	DNSName           string   `json:"dns-name,omitempty"`
	IPs               []string `json:"ips,omitempty"`
	OS                string   `json:"os,omitempty"`
	Online            bool     `json:"online"`
	ExitNodeOption    bool     `json:"exit-node-option"`
	ExitRoutesGranted bool     `json:"exit-routes-granted"`
	ExitNode          bool     `json:"exit-node"`
	PrimaryRoutes     []string `json:"primary-routes,omitempty"`
	Path              string   `json:"path,omitempty"`
	RelayRegion       string   `json:"relay-region,omitempty"`
	LastSeen          string   `json:"last-seen,omitempty"`
	KeyExpiry         string   `json:"key-expiry,omitempty"`
	RxBytes           int64    `json:"rx-bytes"`
	TxBytes           int64    `json:"tx-bytes"`
}

type tailscaleStatusPayload struct {
	Present         bool                   `json:"present"`
	State           string                 `json:"state,omitempty"`
	Account         string                 `json:"account,omitempty"`
	SelfName        string                 `json:"self-name,omitempty"`
	SelfDNSName     string                 `json:"self-dns-name,omitempty"`
	SelfKeyExpiry   string                 `json:"self-key-expiry,omitempty"`
	SelfIPs         []string               `json:"self-ips,omitempty"`
	MagicDNSSuffix  string                 `json:"magic-dns-suffix,omitempty"`
	ExitNodes       []string               `json:"exit-nodes,omitempty"`
	CurrentExitNode string                 `json:"current-exit-node,omitempty"`
	Peers           []tailscalePeerPayload `json:"peers,omitempty"`
	RxBytes         int64                  `json:"rx-bytes,omitempty"`
	TxBytes         int64                  `json:"tx-bytes,omitempty"`
	AuthURL         string                 `json:"auth-url,omitempty"`
	AuthKeyPresent  bool                   `json:"auth-key-present"`
	FrontProxy      string                 `json:"front-proxy,omitempty"`
	// FrontMode is the configured front mode (direct-first
	// / auto / direct / proxy); FrontPath is the leg that
	// last landed a system dial (direct / proxy), empty
	// until one lands.
	FrontMode string   `json:"front-mode,omitempty"`
	FrontPath string   `json:"front-path,omitempty"`
	Health    []string `json:"health,omitempty"`
	// SelfOnline always serializes: false is the signal that
	// Running is only a cached netmap, not a connection.
	SelfOnline bool `json:"self-online"`
	// AuthKeyRetired: saved key is spent and withheld.
	AuthKeyRetired bool `json:"auth-key-retired"`
	// PeersStale: peer list is the last real digest.
	PeersStale bool `json:"peers-stale"`
	// ExitCarrying: the hidden exit selector currently
	// points at the tailscale outbound itself, so MATCH
	// traffic really rides the exit node. This — not the
	// saved setting — is what "exit active" may claim.
	ExitCarrying bool `json:"exit-carrying"`
	// RelayUnreachable: home relay (DERP) health warning —
	// the exit must not be reported active while it holds.
	RelayUnreachable bool `json:"relay-unreachable"`
	// Exit data-plane evidence: last landed / failed
	// internet dial through the exit, failure streak, totals.
	LastExitDialOKAt    string `json:"last-exit-dial-ok-at,omitempty"`
	LastExitDialFailAt  string `json:"last-exit-dial-fail-at,omitempty"`
	ExitDialFailStreak  int    `json:"exit-dial-fail-streak"`
	ExitDialOKCount     int64  `json:"exit-dial-ok-count"`
	ExitDialFailCount   int64  `json:"exit-dial-fail-count"`
	LastExitProbeOKAt   string `json:"last-exit-probe-ok-at,omitempty"`
	LastExitRxGrowthAt  string `json:"last-exit-rx-growth-at,omitempty"`
	LastExitProbeFailAt string `json:"last-exit-probe-fail-at,omitempty"`
	ExitProbeOKCount    int64  `json:"exit-probe-ok-count"`
	ExitProbeFailCount  int64  `json:"exit-probe-fail-count"`
	LastDialFailClass   string `json:"last-dial-fail-class,omitempty"`
	LastDialFailErr     string `json:"last-dial-fail-error,omitempty"`
	LastDialFailAt      string `json:"last-dial-fail-at,omitempty"`
	Error               string `json:"error,omitempty"`
}

func encodeTailscalePayload(payload any) string {
	data, _ := json.Marshal(payload)
	return string(data)
}

// tailscalePayloadFromStatus is the pure status → JSON payload
// shape mapping; the handler only adds present/error framing.
func tailscalePayloadFromStatus(status *outbound.TailscaleStatus) tailscaleStatusPayload {
	payload := tailscaleStatusPayload{
		Present:             true,
		State:               status.State,
		Account:             status.Account,
		SelfName:            status.SelfName,
		SelfDNSName:         status.SelfDNSName,
		SelfKeyExpiry:       status.SelfKeyExpiry,
		SelfIPs:             status.SelfIPs,
		MagicDNSSuffix:      status.MagicDNSSuffix,
		ExitNodes:           status.ExitNodes,
		CurrentExitNode:     status.CurrentExitNode,
		RxBytes:             status.RxBytes,
		TxBytes:             status.TxBytes,
		AuthURL:             status.AuthURL,
		AuthKeyPresent:      status.AuthKeyPresent,
		FrontProxy:          status.FrontProxy,
		FrontMode:           status.FrontMode,
		FrontPath:           status.FrontPath,
		Health:              status.Health,
		SelfOnline:          status.SelfOnline,
		AuthKeyRetired:      status.AuthKeyRetired,
		PeersStale:          status.PeersStale,
		RelayUnreachable:    status.RelayUnreachable,
		LastExitDialOKAt:    status.LastExitDialOKAt,
		LastExitDialFailAt:  status.LastExitDialFailAt,
		ExitDialFailStreak:  status.ExitDialFailStreak,
		ExitDialOKCount:     status.ExitDialOKCount,
		ExitDialFailCount:   status.ExitDialFailCount,
		LastExitProbeOKAt:   status.LastExitProbeOKAt,
		LastExitRxGrowthAt:  status.LastExitRxGrowthAt,
		LastExitProbeFailAt: status.LastExitProbeFailAt,
		ExitProbeOKCount:    status.ExitProbeOKCount,
		ExitProbeFailCount:  status.ExitProbeFailCount,
		LastDialFailClass:   status.LastDialFailClass,
		LastDialFailErr:     status.LastDialFailErr,
		LastDialFailAt:      status.LastDialFailAt,
	}
	for _, peer := range status.Peers {
		payload.Peers = append(payload.Peers, tailscalePeerPayload{
			ID:                peer.ID,
			Name:              peer.Name,
			DNSName:           peer.DNSName,
			IPs:               peer.IPs,
			OS:                peer.OS,
			Online:            peer.Online,
			ExitNodeOption:    peer.ExitNodeOption,
			ExitRoutesGranted: peer.ExitRoutesGranted,
			ExitNode:          peer.ExitNode,
			PrimaryRoutes:     peer.PrimaryRoutes,
			Path:              peer.Path,
			RelayRegion:       peer.RelayRegion,
			LastSeen:          peer.LastSeen,
			KeyExpiry:         peer.KeyExpiry,
			RxBytes:           peer.RxBytes,
			TxBytes:           peer.TxBytes,
		})
	}
	return payload
}

// handleGetTailscaleStatus backs the settings page's plain
// connected / not-connected line and the status detail page
// (account, traffic, this device, peer list) for the built-in
// Tailscale entry. It finds the running tailscale outbound (the
// injected one, or a profile-authored one — either is the
// device's tailnet connection), starts it if this is the first
// use (first login happens here), and reports the backend state.
//
// The wait is bounded: a first login on a slow network gets
// 25 seconds, then the answer is a plain timeout the UI can
// show, never a hang. The payload carries no credentials.
func handleGetTailscaleStatus() string {
	ensureTailscaleExitDriver()
	ts := findTailscaleOutbound()
	if ts == nil {
		return encodeTailscalePayload(tailscaleStatusPayload{Present: false})
	}

	ctx, cancel := context.WithTimeout(context.Background(), 25*time.Second)
	defer cancel()
	status, err := ts.Status(ctx)
	if err != nil {
		if ctx.Err() != nil {
			return encodeTailscalePayload(tailscaleStatusPayload{
				Present: true,
				State:   "Timeout",
				Error:   "timed out waiting for Tailscale to connect; check the network and the auth key, then try again",
			})
		}
		return encodeTailscalePayload(tailscaleStatusPayload{Present: true, State: "Error", Error: err.Error()})
	}
	payload := tailscalePayloadFromStatus(status)
	payload.ExitCarrying = tailscaleExitCarrying()
	return encodeTailscalePayload(payload)
}

// handleLogoutTailscale signs this device out of the tailnet.
// The answer is always {ok, error} JSON so the UI can show the
// plain failure instead of a dead button.
func handleLogoutTailscale() string {
	type payload struct {
		OK    bool   `json:"ok"`
		Error string `json:"error,omitempty"`
	}
	ts := findTailscaleOutbound()
	if ts == nil {
		return encodeTailscalePayload(payload{Error: "tailscale outbound not present"})
	}
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	if err := ts.Logout(ctx); err != nil {
		return encodeTailscalePayload(payload{Error: err.Error()})
	}
	return encodeTailscalePayload(payload{OK: true})
}

// parseTailscalePingIP accepts the action's string payload in
// either shape the app sends: the bare tailnet IP, or a JSON
// object carrying it as {"ip": "..."}.
func parseTailscalePingIP(data string) string {
	data = strings.TrimSpace(data)
	if strings.HasPrefix(data, "{") {
		var params struct {
			IP string `json:"ip"`
		}
		if err := json.Unmarshal([]byte(data), &params); err == nil {
			return strings.TrimSpace(params.IP)
		}
		return ""
	}
	return data
}

// handlePingTailscalePeer sends one disco ping to a peer's
// tailnet IP (the action's string payload, see
// parseTailscalePingIP) and answers {ok, latency-ms, endpoint,
// derp-region, derp-region-id, peer-relay, error}: endpoint set
// means a direct path, derp-region / peer-relay name the relay
// the ping actually rode.
func handlePingTailscalePeer(data string) string {
	type payload struct {
		OK           bool    `json:"ok"`
		LatencyMs    float64 `json:"latency-ms,omitempty"`
		Endpoint     string  `json:"endpoint,omitempty"`
		DERPRegion   string  `json:"derp-region,omitempty"`
		DERPRegionID int     `json:"derp-region-id,omitempty"`
		PeerRelay    string  `json:"peer-relay,omitempty"`
		Error        string  `json:"error,omitempty"`
	}
	ip := parseTailscalePingIP(data)
	if ip == "" {
		return encodeTailscalePayload(payload{Error: "missing peer IP"})
	}
	ts := findTailscaleOutbound()
	if ts == nil {
		return encodeTailscalePayload(payload{Error: "tailscale outbound not present"})
	}
	ctx, cancel := context.WithTimeout(context.Background(), 15*time.Second)
	defer cancel()
	result, err := ts.Ping(ctx, ip)
	if err != nil {
		return encodeTailscalePayload(payload{Error: err.Error()})
	}
	return encodeTailscalePayload(payload{
		OK:           result.Error == "",
		LatencyMs:    result.LatencyMs,
		Endpoint:     result.Endpoint,
		DERPRegion:   result.DERPRegionCode,
		DERPRegionID: result.DERPRegionID,
		PeerRelay:    result.PeerRelay,
		Error:        result.Error,
	})
}

// findTailscaleOutbound locates the running tailscale outbound,
// whether the built-in entry injected it or a profile authored
// it (including through a proxy provider).
func findTailscaleOutbound() *outbound.Tailscale {
	find := func(proxy C.Proxy) *outbound.Tailscale {
		if proxy.Type() != C.Tailscale {
			return nil
		}
		return outbound.AsTailscale(proxy.Adapter())
	}
	for _, proxy := range tunnel.Proxies() {
		if ts := find(proxy); ts != nil {
			return ts
		}
	}
	for _, provider := range tunnel.Providers() {
		for _, proxy := range provider.Proxies() {
			if ts := find(proxy); ts != nil {
				return ts
			}
		}
	}
	return nil
}

func tailscaleOutboundPresent() bool {
	return findTailscaleOutbound() != nil
}

// --- exit selector driver ---
//
// The hidden exit group is a plain selector; this driver is
// its only writer. Every tick it reads the outbound's
// carrying evidence (backend state plus fresh data-plane
// proof — a landed dial or probe; see ExitEvidence) and
// points the selector at the tailscale outbound while
// that holds, at the profile MATCH target otherwise. This
// replaces the old fallback health probe, which picked the
// proxy while logged out and never flipped back after a
// real login (2026-12-17). State evidence cannot strand
// traffic on the wrong side: login, logout, peer loss and
// exit-peer-offline all show up in the same read.

var tailscaleExitDriverOnce sync.Once

func ensureTailscaleExitDriver() {
	tailscaleExitDriverOnce.Do(func() {
		go func() {
			// Adaptive cadence: 2s only while an exit
			// selector exists to drive; 60s otherwise so a
			// profile without Tailscale does not wake the
			// CPU 43,200 times a day (battery: 阻止休眠).
			timer := time.NewTimer(2 * time.Second)
			defer timer.Stop()
			for range timer.C {
				if driveTailscaleExitSelector() {
					timer.Reset(2 * time.Second)
				} else {
					timer.Reset(60 * time.Second)
				}
			}
		}()
	})
}

// tailscaleExitGroup finds the hidden exit selector: a
// hidden select group whose members include the tailscale
// outbound. Returns the selector, its group name, the
// outbound name and the fallback (proxy-side) member name.
func tailscaleExitGroup() (*outboundgroup.Selector, string, string, string) {
	ts := findTailscaleOutbound()
	if ts == nil {
		return nil, "", "", ""
	}
	for name, proxy := range tunnel.Proxies() {
		adapterProxy, ok := proxy.(*adapter.Proxy)
		if !ok {
			continue
		}
		selector, ok := adapterProxy.ProxyAdapter.(*outboundgroup.Selector)
		if !ok || !selector.Hidden() {
			continue
		}
		members := selector.Proxies()
		if len(members) != 2 {
			continue
		}
		names := []string{members[0].Name(), members[1].Name()}
		if names[0] == ts.Name() {
			return selector, name, ts.Name(), names[1]
		}
		if names[1] == ts.Name() {
			return selector, name, ts.Name(), names[0]
		}
	}
	return nil, "", "", ""
}

func tailscaleExitCarrying() bool {
	selector, _, outboundName, _ := tailscaleExitGroup()
	return selector != nil && selector.Now() == outboundName
}

// staleExitConnection reports whether a tracked connection
// rode the exit selector on the side the selector just left:
// flipping to the exit strands connections dialed through the
// fallback (they keep the chain path for their whole life —
// long-lived app connections showed the app's own chain next
// to exit paths on a real device, 2026-12-20), and flipping
// back strands connections dialed through the exit. Closing
// exactly those makes apps redial through the new side;
// connections that never touched the selector (tailnet, LAN,
// internal node dials) are untouched.
func staleExitConnection(chain []string, selectorName, outboundName string, toExit bool) bool {
	if !slices.Contains(chain, selectorName) {
		return false
	}
	viaExit := slices.Contains(chain, outboundName)
	return viaExit != toExit
}

func closeStaleExitConnections(selectorName, outboundName string, toExit bool) int {
	closed := 0
	statistic.DefaultManager.Range(func(c statistic.Tracker) bool {
		if staleExitConnection([]string(c.Info().Chain), selectorName, outboundName, toExit) {
			_ = c.Close()
			closed++
		}
		return true
	})
	return closed
}

// driveTailscaleExitSelector reports whether an exit
// selector exists (active cadence) or not (idle cadence).
func driveTailscaleExitSelector() bool {
	selector, selectorName, outboundName, fallbackName := tailscaleExitGroup()
	if selector == nil {
		return false
	}
	ts := findTailscaleOutbound()
	if ts == nil {
		return false
	}
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	evidence := ts.ExitEvidence(ctx)
	cancel()
	want := fallbackName
	if evidence {
		want = outboundName
	}
	if selector.Now() == want {
		return true
	}
	if err := selector.Set(want); err != nil {
		log.Warnln("[Tailscale] exit selector flip failed: %v", err)
		return true
	}
	closed := closeStaleExitConnections(selectorName, outboundName, evidence)
	if evidence {
		log.Infoln("[Tailscale] exit evidence holds; MATCH traffic now rides the exit node (%d stale proxy-side connections closed)", closed)
	} else {
		log.Infoln("[Tailscale] exit evidence gone; MATCH traffic back on proxy routing (%d stale exit-side connections closed)", closed)
	}
	return true
}
