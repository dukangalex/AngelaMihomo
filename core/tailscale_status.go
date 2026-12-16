package main

import (
	"context"
	"encoding/json"
	"time"

	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

// handleGetTailscaleStatus backs the settings page's plain
// connected / not-connected line for the built-in Tailscale
// entry. It finds the running tailscale outbound (the injected
// one, or a profile-authored one — either is the device's
// tailnet connection), starts it if this is the first use
// (first login happens here), and reports the backend state.
//
// The wait is bounded: a first login on a slow network gets
// 25 seconds, then the answer is a plain timeout the UI can
// show, never a hang. The payload carries no credentials.
func handleGetTailscaleStatus() string {
	type payload struct {
		Present         bool     `json:"present"`
		State           string   `json:"state,omitempty"`
		SelfIPs         []string `json:"self-ips,omitempty"`
		MagicDNSSuffix  string   `json:"magic-dns-suffix,omitempty"`
		ExitNodes       []string `json:"exit-nodes,omitempty"`
		CurrentExitNode string   `json:"current-exit-node,omitempty"`
		AuthURL         string   `json:"auth-url,omitempty"`
		Error           string   `json:"error,omitempty"`
	}
	encode := func(p payload) string {
		data, _ := json.Marshal(p)
		return string(data)
	}

	ts := findTailscaleOutbound()
	if ts == nil {
		return encode(payload{Present: false})
	}

	ctx, cancel := context.WithTimeout(context.Background(), 25*time.Second)
	defer cancel()
	status, err := ts.Status(ctx)
	if err != nil {
		if ctx.Err() != nil {
			return encode(payload{
				Present: true,
				State:   "Timeout",
				Error:   "timed out waiting for Tailscale to connect; check the network and the auth key, then try again",
			})
		}
		return encode(payload{Present: true, State: "Error", Error: err.Error()})
	}
	return encode(payload{
		Present:         true,
		State:           status.State,
		SelfIPs:         status.SelfIPs,
		MagicDNSSuffix:  status.MagicDNSSuffix,
		ExitNodes:       status.ExitNodes,
		CurrentExitNode: status.CurrentExitNode,
		AuthURL:         status.AuthURL,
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
