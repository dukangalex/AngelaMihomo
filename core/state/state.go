package state

import (
	"net/netip"
	"time"
)

var DefaultIpv4Address = "198.51.100.1/30"
var DefaultDnsAddress = "198.51.100.2"
var DefaultIpv6Address = "fdfe:dcba:9876::1/126"

type AndroidVpnOptions struct {
	Enable                bool           `json:"enable"`
	Port                  int            `json:"port"`
	AccessControl         *AccessControl `json:"accessControl"`
	AllowBypass           bool           `json:"allowBypass"`
	SystemProxy           bool           `json:"systemProxy"`
	BypassDomain          []string       `json:"bypassDomain"`
	RouteAddress          []netip.Prefix `json:"routeAddress"`
	RouteMode             string         `json:"routeMode"`
	IncludePackage        []string       `json:"includePackage"`
	ExcludePackage        []string       `json:"excludePackage"`
	Ipv4Address           string         `json:"ipv4Address"`
	Ipv6Address           string         `json:"ipv6Address"`
	DnsServerAddress      string         `json:"dnsServerAddress"`
	DozeSuspend           bool           `json:"dozeSuspend"`
	DisableIcmpForwarding bool           `json:"disableIcmpForwarding"`
	Mtu                   uint32         `json:"mtu"`
	// T628: TUN listener construction parameters. The Android
	// VpnService builder ignores these; they ride along so the
	// app can fingerprint the full set of parameters the running
	// TUN was built with and skip the VPN rebuild when a config
	// apply changes none of them.
	TunDevice              string   `json:"tunDevice"`
	TunStack               string   `json:"tunStack"`
	TunDnsMode             string   `json:"tunDnsMode"`
	CongestionController   string   `json:"congestionController"`
	EndpointIndependentNat bool     `json:"endpointIndependentNat"`
	RouteExcludeAddress    []string `json:"routeExcludeAddress"`
	IncludeAndroidUser     []int    `json:"includeAndroidUser"`
}

type AccessControl struct {
	Enable     bool     `json:"enable"`
	Mode       string   `json:"mode"`
	AcceptList []string `json:"acceptList"`
	RejectList []string `json:"rejectList"`
}

type AndroidVpnRawOptions struct {
	Enable        bool           `json:"enable"`
	AccessControl *AccessControl `json:"accessControl"`
	AllowBypass   bool           `json:"allowBypass"`
	SystemProxy   bool           `json:"systemProxy"`
	RouteMode     string         `json:"routeMode"`
	DozeSuspend   bool           `json:"dozeSuspend"`
	QuickResponse bool           `json:"quickResponse"`
}

type TrafficStatsOptions struct {
	Enable        bool `json:"enable"`
	Detail        bool `json:"detail"`
	RetentionDays int  `json:"retention-days"`
	TzOffset      int  `json:"tz-offset"`
}

func DefaultTrafficStatsOptions() TrafficStatsOptions {
	_, offset := time.Now().Zone()
	return TrafficStatsOptions{
		Enable:        false,
		Detail:        true,
		RetentionDays: 7,
		TzOffset:      offset / 60,
	}
}

type State struct {
	VpnProps            AndroidVpnRawOptions `json:"vpn-props"`
	CurrentProfileName  string               `json:"current-profile-name"`
	OnlyStatisticsProxy bool                 `json:"only-statistics-proxy"`
	BypassDomain        []string             `json:"bypass-domain"`
	TrafficStats        TrafficStatsOptions  `json:"traffic-stats"`
	// Node health history + smart takeover (Bettbox v1.20.5
	// mechanism): recording master switch, takeover switch,
	// per-network history separation, sensitivity level name
	// (lazy/balanced/active) and the current network identity
	// key (opaque, app-derived; empty when unknown).
	DelayHistory     bool   `json:"delay-history"`
	SmartPick        bool   `json:"smart-pick"`
	SmartNetwork     bool   `json:"smart-network"`
	SmartSensitivity string `json:"smart-sensitivity"`
	NetworkKey       string `json:"network-key"`
}

var CurrentState = &State{
	OnlyStatisticsProxy: false,
	CurrentProfileName:  "",
	TrafficStats:        DefaultTrafficStatsOptions(),
}

func GetDnsServerAddress() string {
	return DefaultDnsAddress
}
