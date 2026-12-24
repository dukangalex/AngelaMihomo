package main

import (
	"context"
	"crypto/ecdsa"
	"crypto/elliptic"
	"crypto/rand"
	"crypto/x509"
	"encoding/base64"
	"fmt"
	"io"
	"net"
	"net/netip"
	"os"
	"path/filepath"
	"runtime"
	"runtime/debug"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/tunnel"
)

// TestMemLeakLongChurn is the env-gated long regression for the
// combined23 memory work. It deliberately uses only synthetic
// local endpoints and generated throwaway keys. The shape mixes
// the three earlier harnesses: 210k provider entries, repeated
// forced applies, DIRECT TCP churn, fake-ip churn, log flood and
// stateful outbound replacement/dial churn. It proves bounded
// synthetic behaviour only; it is not a real-device verdict.
//
// Run with:
//
//	MEMLEAK_LONG=1 go test -run '^TestMemLeakLongChurn$' -count=1 -v -timeout 600s .
func memLongAllocMiB() float64 {
	debug.FreeOSMemory()
	var m runtime.MemStats
	runtime.ReadMemStats(&m)
	return float64(m.HeapAlloc) / 1048576
}

func memLongMeasure(t *testing.T, label string) (float64, int) {
	t.Helper()
	alloc := memLongAllocMiB()
	goroutines := runtime.NumGoroutine()
	t.Logf("%s alloc=%.1fMiB goroutines=%d", label, alloc, goroutines)
	if alloc > 65 {
		t.Fatalf("%s alloc=%.1fMiB exceeds 65MiB core target", label, alloc)
	}
	return alloc, goroutines
}

