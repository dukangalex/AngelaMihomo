//go:build with_gvisor && !no_tailscale

package outbound

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"regexp"
	"runtime"
	"sort"
	"strings"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/component/ca"
	"github.com/metacubex/mihomo/component/dialer"
	"github.com/metacubex/mihomo/component/iface/anet"
	"github.com/metacubex/mihomo/component/resolver"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/dns"
	"github.com/metacubex/mihomo/log"

	D "github.com/miekg/dns"
	"github.com/samber/lo"
	ts "tailscale.com"
	"tailscale.com/envknob"
	"tailscale.com/hostinfo"
	"tailscale.com/ipn"
	"tailscale.com/ipn/ipnstate"
	"tailscale.com/net/netmon"
	"tailscale.com/net/tsaddr"
	"tailscale.com/tailcfg"
	"tailscale.com/tsnet"
)

type Tailscale struct {
	*Base
	server      *tsnet.Server
	dnsResolver *dns.Resolver
	option      TailscaleOption
	ctx         context.Context
	cancel      context.CancelFunc
	startOnce   sync.Once
	startErr    error

	backendInitOnce sync.Once
	backendInitCh   chan struct{}
	backendInitErr  error

	serverStarted bool

	unregisterDNSResolver func()

	// Browser-login surface (FlClash flow): the control plane's
	// BrowseToURL from the IPN bus, kept until login finishes.
	// It is a one-time login link for this device; never logged.
	authMu  sync.Mutex
	authURL string

	// Login-request discipline (2026-12-17 real-device
	// livelock): every status poll used to call
	// StartLoginInteractive, and each call cancels the
	// in-flight control-plane registration
	// (controlclient.Auto.Login cancels the auth context).
	// Polls arrive every 1-3s from several pages, so a
	// registration slower than the poll interval — the norm
	// from inside China, direct or via a front proxy — was
	// cancelled and restarted forever: no login link, and
	// the saved auth key never finished signing in either.
	// Requests are therefore throttled, and a saved auth
	// key gets the first window to itself.
	loginMu          sync.Mutex
	startedAt        time.Time
	lastLoginRequest time.Time

	// Last system-dial failure, shape only (class / error
	// class / time): the diagnostic that tells a fake
	// Running (cached netmap, control plane never reached)
	// apart from a real connection in the status payload
	// and the log, without naming any address.
	dialMu            sync.Mutex
	lastDialFailClass string
	lastDialFailErr   string
	lastDialFailAt    time.Time

	// Front path evidence: which leg ("direct" or "proxy")
	// last landed a system dial. In direct-first mode this
	// is the only honest answer to "which way is the
	// control plane actually going"; the configured mode
	// alone cannot say. Empty until a dial lands.
	lastFrontPath   string
	lastFrontPathAt time.Time

	// directDialer is the plain device-socket dialer for
	// the direct leg (interface / routing-mark / IP-version
	// options applied, no dialer-proxy). The embedded
	// Base dialer remains the configured path: the proxy
	// leg when a dialer-proxy is set, plain otherwise.
	directDialer C.Dialer

	// Auth-key retirement (FlClash form): once a key has
	// signed in, failed, or the user logs out, its hash is
	// recorded in the state dir and the key is never offered
	// again, so a revoked key cannot block browser login and
	// logout cannot be undone by the saved key re-registering.
	keyMu          sync.Mutex
	authKeyRetired bool

	// Last non-empty status digest, for empty-frame
	// protection: a Running read with zero peers must not
	// blank a peer list that was real seconds ago.
	digestMu     sync.Mutex
	lastDigest   *TailscaleStatus
	lastDigestAt time.Time

	// Exit data-plane evidence: real internet dials through
	// the netstack (exit node path) and how they landed.
	// Selector/peer state alone proved nothing on a real
	// device (2026-12-17: "exit active", rx 0 B, home relay
	// unreachable) — only a landed dial or received bytes
	// may back an "exit active" claim.
	exitDialMu         sync.Mutex
	lastExitDialOKAt   time.Time
	lastExitDialFailAt time.Time
	exitDialFailStreak int
	exitDialOKCount    int64
	exitDialFailCount  int64
	// Exit route families actually granted (AllowedIPs /0
	// per family), learned from status reads. A single-family
	// exit must never be dialed in the other family: those
	// attempts cannot land by construction and used to
	// pollute the failure streak (real device 2026-12-25).
	exitFamiliesKnown bool
	exitV4            bool
	exitV6            bool
	// Last UDP payload received through the exit (real
	// traffic or the UDP probe). QUIC (UDP/443) is only
	// allowed through the exit while this is fresh;
	// otherwise it is rejected so apps fall back to TCP
	// instead of black-holing on an unproven UDP path.
	lastExitUDPPayloadAt time.Time

	// Exit carrying gate: MATCH traffic may ride the exit
	// only on fresh data-plane proof (a landed dial or a
	// landed probe, see exitGate). Peer-online + relay
	// health alone flipped the selector in, mass dial
	// timeouts flipped it back out, and a blind 2-minute
	// cooldown retry repeated the cycle with the user's
	// real traffic as the probe (real device 2026-12-17:
	// evidence holds/gone twice in five minutes, ~26 dial
	// timeouts, rx trickling from control traffic only).
	exitGateMu sync.Mutex
	exitGate   exitGate

	// Reuse refcount: a config re-apply with identical
	// identity returns this same instance (same-identity
	// no-restart); each returned wrapper's Close drops one
	// ref and only the last really closes the backend.
	refsMu      sync.Mutex
	refs        int
	closed      bool
	fingerprint string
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
	// FrontMode is how tsnet's own control/DERP dials reach
	// their server: "direct-first" races a direct dial
	// against the dialer-proxy (direct starts at once, the
	// proxy joins after 800ms or on direct failure, first
	// to land wins); "auto" and "proxy" ride the
	// dialer-proxy only; "direct" dials direct only.
	// Empty keeps the legacy profile-authored semantics
	// exactly: dialer-proxy set means proxy only, unset
	// means direct only. The app's built-in entry always
	// sets it (core/tailscale_patch.go).
	FrontMode string `proxy:"front-mode,omitempty"`
	// AuthKeySavedAt is when the user last saved the key
	// (unix ms, app-side). A save newer than a retirement
	// un-retires the key: re-pasting is an explicit act.
	AuthKeySavedAt int64 `proxy:"auth-key-saved-at,omitempty"`
}

func init() {
	hostinfo.RegisterHostinfoNewHook(func(hi *tailcfg.Hostinfo) {
		versionDotTxt := strings.TrimSpace(ts.VersionDotTxt)
		hi.IPNVersion = fmt.Sprintf("%s-%s-%s", versionDotTxt, C.MihomoName, C.Version)
	})
	envknob.SetNoLogsNoSupport()
	if runtime.GOOS == "android" { // Android SDK 30 no longer permits Go's net.Interfaces to work (Issue 2293)
		netmon.RegisterInterfaceGetter(func() (nif []netmon.Interface, err error) {
			log.Debugln("[Tailscale] InterfaceGetter: start, IsForceAnet: %v", anet.IsForceAnet())
			ifaces, err := anet.Interfaces()
			if err != nil {
				log.Warnln("[Tailscale] anet.Interfaces failed: %v", err)
				return nil, err
			}
			for _, iff := range ifaces {
				addrs, err := anet.InterfaceAddrsByInterface(&iff)
				if err != nil {
					log.Warnln("[Tailscale] anet.InterfaceAddrsByInterface(%v) failed: %v", iff.Name, err)
					continue
				}
				nif = append(nif, netmon.Interface{
					Interface: &net.Interface{
						Index:        iff.Index,
						MTU:          iff.MTU,
						Name:         iff.Name,
						HardwareAddr: iff.HardwareAddr,
						Flags:        iff.Flags,
					},
					AltAddrs: addrs,
				})
			}

			log.Debugln("[Tailscale] InterfaceGetter: %v", lo.Map(nif, func(item netmon.Interface, index int) string {
				var addrs any
				addrs, err := item.Addrs()
				if err != nil {
					addrs = err
				}
				return fmt.Sprintf("{Name: %s, Addrs: %v, IsUp: %v, IsLoopback: %v}", item.Name, addrs, item.IsUp(), item.IsLoopback())
			}))
			return
		})
	}
}

func NewTailscale(option TailscaleOption) (*Tailscale, error) {
	if _, err := buildTailscaleMaskedPrefs(option); err != nil {
		return nil, err
	}
	for _, tag := range option.AdvertiseTags {
		if err := tailcfg.CheckTag(tag); err != nil {
			return nil, fmt.Errorf("invalid advertise-tags %q: %w", tag, err)
		}
	}
	if option.StateDir == "" {
		option.StateDir = "tailscale"
	}
	option.StateDir = C.Path.Resolve(option.StateDir)
	if !C.Path.IsSafePath(option.StateDir) {
		return nil, C.Path.ErrNotSafePath(option.StateDir)
	}

	// Same-identity no-restart: a re-apply whose tailscale
	// parameters are unchanged reuses the live backend
	// instead of rebuilding tsnet (which dropped the
	// connection and re-ran login on every unrelated
	// settings change). Identity is every field that shapes
	// the node; the auth key enters by hash only.
	fingerprint := tailscaleFingerprint(option)
	if existing := tailscaleLiveInstance(option.StateDir); existing != nil && existing.fingerprint == fingerprint {
		existing.refsMu.Lock()
		if !existing.closed {
			existing.refs++
			existing.refsMu.Unlock()
			log.Infoln("[Tailscale](%s) reusing live backend (same identity)", option.Name)
			return existing, nil
		}
		existing.refsMu.Unlock()
	}

	addr := option.ControlURL
	if addr == "" {
		addr = "tailscale"
	}
	ctx, cancel := context.WithCancel(context.Background())
	outbound := &Tailscale{
		Base: NewBase(BaseOption{
			Name:         option.Name,
			Addr:         addr,
			Type:         C.Tailscale,
			ProviderName: option.ProviderName,
			UDP:          option.UDP,
			Interface:    option.Interface,
			RoutingMark:  option.RoutingMark,
			Prefer:       option.IPVersion,
		}),
		option:        option,
		ctx:           ctx,
		cancel:        cancel,
		backendInitCh: make(chan struct{}),
		refs:          1,
		fingerprint:   fingerprint,
	}
	outbound.dialer = option.NewDialer(outbound.DialOptions())
	if option.DialerForAPI != nil {
		outbound.directDialer = option.DialerForAPI
	} else {
		outbound.directDialer = dialer.NewDialer(outbound.DialOptions()...)
	}
	outbound.server = &tsnet.Server{
		Dir:           option.StateDir,
		Hostname:      option.Hostname,
		AuthKey:       option.AuthKey,
		ControlURL:    option.ControlURL,
		Ephemeral:     option.Ephemeral,
		AdvertiseTags: option.AdvertiseTags,
		SystemDialer: func(ctx context.Context, network, address string) (net.Conn, error) {
			// Shape only: which class of infrastructure, which
			// port, via which front path, and whether it
			// landed. The address itself never enters the log;
			// the class is what tells the next real-device
			// report whether the control plane is reachable
			// at all (2026-12-17: a full failure log carried
			// zero control-plane lines).
			dialStart := time.Now()
			conn, path, err := outbound.systemDial(ctx, network, address)
			if err != nil {
				outbound.recordDialFailure(tailscaleDialClass(address), tailscaleErrClass(err), time.Now())
			} else if path != "" {
				// A lazy DERP conn reports path "" here; its
				// landing callback records the real leg.
				outbound.recordFrontPath(path, time.Now())
			}
			// front= is the configured proxy leg (or DIRECT);
			// path= is the leg that actually landed this
			// dial — direct, proxy, or pending for a lazy
			// relay conn still dialing past the caller's
			// budget. In direct-first mode the two differ
			// exactly when the race fell back.
			log.Infoln("[Tailscale](%s) system dial class=%s network=%s port=%s front=%s mode=%s path=%s ok=%v err=%s ms=%d",
				option.Name, tailscaleDialClass(address), network, tailscaleDialPort(address),
				tailscaleFrontLabel(option.DialerProxy), outbound.frontMode(),
				tailscaleFrontPathLabel(path, err), err == nil, tailscaleErrClass(err),
				time.Since(dialStart).Milliseconds())
			return conn, err
		},
		SystemPacketListener: func(ctx context.Context, network, address string) (net.PacketConn, error) {
			log.Debugln("[Tailscale](%s) SystemPacketListener: start listen %s %s", option.Name, network, address)
			var rAddrPort netip.AddrPort
			if strings.HasSuffix(network, "6") {
				rAddrPort = netip.AddrPortFrom(netip.IPv6Unspecified(), 0)
			} else {
				rAddrPort = netip.AddrPortFrom(netip.IPv4Unspecified(), 0)
			}
			// magicsock UDP must ride a device socket, never the
			// front proxy: a proxied packet listener cannot
			// form direct peer paths and netcheck reports
			// udp=false, forcing every exit flow onto DERP
			// (FlClash keeps UDP on the device socket too).
			// Control/DERP TCP still uses the front proxy via
			// SystemDialer above.
			pc, err := dialer.NewDialer(outbound.DialOptions()...).ListenPacket(ctx, network, address, rAddrPort)
			if err == nil {
				rcv, snd := enlargeTailscaleUDPBuffers(pc)
				// Shape only: requested vs kernel-granted
				// buffer sizes. The granted value is what
				// tells a real-device report whether the
				// OS cap (not the request) is the binding
				// constraint on burst absorption.
				log.Infoln("[Tailscale](%s) magicsock udp buffers network=%s requested=%d granted-rcv=%d granted-snd=%d",
					option.Name, network, tailscaleUDPBufferSize, rcv, snd)
			}
			log.Debugln("[Tailscale](%s) SystemPacketListener: finish listen %s %s, err: %v", option.Name, network, address, err)
			return pc, err
		},
		ExtraRootCAs: ca.GetCertPool(),
		LookupHook: func(ctx context.Context, host string) ([]netip.Addr, error) {
			ips, err := resolver.LookupIPWithResolver(ctx, host, resolver.ProxyServerHostResolver)
			log.Infoln("[Tailscale](%s) lookup class=%s answers=%d ok=%v err=%s",
				option.Name, tailscaleDialClass(host), len(ips), err == nil, tailscaleErrClass(err))
			return ips, err
		},
		UserLogf: func(format string, args ...any) {
			log.Infoln("[Tailscale](%s) %s", option.Name, redactTailscaleLogLine(fmt.Sprintf(format, args...)))
		},
		Logf: func(format string, args ...any) {
			// tsnet's internal log is the only place control
			// plane / registration failures are named, and it
			// used to land at debug level where the shipped
			// log never shows it — a full real-device failure
			// log carried no control-plane line at all
			// (2026-12-17). Surface the login/control/health
			// lines at info, redacted; the rest (magicsock,
			// netstack chatter) stays debug so the log does
			// not flood.
			line := fmt.Sprintf(format, args...)
			if tailscaleLogLineWorthSurfacing(line) {
				log.Infoln("[Tailscale](%s) %s", option.Name, redactTailscaleLogLine(line))
			} else {
				log.Debugln("[Tailscale](%s) %s", option.Name, redactTailscaleLogLine(line))
			}
		},
	}
	dnsTransport := tailscaleDNSTransport{tailscale: outbound}
	outbound.dnsResolver = dns.NewResolverFromClient(dnsTransport)
	outbound.unregisterDNSResolver = dns.RegisterTailscaleDnsClient(option.Name, dnsTransport)
	return outbound, nil
}

func tailscaleLiveInstance(dir string) *Tailscale {
	if v, ok := tailscaleLiveByStateDir.Load(dir); ok {
		if ts, ok := v.(*Tailscale); ok {
			return ts
		}
	}
	return nil
}

