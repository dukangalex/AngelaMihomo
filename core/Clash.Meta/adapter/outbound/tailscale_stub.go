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

	AdvertiseTags []string `proxy:"advertise-tags,omitempty"`

	AcceptRoutes           *bool  `proxy:"accept-routes,omitempty"`
	ExitNode               string `proxy:"exit-node,omitempty"`
	ExitNodeAllowLANAccess *bool  `proxy:"exit-node-allow-lan-access,omitempty"`
	FrontMode              string `proxy:"front-mode,omitempty"`
	AuthKeySavedAt         int64  `proxy:"auth-key-saved-at,omitempty"`
}

func NewTailscale(option TailscaleOption) (*Tailscale, error) {
	return nil, fmt.Errorf("tailscale support is disabled by \"no_tailscale\" build tag or not include \"with_gvisor\" build tag")
}

// TailscalePeer mirrors the full build's peer surface so callers
// compile unchanged in lite builds.
type TailscalePeer struct {
	ID                string
	Name              string
	DNSName           string
	IPs               []string
	OS                string
	Online            bool
	ExitNodeOption    bool
	ExitRoutesGranted bool
	ExitNode          bool
	PrimaryRoutes     []string
	Path              string
	RelayRegion       string
	LastSeen          string
	KeyExpiry         string
	RxBytes           int64
	TxBytes           int64
}

// TailscaleStatus mirrors the full build's status surface so
// callers compile unchanged in lite builds.
type TailscaleStatus struct {
	State               string
	Account             string
	SelfName            string
	SelfDNSName         string
	SelfKeyExpiry       string
	SelfIPs             []string
	MagicDNSSuffix      string
	ExitNodes           []string
	CurrentExitNode     string
	Peers               []TailscalePeer
	RxBytes             int64
	TxBytes             int64
	AuthURL             string
	AuthKeyPresent      bool
	FrontProxy          string
	FrontMode           string
	FrontPath           string
	Health              []string
	SelfOnline          bool
	LastDialFailClass   string
	LastDialFailErr     string
	LastDialFailAt      string
	AuthKeyRetired      bool
	PeersStale          bool
	RelayUnreachable    bool
	LastExitDialOKAt    string
	LastExitDialFailAt  string
	ExitDialFailStreak  int
	ExitDialOKCount     int64
	ExitDialFailCount   int64
	LastExitProbeOKAt   string
	LastExitRxGrowthAt  string
	LastExitProbeFailAt string
	ExitProbeOKCount    int64
	ExitProbeFailCount  int64
	ExitProofInherited  bool
	ExitUDPProven       bool
}

// TailscalePingResult mirrors the full build's ping surface.
type TailscalePingResult struct {
	LatencyMs      float64
	Endpoint       string
	DERPRegionID   int
	DERPRegionCode string
	PeerRelay      string
	Error          string
}

func (t *Tailscale) Status(ctx context.Context) (*TailscaleStatus, error) {
	return nil, fmt.Errorf("tailscale support is disabled in this build")
}

func (t *Tailscale) ExitEvidence(ctx context.Context) bool { return false }

func (t *Tailscale) Logout(ctx context.Context) error {
	return fmt.Errorf("tailscale support is disabled in this build")
}

func (t *Tailscale) Ping(ctx context.Context, ip string) (*TailscalePingResult, error) {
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
