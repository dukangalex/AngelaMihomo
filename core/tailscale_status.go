package main

import (
	"context"
	"encoding/json"
	"strings"
	"time"

	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

// tailscalePeerPayload is one peer in the status payload. The
// boolean and counter fields always serialize (false and 0 are
// real answers the device list renders), the rest omit when empty.
type tailscalePeerPayload struct {
	ID             string   `json:"id,omitempty"`
	Name           string   `json:"name,omitempty"`
	DNSName        string   `json:"dns-name,omitempty"`
	IPs            []string `json:"ips,omitempty"`
	OS             string   `json:"os,omitempty"`
	Online         bool     `json:"online"`
	ExitNodeOption bool     `json:"exit-node-option"`
	ExitNode       bool     `json:"exit-node"`
	PrimaryRoutes  []string `json:"primary-routes,omitempty"`
	LastSeen       string   `json:"last-seen,omitempty"`
	KeyExpiry      string   `json:"key-expiry,omitempty"`
	RxBytes        int64    `json:"rx-bytes"`
	TxBytes        int64    `json:"tx-bytes"`
}

type tailscaleStatusPayload struct {
	Present         bool                   `json:"present"`
	State           string                 `json:"state,omitempty"`
	Account         string                 `json:"account,omitempty"`
	SelfName        string                 `json:"self-name,omitempty"`
	SelfDNSName     string                 `json:"self-dns-name,omitempty"`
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
	Health          []string               `json:"health,omitempty"`
	Error           string                 `json:"error,omitempty"`
}

func encodeTailscalePayload(payload any) string {
	data, _ := json.Marshal(payload)
	return string(data)
}

// tailscalePayloadFromStatus is the pure status → JSON payload
// shape mapping; the handler only adds present/error framing.
func tailscalePayloadFromStatus(status *outbound.TailscaleStatus) tailscaleStatusPayload {
	payload := tailscaleStatusPayload{
		Present:         true,
		State:           status.State,
		Account:         status.Account,
		SelfName:        status.SelfName,
		SelfDNSName:     status.SelfDNSName,
		SelfIPs:         status.SelfIPs,
		MagicDNSSuffix:  status.MagicDNSSuffix,
		ExitNodes:       status.ExitNodes,
		CurrentExitNode: status.CurrentExitNode,
		RxBytes:         status.RxBytes,
		TxBytes:         status.TxBytes,
		AuthURL:         status.AuthURL,
		AuthKeyPresent:  status.AuthKeyPresent,
		FrontProxy:      status.FrontProxy,
		Health:          status.Health,
	}
	for _, peer := range status.Peers {
		payload.Peers = append(payload.Peers, tailscalePeerPayload{
			ID:             peer.ID,
			Name:           peer.Name,
			DNSName:        peer.DNSName,
			IPs:            peer.IPs,
			OS:             peer.OS,
			Online:         peer.Online,
			ExitNodeOption: peer.ExitNodeOption,
			ExitNode:       peer.ExitNode,
			PrimaryRoutes:  peer.PrimaryRoutes,
			LastSeen:       peer.LastSeen,
			KeyExpiry:      peer.KeyExpiry,
			RxBytes:        peer.RxBytes,
			TxBytes:        peer.TxBytes,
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
	return encodeTailscalePayload(tailscalePayloadFromStatus(status))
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