func tailscaleFingerprint(option TailscaleOption) string {
	boolPtr := func(b *bool) string {
		if b == nil {
			return "-"
		}
		if *b {
			return "1"
		}
		return "0"
	}
	keyHash := ""
	if k := strings.TrimSpace(option.AuthKey); k != "" {
		sum := sha256.Sum256([]byte(k))
		keyHash = hex.EncodeToString(sum[:])
	}
	parts := []string{
		option.Name, option.Hostname, keyHash, option.ControlURL,
		option.StateDir, fmt.Sprint(option.Ephemeral), fmt.Sprint(option.UDP),
		boolPtr(option.AcceptRoutes), option.ExitNode,
		boolPtr(option.ExitNodeAllowLANAccess),
		fmt.Sprint(option.AuthKeySavedAt),
		option.DialerProxy, option.FrontMode, option.Interface,
		fmt.Sprint(option.RoutingMark), fmt.Sprint(option.IPVersion),
	}
	sum := sha256.Sum256([]byte(strings.Join(parts, "\x00")))
	return hex.EncodeToString(sum[:])
}

// --- auth-key retirement ---

const tailscaleRetiredKeyFile = "angela-retired-auth-key.json"

type tailscaleRetiredKey struct {
	Hash      string `json:"hash"`
	RetiredAt int64  `json:"retired-at"` // unix ms
}

func tailscaleAuthKeyHash(key string) string {
	sum := sha256.Sum256([]byte(strings.TrimSpace(key)))
	return hex.EncodeToString(sum[:])
}

func readTailscaleRetiredKey(dir string) *tailscaleRetiredKey {
	data, err := os.ReadFile(filepath.Join(dir, tailscaleRetiredKeyFile))
	if err != nil {
		return nil
	}
	var rec tailscaleRetiredKey
	if json.Unmarshal(data, &rec) != nil || rec.Hash == "" {
		return nil
	}
	return &rec
}

// retireAuthKey records the saved key as spent. Idempotent;
// a no-op without a key. The key itself is never written,
// only its hash.
func (t *Tailscale) retireAuthKey(reason string) {
	key := strings.TrimSpace(t.option.AuthKey)
	if key == "" {
		return
	}
	t.keyMu.Lock()
	defer t.keyMu.Unlock()
	if t.authKeyRetired {
		return
	}
	rec := tailscaleRetiredKey{Hash: tailscaleAuthKeyHash(key), RetiredAt: time.Now().UnixMilli()}
	data, err := json.Marshal(rec)
	if err == nil {
		_ = os.MkdirAll(t.option.StateDir, 0o700)
		err = os.WriteFile(filepath.Join(t.option.StateDir, tailscaleRetiredKeyFile), data, 0o600)
	}
	if err != nil {
		log.Warnln("[Tailscale](%s) retire auth key failed: %v", t.option.Name, err)
		return
	}
	t.authKeyRetired = true
	log.Infoln("[Tailscale](%s) auth key retired (%s); it will not be offered again", t.option.Name, reason)
}

func (t *Tailscale) isAuthKeyRetired() bool {
	t.keyMu.Lock()
	defer t.keyMu.Unlock()
	return t.authKeyRetired
}

// applyAuthKeyRetirement runs before server.Start: a retired
// key is withheld from tsnet entirely. A user re-save newer
// than the retirement clears the record and the key is used.
func (t *Tailscale) applyAuthKeyRetirement() {
	key := strings.TrimSpace(t.option.AuthKey)
	if key == "" {
		return
	}
	rec := readTailscaleRetiredKey(t.option.StateDir)
	if rec == nil || rec.Hash != tailscaleAuthKeyHash(key) {
		return
	}
	if t.option.AuthKeySavedAt > rec.RetiredAt {
		_ = os.Remove(filepath.Join(t.option.StateDir, tailscaleRetiredKeyFile))
		log.Infoln("[Tailscale](%s) auth key re-saved after retirement; using it again", t.option.Name)
		return
	}
	t.keyMu.Lock()
	t.authKeyRetired = true
	t.keyMu.Unlock()
	t.server.AuthKey = ""
	log.Infoln("[Tailscale](%s) saved auth key is retired; withholding it, browser login remains available", t.option.Name)
}

// tailscaleStateDirLocks serialises backend start per state
// dir: the old owner is closed (drained) and the new one
// started under the same lock, so two tsnet servers never
// share a dir at once.
var tailscaleStateDirLocks sync.Map // string -> *sync.Mutex

func tailscaleStateDirLock(dir string) *sync.Mutex {
	m, _ := tailscaleStateDirLocks.LoadOrStore(dir, &sync.Mutex{})
	return m.(*sync.Mutex)
}

// tailscaleLiveByStateDir tracks the one live outbound per
// state directory. A profile re-apply builds a fresh outbound
// while the previous one may still be running (the core keeps
// replaced proxies alive for existing connections); two tsnet
// servers sharing one state dir race on tailscaled.state and
// the loser can write back a logged-out state. Starting a new
// instance therefore closes the previous owner of the same dir
// first — its connections are already draining to the new
// config, and the node identity lives in the state dir, not
// in the instance.
var tailscaleLiveByStateDir sync.Map // string -> *Tailscale

func (t *Tailscale) claimStateDir() {
	if previous, loaded := tailscaleLiveByStateDir.Swap(t.option.StateDir, t); loaded {
		if old, ok := previous.(*Tailscale); ok && old != t {
			// A different identity takes the dir: drain
			// the old backend fully (not one ref) before
			// the new one starts under the dir lock.
			t.inheritExitEvidence(old)
			old.forceClose()
		}
	}
}

// inheritExitEvidence carries fresh exit proof across a
// backend restart that keeps the same exit node. Changing
// the front path or another identity field rebuilds the
// outbound and its gate; discarding proof earned seconds
// earlier through the same exit left the exit unproven
// until a fresh probe landed, and when that probe raced
// peer-path re-establishment and timed out, the exit
// stayed off for minutes despite having just carried
// (real device 2026-12-25: probe landed, backend
// restarted 2s later on a settings change, next probes
// timed out, exit read "not effective" throughout).
// Only proof timestamps and the exit peer identity transfer —
// never probing/backoff state, so a stale proof still
// re-probes at once on the new backend, and the dial
// failure streak restarts at zero because old-front
// failures do not describe the new underlay. Carrying on
// inherited proof is still evidence-based: the proof is
// a landed connect through this exit within the same
// freshness window the gate always uses, and real dials
// plus the failure streak fall back at once if the new
// underlay does not actually carry.
func (t *Tailscale) inheritExitEvidence(old *Tailscale) {
	if t.option.ExitNode == "" || t.option.ExitNode != old.option.ExitNode {
		return
	}
	old.exitGateMu.Lock()
	gate := old.exitGate
	old.exitGateMu.Unlock()
	old.exitDialMu.Lock()
	lastDialOK := old.lastExitDialOKAt
	old.exitDialMu.Unlock()

	t.exitGateMu.Lock()
	t.exitGate.lastProbeOKAt = gate.lastProbeOKAt
	t.exitGate.lastRxGrowthAt = gate.lastRxGrowthAt
	t.exitGate.lastExitPeerID = gate.lastExitPeerID
	// Inherited proof is downgraded: it may keep traffic
	// riding while re-proving, but it is marked inherited
	// (UI: verifying, not active) and its freshness window
	// is halved in decide until this backend earns its own
	// landed dial/probe/rx proof.
	if !gate.lastProbeOKAt.IsZero() || !gate.lastRxGrowthAt.IsZero() || !lastDialOK.IsZero() {
		t.exitGate.inheritedProof = true
		// Downgrade ends when proof newer than the newest
		// inherited proof lands on this backend.
		inheritedAt := lastDialOK
		if gate.lastProbeOKAt.After(inheritedAt) {
			inheritedAt = gate.lastProbeOKAt
		}
		if gate.lastRxGrowthAt.After(inheritedAt) {
			inheritedAt = gate.lastRxGrowthAt
		}
		t.exitGate.inheritedAt = inheritedAt
	}
	// The rx counter itself restarts with the backend;
	// leave the baseline unset so the first sample
	// re-baselines instead of reading as a counter
	// reset that erases the inherited growth proof.
	t.exitGate.lastExitRx = 0
	t.exitGateMu.Unlock()
	t.exitDialMu.Lock()
	t.lastExitDialOKAt = lastDialOK
	t.exitDialMu.Unlock()
}

func (t *Tailscale) forceClose() {
	t.refsMu.Lock()
	t.refs = 0
	t.refsMu.Unlock()
	_ = t.Close()
}

func (t *Tailscale) releaseStateDir() {
	tailscaleLiveByStateDir.CompareAndDelete(t.option.StateDir, t)
}

// tailscaleStateEnrolled reports whether a tailscaled.state
// file holds an enrolled node identity, by key shape only:
// tsnet writes the state file on first start even when logged
// out (machine key, prefs), so "file exists and is non-empty"
// — the old migration trigger — is true for a device that has
// never logged in. That is exactly how the state heal failed
// on a real device (2026-12-17): earlier builds had already
// started tsnet in the new per-profile dir and written a
// logged-out state, so the migration saw a non-empty file and
// never copied the enrolled legacy state in. Enrolled means
// a current-profile pointer or a profile record is present.
// Values are never logged or returned.
func tailscaleStateEnrolled(stateFile string) bool {
	data, err := os.ReadFile(stateFile)
	if err != nil || len(data) == 0 {
		return false
	}
	var store map[string]json.RawMessage
	if err := json.Unmarshal(data, &store); err != nil {
		return false
	}
	for key, value := range store {
		text := strings.Trim(string(value), `"`)
		if key == "_current-profile" && len(text) > 0 {
			return true
		}
		if strings.HasPrefix(key, "profile-") && len(text) > 32 {
			return true
		}
	}
	return false
}

// migrateTailscaleStateDir heals a state-dir move: when the
// configured dir is not enrolled yet but a neighbouring dir
// is (the legacy global `tailscale/`, a per-profile subdir of
// it after the profile id drifted, or a sibling per-profile
// dir), copy the newest enrolled state in before tsnet
// starts, so an upgrade / profile change never drops a
// logged-in device back to NeedsLogin. Measured on a real
// device (2026-12-17): six different per-profile state dirs
// in one log, because the profile id is a creation timestamp
// that changes on re-import — node identity must not be
// keyed to it, and the heal must recognise enrolled state
// wherever earlier builds left it. An enrolled current dir
// is never touched; a logged-out current state is replaced
// only by an enrolled one. Counts only in the log — the
// state holds node keys.
func migrateTailscaleStateDir(dir string) {
	if tailscaleStateEnrolled(filepath.Join(dir, "tailscaled.state")) {
		return
	}
	parent := filepath.Dir(dir)
	candidateSet := map[string]bool{parent: true}
	for _, base := range []string{parent, dir} {
		if entries, err := os.ReadDir(base); err == nil {
			for _, entry := range entries {
				if entry.IsDir() {
					candidateSet[filepath.Join(base, entry.Name())] = true
				}
			}
		}
	}
	best := ""
	var bestTime time.Time
	enrolled := 0
	for candidate := range candidateSet {
		if candidate == dir {
			continue
		}
		stateFile := filepath.Join(candidate, "tailscaled.state")
		if !tailscaleStateEnrolled(stateFile) {
			continue
		}
		enrolled++
		info, err := os.Stat(stateFile)
		if err != nil {
			continue
		}
		if best == "" || info.ModTime().After(bestTime) {
			best, bestTime = candidate, info.ModTime()
		}
	}
	if best == "" {
		log.Infoln("[Tailscale] state heal: current dir not enrolled, no enrolled neighbour among %d candidates", len(candidateSet))
		return
	}
	if err := os.MkdirAll(dir, 0o700); err != nil {
		log.Warnln("[Tailscale] state migration failed: %v", err)
		return
	}
	copied := 0
	err := filepath.WalkDir(best, func(path string, entry os.DirEntry, err error) error {
		if err != nil {
			return err
		}
		rel, err := filepath.Rel(best, path)
		if err != nil || rel == "." {
			return err
		}
		// Per-profile dirs live under the legacy dir; copying
		// the legacy state must not drag them along. The same
		// holds when the enrolled state sits in a subdir of
		// the current dir: only its own files move up.
		if entry.IsDir() {
			if path != best {
				return filepath.SkipDir
			}
			return nil
		}
		if !entry.Type().IsRegular() {
			return nil
		}
		target := filepath.Join(dir, rel)
		if err := os.MkdirAll(filepath.Dir(target), 0o700); err != nil {
			return err
		}
		if err := copyTailscaleStateFile(path, target); err != nil {
			return err
		}
		copied++
		return nil
	})
	if err != nil {
		log.Warnln("[Tailscale] state migration failed: %v", err)
		return
	}
	log.Infoln("[Tailscale] state heal: migrated enrolled state into current state dir (%d files, %d enrolled candidates)", copied, enrolled)
}

func copyTailscaleStateFile(src, dst string) error {
	in, err := os.Open(src)
	if err != nil {
		return err
	}
	defer in.Close()
	out, err := os.OpenFile(dst, os.O_CREATE|os.O_TRUNC|os.O_WRONLY, 0o600)
	if err != nil {
		return err
	}
	if _, err := io.Copy(out, in); err != nil {
		out.Close()
		return err
	}
	return out.Close()
}

// isClosed reports whether Close has claimed the backend.
// start() checks it at each stage boundary: a stop that
// lands mid-start (config re-apply replacing this instance)
// must not leave start grinding through prefs/watcher setup
// while Close blocks on startOnce — that stall is the
// stop/reclaim jank. Close still waits for the Once (tsnet
// Server.Close must not run concurrently with Start), but
// the wait shrinks to the current stage.
func (t *Tailscale) isClosed() bool {
	t.refsMu.Lock()
	defer t.refsMu.Unlock()
	return t.closed
}

func (t *Tailscale) start() error {
	t.startOnce.Do(func() {
		t.loginMu.Lock()
		t.startedAt = time.Now()
		t.loginMu.Unlock()
		// Same-dir mutual exclusion with drain: hold the
		// dir lock across closing the previous owner,
		// migrating state, withholding a retired key and
		// starting tsnet, so no two backends ever write
		// the same state dir concurrently.
		dirLock := tailscaleStateDirLock(t.option.StateDir)
		dirLock.Lock()
		defer dirLock.Unlock()
		if t.isClosed() {
			// Stopped before we ever claimed the dir:
			// do not evict the live owner or start tsnet
			// for a backend nobody will use.
			t.startErr = errors.New("tailscale outbound closed")
			t.setBackendInitialized(t.startErr)
			return
		}
		t.claimStateDir()
		migrateTailscaleStateDir(t.option.StateDir)
		t.applyAuthKeyRetirement()
		if err := t.server.Start(); err != nil {
			t.startErr = err
			t.setBackendInitialized(err)
			return
		}
		t.serverStarted = true
		if t.isClosed() {
			// Stopped while tsnet was starting: skip prefs
			// and the watcher; Close (blocked on startOnce)
			// closes the server as soon as we return.
			t.startErr = errors.New("tailscale outbound closed")
			t.setBackendInitialized(t.startErr)
			return
		}
		ctx, cancel := context.WithTimeout(t.ctx, 30*time.Second)
		defer cancel()
		if err := t.applyPrefs(ctx); err != nil {
			t.startErr = err
			t.setBackendInitialized(err)
			return
		}
		go t.watchBackendState()
	})
	return t.startErr
}

func (t *Tailscale) ensureStarted(ctx context.Context) error {
	if err := t.start(); err != nil {
		return err
	}
	return t.waitBackendInitialized(ctx)
}

