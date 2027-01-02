package dns

import (
	"context"
	"errors"
	"fmt"
	"net"
	"net/netip"
	"strconv"
	"strings"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/picker"
	"github.com/metacubex/mihomo/component/ech/echparser"
	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/log"

	D "github.com/miekg/dns"
	"github.com/samber/lo"
	"golang.org/x/exp/slices"
)

const (
	MaxMsgSize = 65535
)

const serverFailureCacheTTL uint32 = 5

func minimalTTL(records []D.RR) uint32 {
	rr := lo.MinBy(records, func(r1 D.RR, r2 D.RR) bool {
		return r1.Header().Ttl < r2.Header().Ttl
	})
	if rr == nil {
		return 0
	}
	return rr.Header().Ttl
}

func updateTTL(records []D.RR, ttl uint32) {
	if len(records) == 0 {
		return
	}
	delta := minimalTTL(records) - ttl
	for i := range records {
		records[i].Header().Ttl = lo.Clamp(records[i].Header().Ttl-delta, 1, records[i].Header().Ttl)
	}
}

// getMsgFromCache returns a cached dns message if it exists, otherwise returns nil.
// the returned msg is a copy of the original msg, so it can be modified without affecting the original msg.
func getMsgFromCache(c dnsCache, q D.Question) (*D.Msg, time.Time, bool) {
	msg, expireTime, hit := c.GetWithExpire(q.String())
	if msg != nil {
		msg = msg.Copy() // never modify the original msg
	}
	return msg, expireTime, hit
}

// putMsgToCache puts a dns message into the cache.
// the msg is copied before being stored in the cache, so it can be modified without affecting the original msg.
func putMsgToCache(c dnsCache, q D.Question, msg *D.Msg) {
	// skip dns cache for acme challenge
	if q.Qtype == D.TypeTXT && strings.HasPrefix(q.Name, "_acme-challenge.") {
		log.Debugln("[DNS] dns cache ignored because of acme challenge for: %s", q.Name)
		return
	}

	msg = msg.Copy() // never modify the original msg

	// OPT RRs MUST NOT be cached, forwarded, or stored in or loaded from master files.
	msg.Extra = lo.Filter(msg.Extra, func(rr D.RR, index int) bool {
		return rr.Header().Rrtype != D.TypeOPT
	})

	var ttl uint32
	if msg.Rcode == D.RcodeServerFailure {
		// [...] a resolver MAY cache a server failure response.
		// If it does so it MUST NOT cache it for longer than five (5) minutes [...]
		ttl = serverFailureCacheTTL
	} else {
		ttl = minimalTTL(lo.Concat(msg.Answer, msg.Ns, msg.Extra))
	}
	if ttl == 0 {
		return
	}

	c.SetWithExpire(q.String(), msg, time.Now().Add(time.Duration(ttl)*time.Second))
}

func setMsgTTL(msg *D.Msg, ttl uint32) {
	for _, answer := range msg.Answer {
		answer.Header().Ttl = ttl
	}

	for _, ns := range msg.Ns {
		ns.Header().Ttl = ttl
	}

	for _, extra := range msg.Extra {
		if extra.Header().Rrtype == D.TypeOPT { // TTL section in OPT is the extended RCODE and flags (RFC 6891), not real TTL value
			continue
		}
		extra.Header().Ttl = ttl
	}
}

func updateMsgTTL(msg *D.Msg, ttl uint32) {
	updateTTL(msg.Answer, ttl)
	updateTTL(msg.Ns, ttl)
	updateTTL(msg.Extra, ttl)
}

func isIPRequest(q D.Question) bool {
	return q.Qclass == D.ClassINET && (q.Qtype == D.TypeA || q.Qtype == D.TypeAAAA || q.Qtype == D.TypeCNAME)
}

func transform(servers []NameServer, resolver resolver.Resolver) []dnsClient {
	ret := make([]dnsClient, 0, len(servers))
	for _, s := range servers {
		var c dnsClient
		switch s.Net {
		case "tls":
			c = newDoTClient(s.Addr, resolver, s.Params, s.ProxyAdapter, s.ProxyName)
		case "https":
			c = newDoHClient(s.Addr, resolver, s.PreferH3, s.Params, s.ProxyAdapter, s.ProxyName)
		case "dhcp":
			c = newDHCPClient(s.Addr)
		case "system":
			c = newSystemClient()
		case "tailscale":
			c = newTailscaleClient(s.Addr)
		case "easytier":
			c = newEasyTierClient(s.Addr)
		case "rcode":
			c = newRCodeClient(s.Addr)
		case "quic":
			c = newDoQ(s.Addr, resolver, s.Params, s.ProxyAdapter, s.ProxyName)
		default:
			c = newClient(s.Addr, resolver, s.Net, s.Params, s.ProxyAdapter, s.ProxyName)
		}
		c = rewrapClient(c, s.Params)
		ret = append(ret, c)
	}
	return ret
}

