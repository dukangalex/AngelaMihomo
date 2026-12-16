//go:build !with_gvisor || no_tailscale

package outbound

import (
	"context"
	"fmt"
)

type Tailscale struct {
	*Base
}

type TailscaleOption struct {
	BasicOption
	Name       string `proxy:"name"`
	Hostname   string `proxy:"hostname,omitempty"`
	AuthKey    string `proxy:"auth-key,omitempty"`
	ControlURL string `proxy:"control-url,omitempty"`
	StateDir   string `proxy:"state-dir,omitempty"`
	Ephemeral  bool   `proxy:"ephemeral,omitempty"`
	UDP        bool   `proxy:"udp,omitempty"`

	AcceptRoutes           *bool  `proxy:"accept-routes,omitempty"`
	ExitNode               string `proxy:"exit-node,omitempty"`
	ExitNodeAllowLANAccess *bool  `proxy:"exit-node-allow-lan-access,omitempty"`
}

func NewTailscale(option TailscaleOption) (*Tailscale, error) {
	return nil, fmt.Errorf("tailscale support is disabled by \"no_tailscale\" build tag or not include \"with_gvisor\" build tag")
}

// TailscaleStatus mirrors the full build's status surface so
// callers compile unchanged in lite builds.
type TailscaleStatus struct {
	State           string
	SelfIPs         []string
	MagicDNSSuffix  string
	ExitNodes       []string
	CurrentExitNode string
	AuthURL         string
}

func (t *Tailscale) Status(ctx context.Context) (*TailscaleStatus, error) {
	return nil, fmt.Errorf("tailscale support is disabled in this build")
}

// AsTailscale mirrors the full build's unwrap helper.
func AsTailscale(adapter any) *Tailscale {
	for adapter != nil {
		if ts, ok := adapter.(*Tailscale); ok {
			return ts
		}
		wrapper, ok := adapter.(*autoCloseProxyAdapter)
		if !ok {
			return nil
		}
		adapter = wrapper.ProxyAdapter
	}
	return nil
}