func (t *Tailscale) watchBackendState() {
	lc, err := t.server.LocalClient()
	if err != nil {
		t.setBackendInitialized(err)
		return
	}
	watcher, err := lc.WatchIPNBus(t.ctx, ipn.NotifyInitialState)
	if err != nil {
		t.setBackendInitialized(err)
		return
	}
	defer watcher.Close()

	backendInitialized := false
	exitNodeNeedsStatus := tailscaleExitNodeNeedsStatus(t.option)
	for {
		n, err := watcher.Next()
		if err != nil {
			t.setBackendInitialized(err)
			return
		}
		if n.BrowseToURL != nil && *n.BrowseToURL != "" {
			t.authMu.Lock()
			t.authURL = *n.BrowseToURL
			t.authMu.Unlock()
		}
		if n.LoginFinished != nil {
			t.authMu.Lock()
			t.authURL = ""
			t.authMu.Unlock()
			// Signed in (browser or key): the saved key
			// has done its job and is retired so it can
			// never re-register this device after a
			// logout or block a later browser login.
			t.retireAuthKey("signed in")
		}
		if n.State == nil {
			continue
		}

		if *n.State != ipn.NoState && !backendInitialized {
			t.setBackendInitialized(nil)
			backendInitialized = true
		}
		if exitNodeNeedsStatus && *n.State == ipn.Running {
			if err := t.applyExitNodePrefs(t.ctx); err != nil {
				// Peers may not be in the first netmap yet; keep
				// retrying on later bus notifications instead of
				// leaving MATCH routed at an exit-less outbound.
				log.Warnln("[Tailscale](%s) set exit node failed, will retry: %v", t.Name(), err)
			} else {
				exitNodeNeedsStatus = false
			}
		}
	}
}

func (t *Tailscale) setBackendInitialized(err error) {
	t.backendInitOnce.Do(func() {
		t.backendInitErr = err
		close(t.backendInitCh)
	})
}

func (t *Tailscale) waitBackendInitialized(ctx context.Context) error {
	select {
	case <-t.backendInitCh:
		return t.backendInitErr
	case <-ctx.Done():
		return ctx.Err()
	case <-t.ctx.Done():
		return t.ctx.Err()
	}
}

func (t *Tailscale) applyPrefs(ctx context.Context) error {
	mp, err := buildTailscaleMaskedPrefs(t.option)
	if err != nil {
		return err
	}
	if mp == nil {
		return nil
	}
	lc, err := t.server.LocalClient()
	if err != nil {
		return err
	}
	_, err = lc.EditPrefs(ctx, mp)
	return err
}

func (t *Tailscale) applyExitNodePrefs(ctx context.Context) error {
	ctx, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()

	lc, err := t.server.LocalClient()
	if err != nil {
		return err
	}
	status, err := lc.Status(ctx)
	if err != nil {
		return err
	}
	mp, err := buildExitNodeMaskedPrefs(status, t.option)
	if err != nil {
		return err
	}
	_, err = lc.EditPrefs(ctx, mp)
	return err
}

// buildExitNodeMaskedPrefs expresses the chosen exit node in
// prefs. The stable ID is the primary expression: SetExitNodeIP
// validates against PeerStatus.ExitNodeOption, which requires a
// dual-stack /0 pair (see peerCanExitNode), so a single-family
// approved exit node fails that check even though it can serve
// — and an IP expression also goes stale when the peer's
// tailnet address changes. SetExitNodeIP remains only as the
// fallback for a peer whose stable ID is not (yet) known. The
// losing expressions are explicitly cleared so a stale stored
// value cannot shadow the chosen one (a stored AutoExitNode
// takes precedence over both ID and IP).
func buildExitNodeMaskedPrefs(status *ipnstate.Status, option TailscaleOption) (*ipn.MaskedPrefs, error) {
	mp := &ipn.MaskedPrefs{
		ExitNodeIPSet:   true,
		ExitNodeIDSet:   true,
		AutoExitNodeSet: true,
	}
	if option.ExitNodeAllowLANAccess != nil {
		mp.ExitNodeAllowLANAccess = *option.ExitNodeAllowLANAccess
		mp.ExitNodeAllowLANAccessSet = true
	}
	if id, ok := resolveExitNodeID(status, option.ExitNode); ok {
		mp.ExitNodeID = id
		mp.ExitNodeIP = netip.Addr{}
		return mp, nil
	}
	if err := mp.SetExitNodeIP(option.ExitNode, status); err != nil {
		return nil, err
	}
	mp.ExitNodeID = ""
	return mp, nil
}

// exitSelectionDigest is the desensitized shape of the exit
// selection for the status log: whether prefs carry an exit
// node ID at all, and whether the backend currently reports a
// peer as the selected exit node. Booleans only — no names, no
// addresses. The pair tells "selection never landed in prefs"
// apart from "landed but not carrying", which the probe log
// alone cannot.
func exitSelectionDigest(prefs *ipn.Prefs, status *ipnstate.Status) (prefsIDSet, selected bool) {
	if prefs != nil && !prefs.ExitNodeID.IsZero() {
		prefsIDSet = true
	}
	if status != nil {
		for _, peer := range status.Peer {
			if peer != nil && peer.ExitNode {
				selected = true
				break
			}
		}
	}
	return prefsIDSet, selected
}

// resolveExitNodeID finds the stable ID of the peer named by the
// exit-node setting (MagicDNS name, host name, or tailnet IP)
// when that peer can serve as exit node.
func resolveExitNodeID(status *ipnstate.Status, want string) (tailcfg.StableNodeID, bool) {
	want = strings.TrimSuffix(strings.TrimSpace(want), ".")
	for _, peer := range status.Peer {
		if peer == nil || peer.ID == "" || !peerCanExitNode(peer) {
			continue
		}
		if strings.EqualFold(want, strings.TrimSuffix(peer.DNSName, ".")) ||
			strings.EqualFold(want, peer.HostName) {
			return peer.ID, true
		}
		for _, ip := range peer.TailscaleIPs {
			if want == ip.String() {
				return peer.ID, true
			}
		}
	}
	return "", false
}

func buildTailscaleMaskedPrefs(option TailscaleOption) (*ipn.MaskedPrefs, error) {
	var mp ipn.MaskedPrefs
	changed := false

	if option.AcceptRoutes != nil {
		mp.RouteAll = *option.AcceptRoutes
		mp.RouteAllSet = true
		changed = true
	}
	if option.ExitNode != "" {
		if autoExitNode, ok := ipn.ParseAutoExitNodeString(option.ExitNode); ok {
			mp.AutoExitNode = autoExitNode
			mp.AutoExitNodeSet = true
			changed = true
		}
	}
	if option.ExitNodeAllowLANAccess != nil && !tailscaleExitNodeNeedsStatus(option) {
		mp.ExitNodeAllowLANAccess = *option.ExitNodeAllowLANAccess
		mp.ExitNodeAllowLANAccessSet = true
		changed = true
	}
	if !changed {
		return nil, nil
	}
	return &mp, nil
}

func tailscaleExitNodeNeedsStatus(option TailscaleOption) bool {
	if option.ExitNode == "" {
		return false
	}
	_, ok := ipn.ParseAutoExitNodeString(option.ExitNode)
	return !ok
}

func (t *Tailscale) DialContext(ctx context.Context, metadata *C.Metadata) (_ C.Conn, err error) {
	// The tunnel hands every outbound a 5s TCP budget, but a
	// DERP-relayed exit path (front proxy + relay + exit peer)
	// routinely needs longer for DNS + SYN; measured on a real
	// device 2026-12-17 as mass "context deadline exceeded"
	// while the exit peer was online. Give the exit dial its
	// own floor budget; caller cancellation of the app side is
	// still honoured by the tunnel closing the conn.
	// 12s floor: a path that
	// cannot land a SYN in 12s is not carrying, and a
	// longer floor only stretches the black-hole window
	// (and delays the failure streak that falls back)
	// when the path dies mid-flight.
	// DNS-purpose dials keep the caller's budget: the DNS
	// exchange already times out at resolver.DNSTimeout, and
	// extending a v6 nameserver dial through an exit that
	// cannot carry v6 to a 12s floor only kept the dead dial
	// (and its warning) alive long after the v4 nameservers
	// in the same batch had answered and cancelled it
	// (PRE v1.20.4-chain.36-pre1). Failing inside the DNS
	// budget is what lets the batch fall back fast and the
	// internal gate arm its backoff.
	if metadata.InternalPurpose != "dns" {
		if deadline, ok := ctx.Deadline(); ok && time.Until(deadline) < 10*time.Second {
			var cancel context.CancelFunc
			ctx, cancel = context.WithTimeout(context.WithoutCancel(ctx), 12*time.Second)
			defer cancel()
		}
	}
	if err = t.ensureStarted(ctx); err != nil {
		return nil, err
	}
	netStack, err := t.server.Netstack(ctx)
	if err != nil {
		return nil, err
	}
	v4, v6 := t.server.TailscaleIPs()
	options := t.DialOptions()
	options = append(options, dialer.WithResolver(t.hybridResolver()))
	// Exit evidence is accounted per target, never per IP
	// attempt: tcp-concurrent / dual-stack racing dials
	// several addresses for one target and the losers fail
	// (or are cancelled) even when the target lands, and a
	// single-family exit fails the other family by
	// construction. Per-attempt accounting let those losers
	// build a failure streak >= 5 on a healthy exit, the
	// selector flipped out and killed established
	// connections, the probe cleared the streak, it flipped
	// back and killed again (real device 2026-12-25:
	// evidence gone, 22 connections closed, holds 2s later,
	// 8 more closed, page ERR_CONNECTION_CLOSED while rx/tx
	// kept growing). Attempts only note what was tried; the
	// target outcome is recorded once, below.
	var attemptedInternet atomic.Bool
	var attemptedUnsupportedFamily atomic.Bool
	options = append(options, dialer.WithNetDialer(dialer.NetDialerFunc(func(ctx context.Context, network, address string) (net.Conn, error) {
		dst, err := netip.ParseAddrPort(address) // the dialer will resolve the domain to ip
		if err != nil {
			return nil, err
		}
		if !tailscaleIsTailnetAddr(dst.Addr()) {
			if !t.exitFamilyAllowed(dst.Addr()) {
				attemptedUnsupportedFamily.Store(true)
				return nil, errExitFamilyUnsupported
			}
			attemptedInternet.Store(true)
		}
		src := v4
		if dst.Addr().Is6() {
			src = v6
		}
		tcpConn, err := netStack.DialContextTCPWithBind(ctx, src, dst)
		if err != nil {
			return nil, err
		}
		return tcpConn, nil
	})))
	var conn net.Conn
	conn, err = dialer.NewDialer(options...).DialContext(ctx, "tcp", metadata.RemoteAddress())
	if err != nil {
		// One failure per target, and only when a real
		// internet attempt was made: race losers, caller
		// cancellation and unsupported-family-only targets
		// say nothing about the exit path.
		if attemptedInternet.Load() {
			t.recordExitTarget(false, err, time.Now())
		}
		return nil, err
	}
	if conn == nil {
		return nil, errors.New("conn is nil")
	}
	if attemptedInternet.Load() {
		t.recordExitTarget(true, nil, time.Now())
	}
	return NewConn(conn, t), nil
}

func (t *Tailscale) ListenPacketContext(ctx context.Context, metadata *C.Metadata) (_ C.PacketConn, err error) {
	if err = t.ensureStarted(ctx); err != nil {
		return nil, err
	}
	if err = t.ResolveUDP(ctx, metadata); err != nil {
		return nil, err
	}
	internet := metadata.DstIP.IsValid() && !tailscaleIsTailnetAddr(metadata.DstIP)
	if internet && !t.exitFamilyAllowed(metadata.DstIP) {
		return nil, errExitFamilyUnsupported
	}
	// QUIC through the exit is allowed only on fresh UDP
	// payload proof (real received UDP or the UDP probe).
	// Unproven, UDP/443 is rejected at once so the app
	// falls back to TCP, which the gate has proven, instead
	// of timing out on a UDP path that may not forward.
	if internet && metadata.DstPort == 443 && !t.exitUDPProven(time.Now()) {
		return nil, errExitQUICUnproven
	}
	v4, v6 := t.server.TailscaleIPs()
	src := v4
	if metadata.DstIP.Is6() {
		src = v6
	}
	pc, err := t.server.ListenPacket("udp", net.JoinHostPort(src.String(), "0"))
	if err != nil {
		return nil, err
	}
	if pc == nil {
		return nil, errors.New("packetConn is nil")
	}
	if internet {
		pc = &exitPayloadPacketConn{PacketConn: pc, onPayload: func() { t.recordExitUDPPayload(time.Now()) }}
	}
	return NewPacketConn(pc, t), nil
}

// exitPayloadPacketConn notes received UDP payload through
// the exit: one real datagram back is stronger proof than
// any probe, and it is what keeps QUIC allowed.
type exitPayloadPacketConn struct {
	net.PacketConn
	onPayload func()
}

func (c *exitPayloadPacketConn) ReadFrom(p []byte) (int, net.Addr, error) {
	n, addr, err := c.PacketConn.ReadFrom(p)
	if n > 0 && c.onPayload != nil {
		c.onPayload()
	}
	return n, addr, err
}

func (t *Tailscale) ResolveUDP(ctx context.Context, metadata *C.Metadata) error {
	if metadata.Host != "" {
		ip, err := resolveIPWithResolver(ctx, metadata.Host, t.prefer, t.hybridResolver())
		if err != nil {
			return fmt.Errorf("can't resolve ip: %w", err)
		}
		metadata.DstIP = ip
	}
	return nil
}

// hybridResolver resolves names for dialing through this
// outbound. tsnet QueryDNS only answers MagicDNS and whatever
// split/global nameservers the tailnet is configured with; a
// tailnet without global DNS returns nothing for public names,
// so routing every lookup there made a selected exit node
// black-hole all internet traffic with "couldn't find ip"
// (measured on a real device, 2026-12-17: 1044 occurrences).
// MagicDNS names stay on QueryDNS; public names try QueryDNS
// first (exit-side resolution when the tailnet offers it) and
// fall back to the core resolver, whose answer is then dialed
// through the exit node like any other destination.
type tailscaleHybridResolver struct {
	ts   resolver.Resolver
	core func() resolver.Resolver
	// filter drops addresses in families the exit route
	// does not grant (single-family exit), so a dual-stack
	// answer is dialed only in the family that can land.
	filter func([]netip.Addr) []netip.Addr
}

func (t *Tailscale) hybridResolver() resolver.Resolver {
	return tailscaleHybridResolver{ts: t.dnsResolver, core: func() resolver.Resolver {
		return resolver.DefaultResolver
	}, filter: t.filterExitFamilies}
}

func isMagicDNSName(host string) bool {
	host = strings.ToLower(strings.TrimSuffix(host, "."))
	return strings.HasSuffix(host, ".ts.net")
}

func (r tailscaleHybridResolver) lookup(ctx context.Context, host string, fn func(context.Context, resolver.Resolver) ([]netip.Addr, error)) ([]netip.Addr, error) {
	if isMagicDNSName(host) {
		return fn(ctx, r.ts)
	}
	filtered := func(ips []netip.Addr, err error) ([]netip.Addr, error) {
		if r.filter != nil && len(ips) > 0 {
			ips = r.filter(ips)
		}
		return ips, err
	}
	core := r.core()
	if core == nil {
		return filtered(fn(ctx, r.ts))
	}
	// Public names race exit-side QueryDNS against the core
	// resolver, first answer wins. Sequential try-first let a
	// tailnet without global DNS burn the whole dial budget
	// inside QueryDNS before the fallback even started
	// (real device 2026-12-17: exit dials mass-deadlined
	// while the exit peer was online). QueryDNS is capped so
	// its goroutine cannot linger.
	type result struct {
		ips []netip.Addr
		err error
	}
	results := make(chan result, 2)
	tsCtx, cancel := context.WithTimeout(ctx, time.Second)
	defer cancel()
	go func() { ips, err := fn(tsCtx, r.ts); results <- result{ips, err} }()
	go func() { ips, err := fn(ctx, core); results <- result{ips, err} }()
	var firstErr error
	for i := 0; i < 2; i++ {
		res := <-results
		if ips, _ := filtered(res.ips, nil); len(ips) > 0 {
			return ips, nil
		}
		if firstErr == nil {
			firstErr = res.err
		}
	}
	return nil, firstErr
}