// rewrapClient peels any existing wrapper layers off c to reach the raw transport
// client, then re-wraps it according to params. Passing a raw client is fine (the
// peel is a no-op), which lets a shared raw transport be re-wrapped per name server.
func rewrapClient(c dnsClient, params map[string]string) dnsClient {
	for {
		u, ok := c.(interface{ Unwrap() dnsClient })
		if !ok {
			break
		}
		c = u.Unwrap()
	}
	c = wrapClientWithEdns0Subnet(c, params)
	c = wrapClientWithDisableTypes(c, params)
	return c
}

// isWrapperOnlyParam reports whether a param only affects the wrapper layer and not
// the transport connection, so it can be ignored when comparing transports.
func isWrapperOnlyParam(key string) bool {
	return isDisableTypesParam(key) || isEdns0SubnetParam(key)
}

type clientWithDisableTypes struct {
	dnsClient
	disableTypes map[uint16]struct{}
}

func (c clientWithDisableTypes) ExchangeContext(ctx context.Context, m *D.Msg) (msg *D.Msg, err error) {
	// filter dns request
	if slices.ContainsFunc(m.Question, c.inQuestion) {
		// In fact, DNS requests are not allowed to contain multiple questions:
		// https://stackoverflow.com/questions/4082081/requesting-a-and-aaaa-records-in-single-dns-query/4083071
		// so, when we find a question containing the type, we can simply discard the entire dns request.
		return handleMsgWithEmptyAnswer(m), nil
	}

	// do real exchange
	msg, err = c.dnsClient.ExchangeContext(ctx, m)
	if err != nil {
		return
	}

	// filter dns response
	msg.Answer = slices.DeleteFunc(msg.Answer, c.inRR)
	msg.Ns = slices.DeleteFunc(msg.Ns, c.inRR)
	msg.Extra = slices.DeleteFunc(msg.Extra, c.inRR)
	return
}

func (c clientWithDisableTypes) inQuestion(q D.Question) bool {
	_, ok := c.disableTypes[q.Qtype]
	return ok
}

func (c clientWithDisableTypes) inRR(rr D.RR) bool {
	_, ok := c.disableTypes[rr.Header().Rrtype]
	return ok
}

func (c clientWithDisableTypes) Unwrap() dnsClient { return c.dnsClient }

// isDisableTypesParam reports the params consumed by wrapClientWithDisableTypes.
func isDisableTypesParam(key string) bool {
	switch key {
	case "disable-ipv4", "disable-ipv6":
		return true
	}
	return strings.HasPrefix(key, "disable-qtype-")
}

func wrapClientWithDisableTypes(c dnsClient, params map[string]string) dnsClient {
	disableTypes := make(map[uint16]struct{})
	if params["disable-ipv4"] == "true" {
		disableTypes[D.TypeA] = struct{}{}
	}
	if params["disable-ipv6"] == "true" {
		disableTypes[D.TypeAAAA] = struct{}{}
	}
	for key, value := range params {
		const prefix = "disable-qtype-"
		if strings.HasPrefix(key, prefix) && value == "true" { // eg: disable-qtype-65=true
			qType, err := strconv.ParseUint(key[len(prefix):], 10, 16)
			if err != nil {
				continue
			}
			if _, ok := D.TypeToRR[uint16(qType)]; !ok { // check valid RR_Header.Rrtype and Question.qtype
				continue
			}
			disableTypes[uint16(qType)] = struct{}{}
		}
	}
	if len(disableTypes) > 0 {
		return clientWithDisableTypes{c, disableTypes}
	}
	return c
}

type clientWithEdns0Subnet struct {
	dnsClient
	ecsPrefix   netip.Prefix
	ecsOverride bool
}

func (c clientWithEdns0Subnet) ExchangeContext(ctx context.Context, m *D.Msg) (*D.Msg, error) {
	m = m.Copy()
	setEdns0Subnet(m, c.ecsPrefix, c.ecsOverride)
	return c.dnsClient.ExchangeContext(ctx, m)
}

func (c clientWithEdns0Subnet) Unwrap() dnsClient { return c.dnsClient }

// isEdns0SubnetParam reports the params consumed by wrapClientWithEdns0Subnet.
func isEdns0SubnetParam(key string) bool {
	switch key {
	case "ecs", "ecs-override":
		return true
	}
	return false
}