func TestMemLeakLongChurn(t *testing.T) {
	if os.Getenv("MEMLEAK_LONG") != "1" {
		t.Skip("set MEMLEAK_LONG=1 to run the long memory churn regression")
	}

	home := t.TempDir()
	previousHome := constant.Path.HomeDir()
	constant.SetHomeDir(home)
	defer constant.SetHomeDir(previousHome)

	ln, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer ln.Close()
	go func() {
		for {
			c, err := ln.Accept()
			if err != nil {
				return
			}
			go func(conn net.Conn) {
				defer conn.Close()
				_, _ = io.Copy(conn, conn)
			}(c)
		}
	}()
	echoPort := ln.Addr().(*net.TCPAddr).Port

	priv, err := ecdsa.GenerateKey(elliptic.P256(), rand.Reader)
	if err != nil {
		t.Fatal(err)
	}
	privDer, err := x509.MarshalECPrivateKey(priv)
	if err != nil {
		t.Fatal(err)
	}
	pubDer, err := x509.MarshalPKIXPublicKey(&priv.PublicKey)
	if err != nil {
		t.Fatal(err)
	}
	privB64 := base64.StdEncoding.EncodeToString(privDer)
	pubB64 := base64.StdEncoding.EncodeToString(pubDer)

	var b strings.Builder
	b.WriteString("mode: rule\nlog-level: info\ndns:\n  enable: true\n  enhanced-mode: fake-ip\n  fake-ip-range: 198.18.0.1/16\n  nameserver: [223.5.5.5]\nproxies:\n")
	for i := 0; i < 60; i++ {
		fmt.Fprintf(&b, "  - {name: P%d, type: ss, server: 127.0.0.1, port: %d, cipher: aes-128-gcm, password: x}\n", i, 10000+i)
	}
	fmt.Fprintf(&b, "  - {name: WG, type: wireguard, server: 127.0.0.1, port: 51820, private-key: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa=, public-key: bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb=, ip: 172.16.0.2, allowed-ips: ['0.0.0.0/0']}\n")
	fmt.Fprintf(&b, "  - {name: MQ, type: masque, server: 127.0.0.1, port: 443, private-key: %s, public-key: %s, ip: 172.16.0.2, network: h2}\n", privB64, pubB64)
	fmt.Fprintf(&b, "  - {name: MQ3, type: masque, server: 127.0.0.1, port: 444, private-key: %s, public-key: %s, ip: 172.16.0.2}\n", privB64, pubB64)
	b.WriteString("  - {name: HY2, type: hysteria2, server: 127.0.0.1, port: 8443, password: x, sni: example.com, skip-cert-verify: true}\n")
	b.WriteString("  - {name: TUIC, type: tuic, server: 127.0.0.1, port: 8444, uuid: 00000000-0000-0000-0000-000000000001, password: x, sni: example.com, skip-cert-verify: true}\n")
	b.WriteString("  - {name: ANY, type: anytls, server: 127.0.0.1, port: 8445, password: x, sni: example.com, skip-cert-verify: true}\n")
	b.WriteString("proxy-groups:\n  - {name: G, type: select, proxies: [DIRECT, P0, WG, MQ]}\n")
	b.WriteString("rule-providers:\n  dom:\n    type: inline\n    behavior: domain\n    payload:\n")
	for i := 0; i < 120000; i++ {
		fmt.Fprintf(&b, "      - '+.d%d.example.com'\n", i)
	}
	b.WriteString("  cls:\n    type: inline\n    behavior: classical\n    payload:\n")
	for i := 0; i < 60000; i++ {
		fmt.Fprintf(&b, "      - 'DOMAIN-SUFFIX,c%d.example.net'\n", i)
	}
	b.WriteString("  ipc:\n    type: inline\n    behavior: ipcidr\n    payload:\n")
	for i := 0; i < 30000; i++ {
		fmt.Fprintf(&b, "      - '10.%d.%d.0/24'\n", i/256%256, i%256)
	}
	b.WriteString("rules:\n  - RULE-SET,dom,DIRECT\n  - RULE-SET,cls,G\n  - RULE-SET,ipc,DIRECT\n  - MATCH,G\n")

	profile := filepath.Join(home, "p.yaml")
	if err := os.WriteFile(profile, []byte(b.String()), 0o644); err != nil {
		t.Fatal(err)
	}
	b.Reset()

	apply := func(i int) {
		t.Helper()
		_, _, applied, _, err := setupConfig(&SetupParams{
			ProfilePath: profile,
			TestURL:     "http://127.0.0.1/",
			Force:       true,
			Reason:      "memleak-long",
		})
		if err != nil || !applied {
			t.Fatalf("apply %d applied=%v err=%v", i, applied, err)
		}
	}
	dialStateful := func() {
		for _, name := range []string{"WG", "MQ", "MQ3", "HY2", "TUIC", "ANY"} {
			p := tunnel.Proxies()[name]
			if p == nil {
				t.Fatalf("stateful proxy %s missing after apply", name)
			}
			md := &constant.Metadata{
				NetWork: constant.TCP,
				Host:    "example.com",
				DstIP:   netip.MustParseAddr("93.184.216.34"),
				DstPort: 443,
			}
			ctx, cancel := context.WithTimeout(context.Background(), 750*time.Millisecond)
			c, err := p.DialContext(ctx, md)
			cancel()
			if err == nil {
				_ = c.Close()
			}
		}
	}

	apply(0)
	dialStateful()
	time.Sleep(9 * time.Second) // let the Rust shadow probe settle
	baselineAlloc, baselineGoroutines := memLongMeasure(t, "baseline after apply+probe")

	direct := tunnel.Proxies()["DIRECT"]
	if direct == nil {
		t.Fatal("DIRECT proxy missing after apply")
	}
	for i := 0; i < 3000; i++ {
		md := &constant.Metadata{
			NetWork: constant.TCP,
			DstIP:   netip.MustParseAddr("127.0.0.1"),
			DstPort: uint16(echoPort),
		}
		ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		c, err := direct.DialContext(ctx, md)
		cancel()
		if err != nil {
			t.Fatalf("DIRECT dial %d: %v", i, err)
		}
		if _, err := c.Write([]byte("hello")); err != nil {
			_ = c.Close()
			t.Fatalf("DIRECT write %d: %v", i, err)
		}
		buf := make([]byte, 5)
		if _, err := io.ReadFull(c, buf); err != nil {
			_ = c.Close()
			t.Fatalf("DIRECT read %d: %v", i, err)
		}
		_ = c.Close()
	}
	memLongMeasure(t, "after 3000 DIRECT TCP churn")

	if hm := resolver.DefaultHostMapper; hm != nil {
		for i := 0; i < 50000; i++ {
			host := fmt.Sprintf("h%d.example.org", i)
			ip := netip.AddrFrom4([4]byte{198, 18, byte(i / 256), byte(i % 256)})
			hm.InsertHostByIP(ip, host)
			_, _ = hm.FindHostByIP(ip)
		}
	}
	memLongMeasure(t, "after 50000 fake-ip churn")

	ensureLogSubscriber()
	for i := 0; i < 5000; i++ {
		log.Infoln("[TCP] churn log line %d example.com --> 1.2.3.4 using DIRECT", i)
	}
	time.Sleep(time.Second)
	if len(logHistory) > 512 {
		t.Fatalf("logHistory len=%d exceeds cap 512", len(logHistory))
	}
	if len(requestHistory) > 1024 {
		t.Fatalf("requestHistory len=%d exceeds cap 1024", len(requestHistory))
	}
	memLongMeasure(t, "after 5000 log flood")

	for i := 1; i < 12; i++ {
		apply(i)
		dialStateful()
		time.Sleep(200 * time.Millisecond)
		memLongMeasure(t, fmt.Sprintf("after apply %d", i))
	}

	time.Sleep(9 * time.Second) // final shadow probe settle
	finalAlloc, finalGoroutines := memLongMeasure(t, "final after 12 applies+probe")
	if growth := finalAlloc - baselineAlloc; growth > 8 {
		t.Fatalf("alloc growth %.1fMiB exceeds 8MiB bound (baseline %.1f final %.1f)", growth, baselineAlloc, finalAlloc)
	}
	if finalGoroutines > baselineGoroutines+16 {
		t.Fatalf("goroutines grew from %d to %d, bound is +16", baselineGoroutines, finalGoroutines)
	}

	handleShutdown()
	time.Sleep(time.Second)
	// Shutdown is an exit path and tunnel globals may still pin
	// the resident config; record the number without claiming
	// release. The 65MiB ceiling still applies.
	memLongMeasure(t, "after shutdown (recorded, release not asserted)")
}