func (r tailscaleHybridResolver) LookupIP(ctx context.Context, host string) ([]netip.Addr, error) {
	return r.lookup(ctx, host, func(c context.Context, x resolver.Resolver) ([]netip.Addr, error) { return x.LookupIP(c, host) })
}
func (r tailscaleHybridResolver) LookupIPv4(ctx context.Context, host string) ([]netip.Addr, error) {
	return r.lookup(ctx, host, func(c context.Context, x resolver.Resolver) ([]netip.Addr, error) { return x.LookupIPv4(c, host) })
}
func (r tailscaleHybridResolver) LookupIPv6(ctx context.Context, host string) ([]netip.Addr, error) {
	return r.lookup(ctx, host, func(c context.Context, x resolver.Resolver) ([]netip.Addr, error) { return x.LookupIPv6(c, host) })
}
func (r tailscaleHybridResolver) ResolveECH(ctx context.Context, host string) ([]byte, error) {
	if core := r.core(); core != nil && !isMagicDNSName(host) {
		return core.ResolveECH(ctx, host)
	}
	return r.ts.ResolveECH(ctx, host)
}
func (r tailscaleHybridResolver) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	tsCtx, cancel := context.WithTimeout(ctx, time.Second)
	msg, err := r.ts.ExchangeContext(tsCtx, m)
	cancel()
	if err == nil && msg != nil && len(msg.Answer) > 0 {
		return msg, nil
	}
	if len(m.Question) > 0 && isMagicDNSName(m.Question[0].Name) {
		return msg, err
	}
	if core := r.core(); core != nil {
		if msg2, err2 := core.ExchangeContext(ctx, m); err2 == nil && msg2 != nil && len(msg2.Answer) > 0 {
			return msg2, nil
		}
	}
	return msg, err
}
func (r tailscaleHybridResolver) Invalid() bool { return r.ts.Invalid() }
func (r tailscaleHybridResolver) ClearCache()   { r.ts.ClearCache() }
func (r tailscaleHybridResolver) ResetConnection() {
	r.ts.ResetConnection()
}

type tailscaleDNSTransport struct {
	tailscale *Tailscale
}

func (t tailscaleDNSTransport) Address() string {
	return "tailscale://" + t.tailscale.Name()
}

func (t tailscaleDNSTransport) ResetConnection() {}

func (t tailscaleDNSTransport) ExchangeContext(ctx context.Context, msg *D.Msg) (*D.Msg, error) {
	if len(msg.Question) == 0 {
		return nil, errors.New("should have one question at least")
	}
	if err := t.tailscale.ensureStarted(ctx); err != nil {
		return nil, err
	}
	q := msg.Question[0]
	qtypeName, ok := D.TypeToString[q.Qtype]
	if !ok {
		return nil, fmt.Errorf("unsupported query type: %d", q.Qtype)
	}
	lc, err := t.tailscale.server.LocalClient()
	if err != nil {
		return nil, err
	}
	response, _, err := lc.QueryDNS(ctx, q.Name, qtypeName)
	if err != nil {
		return nil, err
	}
	var responseMsg D.Msg
	if err = responseMsg.Unpack(response); err != nil {
		return nil, err
	}
	responseMsg.Id = msg.Id
	return &responseMsg, nil
}

// TailscalePeer is one tailnet peer as the app's device list
// shows it: identity, addresses, reachability, exit-node role,
// subnet routes it serves, and traffic counters. It carries no
// keys and no endpoint addresses.
type TailscalePeer struct {
	ID             string
	Name           string // HostName
	DNSName        string // MagicDNS FQDN, no trailing dot
	IPs            []string
	OS             string
	Online         bool
	ExitNodeOption bool
	// ExitRoutesGranted: control actually sent this peer's
	// exit routes (/0) in AllowedIPs, i.e. this device is
	// granted internet through it (autogroup:internet).
	// Suggest-exit-node alone is only a candidate marker:
	// measured 2026-12-17, an approved exit node carried
	// the suggestion but no /0 to any client, selecting it
	// by ID set the pref and showed "current exit", yet
	// no internet packet ever reached it (forward counters
	// on the exit device stayed zero) because the route
	// manager had no default route to install.
	ExitRoutesGranted bool
	ExitNode          bool // currently selected exit node
	PrimaryRoutes     []string
	// Path is how traffic to this peer currently travels:
	// "direct" (hole-punched UDP), "relay" (DERP),
	// "peer-relay", or "" when no path is established.
	// RelayRegion is the DERP region code when relayed.
	// The peer endpoint address itself is never carried:
	// direct-vs-relay is the smoothness signal (a relayed
	// exit adds a full extra leg), the address is not.
	Path        string
	RelayRegion string
	LastSeen    string // RFC3339, empty when unset
	KeyExpiry   string // RFC3339, empty when unset
	RxBytes     int64
	TxBytes     int64
}

// TailscaleStatus is the plain status surface for the app's
// built-in Tailscale entry: backend state verbatim, the signed-in
// account, this device's name and tailnet addresses, the
// MagicDNS suffix, the peers that can serve as exit node right
// now, the full peer list, and total traffic across all peers.
// It carries no credentials.
type TailscaleStatus struct {
	State           string
	Account         string // login name, empty when unknown
	SelfName        string // this device's HostName
	SelfKeyExpiry   string // RFC3339 node-key expiry, empty when disabled/unknown
	SelfDNSName     string // this device's MagicDNS FQDN, no trailing dot
	SelfIPs         []string
	MagicDNSSuffix  string
	ExitNodes       []string
	CurrentExitNode string
	Peers           []TailscalePeer
	RxBytes         int64 // summed over all peers
	TxBytes         int64 // summed over all peers
	AuthURL         string
	// AuthKeyPresent: a key is saved and being offered to the
	// control plane, so the UI can say "key saved but not
	// signed in" instead of a bare NeedsLogin.
	AuthKeyPresent bool
	// FrontProxy is the proxy leg for tsnet's own
	// control/DERP dials: a proxy/group name, or "DIRECT"
	// when no proxy leg is configured.
	FrontProxy string
	// FrontMode is the effective front mode: direct-first,
	// auto, direct, or proxy (legacy profile-authored
	// outbounds report proxy/direct by their dialer-proxy).
	FrontMode string
	// FrontPath is the leg that last landed a system dial,
	// "direct" or "proxy"; empty until one lands. This —
	// not the mode — is what the UI may claim about the
	// path in use.
	FrontPath string
	// Health carries the backend's health warnings, redacted.
	Health []string
	// SelfOnline is ipnstate Self.Online: true only while the
	// control-plane netmap poll is really established. A
	// cached netmap can report BackendState Running with a
	// self IP while this is false — that is not connected,
	// and the UI must not say it is (measured 2026-12-17:
	// app showed connected + exit active, admin console
	// showed the device offline, peers=0, traffic 0).
	SelfOnline bool
	// Last system-dial failure shape (class / error class /
	// RFC3339 time), empty when no dial has failed.
	LastDialFailClass string
	LastDialFailErr   string
	LastDialFailAt    string
	// AuthKeyRetired: a saved key exists but is spent
	// (signed in / failed / logged out) and withheld.
	AuthKeyRetired bool
	// PeersStale: the peer list is the last real digest,
	// kept because this read came back Running with zero
	// peers (empty frame). Never a connected claim.
	PeersStale bool
	// RelayUnreachable: a health warning says the home
	// relay (DERP) cannot be reached. With no direct peer
	// path the exit dial then cannot land, so the exit
	// must never be reported active while this holds.
	RelayUnreachable bool
	// Exit data-plane evidence (this backend instance):
	// when an internet dial through the exit last landed /
	// last failed, the current consecutive-failure streak,
	// and totals. Empty times mean no attempt yet — the
	// honest "selected, unverified" state.
	LastExitDialOKAt   string
	LastExitDialFailAt string
	ExitDialFailStreak int
	ExitDialOKCount    int64
	ExitDialFailCount  int64
	// Exit probe evidence: the gate's own single TCP
	// connect through the exit (no payload), landed /
	// failed times and totals.
	LastExitProbeOKAt   string
	LastExitRxGrowthAt  string
	LastExitProbeFailAt string
	ExitProbeOKCount    int64
	ExitProbeFailCount  int64
	// ExitProofInherited: carrying rests on proof earned
	// by the previous backend instance (same exit), not
	// yet re-proven on this one. UI shows verifying, never
	// plain active, until fresh proof lands here.
	ExitProofInherited bool
	// ExitUDPProven: fresh UDP payload proof through the
	// exit; QUIC is allowed only while this holds.
	ExitUDPProven bool
}

// recordDialFailure keeps the newest system-dial failure shape.
func (t *Tailscale) recordDialFailure(class, errClass string, at time.Time) {
	t.dialMu.Lock()
	defer t.dialMu.Unlock()
	t.lastDialFailClass = class
	t.lastDialFailErr = errClass
	t.lastDialFailAt = at
}

func (t *Tailscale) lastDialFailure() (class, errClass, at string) {
	t.dialMu.Lock()
	defer t.dialMu.Unlock()
	if !t.lastDialFailAt.IsZero() {
		at = t.lastDialFailAt.UTC().Format(time.RFC3339)
	}
	return t.lastDialFailClass, t.lastDialFailErr, at
}

// TailscalePingResult is one disco ping's outcome for the peer
// detail page: latency plus how the peer was reached (direct
// endpoint, DERP region, or peer relay). Error carries the
// backend's plain failure text when the ping did not land.
type TailscalePingResult struct {
	LatencyMs      float64
	Endpoint       string // direct UDP ip:port, empty when relayed
	DERPRegionID   int
	DERPRegionCode string
	PeerRelay      string
	Error          string
}

// Status starts the backend if needed (first login happens
// here, bounded by ctx) and reports where it stands. A bad or
// expired auth key surfaces as State "NeedsLogin", not an
// error, so the app can say so in plain language.
func (t *Tailscale) Status(ctx context.Context) (*TailscaleStatus, error) {
	if err := t.ensureStarted(ctx); err != nil {
		return nil, err
	}
	lc, err := t.server.LocalClient()
	if err != nil {
		return nil, err
	}
	status, err := lc.Status(ctx)
	if err != nil {
		return nil, err
	}
	// Browser login is the primary flow, but requesting the
	// link is not free: StartLoginInteractive cancels the
	// in-flight registration (see loginMu), so it is
	// throttled, and a saved auth key gets the first window
	// after start to sign in on its own — tsnet already
	// offered it at Start. Only when that window passes with
	// the backend still in NeedsLogin (key rejected, or the
	// control plane unreachable) is an interactive link
	// requested, at most once per throttle window, however
	// often the UI polls. The link itself is read from the
	// status snapshot (AuthURL) as well as the IPN bus, so a
	// missed bus notification cannot strand the login button.
	if status.BackendState == "NeedsLogin" && status.AuthURL == "" {
		if t.shouldRequestLogin(time.Now()) {
			if err := lc.StartLoginInteractive(ctx); err != nil {
				log.Warnln("[Tailscale](%s) start login failed: %v", t.Name(), err)
			}
			// Give the bus a brief moment to deliver the link
			// so a single status read usually carries it.
			for i := 0; i < 20; i++ {
				t.authMu.Lock()
				got := t.authURL != ""
				t.authMu.Unlock()
				if got {
					break
				}
				select {
				case <-ctx.Done():
					i = 20
				case <-time.After(100 * time.Millisecond):
				}
			}
			if refreshed, err := lc.Status(ctx); err == nil {
				status = refreshed
			}
		}
	}
	// Self-heal the exit-node pref: if one is configured but
	// the backend is not actually using any exit node (the
	// one-shot apply at first Running can miss when peers are
	// not in the netmap yet), re-apply now so saved and actual
	// converge instead of warning forever while MATCH traffic
	// dials an exit-less outbound.
	if status.BackendState == "Running" && tailscaleExitNodeNeedsStatus(t.option) {
		actual := false
		for _, peer := range status.Peer {
			if peer != nil && peer.ExitNode {
				actual = true
				break
			}
		}
		if !actual {
			if err := t.applyExitNodePrefs(ctx); err != nil {
				log.Warnln("[Tailscale](%s) set exit node failed: %v", t.Name(), err)
			} else if refreshed, err := lc.Status(ctx); err == nil {
				status = refreshed
			}
		}
	}
	// Key-failure retirement: still NeedsLogin after the
	// key's exclusive window means the key did not sign in
	// (revoked / expired / rejected). Retire it so it stops
	// being offered and cannot fight the browser login.
	// A merely unreachable control plane also lands here;
	// the page says the key is retired and re-pasting it
	// (a fresh save) un-retires it, so nothing is bricked.
	if status.BackendState == "NeedsLogin" && strings.TrimSpace(t.option.AuthKey) != "" && !t.isAuthKeyRetired() {
		t.loginMu.Lock()
		startedAt := t.startedAt
		t.loginMu.Unlock()
		if !startedAt.IsZero() && time.Since(startedAt) > tailscaleAuthKeyWindow {
			t.retireAuthKey("did not sign in")
		}
	}
	out := mapTailscaleStatus(status)
	// Signed-in retirement, for a backend that was already
	// Running before this instance watched it (no
	// LoginFinished will arrive): real connection evidence
	// retires the saved key the same way.
	if out.State == "Running" && out.SelfOnline && len(out.Peers) > 0 {
		t.retireAuthKey("signed in")
	}
	out.AuthKeyRetired = t.isAuthKeyRetired()
	// Digest same-source + empty-frame protection: every
	// field above came from this one lc.Status read. A
	// Running read with zero peers does not blank a peer
	// list that was real moments ago; the kept list is
	// marked stale and the state/self-online of THIS read
	// still govern the connected claim.
	t.digestMu.Lock()
	if len(out.Peers) > 0 {
		snapshot := *out
		t.lastDigest = &snapshot
		t.lastDigestAt = time.Now()
	} else if out.State == "Running" && t.lastDigest != nil && time.Since(t.lastDigestAt) < 5*time.Minute {
		out.Peers = t.lastDigest.Peers
		out.ExitNodes = t.lastDigest.ExitNodes
		out.CurrentExitNode = t.lastDigest.CurrentExitNode
		out.RxBytes = t.lastDigest.RxBytes
		out.TxBytes = t.lastDigest.TxBytes
		out.PeersStale = true
	}
	t.digestMu.Unlock()
	// Diagnostic counts only (no names, addresses, or account):
	// the exit picker twice read empty on a real device while
	// the console showed approved exits online, and counts are
	// what tells the next report which filter ate them.
	online, exitCapable, exitGranted := 0, 0, 0
	exitPath := ""
	for _, peer := range out.Peers {
		if peer.ExitNode {
			// direct / relay / peer-relay / "" — the
			// smoothness signal, no endpoint address.
			exitPath = peer.Path
			if peer.Path == "relay" && peer.RelayRegion != "" {
				exitPath = "relay:" + peer.RelayRegion
			}
		}
		if peer.Online {
			online++
		}
		if peer.ExitNodeOption {
			exitCapable++
		}
		if peer.ExitRoutesGranted {
			exitGranted++
		}
	}
	out.LastDialFailClass, out.LastDialFailErr, out.LastDialFailAt = t.lastDialFailure()
	prefs, _ := lc.GetPrefs(ctx)
	prefsExitIDSet, exitSelected := exitSelectionDigest(prefs, status)
	log.Infoln("[Tailscale](%s) status state=%s self-online=%v peers=%d online=%d exit-capable=%d exit-granted=%d exit-nodes=%d prefs-exit-id-set=%v exit-selected=%v exit-path=%s rx=%d tx=%d health=%d last-dial-fail=%s/%s@%s",
		t.Name(), out.State, out.SelfOnline, len(out.Peers), online, exitCapable, exitGranted, len(out.ExitNodes), prefsExitIDSet, exitSelected, exitPath, out.RxBytes, out.TxBytes,
		len(status.Health), out.LastDialFailClass, out.LastDialFailErr, out.LastDialFailAt)
	t.authMu.Lock()
	out.AuthURL = t.authURL
	t.authMu.Unlock()
	if out.AuthURL == "" {
		out.AuthURL = status.AuthURL
	}
	if status.BackendState == "Running" && out.SelfOnline {
		out.AuthURL = ""
	}
	out.AuthKeyPresent = strings.TrimSpace(t.option.AuthKey) != "" && !out.AuthKeyRetired
	out.FrontProxy = tailscaleFrontLabel(t.option.DialerProxy)
	out.FrontMode = t.frontMode()
	out.FrontPath = t.frontPath()
	for _, warning := range status.Health {
		out.Health = append(out.Health, redactTailscaleLogLine(warning))
	}
	out.RelayUnreachable = tailscaleRelayUnreachable(status.Health)
	out.LastExitDialOKAt, out.LastExitDialFailAt, out.ExitDialFailStreak, out.ExitDialOKCount, out.ExitDialFailCount = t.exitDialEvidence()
	out.LastExitProbeOKAt, out.LastExitProbeFailAt, out.ExitProbeOKCount, out.ExitProbeFailCount = t.exitProbeEvidence()
	t.exitGateMu.Lock()
	if !t.exitGate.lastRxGrowthAt.IsZero() {
		out.LastExitRxGrowthAt = t.exitGate.lastRxGrowthAt.UTC().Format(time.RFC3339)
	}
	out.ExitProofInherited = t.exitGate.inheritedProof
	t.exitGateMu.Unlock()
	out.ExitUDPProven = t.exitUDPProven(time.Now())
	return out, nil
}