func wrapClientWithEdns0Subnet(c dnsClient, params map[string]string) dnsClient {
	var ecsPrefix netip.Prefix
	var ecsOverride bool
	if ecs := params["ecs"]; ecs != "" {
		prefix, err := netip.ParsePrefix(ecs)
		if err != nil {
			addr, err := netip.ParseAddr(ecs)
			if err != nil {
				log.Warnln("DNS [%s] config with invalid ecs: %s", c.Address(), ecs)
			} else {
				ecsPrefix = netip.PrefixFrom(addr, addr.BitLen())
			}
		} else {
			ecsPrefix = prefix
		}
	}

	if ecsPrefix.IsValid() {
		log.Debugln("DNS [%s] config with ecs: %s", c.Address(), ecsPrefix)
		if params["ecs-override"] == "true" {
			ecsOverride = true
		}
		return clientWithEdns0Subnet{c, ecsPrefix, ecsOverride}
	}
	return c
}

func handleMsgWithEmptyAnswer(r *D.Msg) *D.Msg {
	msg := &D.Msg{}
	msg.Answer = []D.RR{}

	msg.SetRcode(r, D.RcodeSuccess)
	msg.Authoritative = true
	msg.RecursionAvailable = true

	return msg
}

func msgToIP(msg *D.Msg) (ips []netip.Addr) {
	for _, answer := range msg.Answer {
		var ip netip.Addr
		switch ans := answer.(type) {
		case *D.AAAA:
			ip, _ = netip.AddrFromSlice(ans.AAAA)
		case *D.A:
			ip, _ = netip.AddrFromSlice(ans.A)
		default:
			continue
		}
		if !ip.IsValid() {
			continue
		}
		ip = ip.Unmap()
		ips = append(ips, ip)
	}
	return
}

func msgToDomain(msg *D.Msg) string {
	if len(msg.Question) > 0 {
		return strings.TrimRight(msg.Question[0].Name, ".")
	}

	return ""
}

func msgToQtype(msg *D.Msg) (uint16, string) {
	if len(msg.Question) > 0 {
		qType := msg.Question[0].Qtype
		return qType, D.Type(qType).String()
	}
	return 0, ""
}

func msgToHTTPSRRInfo(msg *D.Msg) string {
	var alpns []string
	var publicName string
	var hasIPv4, hasIPv6 bool

	collect := func(rrs []D.RR) {
		for _, rr := range rrs {
			httpsRR, ok := rr.(*D.HTTPS)
			if !ok {
				continue
			}

			for _, kv := range httpsRR.Value {
				switch v := kv.(type) {
				case *D.SVCBAlpn:
					if len(alpns) == 0 && len(v.Alpn) > 0 {
						alpns = append(alpns, v.Alpn...)
					}
				case *D.SVCBIPv4Hint:
					if len(v.Hint) > 0 {
						hasIPv4 = true
					}
				case *D.SVCBIPv6Hint:
					if len(v.Hint) > 0 {
						hasIPv6 = true
					}
				case *D.SVCBECHConfig:
					if publicName == "" && len(v.ECH) > 0 {
						if cfgs, err := echparser.ParseECHConfigList(v.ECH); err == nil && len(cfgs) > 0 {
							publicName = string(cfgs[0].PublicName)
						}
					}
				}
			}
		}
	}

	collect(msg.Answer)

	//TODO: Do we need to process the data in msg.Extra?
	//      If so, do we need to validate whether the domain names within it match our request?
	//      To simplify the problem, let's ignore it for now.
	//collect(msg.Extra)

	if len(alpns) == 0 && publicName == "" && !hasIPv4 && !hasIPv6 {
		return ""
	}

	var parts []string
	if len(alpns) > 0 {
		parts = append(parts, "alpn:"+strings.Join(alpns, ","))
	}
	if publicName != "" {
		parts = append(parts, "pn:"+publicName)
	}
	if hasIPv4 {
		parts = append(parts, "ipv4hint")
	}
	if hasIPv6 {
		parts = append(parts, "ipv6hint")
	}

	return strings.Join(parts, ";")
}

func msgToLogString(msg *D.Msg) string {
	qType, qTypeStr := msgToQtype(msg)
	switch qType {
	case D.TypeHTTPS:
		return fmt.Sprintf("[%s] %s", msgToHTTPSRRInfo(msg), qTypeStr)
	default:
		return fmt.Sprintf("%s %s", msgToIP(msg), qTypeStr)
	}
}

