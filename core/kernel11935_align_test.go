package main

import "testing"

// Mihomo v1.19.35 dns.fake-ip-disable-mapping: the patch
// pipeline (posture enforcement + rule-set sanitize) must
// preserve the value from whichever side authored the DNS
// section — the profile's own dns, or the app override
// settings forwarded as the `dns` patch parameter.

const fakeIpDisableMappingProfile = `
proxies:
  - {name: NodeA, type: ss, server: node.example.com, port: 8388, cipher: aes-256-gcm, password: x}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
dns:
  enable: true
  enhanced-mode: fake-ip
  fake-ip-disable-mapping: true
  fake-ip-filter: ['rule-set:undefined-set', '+.lan']
  nameserver: ['https://dns.google/dns-query']
  default-nameserver: ['https://223.5.5.5/dns-query#DIRECT']
  proxy-server-nameserver: ['https://223.5.5.5/dns-query#DIRECT']
rules:
  - MATCH,Main
`

func TestFakeIPDisableMappingProfilePreserved(t *testing.T) {
	raw := parsePatchProfile(t, fakeIpDisableMappingProfile)
	if !raw.DNS.FakeIPDisableMapping {
		t.Fatal("profile fake-ip-disable-mapping must parse as true")
	}
	if _, err := applyPatch(raw, patchParams(t, `{}`)); err != nil {
		t.Fatal(err)
	}
	if !raw.DNS.FakeIPDisableMapping {
		t.Error("posture/sanitize must preserve profile fake-ip-disable-mapping")
	}
	// The dangling rule-set filter entry is sanitized away;
	// the mapping flag is not collateral damage.
	for _, entry := range raw.DNS.FakeIPFilter {
		if entry == "rule-set:undefined-set" {
			t.Error("dangling fake-ip-filter rule-set entry must be dropped")
		}
	}
}

func TestFakeIPDisableMappingAppOverridePreserved(t *testing.T) {
	raw := parsePatchProfile(t, fakeIpDisableMappingProfile)
	params := patchParams(t, `{
		"override-dns": true,
		"dns": {
			"enable": true,
			"enhanced-mode": "fake-ip",
			"fake-ip-disable-mapping": true,
			"nameserver": ["https://dns.google/dns-query"],
			"default-nameserver": ["https://223.5.5.5/dns-query#DIRECT"],
			"proxy-server-nameserver": ["https://223.5.5.5/dns-query#DIRECT"]
		}
	}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	if !raw.DNS.FakeIPDisableMapping {
		t.Error("app override fake-ip-disable-mapping=true must survive patchDns")
	}
}

func TestFakeIPDisableMappingAppOverrideFalseWins(t *testing.T) {
	// The app toggle is the user's explicit setting: with
	// override on, its false replaces the profile's true
	// (the converter skeleton also emits explicit false).
	raw := parsePatchProfile(t, fakeIpDisableMappingProfile)
	params := patchParams(t, `{
		"override-dns": true,
		"dns": {
			"enable": true,
			"enhanced-mode": "fake-ip",
			"fake-ip-disable-mapping": false,
			"nameserver": ["https://dns.google/dns-query"],
			"default-nameserver": ["https://223.5.5.5/dns-query#DIRECT"],
			"proxy-server-nameserver": ["https://223.5.5.5/dns-query#DIRECT"]
		}
	}`)
	if _, err := applyPatch(raw, params); err != nil {
		t.Fatal(err)
	}
	if raw.DNS.FakeIPDisableMapping {
		t.Error("app override fake-ip-disable-mapping=false must win over profile true")
	}
}