// mapTailscaleStatus is the pure ipnstate.Status → TailscaleStatus
// mapping (AuthURL is filled by Status, it lives on the IPN bus,
// not in the status snapshot).
func mapTailscaleStatus(status *ipnstate.Status) *TailscaleStatus {
	out := &TailscaleStatus{State: status.BackendState}
	for _, ip := range status.TailscaleIPs {
		out.SelfIPs = append(out.SelfIPs, ip.String())
	}
	if status.CurrentTailnet != nil {
		out.MagicDNSSuffix = status.CurrentTailnet.MagicDNSSuffix
	}
	if out.MagicDNSSuffix == "" {
		out.MagicDNSSuffix = status.MagicDNSSuffix
	}
	if status.Self != nil {
		out.SelfOnline = status.Self.Online
		out.SelfName = status.Self.HostName
		out.SelfDNSName = strings.TrimSuffix(status.Self.DNSName, ".")
		if status.Self.KeyExpiry != nil && !status.Self.KeyExpiry.IsZero() {
			out.SelfKeyExpiry = status.Self.KeyExpiry.UTC().Format(time.RFC3339)
		}
		if profile, ok := status.User[status.Self.UserID]; ok {
			out.Account = profile.LoginName
		}
	}
	for _, peer := range status.Peer {
		if peer == nil {
			continue
		}
		mapped := mapTailscalePeer(peer)
		out.Peers = append(out.Peers, mapped)
		out.RxBytes += peer.RxBytes
		out.TxBytes += peer.TxBytes
		name := mapped.DNSName
		if name == "" {
			name = mapped.Name
		}
		// ExitNodes is derived from the same peer list the app
		// renders, with the same candidate rule (online, can
		// serve as exit node, has an address), so the legacy
		// name list and the peer list can never disagree.
		if mapped.Online && mapped.ExitNodeOption && len(mapped.IPs) > 0 && name != "" {
			out.ExitNodes = append(out.ExitNodes, name)
		}
		if mapped.ExitNode && name != "" {
			out.CurrentExitNode = name
		}
	}
	sort.Strings(out.ExitNodes)
	sort.Slice(out.Peers, func(i, j int) bool {
		a, b := out.Peers[i], out.Peers[j]
		if a.Name != b.Name {
			return a.Name < b.Name
		}
		if a.DNSName != b.DNSName {
			return a.DNSName < b.DNSName
		}
		return a.ID < b.ID
	})
	return out
}

// peerCanExitNode reports whether a peer is an exit-node
// candidate worth offering/selecting. PeerStatus.ExitNodeOption
// is set only when AllowedIPs contains BOTH 0.0.0.0/0 and ::/0
// (tsaddr.ContainsExitRoutes). Measured on a real tailnet
// (2026-12-16/17): an approved, online exit node (its own
// status carried both /0 routes, forwarding on) reached every
// client with NO /0 in AllowedIPs — only its own /32 and /128 —
// plus the suggest-exit-node capability, and the official CLI
// on those clients reported "no exit nodes found". That is the
// control plane withholding the exit routes from this device:
// the tailnet policy grants it no autogroup:internet, so the
// route manager installs no default route and internet dials
// through the selected exit can never land, however healthy
// the peer path (DERP/direct) is. The suggestion still marks a
// real candidate, so it stays selectable — once the policy
// grant lands, the /0 routes arrive and the same selection
// starts carrying with no re-pick — but candidacy must never
// be read as granted: peerExitRoutesGranted is that signal,
// and the UI names the missing grant instead of blaming the
// front proxy. Accept any of the three candidate signals:
// ExitNodeOption, an approved /0 of either family, or the
// suggest-exit-node capability.
func peerCanExitNode(peer *ipnstate.PeerStatus) bool {
	if peer.ExitNodeOption {
		return true
	}
	if peer.AllowedIPs != nil && tsaddr.ContainsExitRoute(*peer.AllowedIPs) {
		return true
	}
	_, suggested := peer.CapMap[tailcfg.NodeAttrSuggestExitNode]
	return suggested
}

// peerExitRoutesGranted reports whether control sent this
// peer's exit routes to this device (see peerCanExitNode).
func peerExitRoutesGranted(peer *ipnstate.PeerStatus) bool {
	if peer.ExitNodeOption {
		return true
	}
	return peer.AllowedIPs != nil && tsaddr.ContainsExitRoute(*peer.AllowedIPs)
}

// tailscalePeerPath classifies the current path to a peer
// the same way ipnstate does: a current endpoint address
// means direct UDP, otherwise a peer relay or DERP relay
// carries it, otherwise no path is established yet.
func tailscalePeerPath(peer *ipnstate.PeerStatus) string {
	switch {
	case peer.CurAddr != "":
		return "direct"
	case peer.PeerRelay != "":
		return "peer-relay"
	case peer.Relay != "":
		return "relay"
	default:
		return ""
	}
}

func mapTailscalePeer(peer *ipnstate.PeerStatus) TailscalePeer {
	out := TailscalePeer{
		ID:                string(peer.ID),
		Name:              peer.HostName,
		DNSName:           strings.TrimSuffix(peer.DNSName, "."),
		OS:                peer.OS,
		Online:            peer.Online,
		ExitNodeOption:    peerCanExitNode(peer),
		ExitRoutesGranted: peerExitRoutesGranted(peer),
		ExitNode:          peer.ExitNode,
		Path:              tailscalePeerPath(peer),
		RelayRegion:       peer.Relay,
		RxBytes:           peer.RxBytes,
		TxBytes:           peer.TxBytes,
	}
	for _, ip := range peer.TailscaleIPs {
		out.IPs = append(out.IPs, ip.String())
	}
	if peer.PrimaryRoutes != nil {
		for i := 0; i < peer.PrimaryRoutes.Len(); i++ {
			out.PrimaryRoutes = append(out.PrimaryRoutes, peer.PrimaryRoutes.At(i).String())
		}
	}
	if !peer.LastSeen.IsZero() {
		out.LastSeen = peer.LastSeen.UTC().Format(time.RFC3339)
	}
	if peer.KeyExpiry != nil && !peer.KeyExpiry.IsZero() {
		out.KeyExpiry = peer.KeyExpiry.UTC().Format(time.RFC3339)
	}
	return out
}

// Login-request windows: a saved auth key signs in during
// the first window after backend start with no interactive
// request cancelling it; after that, interactive link
// requests are throttled so status polls cannot livelock
// the registration they are waiting for.
const (
	tailscaleAuthKeyWindow = 60 * time.Second
	tailscaleLoginThrottle = 30 * time.Second
)

// shouldRequestLogin decides, and records, whether this
// status read may ask the control plane for an interactive
// login link.
func (t *Tailscale) shouldRequestLogin(now time.Time) bool {
	t.loginMu.Lock()
	defer t.loginMu.Unlock()
	if strings.TrimSpace(t.option.AuthKey) != "" && !t.startedAt.IsZero() &&
		now.Sub(t.startedAt) < tailscaleAuthKeyWindow && t.lastLoginRequest.IsZero() {
		return false
	}
	if !t.lastLoginRequest.IsZero() && now.Sub(t.lastLoginRequest) < tailscaleLoginThrottle {
		return false
	}
	t.lastLoginRequest = now
	return true
}

// tailscaleUDPBufferSize matches the official client's
// magicsock socketBufferSize (7MiB, wgengine/magicsock).
// The previous 4MiB request left burst absorption below
// official parity wherever the kernel cap allows more.
const tailscaleUDPBufferSize = 7 << 20

// enlargeTailscaleUDPBuffers raises the magicsock UDP
// socket buffers above the OS default and returns the
// kernel-granted receive/send sizes (0 when unreadable)
// so the caller can log requested vs granted. The
// embedded path terminates TCP in the gVisor netstack, so
// a burst of WireGuard datagrams arriving faster than the
// userspace stack drains them overflows the default
// receive buffer and the loss is paid back as TCP
// retransmits on a high-RTT exit path. Best effort: the
// kernel caps the request at its own maximum, and a
// failure here must never block connecting.
func enlargeTailscaleUDPBuffers(pc net.PacketConn) (rcv, snd int) {
	uc, ok := pc.(*net.UDPConn)
	if !ok {
		return 0, 0
	}
	_ = uc.SetReadBuffer(tailscaleUDPBufferSize)
	_ = uc.SetWriteBuffer(tailscaleUDPBufferSize)
	return tailscaleUDPBufferSizes(uc)
}

// tailscaleFrontLabel names the effective front path for
// display and shape logs: the dialer-proxy name, or DIRECT.
func tailscaleFrontLabel(dialerProxy string) string {
	if strings.TrimSpace(dialerProxy) == "" {
		return "DIRECT"
	}
	return dialerProxy
}

// tailscaleDialClass buckets an infrastructure dial/lookup
// target without naming it: control plane, DERP, logtail, or
// other. Hostnames and IPs both arrive here.
func tailscaleDialClass(address string) string {
	host := address
	if h, _, err := net.SplitHostPort(address); err == nil {
		host = h
	}
	host = strings.ToLower(strings.TrimSuffix(host, "."))
	switch {
	case strings.Contains(host, "controlplane") || strings.HasSuffix(host, "tailscale.com") && !strings.Contains(host, "derp") && !strings.Contains(host, "log"):
		return "control"
	case strings.Contains(host, "derp"):
		return "derp"
	case strings.Contains(host, "log.tailscale") || strings.Contains(host, "logtail"):
		return "logtail"
	case net.ParseIP(host) != nil:
		return "ip"
	default:
		return "other"
	}
}

func tailscaleDialPort(address string) string {
	if _, port, err := net.SplitHostPort(address); err == nil {
		return port
	}
	return ""
}

// tailscaleErrClass buckets a dial/lookup error for shape
// logs: timeout, refused, DNS, proxy-not-found, other, none.
func tailscaleErrClass(err error) string {
	if err == nil {
		return "none"
	}
	text := strings.ToLower(err.Error())
	switch {
	case strings.Contains(text, "deadline") || strings.Contains(text, "timeout") || strings.Contains(text, "timed out"):
		return "timeout"
	case strings.Contains(text, "refused"):
		return "refused"
	case strings.Contains(text, "no such host") || strings.Contains(text, "resolve") || strings.Contains(text, "dns"):
		return "dns"
	case strings.Contains(text, "not found"):
		return "not-found"
	case strings.Contains(text, "context canceled") || strings.Contains(text, "context cancelled"):
		return "canceled"
	default:
		return "other"
	}
}

var (
	tailscaleKeyLogPattern   = regexp.MustCompile(`(?i)\btskey-[A-Za-z0-9][A-Za-z0-9_-]*`)
	tailscaleMailPattern     = regexp.MustCompile(`[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}`)
	tailscaleMagicDNSPattern = regexp.MustCompile(`(?i)\b[a-z0-9-]+(\.[a-z0-9-]+)*\.ts\.net\b`)
	tailscaleIPv4Pattern     = regexp.MustCompile(`\b(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\b`)
	tailscaleURLPattern      = regexp.MustCompile(`https?://[^\s"']+`)
	tailscaleLongHexPattern  = regexp.MustCompile(`\b[0-9a-fA-F]{32,}\b`)
)

// redactTailscaleLogLine makes a tsnet log line safe for the
// shipped log: auth keys, account names, MagicDNS names,
// addresses, URLs (login links) and long key material are
// masked; the failure wording around them stays, which is
// the part that layers the next real-device report.
func redactTailscaleLogLine(line string) string {
	line = tailscaleKeyLogPattern.ReplaceAllString(line, "tskey-***")
	line = tailscaleURLPattern.ReplaceAllString(line, "<url>")
	line = tailscaleMailPattern.ReplaceAllString(line, "<account>")
	line = tailscaleMagicDNSPattern.ReplaceAllString(line, "<magicdns>")
	line = tailscaleIPv4Pattern.ReplaceAllString(line, "<ip>")
	line = tailscaleLongHexPattern.ReplaceAllString(line, "<key>")
	return line
}

// tailscaleLogLineWorthSurfacing picks the tsnet internal
// lines that name control-plane / login / health state for
// the info log; everything else stays debug.
func tailscaleLogLineWorthSurfacing(line string) bool {
	lower := strings.ToLower(line)
	for _, keyword := range []string{
		"control", "login", "register", "auth", "health",
		"map response", "netmap", "derp", "noise", "ts2021",
		"backend state", "needslogin", "needs machine",
		"key expired", "logout", "state is",
	} {
		if strings.Contains(lower, keyword) {
			return true
		}
	}
	return false
}

// Logout signs this device out of the tailnet. The captured
// browser-login link is dropped either way: after a logout (or a
// failed one) it no longer leads anywhere useful, and the next
// status read asks for a fresh one.
func (t *Tailscale) Logout(ctx context.Context) error {
	defer func() {
		t.authMu.Lock()
		t.authURL = ""
		t.authMu.Unlock()
	}()
	// Retire before logout (FlClash order): even if the
	// backend dies mid-logout, the saved key cannot pull
	// the device straight back in on next start.
	t.retireAuthKey("logout")
	if err := t.ensureStarted(ctx); err != nil {
		return err
	}
	lc, err := t.server.LocalClient()
	if err != nil {
		return err
	}
	return lc.Logout(ctx)
}

// Ping sends one disco ping to a peer's tailnet IP. Disco is the
// type that reports how the peer was reached (direct endpoint,
// DERP region, peer relay); TSMP leaves those fields unset. A
// ping that does not land comes back as a result with Error set,
// not a Go error; only a bad address or a dead backend errors.
func (t *Tailscale) Ping(ctx context.Context, ip string) (*TailscalePingResult, error) {
	addr, err := netip.ParseAddr(strings.TrimSpace(ip))
	if err != nil {
		return nil, fmt.Errorf("invalid tailscale IP: %w", err)
	}
	if err := t.ensureStarted(ctx); err != nil {
		return nil, err
	}
	lc, err := t.server.LocalClient()
	if err != nil {
		return nil, err
	}
	result, err := lc.Ping(ctx, addr, tailcfg.PingDisco)
	if err != nil {
		return nil, err
	}
	return &TailscalePingResult{
		LatencyMs:      result.LatencySeconds * 1000,
		Endpoint:       result.Endpoint,
		DERPRegionID:   int(result.DERPRegionID),
		DERPRegionCode: result.DERPRegionCode,
		PeerRelay:      result.PeerRelay,
		Error:          result.Err,
	}, nil
}