// dnsEmptyAnswerGrace bounds how long an IP query waits for a
// non-empty answer after the first resolver replied with an
// empty (NODATA) success. Domestic bootstrap resolvers routinely
// return empty A/AAAA for foreign proxy-server hostnames while a
// sibling resolver in the same batch has the real answer; the
// old first-success race let the empty answer win, cancel the
// rest, and surface as a bare "couldn't find ip" (and negative-
// cache it). Empty still wins after the grace, or when every
// client has settled, so a genuinely absent record stays fast.
var dnsEmptyAnswerGrace = 300 * time.Millisecond

// dnsV6NameserverStagger bounds how long an IPv6-literal
// nameserver in a mixed batch waits before dialing, giving the
// IPv4 (and hostname/system) nameservers a head start
// (PRE v1.20.4-chain.36-pre1). A v6 nameserver dialed through
// a Tailscale exit node that cannot carry v6 failed
// unreachable on every query and burned the dial budget even
// though the v4 entries in the same batch answered; with the
// stagger, a prompt v4 answer cancels the batch before the v6
// dial ever starts, and a slow or failing v4 tier still gets
// the v6 attempt 300ms in — dual-stack is preserved, v6 is
// only deprioritised as a nameserver transport, never removed
// (no ipv4_only, fake-ip/TUN v6 untouched). A batch with no
// non-v6 client dials immediately: v6-only stays v6-only.
var dnsV6NameserverStagger = 300 * time.Millisecond

// nameserverIsIPv6Literal reports whether a client's endpoint
// host is an IPv6 literal. Hostnames, system/dhcp/tailscale
// forms and IPv4 literals are not: their transport family is
// chosen at dial time (already IPv4-preferring) or is not an
// internet family at all.
func nameserverIsIPv6Literal(c dnsClient) bool {
	addr := c.Address()
	if i := strings.Index(addr, "://"); i >= 0 {
		addr = addr[i+3:]
	}
	if i := strings.IndexAny(addr, "/?#"); i >= 0 {
		addr = addr[:i]
	}
	host := addr
	if h, _, err := net.SplitHostPort(addr); err == nil {
		host = h
	}
	ip, err := netip.ParseAddr(strings.Trim(host, "[]"))
	return err == nil && ip.Unmap().Is6()
}

// v6StaggerFor returns the start delay for one client in a
// batch: the stagger only when the batch also carries a
// non-v6 client that can answer first.
func v6StaggerFor(clients []dnsClient, c dnsClient) time.Duration {
	if !nameserverIsIPv6Literal(c) {
		return 0
	}
	for _, other := range clients {
		if !nameserverIsIPv6Literal(other) {
			return dnsV6NameserverStagger
		}
	}
	return 0
}

// waitStagger sleeps for d or until ctx ends; false means the
// batch already settled and the dial must not start.
func waitStagger(ctx context.Context, d time.Duration) bool {
	if d <= 0 {
		return true
	}
	timer := time.NewTimer(d)
	defer timer.Stop()
	select {
	case <-timer.C:
		return true
	case <-ctx.Done():
		return false
	}
}

// Nameserver endpoint cooldown (2027-01-02 device log): one
// domestic DoH endpoint refused every dial all day while its
// siblings answered, so every query re-dialed the dead endpoint
// and logged another DIRECT purpose=dns refused warning (105 in
// one export). A client that fails with a real transport error
// (not a sibling-won cancellation) is skipped for a minute when
// siblings remain; if every client is cooling down the batch
// still tries them all, and any success clears the mark.
var dnsClientCooldown = struct {
	sync.Mutex
	until map[string]time.Time
}{until: map[string]time.Time{}}

var dnsCooldownDuration = time.Minute

func dnsMarkClientFailure(c dnsClient, err error) {
	if err == nil || errors.Is(err, context.Canceled) || errors.Is(err, context.DeadlineExceeded) {
		return
	}
	dnsClientCooldown.Lock()
	dnsClientCooldown.until[c.Address()] = time.Now().Add(dnsCooldownDuration)
	dnsClientCooldown.Unlock()
}

func dnsMarkClientSuccess(c dnsClient) {
	dnsClientCooldown.Lock()
	delete(dnsClientCooldown.until, c.Address())
	dnsClientCooldown.Unlock()
}

func dnsFilterCoolingClients(clients []dnsClient) []dnsClient {
	if len(clients) < 2 {
		return clients
	}
	now := time.Now()
	dnsClientCooldown.Lock()
	defer dnsClientCooldown.Unlock()
	kept := make([]dnsClient, 0, len(clients))
	for _, c := range clients {
		if until, ok := dnsClientCooldown.until[c.Address()]; ok && now.Before(until) {
			continue
		}
		kept = append(kept, c)
	}
	if len(kept) == 0 {
		return clients
	}
	return kept
}