// ExitEvidence is the read the exit selector driver flips
// on. Raw backend state (Running, self-online, peers
// synced, exit peer online) is necessary but never
// sufficient: on a real device (2026-12-17) all of it held
// while every internet dial through the exit timed out —
// DERP reconnecting in a churn, rx trickling in from
// control traffic, no SYN ever answered. Flipping MATCH
// in on state alone, out on the failure streak, and back
// in after a blind cooldown made the user's traffic the
// probe and the selector flap every few minutes.
//
// So carrying is gated on fresh data-plane proof: a real
// dial through the exit landed within exitProofFresh, or
// the gate's own probe (one payload-free TCP connect
// through the exit) landed within the same window. With
// no fresh proof the selector stays on proxy routing and
// the gate probes on an exponential backoff (10s doubling
// to 60s) — recovery is picked up automatically, but a
// dead exit is re-tested by one probe, never by flipping
// all MATCH traffic back into it. A failure streak while
// carrying falls back immediately and enters the same
// backoff. While carrying idle, proof is refreshed by a
// background probe before it expires, so a healthy exit
// does not flap out for lack of traffic.
func (t *Tailscale) ExitEvidence(ctx context.Context) bool {
	if err := t.ensureStarted(ctx); err != nil {
		return false
	}
	lc, err := t.server.LocalClient()
	if err != nil {
		return false
	}
	status, err := lc.Status(ctx)
	if err != nil || status.BackendState != "Running" {
		return false
	}
	if status.Self == nil || !status.Self.Online || len(status.Peer) == 0 {
		return false
	}
	rawOK := false
	var exitRx int64
	exitPeerID := ""
	for _, peer := range status.Peer {
		if peer != nil && peer.ExitNode && peer.Online {
			rawOK = true
			exitRx = peer.RxBytes
			exitPeerID = string(peer.ID)
			t.noteExitFamilies(peer)
			break
		}
	}
	if !rawOK {
		t.exitGateMu.Lock()
		t.exitGate.carrying = false
		t.exitGateMu.Unlock()
		return false
	}
	_, _, streak, _, _ := t.exitDialEvidence()
	lastDialOK, lastDialFail := t.exitDialTimes()
	now := time.Now()
	t.exitGateMu.Lock()
	t.exitGate.noteExitPeer(exitPeerID, exitRx)
	carrying, startProbe := t.exitGate.decide(now, tailscaleRelayUnreachable(status.Health), lastDialOK, lastDialFail, streak, exitRx)
	probeGen := t.exitGate.probeGen
	t.exitGateMu.Unlock()
	if startProbe {
		go t.runExitProbe(probeGen)
	}
	return carrying
}

const (
	// exitProofFresh: how long a landed dial/probe backs
	// the carrying claim.
	exitProofFresh = 90 * time.Second
	// exitProofRefresh: idle carrying re-probes this long
	// after the last proof, before it expires.
	exitProofRefresh = 60 * time.Second
	// exitProbeTargetBudget: the whole probe, all targets
	// racing in parallel under one budget, first landed
	// connect wins. Sequential attempts (real device
	// 2026-12-25) took 18s to reach a verdict — three
	// 6s timeouts in a row — while the peer path was
	// still being established after a backend restart,
	// and each target's 6s was stricter than the 12s
	// floor a real exit dial gets: a path that lands
	// real dials in 8s read as dead to the probe. Racing
	// every target under a 10s budget reaches the same
	// verdict in at most 10s, and one dropped anycast
	// target or family can neither starve nor veto the
	// others.
	exitProbeTargetBudget = 10 * time.Second
	// Probe retry cadence: a probe is a handful of SYNs,
	// so re-testing a dead exit every 10-60s costs
	// nothing measurable, while the old 30s-doubling-to-
	// 5m backoff left a recovered exit unproven (and
	// MATCH on proxy routing) for minutes after the
	// path came back (real device 2026-12-25: probe
	// timeouts at 08:08/08:09, next retry pushed past
	// the user's next settings change, exit read
	// "not effective" the whole time).
	exitBackoffMin = 10 * time.Second
	exitBackoffMax = 60 * time.Second
	// exitProbeHardTimeout: a probe whose dial ignores its
	// context (netstack black-hole, real device 2026-12-25:
	// probe failed, backoff elapsed, then no probe result
	// ever again) must not wedge the gate in probing=true
	// for the life of the backend. Past this bound the
	// gate records the probe as failed and re-arms; the
	// hung goroutine's late result is ignored by generation.
	exitProbeHardTimeout = 25 * time.Second
	// exitProbeMinInterval rate-limits refresh probes
	// while carrying: a short dial-failure streak used
	// to re-probe on every gate tick after the previous
	// probe landed (real device 2026-12-25: landed
	// probes 2s apart), burning exit connects for no
	// new information. Carrying continues on the fresh
	// proof meanwhile.
	exitProbeMinInterval = 15 * time.Second
	// Fallback hysteresis: leaving the exit needs the
	// down condition confirmed on consecutive gate ticks
	// spanning this long. One tick's streak/proof read
	// flipped the selector out and back within seconds on
	// a healthy exit (real device 2026-12-25), and every
	// flip killed established connections. Entry stays
	// proof-gated as before; only exit is damped.
	exitFallbackConfirmTicks = 3
	exitFallbackConfirmSpan  = 10 * time.Second
)

// exitGate is the carrying state machine. Pure decision
// logic with an injected clock; the outbound owns locking
// and actually running probes.
type exitGate struct {
	carrying       bool
	probing        bool
	probeStartedAt time.Time
	// lastProbeStartAt is when the most recent probe
	// began, for the refresh rate limit; probeStartedAt
	// alone cannot serve once that probe has finished.
	lastProbeStartAt time.Time
	probeGen         int
	backoff          time.Duration
	nextProbeAt      time.Time
	lastProbeOKAt    time.Time
	lastProbeFail    time.Time
	probeOKCount     int64
	probeFailCnt     int64
	// streakBackoffFor is the last-dial-fail time the
	// current backoff was entered for, so one failure
	// episode enters backoff once — the streak stays >= 5
	// while on fallback (no exit dials happen there) and
	// must not re-arm the backoff before the retry probe.
	streakBackoffFor time.Time
	// Exit peer rx sampling: while carrying, real received
	// bytes through the exit are the strongest proof the
	// path lives — stronger than a probe to one anycast
	// target. Real device 2026-12-17: rx grew 412B ->
	// 885KB while the claim flapped active/inactive on
	// proof expiry + a slow/failed refresh probe.
	lastExitRx     int64
	lastRxGrowthAt time.Time
	// lastExitPeerID is the exit peer the rx baseline
	// belongs to. RxBytes is a per-peer counter: switching
	// exit peers without resetting the baseline either
	// hides real growth (new counter below the old
	// baseline, proof never refreshes, brief flap) or
	// fakes it (new counter already far above).
	lastExitPeerID string
	// Fallback hysteresis state: first tick the down
	// condition was seen while carrying, and how many
	// consecutive ticks have confirmed it.
	downSince   time.Time
	downConfirm int
	// Inherited proof (previous backend, same exit):
	// downgraded until this backend earns its own proof.
	inheritedProof bool
	inheritedAt    time.Time
}

// noteExitPeer records which exit peer the rx samples come
// from. A different peer resets the baseline to its current
// counter and drops rx-growth proof earned through the old
// exit; the new exit must prove itself (dial/probe/growth).
func (g *exitGate) noteExitPeer(peerID string, exitRx int64) {
	if peerID == "" || peerID == g.lastExitPeerID {
		return
	}
	g.lastExitPeerID = peerID
	g.lastExitRx = exitRx
	g.lastRxGrowthAt = time.Time{}
	g.inheritedProof = false
	g.inheritedAt = time.Time{}
}

// decide returns whether MATCH may ride the exit now, and
// whether the caller should start a probe.
func (g *exitGate) decide(now time.Time, relayUnreachable bool, lastDialOK, lastDialFail time.Time, streak int, exitRx int64) (bool, bool) {
	if g.probing && !g.probeStartedAt.IsZero() && now.Sub(g.probeStartedAt) > exitProbeHardTimeout {
		// Hung probe (see exitProbeHardTimeout): count it
		// failed and re-arm after the minimum backoff.
		// Carrying is left to the proof logic below — a
		// hung refresh probe must not tear down a path
		// with fresh real-dial proof.
		g.probing = false
		g.lastProbeFail = now
		g.probeFailCnt++
		g.nextProbeAt = now.Add(exitBackoffMin)
	}
	// Rx growth maintains, never starts, carrying: on
	// fallback the exit peer still sees probe/control
	// bytes, so growth alone must not flip MATCH in. But
	// once carrying, >=4KiB received since the last sample
	// is data-plane proof no probe failure may override.
	if g.carrying && g.lastExitRx > 0 && exitRx-g.lastExitRx >= 4096 {
		g.lastRxGrowthAt = now
	}
	if exitRx < g.lastExitRx {
		// Counter went backwards: same peer restarted or
		// its session reset. Re-baseline instead of
		// waiting for the counter to climb past the old
		// high-water mark before growth counts again.
		g.lastExitRx = exitRx
		g.lastRxGrowthAt = time.Time{}
	} else if exitRx > g.lastExitRx {
		g.lastExitRx = exitRx
	}
	proofAt := lastDialOK
	if g.lastRxGrowthAt.After(proofAt) {
		proofAt = g.lastRxGrowthAt
	}
	if g.lastProbeOKAt.After(proofAt) {
		proofAt = g.lastProbeOKAt
	}
	// Proof earned on this backend (after the inherit
	// moment) ends the inherited downgrade.
	if g.inheritedProof && proofAt.After(g.inheritedAt) {
		g.inheritedProof = false
		g.inheritedAt = time.Time{}
	}
	proofWindow := exitProofFresh
	if g.inheritedProof {
		proofWindow = exitProofFresh / 2
	}
	freshProof := !proofAt.IsZero() && now.Sub(proofAt) <= proofWindow

	// Fallback hysteresis: while carrying, a down read
	// (failure streak, or proof no longer fresh) must be
	// confirmed on consecutive ticks spanning
	// exitFallbackConfirmSpan before the selector may
	// leave the exit. During confirmation traffic keeps
	// riding and a probe is earned, so a transient read
	// on a healthy path never flips anything.
	rxFreshEarly := !g.lastRxGrowthAt.IsZero() && now.Sub(g.lastRxGrowthAt) <= exitProofFresh
	down := (streak >= 5 && !rxFreshEarly) || !freshProof
	if g.carrying && down {
		if g.downSince.IsZero() {
			g.downSince = now
			g.downConfirm = 1
		} else {
			g.downConfirm++
		}
		if g.downConfirm < exitFallbackConfirmTicks || now.Sub(g.downSince) < exitFallbackConfirmSpan {
			probe := !g.probing && !now.Before(g.nextProbeAt) &&
				(g.lastProbeStartAt.IsZero() || now.Sub(g.lastProbeStartAt) >= exitProbeMinInterval)
			if probe {
				g.beginProbe(now)
			}
			return true, probe
		}
	} else {
		g.downSince = time.Time{}
		g.downConfirm = 0
	}

	// Real dials failing in a streak while carrying, and
	// the hysteresis above has confirmed it across ticks:
	// the path died under traffic. Fall back, retry by
	// probe after backoff.
	rxFresh := !g.lastRxGrowthAt.IsZero() && now.Sub(g.lastRxGrowthAt) <= exitProofFresh
	if streak >= 5 && !rxFresh && !lastDialFail.Equal(g.streakBackoffFor) {
		g.streakBackoffFor = lastDialFail
		// Fall back and schedule the retry probe, but do
		// not raise the backoff level: the level is the
		// probe-failure ladder, and dial failures already
		// being counted here must not also inflate it.
		// Real device 2026-12-25: the first logged probe
		// failure already carried a 2m retry because
		// unlogged streak entries had doubled the level
		// twice before it, delaying recovery proof by
		// minutes. An already-scheduled retry is kept.
		g.carrying = false
		if now.After(g.nextProbeAt) {
			g.nextProbeAt = now.Add(exitBackoffMin)
		}
		return false, false
	}
	if freshProof && (streak < 5 || rxFresh) {
		// Proof in hand. A relay warning does not tear
		// down a path that is demonstrably landing dials
		// (direct peer path); the UI still names the
		// relay problem instead of claiming plain active.
		// A short failure streak (3-4, e.g. a burst of
		// dead sites) does not flip traffic out either —
		// it earns an immediate re-probe, and only a
		// failed probe or a 5-streak falls back.
		g.carrying = true
		// A failed refresh probe does not override fresh
		// real-dial proof (the probe target may be the
		// blocked thing), but it does rate-limit the next
		// refresh so probes cannot loop.
		refresh := (now.Sub(proofAt) > exitProofRefresh || streak >= 3) &&
			!g.probing && !now.Before(g.nextProbeAt) &&
			(g.lastProbeStartAt.IsZero() || now.Sub(g.lastProbeStartAt) >= exitProbeMinInterval)
		if refresh {
			g.backoff = 0
			g.nextProbeAt = time.Time{}
		}
		if refresh {
			g.beginProbe(now)
		}
		return true, refresh
	}
	// No fresh proof: stay on proxy routing. This covers
	// just-selected, relay-unreachable with no direct
	// path, and the dead-forwarding shape alike — the
	// probe, not user traffic, settles which it is.
	g.carrying = false
	if g.probing || now.Before(g.nextProbeAt) {
		return false, false
	}
	g.beginProbe(now)
	return false, true
}

func (g *exitGate) beginProbe(now time.Time) {
	g.probing = true
	g.probeStartedAt = now
	g.lastProbeStartAt = now
	g.probeGen++
}

func (g *exitGate) enterBackoff(now time.Time) {
	// Carrying is deliberately not cleared here: a failed
	// probe is one down read, and decide() owns leaving
	// the exit (proof expiry + hysteresis). Clearing it
	// here flipped the selector out on the next driver
	// tick even with fresh dial proof, then back in.

	if g.backoff < exitBackoffMin {
		g.backoff = exitBackoffMin
	} else {
		g.backoff *= 2
		if g.backoff > exitBackoffMax {
			g.backoff = exitBackoffMax
		}
	}
	g.nextProbeAt = now.Add(g.backoff)
}

// probeDone records one probe outcome. A landed probe is
// proof and clears the dial-failure streak's authority
// (the caller resets the streak); a failed probe enters
// backoff. Returns the retry delay for logging (0 on ok).
func (g *exitGate) probeDone(now time.Time, ok bool) time.Duration {
	retry, _ := g.applyProbeDone(now, ok)
	return retry
}

func (g *exitGate) probeDoneGen(now time.Time, ok bool, gen int) (time.Duration, bool) {
	if gen != g.probeGen || !g.probing {
		// Late result of a probe the watchdog already
		// counted failed: it must not clear a newer
		// probe's state or resurrect stale proof.
		return 0, false
	}
	return g.applyProbeDone(now, ok)
}

func (g *exitGate) applyProbeDone(now time.Time, ok bool) (time.Duration, bool) {
	g.probing = false
	if ok {
		g.lastProbeOKAt = now
		g.inheritedProof = false
		g.inheritedAt = time.Time{}
		g.probeOKCount++
		g.backoff = 0
		g.nextProbeAt = time.Time{}
		return 0, true
	}
	g.lastProbeFail = now
	g.probeFailCnt++
	g.enterBackoff(now)
	return g.backoff, true
}

// runExitProbe makes payload-free TCP connects through the
// exit node to public anycast resolver addresses and closes
// them. IP literals, so no DNS rides along; the only thing
// revealed is the exit node's own address, which carrying
// traffic reveals anyway. Runs only while an exit is
// selected and the backend reports it online. The gate is
// unchanged: only a landed connect is proof, and without
// proof MATCH stays on proxy routing — the probe never
// black-holes user traffic to test itself.
func (t *Tailscale) runExitProbe(gen int) {
	result := t.probeExitOnce()
	now := time.Now()
	t.exitGateMu.Lock()
	retry, applied := t.exitGate.probeDoneGen(now, result.ok, gen)
	t.exitGateMu.Unlock()
	if !applied {
		log.Infoln("[Tailscale](%s) exit probe result arrived after watchdog recovery; ignored", t.Name())
		return
	}
	if result.ok {
		// The path lands connects again; old dial failures
		// no longer describe it.
		t.resetExitDialStreak()
		// UDP payload proof rides along: one DNS exchange
		// through the exit is what allows QUIC (UDP/443)
		// through it. Failure only keeps QUIC on TCP
		// fallback; it never un-proves the TCP path.
		if t.probeExitUDPOnce() {
			t.recordExitUDPPayload(time.Now())
		}
		log.Infoln("[Tailscale](%s) exit probe landed family=%s attempts=%s; exit path proven", t.Name(), result.family, result.summary())
	} else {
		log.Infoln("[Tailscale](%s) exit probe failed attempts=%s; MATCH stays on proxy routing, next probe in %s", t.Name(), result.summary(), retry)
	}
}

func (t *Tailscale) probeExitOnce() exitProbeResult {
	setupCtx, cancel := context.WithTimeout(context.Background(), exitProbeTargetBudget)
	defer cancel()
	if err := t.ensureStarted(setupCtx); err != nil {
		return exitProbeResult{attempts: []exitProbeAttempt{{family: "setup", errClass: classifyExitProbeError(err)}}}
	}
	netStack, err := t.server.Netstack(setupCtx)
	if err != nil {
		return exitProbeResult{attempts: []exitProbeAttempt{{family: "setup", errClass: classifyExitProbeError(err)}}}
	}
	v4, v6 := t.server.TailscaleIPs()
	if !t.exitFamilyAllowed(netip.MustParseAddr("192.0.2.1")) {
		v4 = netip.Addr{}
	}
	if !t.exitFamilyAllowed(netip.MustParseAddr("2001:db8::1")) {
		v6 = netip.Addr{}
	}
	return runExitProbeAttempts(exitProbeTargets(v4, v6), exitProbeTargetBudget,
		func(ctx context.Context, target exitProbeTarget) error {
			conn, err := netStack.DialContextTCPWithBind(ctx, target.src, target.dst)
			if err != nil {
				return err
			}
			return conn.Close()
		})
}

// probeExitUDPOnce sends one root NS DNS query over UDP
// through the exit and reports whether a response payload
// came back. IP-literal anycast resolver, generic question:
// nothing about the user rides along.
func (t *Tailscale) probeExitUDPOnce() bool {
	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := t.ensureStarted(ctx); err != nil {
		return false
	}
	v4, v6 := t.server.TailscaleIPs()
	type target struct{ src, dst string }
	var targets []target
	if v4.IsValid() && t.exitFamilyAllowed(netip.MustParseAddr("192.0.2.1")) {
		targets = append(targets, target{v4.String(), "1.1.1.1:53"})
	}
	if v6.IsValid() && t.exitFamilyAllowed(netip.MustParseAddr("2001:db8::1")) {
		targets = append(targets, target{v6.String(), "[2606:4700:4700::1111]:53"})
	}
	msg := new(D.Msg)
	msg.SetQuestion(".", D.TypeNS)
	query, err := msg.Pack()
	if err != nil {
		return false
	}
	for _, target := range targets {
		pc, err := t.server.ListenPacket("udp", net.JoinHostPort(target.src, "0"))
		if err != nil {
			continue
		}
		dst, err := net.ResolveUDPAddr("udp", target.dst)
		if err != nil {
			_ = pc.Close()
			continue
		}
		_ = pc.SetDeadline(time.Now().Add(5 * time.Second))
		if _, err := pc.WriteTo(query, dst); err != nil {
			_ = pc.Close()
			continue
		}
		buf := make([]byte, 2048)
		n, _, err := pc.ReadFrom(buf)
		_ = pc.Close()
		if err != nil || n == 0 {
			continue
		}
		resp := new(D.Msg)
		if resp.Unpack(buf[:n]) == nil && resp.Response {
			return true
		}
	}
	return false
}

// exitProbeTarget is one probe connect: a source address of
// one family to a public anycast address of the same family.
type exitProbeTarget struct {
	family string
	src    netip.Addr
	dst    netip.AddrPort
}

// exitProbeTargets lists three v4 anycast operators plus
// one v6 target, all raced in parallel. One dropped
// target cannot read as a dead exit, and a v6 failure
// never decides alone: an exit device with no IPv6 default
// route (measured 2026-12-17) still carries v4, and the
// first landed connect of either family is proof. A
// family with no local address is skipped, not failed.
func exitProbeTargets(v4, v6 netip.Addr) []exitProbeTarget {
	var targets []exitProbeTarget
	if v4.IsValid() {
		targets = append(targets,
			exitProbeTarget{"v4", v4, netip.MustParseAddrPort("1.1.1.1:443")},
			exitProbeTarget{"v4", v4, netip.MustParseAddrPort("8.8.8.8:443")},
			exitProbeTarget{"v4", v4, netip.MustParseAddrPort("9.9.9.9:443")},
		)
	}
	if v6.IsValid() {
		targets = append(targets,
			exitProbeTarget{"v6", v6, netip.MustParseAddrPort("[2606:4700:4700::1111]:443")},
		)
	}
	return targets
}

type exitProbeAttempt struct {
	family   string
	errClass string
}

type exitProbeResult struct {
	ok       bool
	family   string
	attempts []exitProbeAttempt
}

// summary is the desensitized attempt trace for the log:
// family and error class per attempt, never an address.
func (r exitProbeResult) summary() string {
	if len(r.attempts) == 0 {
		return "none"
	}
	parts := make([]string, len(r.attempts))
	for i, attempt := range r.attempts {
		parts[i] = attempt.family + ":" + attempt.errClass
	}
	return strings.Join(parts, ",")
}

// runExitProbeAttempts races every target in parallel
// under one shared budget and returns at the first landed
// connect, cancelling the rest. Sequential attempts took
// up to three budgets to reach a verdict while the peer
// path was still being established after a backend
// restart (real device 2026-12-25), and a silently
// timing-out first target delayed proof from a healthy
// second one by its whole budget. Attempts that already
// failed before the winner landed stay in the summary;
// cancelled losers are not failures and are not recorded.
func runExitProbeAttempts(targets []exitProbeTarget, budget time.Duration, dial func(context.Context, exitProbeTarget) error) exitProbeResult {
	var result exitProbeResult
	if len(targets) == 0 {
		return result
	}
	ctx, cancel := context.WithTimeout(context.Background(), budget)
	defer cancel()
	type outcome struct {
		index int
		err   error
	}
	// Buffered so a dial that ignores its context (the
	// hung-probe shape) never blocks its goroutine on
	// send after the probe has already returned.
	outcomes := make(chan outcome, len(targets))
	for i, target := range targets {
		go func() {
			outcomes <- outcome{i, dial(ctx, target)}
		}()
	}
	recorded := make([]*exitProbeAttempt, len(targets))
	record := func(index int, err error) {
		recorded[index] = &exitProbeAttempt{targets[index].family, classifyExitProbeError(err)}
	}
	flush := func() {
		for _, attempt := range recorded {
			if attempt != nil {
				result.attempts = append(result.attempts, *attempt)
			}
		}
	}
	for range targets {
		out := <-outcomes
		if out.err == nil {
			record(out.index, nil)
			result.ok = true
			result.family = targets[out.index].family
			flush()
			return result
		}
		record(out.index, out.err)
	}
	flush()
	return result
}

// classifyExitProbeError reduces a probe dial error to a
// desensitized class for the log. The raw error is never
// logged (it can carry addresses); the class is what tells
// a silent no-return-path timeout apart from an explicit
// refusal or a missing route. Swallowing the error whole
// is what made two full-budget probe failures undiagnosable
// on a real device (2026-12-17).
func classifyExitProbeError(err error) string {
	if err == nil {
		return "ok"
	}
	if errors.Is(err, context.DeadlineExceeded) || os.IsTimeout(err) {
		return "timeout"
	}
	if errors.Is(err, context.Canceled) {
		return "canceled"
	}
	var netErr net.Error
	if errors.As(err, &netErr) && netErr.Timeout() {
		return "timeout"
	}
	msg := strings.ToLower(err.Error())
	switch {
	case strings.Contains(msg, "connection refused"):
		return "refused"
	case strings.Contains(msg, "no route"), strings.Contains(msg, "unreachable"):
		return "no-route"
	case strings.Contains(msg, "i/o timeout"), strings.Contains(msg, "deadline exceeded"),
		strings.Contains(msg, "timed out"), strings.Contains(msg, "timeout"):
		return "timeout"
	case strings.Contains(msg, "connection reset"):
		return "reset"
	case strings.Contains(msg, "permission denied"), strings.Contains(msg, "operation not permitted"):
		return "denied"
	default:
		return "other"
	}
}

func (t *Tailscale) exitProbeEvidence() (okAt, failAt string, okCount, failCount int64) {
	t.exitGateMu.Lock()
	defer t.exitGateMu.Unlock()
	if !t.exitGate.lastProbeOKAt.IsZero() {
		okAt = t.exitGate.lastProbeOKAt.UTC().Format(time.RFC3339)
	}
	if !t.exitGate.lastProbeFail.IsZero() {
		failAt = t.exitGate.lastProbeFail.UTC().Format(time.RFC3339)
	}
	return okAt, failAt, t.exitGate.probeOKCount, t.exitGate.probeFailCnt
}

func (t *Tailscale) ProxyInfo() C.ProxyInfo {
	info := t.Base.ProxyInfo()
	info.DialerProxy = t.option.DialerProxy
	return info
}

func (t *Tailscale) IsL3Protocol(metadata *C.Metadata) bool {
	return true
}

func (t *Tailscale) Close() error {
	// Reuse refcount: a replaced wrapper closing must not
	// kill the backend the new config is still using.
	t.refsMu.Lock()
	if t.closed {
		t.refsMu.Unlock()
		return nil
	}
	t.refs--
	if t.refs > 0 {
		t.refsMu.Unlock()
		return nil
	}
	t.closed = true
	t.refsMu.Unlock()
	t.releaseStateDir()
	if t.cancel != nil {
		t.cancel()
	}
	if t.unregisterDNSResolver != nil {
		t.unregisterDNSResolver()
	}
	t.startOnce.Do(func() {
		t.startErr = errors.New("tailscale outbound closed")
	})
	if t.server != nil && t.serverStarted { // tsnet.Server.Close() must not be called before or concurrently with Start.
		return t.server.Close()
	}
	return nil
}

// --- exit data-plane evidence ---

func (t *Tailscale) recordExitDial(ok bool, at time.Time) {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	if ok {
		t.lastExitDialOKAt = at
		t.exitDialFailStreak = 0
		t.exitDialOKCount++
	} else {
		t.lastExitDialFailAt = at
		t.exitDialFailStreak++
		t.exitDialFailCount++
	}
}

var (
	errExitFamilyUnsupported = errors.New("exit node does not grant this address family")
	errExitQUICUnproven      = errors.New("QUIC via exit node not proven yet; fall back to TCP")
)

// recordExitTarget is the only dial-evidence writer: one
// record per target outcome. Caller cancellation is not
// exit evidence (the app went away, the path was never
// judged); race losers never reach here at all.
func (t *Tailscale) recordExitTarget(ok bool, err error, at time.Time) {
	if !ok && errors.Is(err, context.Canceled) {
		return
	}
	t.recordExitDial(ok, at)
}

// noteExitFamilies learns which default-route families the
// selected exit actually grants from its AllowedIPs.
func (t *Tailscale) noteExitFamilies(peer *ipnstate.PeerStatus) {
	v4, v6 := false, false
	if peer != nil && peer.AllowedIPs != nil {
		for i := 0; i < peer.AllowedIPs.Len(); i++ {
			prefix := peer.AllowedIPs.At(i)
			if prefix.Bits() != 0 {
				continue
			}
			if prefix.Addr().Is4() {
				v4 = true
			} else {
				v6 = true
			}
		}
	}
	t.exitDialMu.Lock()
	t.exitFamiliesKnown = v4 || v6
	t.exitV4, t.exitV6 = v4, v6
	t.exitDialMu.Unlock()
}

// exitFamilyAllowed reports whether an internet address's
// family can ride the exit. Unknown families (no status
// read yet, or no /0 granted) allow everything: filtering
// on a guess could strand a working dual-stack exit.
func (t *Tailscale) exitFamilyAllowed(addr netip.Addr) bool {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	if !t.exitFamiliesKnown || (t.exitV4 && t.exitV6) {
		return true
	}
	if addr.Unmap().Is4() {
		return t.exitV4
	}
	return t.exitV6
}

// filterExitFamilies drops resolved addresses in families
// the exit does not grant. Tailnet addresses always pass.
func (t *Tailscale) filterExitFamilies(ips []netip.Addr) []netip.Addr {
	kept := ips[:0:0]
	for _, ip := range ips {
		// A fake-ip answer is only meaningful inside this
		// core: dialing it through the exit forwards a
		// synthetic address to the exit device, where it
		// times out (real device 2026-12-25). Drop it so
		// the other resolver's real answer wins.
		if resolver.IsFakeIP(ip) {
			continue
		}
		if tailscaleIsTailnetAddr(ip) || t.exitFamilyAllowed(ip) {
			kept = append(kept, ip)
		}
	}
	return kept
}

// exitUDPProofFresh bounds how long one UDP payload proof
// keeps QUIC allowed; refresh probes renew it while
// carrying, real QUIC payload renews it continuously.
const exitUDPProofFresh = 10 * time.Minute

func (t *Tailscale) recordExitUDPPayload(at time.Time) {
	t.exitDialMu.Lock()
	t.lastExitUDPPayloadAt = at
	t.exitDialMu.Unlock()
}

func (t *Tailscale) exitUDPProven(now time.Time) bool {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	return !t.lastExitUDPPayloadAt.IsZero() && now.Sub(t.lastExitUDPPayloadAt) <= exitUDPProofFresh
}

func (t *Tailscale) exitDialEvidence() (okAt, failAt string, streak int, okCount, failCount int64) {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	if !t.lastExitDialOKAt.IsZero() {
		okAt = t.lastExitDialOKAt.UTC().Format(time.RFC3339)
	}
	if !t.lastExitDialFailAt.IsZero() {
		failAt = t.lastExitDialFailAt.UTC().Format(time.RFC3339)
	}
	return okAt, failAt, t.exitDialFailStreak, t.exitDialOKCount, t.exitDialFailCount
}

func (t *Tailscale) exitDialTimes() (okAt, failAt time.Time) {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	return t.lastExitDialOKAt, t.lastExitDialFailAt
}

func (t *Tailscale) resetExitDialStreak() {
	t.exitDialMu.Lock()
	defer t.exitDialMu.Unlock()
	t.exitDialFailStreak = 0
}

var (
	tailscaleTailnetV4 = netip.MustParsePrefix("100.64.0.0/10")
	tailscaleTailnetV6 = netip.MustParsePrefix("fd7a:115c:a1e0::/48")
)

func tailscaleIsTailnetAddr(addr netip.Addr) bool {
	addr = addr.Unmap()
	return tailscaleTailnetV4.Contains(addr) || tailscaleTailnetV6.Contains(addr)
}

// tailscaleRelayUnreachable reports whether a backend health
// warning says the home relay (DERP) cannot be reached: no
// home relay at all, the home relay connection failing, or
// the home relay gone silent. A relay merely reporting an
// issue (low severity, connection up) does not count.
func tailscaleRelayUnreachable(health []string) bool {
	for _, warning := range health {
		text := strings.ToLower(warning)
		if !strings.Contains(text, "relay") && !strings.Contains(text, "derp") {
			continue
		}
		if strings.Contains(text, "could not connect") ||
			strings.Contains(text, "hasn't heard") ||
			strings.Contains(text, "has not heard") ||
			strings.Contains(text, "timed out") ||
			strings.Contains(text, "unreachable") ||
			strings.Contains(text, "unavailable") {
			return true
		}
	}
	return false
}

// --- front path: direct-first race ---
//
// Direct-first is the built-in entry's default front mode:
// tsnet's own control/DERP TCP dials start direct, and the
// front proxy joins as a fallback after a short head start
// (or at once when direct fails outright). First leg to
// land wins; the loser is cancelled and closed if it lands
// late. Where direct works, login and relay traffic stay
// off the proxy and land faster; where the control plane
// is unreachable direct, the proxy leg still lands it, so
// login never depends on direct working. The other modes
// keep their single-path semantics exactly, and a
// profile-authored outbound with no front-mode keeps the
// legacy reading (dialer-proxy = proxy only, none =
// direct only).