func batchExchange(ctx context.Context, clients []dnsClient, m *D.Msg) (msg *D.Msg, cache bool, err error) {
	cache = true
	clients = dnsFilterCoolingClients(clients)
	domain := msgToDomain(m)
	_, qTypeStr := msgToQtype(m)
	for _, client := range clients {
		if _, isRCodeClient := client.(rcodeClient); isRCodeClient {
			msg, err = client.ExchangeContext(ctx, m)
			return msg, false, err
		}
	}
	if len(m.Question) == 0 || !isIPRequest(m.Question[0]) {
		fast, fctx := picker.WithTimeout[*D.Msg](ctx, resolver.DNSTimeout())
		defer fast.Close()
		for _, client := range clients {
			client := client
			stagger := v6StaggerFor(clients, client)
			fast.Go(func() (*D.Msg, error) {
				if !waitStagger(fctx, stagger) {
					return nil, fctx.Err()
				}
				log.Debugln("[DNS] resolve %s %s from %s", domain, qTypeStr, client.Address())
				m, err := client.ExchangeContext(fctx, m)
				if err != nil {
					dnsMarkClientFailure(client, err)
					return nil, err
				} else if m.Rcode == D.RcodeServerFailure || m.Rcode == D.RcodeRefused {
					return nil, errors.New("server failure: " + D.RcodeToString[m.Rcode])
				}
				dnsMarkClientSuccess(client)
				log.Debugln("[DNS] %s --> %s from %s", domain, msgToLogString(m), client.Address())
				return m, nil
			})
		}
		msg = fast.Wait()
		if msg == nil {
			err = errors.New("all DNS requests failed")
			if fErr := fast.Error(); fErr != nil {
				err = fmt.Errorf("%w, first error: %w", err, fErr)
			}
		}
		return
	}

	// IP request: race for the first non-empty answer. An empty
	// success is remembered as the fallback, never the winner
	// while siblings are still in flight (grace-bounded).
	rctx, cancel := context.WithTimeout(ctx, resolver.DNSTimeout())
	defer cancel()
	type exchangeResult struct {
		msg    *D.Msg
		err    error
		client dnsClient
	}
	results := make(chan exchangeResult, len(clients))
	for _, client := range clients {
		client := client
		stagger := v6StaggerFor(clients, client)
		go func() {
			if !waitStagger(rctx, stagger) {
				results <- exchangeResult{err: rctx.Err()}
				return
			}
			log.Debugln("[DNS] resolve %s %s from %s", domain, qTypeStr, client.Address())
			m, err := client.ExchangeContext(rctx, m)
			if err == nil && (m.Rcode == D.RcodeServerFailure || m.Rcode == D.RcodeRefused) {
				err = errors.New("server failure: " + D.RcodeToString[m.Rcode])
				m = nil
			}
			if err == nil {
				dnsMarkClientSuccess(client)
				log.Debugln("[DNS] %s --> %s from %s", domain, msgToLogString(m), client.Address())
			} else {
				// Mark here, not in the collecting loop: the
				// loop returns on the first non-empty answer
				// and may never read this failure.
				dnsMarkClientFailure(client, err)
			}
			results <- exchangeResult{msg: m, err: err, client: client}
		}()
	}
	var emptyMsg *D.Msg
	var firstErr error
	var grace *time.Timer
	var graceC <-chan time.Time
	defer func() {
		if grace != nil {
			grace.Stop()
		}
	}()
	for pending := len(clients); pending > 0; {
		select {
		case res := <-results:
			pending--
			if res.err != nil {
				if res.client != nil {
					dnsMarkClientFailure(res.client, res.err)
				}
				if firstErr == nil {
					firstErr = res.err
				}
				continue
			}
			if res.client != nil {
				dnsMarkClientSuccess(res.client)
			}
			if len(msgToIP(res.msg)) > 0 {
				return res.msg, true, nil
			}
			if emptyMsg == nil {
				emptyMsg = res.msg
				grace = time.NewTimer(dnsEmptyAnswerGrace)
				graceC = grace.C
			}
		case <-graceC:
			return emptyMsg, true, nil
		case <-rctx.Done():
			if emptyMsg != nil {
				return emptyMsg, true, nil
			}
			if firstErr == nil {
				firstErr = rctx.Err()
			}
			return nil, true, fmt.Errorf("all DNS requests failed, first error: %w", firstErr)
		}
	}
	if emptyMsg != nil {
		return emptyMsg, true, nil
	}
	err = errors.New("all DNS requests failed")
	if firstErr != nil {
		err = fmt.Errorf("%w, first error: %w", err, firstErr)
	}
	return nil, true, err
}