const (
	tailscaleFrontDirectFirst = "direct-first"
	tailscaleFrontAuto        = "auto"
	tailscaleFrontDirect      = "direct"
	tailscaleFrontProxy       = "proxy"

	// tailscaleDirectFirstDelay is direct's head start
	// before the proxy leg joins the race. Long enough for
	// a healthy direct path to win outright (no proxy
	// connection opened at all), short enough that a
	// black-holed direct path costs login well under a
	// second before the fallback is dialing.
	tailscaleDirectFirstDelay = 800 * time.Millisecond
)

// frontMode resolves the effective front mode, applying
// the legacy reading when front-mode is unset or unknown.
func (t *Tailscale) frontMode() string {
	switch strings.TrimSpace(t.option.FrontMode) {
	case tailscaleFrontDirectFirst, tailscaleFrontAuto,
		tailscaleFrontDirect, tailscaleFrontProxy:
		return strings.TrimSpace(t.option.FrontMode)
	default:
		if strings.TrimSpace(t.option.DialerProxy) != "" {
			return tailscaleFrontProxy
		}
		return tailscaleFrontDirect
	}
}

func (t *Tailscale) recordFrontPath(path string, at time.Time) {
	t.dialMu.Lock()
	defer t.dialMu.Unlock()
	t.lastFrontPath = path
	t.lastFrontPathAt = at
}

func (t *Tailscale) frontPath() string {
	t.dialMu.Lock()
	defer t.dialMu.Unlock()
	return t.lastFrontPath
}

// tailscaleFrontPathLabel names a dial outcome's leg for
// shape logs: the landed leg, pending for a lazy relay
// conn still dialing, none for a failure.
func tailscaleFrontPathLabel(path string, err error) string {
	if path != "" {
		return path
	}
	if err == nil {
		return "pending"
	}
	return "none"
}

type tailscaleDialFunc func(ctx context.Context) (net.Conn, error)

type tailscaleRaceResult struct {
	path string
	conn net.Conn
	err  error
}

// raceTailscaleDirectFirst dials direct at once and proxy
// after delay (immediately if direct fails first), and
// returns the first leg to land. The losing leg is
// cancelled; if it still lands, its conn is closed by a
// drain goroutine. Both legs failing returns an error
// naming both, so the failure shape survives. Caller
// cancellation cancels both legs and returns ctx.Err.
func raceTailscaleDirectFirst(ctx context.Context, direct, proxy tailscaleDialFunc, delay time.Duration) (net.Conn, string, error) {
	results := make(chan tailscaleRaceResult, 2)
	directCtx, directCancel := context.WithCancel(ctx)
	defer directCancel()
	proxyCtx, proxyCancel := context.WithCancel(ctx)
	defer proxyCancel()
	start := func(path string, dialCtx context.Context, dial tailscaleDialFunc) {
		go func() {
			conn, err := dial(dialCtx)
			results <- tailscaleRaceResult{path: path, conn: conn, err: err}
		}()
	}
	start("direct", directCtx, direct)
	timer := time.NewTimer(delay)
	defer timer.Stop()
	proxyStarted := false
	startProxy := func() {
		if proxyStarted {
			return
		}
		proxyStarted = true
		start("proxy", proxyCtx, proxy)
	}
	var directErr, proxyErr error
	directDone, proxyDone := false, false
	// drain closes conns from legs still in flight after
	// the race is decided, so a late landing never leaks.
	drain := func(remaining int) {
		if remaining <= 0 {
			return
		}
		go func() {
			for i := 0; i < remaining; i++ {
				if result := <-results; result.conn != nil {
					result.conn.Close()
				}
			}
		}()
	}
	for {
		select {
		case <-timer.C:
			startProxy()
		case <-ctx.Done():
			directCancel()
			proxyCancel()
			remaining := 0
			if !directDone {
				remaining++
			}
			if proxyStarted && !proxyDone {
				remaining++
			}
			drain(remaining)
			return nil, "", ctx.Err()
		case result := <-results:
			if result.path == "direct" {
				directDone = true
			} else {
				proxyDone = true
			}
			if result.err == nil && result.conn != nil {
				if result.path == "direct" {
					proxyCancel()
					if proxyStarted && !proxyDone {
						drain(1)
					}
				} else {
					directCancel()
					if !directDone {
						drain(1)
					}
				}
				return result.conn, result.path, nil
			}
			if result.conn != nil {
				result.conn.Close()
			}
			if result.path == "direct" {
				directErr = result.err
				// Direct failed outright: the fallback
				// starts now, not after the head start.
				startProxy()
			} else {
				proxyErr = result.err
			}
			if directDone && proxyDone {
				return nil, "", fmt.Errorf("direct-first dial failed: direct: %v; proxy: %v", directErr, proxyErr)
			}
		}
	}
}

// --- DERP dial budget through a front proxy ---
//
// derphttp gives each DERP node 1.5s to TCP-connect
// (dialNodeTimeout), an assumption baked in for direct
// dials. Through a front proxy — phone to proxy node
// (possibly a chained entry/landing pair) to the relay —
// that budget routinely expires before the connection
// lands, while the control plane (longer budgets) works
// fine: login and peers sync, the home relay never
// connects, and exit dials black-hole (real device
// 2026-12-17: connected, exit "active", rx 0 B, Hong Kong
// relay unreachable). The connect as a whole still has a
// 10s budget in derphttp, so the fix is to let the TCP
// dial keep running past the 1.5s node budget and hand
// back a lazy conn: TLS handshake reads/writes wait for
// the real connection, bounded by the caller's outer
// connect budget closing the conn. Only the DERP node
// shape gets this treatment — a proxy leg configured
// (proxy-only modes, or direct-first with its fallback),
// TCP, relay port, and a caller deadline too short for a
// proxied dial; every other system dial keeps its exact
// semantics. In direct-first the whole race rides inside
// the lazy conn: direct may land past the node budget, or
// the proxy fallback (joining at 800ms) may, and the
// landing callback records which leg actually carried it.

func tailscaleDERPDialShape(frontProxy, network, address string, ctx context.Context, now time.Time) bool {
	if strings.TrimSpace(frontProxy) == "" {
		return false
	}
	if !strings.HasPrefix(network, "tcp") {
		return false
	}
	if port := tailscaleDialPort(address); port != "443" && port != "3340" {
		return false
	}
	deadline, ok := ctx.Deadline()
	if !ok {
		return false
	}
	remaining := deadline.Sub(now)
	return remaining > 0 && remaining <= 2*time.Second
}

type tailscaleDialResult struct {
	conn net.Conn
	path string
	err  error
}

// systemDial is tsnet's SystemDialer body: one control /
// DERP / logtail dial on the configured front path,
// returning the leg that landed it ("direct" or "proxy";
// "" while a lazy relay conn is still dialing). Control
// dials get the race in direct-first mode exactly like
// DERP dials; only the DERP node shape additionally gets
// the lazy-conn budget treatment below.
func (t *Tailscale) systemDial(ctx context.Context, network, address string) (net.Conn, string, error) {
	mode := t.frontMode()
	hasProxy := strings.TrimSpace(t.option.DialerProxy) != ""
	derpShape := tailscaleDERPDialShape(t.option.DialerProxy, network, address, ctx, time.Now())
	directDialer := t.directDialer
	if directDialer == nil {
		directDialer = t.dialer
	}
	proxyDialer := t.dialer
	if proxyDialer == nil {
		proxyDialer = directDialer
	}
	// Prefer IPv4 for relay dials through a front proxy.
	// derphttp races the families with an IPv6 head start
	// (the phone's own IPv6 works), but the proxy egress
	// often has no IPv6: the proxy accepts the connection,
	// the remote dial fails "network is unreachable", and
	// the relay connect dies as EOF in the TLS handshake —
	// repeatedly, because the race keeps picking IPv6
	// first (real-device log 2026-12-17: home relay EOF /
	// network-unreachable through the front group while
	// control plane and peers were fine). Holding the
	// proxy leg's IPv6 dial back lets IPv4 land first;
	// IPv6 remains the fallback when IPv4 does not. The
	// direct leg is never held: the device's own IPv6 is
	// exactly what direct-first is trying first.
	holdProxyIPv6 := func(dialCtx context.Context) error {
		if !derpShape || network != "tcp6" {
			return nil
		}
		timer := time.NewTimer(600 * time.Millisecond)
		defer timer.Stop()
		select {
		case <-timer.C:
			return nil
		case <-dialCtx.Done():
			return dialCtx.Err()
		}
	}
	dialOnce := func(dialCtx context.Context) (net.Conn, string, error) {
		switch {
		case mode == tailscaleFrontDirectFirst && hasProxy && strings.HasPrefix(network, "tcp"):
			return raceTailscaleDirectFirst(dialCtx,
				func(legCtx context.Context) (net.Conn, error) {
					return directDialer.DialContext(legCtx, network, address)
				},
				func(legCtx context.Context) (net.Conn, error) {
					if err := holdProxyIPv6(legCtx); err != nil {
						return nil, err
					}
					return proxyDialer.DialContext(legCtx, network, address)
				},
				tailscaleDirectFirstDelay)
		case mode == tailscaleFrontDirect || mode == tailscaleFrontDirectFirst:
			// Pure direct, direct-first with no usable
			// proxy fallback, or a non-TCP dial (the race
			// is a TCP shape; UDP stays on the device
			// socket like magicsock).
			conn, err := directDialer.DialContext(dialCtx, network, address)
			return conn, "direct", err
		default:
			// Auto / named proxy: the configured dialer
			// only, exactly as before. With no proxy leg
			// (loop-guarded pick refused) that dialer is
			// plain, and the path honestly reads direct.
			if err := holdProxyIPv6(dialCtx); err != nil {
				return nil, "", err
			}
			conn, err := proxyDialer.DialContext(dialCtx, network, address)
			if hasProxy {
				return conn, "proxy", err
			}
			return conn, "direct", err
		}
	}
	if !derpShape {
		return dialOnce(ctx)
	}
	// The dial outlives the caller's node budget but not
	// the connect budget around it (derphttp closes the
	// conn at 10s); 9s keeps a stuck dial from lingering.
	dialCtx, cancel := context.WithTimeout(context.WithoutCancel(ctx), 9*time.Second)
	results := make(chan tailscaleDialResult, 1)
	go func() {
		conn, path, err := dialOnce(dialCtx)
		results <- tailscaleDialResult{conn: conn, path: path, err: err}
	}()
	select {
	case result := <-results:
		cancel()
		return result.conn, result.path, result.err
	case <-ctx.Done():
		log.Infoln("[Tailscale](%s) relay dial past caller budget; continuing mode=%s", t.option.Name, mode)
		return newTailscaleLazyConn(results, cancel, func(result tailscaleDialResult, closed bool) {
			if closed {
				return
			}
			if result.err == nil && result.path != "" {
				t.recordFrontPath(result.path, time.Now())
				log.Infoln("[Tailscale](%s) relay dial landed path=%s mode=%s", t.option.Name, result.path, mode)
			} else if result.err != nil {
				t.recordDialFailure(tailscaleDialClass(address), tailscaleErrClass(result.err), time.Now())
				log.Infoln("[Tailscale](%s) relay dial failed mode=%s err=%s", t.option.Name, mode, tailscaleErrClass(result.err))
			}
		}), "", nil
	}
}

// tailscaleLazyConn is a net.Conn whose underlying
// connection is still being dialed. Reads and writes wait
// for it (honouring deadlines set meanwhile); a dial
// failure surfaces on first use, which is where the TLS
// handshake meets it.
type tailscaleLazyConn struct {
	done   chan struct{}
	cancel context.CancelFunc

	mu            sync.Mutex
	conn          net.Conn
	err           error
	closed        bool
	readDeadline  time.Time
	writeDeadline time.Time
}

// newTailscaleLazyConn wraps a still-dialing relay conn.
// onResolve (may be nil) fires once the dial lands or
// fails, with closed reporting whether the caller had
// already given up — the front-path evidence hook, so a
// lazy landing still records which leg carried it.
func newTailscaleLazyConn(results <-chan tailscaleDialResult, cancel context.CancelFunc, onResolve func(result tailscaleDialResult, closed bool)) *tailscaleLazyConn {
	lazy := &tailscaleLazyConn{done: make(chan struct{}), cancel: cancel}
	go func() {
		result := <-results
		lazy.mu.Lock()
		lazy.conn, lazy.err = result.conn, result.err
		closed := lazy.closed
		readDeadline, writeDeadline := lazy.readDeadline, lazy.writeDeadline
		lazy.mu.Unlock()
		if result.conn != nil {
			if closed {
				result.conn.Close()
			} else {
				if !readDeadline.IsZero() {
					_ = result.conn.SetReadDeadline(readDeadline)
				}
				if !writeDeadline.IsZero() {
					_ = result.conn.SetWriteDeadline(writeDeadline)
				}
			}
		}
		if onResolve != nil {
			onResolve(result, closed)
		}
		close(lazy.done)
	}()
	return lazy
}

func (c *tailscaleLazyConn) wait(deadline time.Time) (net.Conn, error) {
	if !deadline.IsZero() {
		timer := time.NewTimer(time.Until(deadline))
		defer timer.Stop()
		select {
		case <-c.done:
		case <-timer.C:
			return nil, os.ErrDeadlineExceeded
		}
	} else {
		<-c.done
	}
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.closed {
		return nil, net.ErrClosed
	}
	if c.err != nil {
		return nil, c.err
	}
	if c.conn == nil {
		return nil, net.ErrClosed
	}
	return c.conn, nil
}

func (c *tailscaleLazyConn) Read(b []byte) (int, error) {
	c.mu.Lock()
	deadline := c.readDeadline
	c.mu.Unlock()
	conn, err := c.wait(deadline)
	if err != nil {
		return 0, err
	}
	return conn.Read(b)
}

func (c *tailscaleLazyConn) Write(b []byte) (int, error) {
	c.mu.Lock()
	deadline := c.writeDeadline
	c.mu.Unlock()
	conn, err := c.wait(deadline)
	if err != nil {
		return 0, err
	}
	return conn.Write(b)
}

func (c *tailscaleLazyConn) Close() error {
	c.mu.Lock()
	already := c.closed
	c.closed = true
	conn := c.conn
	c.mu.Unlock()
	if c.cancel != nil {
		c.cancel()
	}
	if already {
		return nil
	}
	if conn != nil {
		return conn.Close()
	}
	// Still dialing: the completion goroutine closes the
	// connection when it lands.
	return nil
}

func (c *tailscaleLazyConn) LocalAddr() net.Addr {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.conn != nil {
		return c.conn.LocalAddr()
	}
	return &net.TCPAddr{}
}

func (c *tailscaleLazyConn) RemoteAddr() net.Addr {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.conn != nil {
		return c.conn.RemoteAddr()
	}
	return &net.TCPAddr{}
}

func (c *tailscaleLazyConn) SetDeadline(deadline time.Time) error {
	if err := c.SetReadDeadline(deadline); err != nil {
		return err
	}
	return c.SetWriteDeadline(deadline)
}

func (c *tailscaleLazyConn) SetReadDeadline(deadline time.Time) error {
	c.mu.Lock()
	c.readDeadline = deadline
	conn := c.conn
	c.mu.Unlock()
	if conn != nil {
		return conn.SetReadDeadline(deadline)
	}
	return nil
}

func (c *tailscaleLazyConn) SetWriteDeadline(deadline time.Time) error {
	c.mu.Lock()
	c.writeDeadline = deadline
	conn := c.conn
	c.mu.Unlock()
	if conn != nil {
		return conn.SetWriteDeadline(deadline)
	}
	return nil
}

// AsTailscale unwraps adapter wrappers (the auto-close wrapper
// every parsed proxy carries) to the tailscale outbound, or
// returns nil. A plain type assertion on Adapter() never
// matches in the running core, which made the app's status
// line report not-running while the outbound was present.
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
