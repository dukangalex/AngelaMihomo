# Vendored core patch ledger

The tree under `core/Clash.Meta` is a snapshot of upstream
[MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) (see `CORE_SOURCE`
and `CORE_VERSION`). Local modifications inside that tree are the
exception — project customizations belong outside it (`core/patch.go`
and the rest of `core/`) — but when a fix has to land inside the
vendored tree, it is registered here.

**Re-sync rule:** whenever the vendored core is synced to a new upstream
release, every entry below must be re-applied (or confirmed as fixed
upstream) before the sync is considered done. An entry may only be
removed when the upstream release contains the same fix, with the
upstream commit noted in its place.

## Entries

### Listener errors, fallback lock, group health (2026-12-30, T712)

`listener/listener.go`: ReCreateHTTP/Socks/Redir/TProxy return
their bind error like ReCreateMixed; socks and mixed are atomic
pairs (a UDP bind failure closes the TCP half, new or
pre-existing). `hub/route/configs.go` PATCH and PUT collect
listener errors and answer 500 with the message instead of 204;
`hub/executor` updateListeners/updateTun return the joined
error through ApplyConfigWithListeners.
`adapter/outboundgroup/fallback.go`: a fixed selection is never
cleared for being unhealthy (URLTest parity); traffic falls
back to the first healthy member. `adapter/adapter.go`:
AliveForTestUrl on a group member resolves the current landing
(selector Now member; automatic groups any healthy member, the
same predicate without re-entering Now) with a cycle guard.
Tests: `listener/listener_recreate_error_test.go`,
`hub/route/configs_patch_listener_error_test.go`,
`adapter/group_alive_test.go`,
`adapter/outboundgroup/fallback_selected_test.go`.

### Managed direct-retarget strengthening (2026-12-29, combined52)

Bridge layer only (`core/patch.go`, outside the vendored tree —
recorded here per dispatch instruction; nothing to re-apply on
core re-sync): the direct-exception classifier now also exempts
the fake-ip pool range 198.18.0.0/15, provably-.cn DOMAIN-REGEX
patterns, and inline rule providers whose payload is provably
all China/private/intranet content (third-party sets recognised
by verifiable content, never by name). Managed script
(`assets/scripts/managed.js`) drops the WeChat inline rules —
seeded geosite cn covers the domains (geolocation-cn does not),
cn_ip covers the server ranges — and adds `RULE-SET,cn,直连`
plus a cn branch in the process pack. Audit:
`direct-retarget-audit-20261229.md`; tests:
`core/managed52_retarget_test.go`.

### cache.db startup compaction (2026-12-26, combined35)

`component/profile/cachefile/cache.go`: before opening the
singleton, a cache.db past 32MiB is compacted by copying every
live bucket verbatim into a fresh bbolt file and renaming it
over the original. bbolt never returns freed pages, so the
fake-ip store otherwise keeps its historical peak size
forever. No bucket or entry is dropped.

### Re-sync to v1.19.36 (2026-12-24)

Vendored tree moved from v1.19.35 (af0c8cd6) to v1.19.36
(d3dadabf). Method: three-way merge of every locally modified file
(base v1.19.35, ours, upstream v1.19.36); locally added files kept,
locally deleted upstream files stay deleted, upstream deletions
(adapter/outbound/vless_xhttp_window_test.go) accepted. Only
go.mod/go.sum conflicted: upstream dependency bumps taken
(mieru v3.41.0, sing v0.5.11, sing-mux v0.3.14, sevenzip
v1.6.6-alpha.1, ssh v0.1.1, tfo-go, wazero, lz4 v4.1.30, xz
v0.5.17, new naiveproxy-go/yq), T654 floors kept where higher
(gobwas/ws v1.6.0, fsnotify, cbor, mdlayher/socket,
go-proxyproto, safchain/ethtool), metacubex/tailscale and
tailscale-wireguard-go stay removed in favour of the project
tailscale fork. All entries below re-applied unchanged; none was
fixed upstream in v1.19.36 (overlap files tailscale.go,
tailscale_stub.go, constant/adapters.go, constant/features/tags.go,
constant/metadata.go, dns/doh.go, docs/config.yaml, main.go merged
cleanly, including upstream advertise-tags and the Naive adapter
type).

### SmartPick hook in URLTest.fast (2026-12-24, chain.36)

Health-based smart takeover: `adapter/outboundgroup/patch_smartpick.go`
adds a `SmartPick` hook variable consulted by `URLTest.fast()`
(after the manual-selection check, before fastest-alive) plus
`URLTest.ResetPick()`. The hook itself lives outside the
vendored tree (`core/smart_pick.go`, `core/health_store.go`);
nil hook or nil return keeps stock kernel choice. Re-sync:
re-apply the hook file and the three-line consult in
`urltest.go` unless upstream grows an equivalent member-choice
hook.

### QUIC InitialPacketSize 1200 on TUIC/Hysteria/Hysteria2/ShadowQUIC (2026-12-24, T699)

Some campus middleboxes drop 1280-byte QUIC Initial packets
(Bettbox issue #766), so TUIC never connects there. The four
QUIC outbounds in `adapter/outbound/` (tuic.go, hysteria.go,
hysteria2.go, shadowquic.go) now set `InitialPacketSize: 1200`
(the QUIC minimum) explicitly; path MTU discovery still grows
past it, so throughput on healthy paths is unaffected. MASQUE
already set 1242. Re-sync: re-apply unless upstream sets an
explicit initial packet size on these outbounds.

### Memory live-set bounds: MASQUE h2 idle close + classical payload blob (2026-12-23)

Real-device evidence was a 269MB reading with an approximately
250MB live set and no heap profile naming the owner. Two
vendored-tree retention paths are bounded here. In
`adapter/outbound/masque.go`, `Masque.Close()` now calls
`h2Transport.CloseIdleConnections()` before closing the tun
device: the h2 transport's `DialTLSContext` closure references
the outbound, so its idle pool could root a replaced MASQUE
node and its TLS buffers after the owning config was gone. In
`rules/provider/classical_strategy.go`, accepted classical
payload lines are retained as one `[]byte` blob plus `uint32`
offsets instead of a `[]string`; `DumpPayload()` materialises
the verbatim lines only for snapshot consumers, `FinishInsert()`
trims append slack, and exceeding the uint32 offset capacity
drops the retained payload and returns nil rather than wrapping
an offset or exporting a partial set; `PayloadOverflow()`
distinguishes that from an empty set so snapshot/geo consumers
fall back conservatively (parsed-rule matching is unaffected). Tests:
`rules/provider/classical_strategy_test.go`; MASQUE close is
covered by the bridge stale-stateful-outbound sweep tests and
the env-gated long memory churn regression outside the vendored
tree. Re-sync: re-apply unless upstream closes MASQUE h2 idle
connections on `Close()` and stores classical payloads without
per-line string headers.

### Internal DIRECT storm gate + purpose labels + family fallback (2026-12-20)

Device evidence: 2613 core-internal "mihomo --> DIRECT" i/o
timeouts in one day. Internal dials now carry a fixed
desensitized purpose label (`Metadata.InternalPurpose`:
dns/provider-proxy/provider-rule/geo/core-update/external-ui/
inner, allowlisted in `tunnel/patch_internal_gate.go`, never a
URL or provider name) printed in dial log lines. A narrow
cooldown gate (`tunnel/patch_internal_gate.go`) applies only to
core-internal (Type INNER) dials already resolved to DIRECT:
after a timeout-class failure the same (purpose, target) fails
fast for 30s doubling to 5m (dns) / 2m (fetch); manual fetches
bypass, user traffic is never gated, routing is unchanged.
Repeated timeout warnings dedupe to one line per 5m window.
Provider pull-loop failure retries floor at 5m
(`component/resource/fetcher.go`), and vehicle/geo downloads no
longer immediately re-dial after a timeout
(`component/resource/vehicle.go`, `component/updater/utils.go`).
Address-family mismatch falls back instead of failing:
single-stack dials retry in the other family
(`component/dialer/dialer.go`), outbound resolution retries the
other family and literals resolve as themselves
(`adapter/outbound/util.go`). Tests:
`tunnel/patch_internal_gate_test.go`,
`component/dialer/patch_family_fallback_test.go`,
`adapter/outbound/patch_family_fallback_test.go`, resource
fetcher/vehicle tests.
### Windows process lookup accepts SYN-SENT sockets (2026-12-20)

Desktop combined-build field numbers: Rust hot path
decisions=2861 fallbacks=2112 (~74% fallback), all of it
unknown process identity under `needs-process=true`. Root
cause in `component/process/process_windows.go`: the
`GetExtendedTcpTable` search only accepted ESTABLISHED rows.
That is the system-proxy shape (app socket to the mixed port
is established at match time), but under TUN the app socket
is still SYN-SENT when rules match — the stack answers the
SYN only after the routing decision — so identity lookup
missed for nearly every TUN connection and PROCESS rules
silently never matched in the Go scan either. Fix: table
parsing extracted to `component/process/windows_table.go`
(platform-neutral, unit-tested with synthetic tables in
`windows_table_test.go`); TCP search prefers ESTABLISHED,
then accepts SYN-SENT/SYN-RECEIVED; LISTEN/TIME-WAIT/other
states stay excluded so a recycled local port cannot
attribute a connection to a stale owner. The hot-path half
(empty-identity decisions counted as unknown-identity,
early-hit lookup skip) lives outside the vendored tree in
`core/rust_rule_shadow.go`. Re-sync: re-apply unless
upstream accepts non-ESTABLISHED originating sockets.

### Auto-switch dial-failure recovery window (2026-12-20)

Combined5 spare-device acceptance: after the auto-select group moved
to a node whose dials timed out, every site returned 000 at ~5.02s
per dial, three rounds in a row, until the core was restarted.
`GroupBase.onDialFailed` only accumulated failures inside a window
of exactly `testTimeout` (5s default, 3s in converter groups), but a
dead pick fails sequential dials at the 5s dial timeout, so each
failure expired the previous count (and was itself discarded) and
the health check that would move the group never fired; only the
periodic check or a core restart recovered. Fix in
`adapter/outboundgroup/patch_groupbase.go`: counting extracted to
`recordDialFailure`, window widened to
`(maxFailedTimes+1) * testTimeout` so sequential dial timeouts
accumulate, an expired window counts the current failure as the
first of a fresh window, and the counter re-arms after triggering.
`groupbase.go` `onDialFailed` now calls it. Tests:
`adapter/outboundgroup/patch_groupbase_test.go`
(`TestRecordDialFailure*`).

### Memory-opt — geosite raw list release + streaming geo verify (2026-12-20)

Memory audit follow-up on `feat/memory-opt`; both changes are in
`component/geodata/utils.go`:

- `loadGeoSiteMatcherListSF` no longer stores its result. The raw
  `[]*router.Domain` of a large list (CN ≈ 240k domains, ~14–16MB of
  heap objects) was pinned for the process lifetime even though the
  succinct/mph matchers copy what they need. Concurrent variant
  builds still share one in-flight decode; a later `@attr` variant or
  a rebuild after `ClearGeoSiteCache` re-decodes from disk. Built
  matchers stay cached; matching behavior unchanged.
- `verifyGeoDataStream` (T612) walks the protobuf wire format
  streaming and schema-aware — every tag, wire type and
  length-delimited boundary down to Domain/Attribute/CIDR, payload
  bytes skipped — instead of reading the whole file and fully
  decoding it at every process start. Transient peak drops from
  file-plus-object-graph (tens of MB) to one 32KiB buffer.
  Structural truncation/corruption detection is unchanged (the
  entry-boundary boundary case from T612 still applies); the one
  check dropped is UTF-8 validity inside string payloads, which the
  loader still enforces when a list is actually decoded.
- Tests: `component/geodata/utils_test.go`
  (`TestGeoSiteRawListNotRetained`,
  `TestVerifyGeoDataStreamStreamingTruncationSweep`,
  `TestVerifyGeoDataStreamStreamingCorruption`) plus the existing
  T612 tests in `init_test.go`.


### Mem65 — DNS cache default cap (2026-12-21)

Core ≤65MB target follow-up; one change in `dns/resolver.go`:
the unset `cache-max-size` default drops from 4096 to 1024
entries per resolver. Three resolvers (main/proxy/direct)
each carried a 4096-entry stale-allowed LRU of full DNS
messages — up to roughly 10MB of heap on a phone once filled,
for hit-rate headroom a single-device client does not use.
An explicit `cache-max-size` in the config is untouched.

### T654 — dependency security floors in vendored go.mod (2026-12-17)

govulncheck showed 14 reachable (symbol-level) findings against the
2025-era pins (x/net v0.35.0, x/crypto v0.33.0, klauspost/compress
v1.17.9, andybalholm/brotli v1.1.1, gobwas/ws v1.4.0, x/text v0.22.0).
Both `core/go.mod` and `core/Clash.Meta/go.mod` were raised together
(core-only override would leave the kernel module scan and standalone
kernel builds exposed): x/net v0.64.0, x/crypto v0.60.0, x/text
v0.44.0, x/sys v0.50.0, x/term v0.48.0, x/sync v0.25.0, x/mod
v0.42.0, x/tools v0.52.0, klauspost/compress v1.20.2,
andybalholm/brotli v1.2.7, gobwas/ws v1.6.0 (gobwas/pool dropped by
tidy). x/net v0.64.0 requires go >= 1.26.0, so both go directives
moved to 1.26.0 (CI already pins Go 1.26.12). No vendored source
files changed. Re-sync: keep these floors or higher; only drop this
entry when the upstream release pins at least these versions.

### T647 batch 5 — provider/UI/core-update downloads never fall back to direct (2026-12-10)

Extends T614's `WithTunnelRequired` from geo downloads to every
remaining download the core performs for itself:

- `component/resource/vehicle.go` — `NewHTTPVehicle` now defaults
  `tunnelRequired` on, so rule-provider and proxy-provider fetches
  refuse the HTTP layer's silent direct fallback exactly like geo
  downloads. Provider vehicles are constructed during config apply,
  after the executor initialises the inner tunnel, so bootstrap is
  unaffected; a fetch that cannot ride the tunnel surfaces the
  tunnel error and the fetcher keeps its cached copy.
- `component/updater/utils.go` — `downloadForBytes` (external-UI
  download) requires the tunnel.
- `component/updater/update_core.go` — core self-update version and
  package downloads require the tunnel (CA option unchanged).
- The subscription-side half (a provider's `proxy: DIRECT`
  nomination) is rewritten outside the vendored tree in
  `core/patch.go` (`patchProviderProxy`).

### T612 — GeoSite.dat download truncation (2026-12-10)

Upstream defect: MetaCubeX/mihomo#3543 — an interrupted geodata download
left a truncated file that passed verification; GEOSITE rules past the
truncation point then failed with a misleading "list not found".

- `component/geodata/init.go` — `downloadToPath` now downloads into a
  same-directory temp file, rejects a body shorter than the declared
  `Content-Length`, and renames into place only after a complete copy;
  failures remove the temp file, so no partial file ever appears at the
  target path.
- `component/geodata/utils.go` — `Verify` additionally decodes the whole
  protobuf stream (`verifyGeoDataStream`) before the CN matcher load, so
  a file truncated after the CN section is detected, removed and
  re-downloaded by the existing `Init*` self-heal flow.
- `component/geodata/init.go` — the `Init*` self-heal flows re-verify the
  freshly downloaded copy before trusting it (a re-download that is
  itself truncated, e.g. a cleanly closed chunked stream with no
  `Content-Length`, now fails this launch instead of being used until
  the next one).
- Known boundary: a truncation that lands exactly on an entry boundary
  leaves a structurally valid, smaller list that no stream check can
  detect; the download-side `Content-Length` comparison is the guard
  for that case when the server provides a length.
- Tests: `component/geodata/init_test.go`.

### GeoIP.dat / geoip.metadb name collision self-heal (2026-12-29)

Device error: `can't initial GeoIP: downloaded GeoIP.dat still
invalid: failed to decode geodata file: geoip.metadb, proto: cannot
parse invalid wire-format data`, repeating every sync. Root cause:
`constant/path.go` `Path.MMDB()` rewrote the global `GeoipName` to
the metadb file name it found on disk; the geodata loader opens
`GeoipName`, so it decoded the MaxMind metadb as a protobuf
GeoIP.dat, and self-heal deleted every fresh GeoIP.dat download as
"still invalid" while the metadb itself was never touched.

- `constant/path.go` — `GeoipName`/`GeositeName` are constants;
  `MMDB()`/`GeoIP()`/`GeoSite()` no longer mutate globals.
- `component/geodata/geodata.go` — loader resolves the on-disk
  GeoIP.dat/GeoSite.dat name per load; `utils.go` `Verify`
  dispatches on the literal file name.
- `component/geodata/init.go` — `InitGeoIP` split into
  geodata/MMDB helpers; if GeoIP.dat cannot be obtained valid and
  a valid metadb is on disk, fall back to MMDB mode for the session
  (warn logged, no direct download) instead of failing every sync.
- `component/mmdb/mmdb.go` — `Verify` probes metadata sanity plus
  real lookups; `Open` alone let a corrupt search tree through to
  `Fatalln` in `IPInstance`.
- Tests: `component/geodata/geoip_selfheal_test.go`,
  `component/mmdb/mmdb_verify_test.go`.

### GeoIP residual loop paths (combined53, 2026-12-30)

The 2026-12-29 device log (invalid -> download -> still invalid,
four rounds) predates the name-collision fix above; auditing the
remaining paths that could replay it on current main found four:

- `constant/path.go` — `MMDB()` returned the first EqualFold match
  in ReadDir order, so a legacy `Country.mmdb` shadowed the seeded
  `geoip.metadb`; the MMDB fallback verified the stale file, failed,
  and never triggered. Resolution is now by explicit preference
  (exact canonical name first, then case variants); canonical
  `GeoIP.dat` wins over lowercase residue, a sole lowercase copy is
  still found. `ASNName`/`BundleMRSName` are constants too.
- `component/geodata/utils.go` + loaders — a structurally valid
  GeoIP.dat/GeoSite.dat without the CN list was judged "invalid",
  downloaded over, and deleted as still invalid. Loaders now wrap
  `ErrGeoEntryNotFound`; Init accepts the file (GeoIP falls back to
  MMDB for the session when a metadb is available so GEOIP,CN hits).
- `component/geodata/init.go` — downloads are content-verified on
  the temp file before rename (`downloadToPathVerified`), so a
  garbage payload from a custom source never replaces the file on
  disk; the MMDB fallback chain also downloads a metadb when the
  on-disk copy is corrupt instead of giving up.
- App side (`lib/common/storage_audit.dart`) — the startup prune
  deleted `geoip.dat` in any case, including the canonical
  `GeoIP.dat`, at every start; it now sweeps only the lowercase
  duplicate and promotes a sole lowercase copy to the canonical name.
- Tests: `component/geodata/geoip_c53_test.go`,
  `constant/path_geo_test.go`, `test/common/storage_audit_test.dart`.

### T647 — geo cold-start bootstrap recovery (2026-12-10)

Audit slice1 M7: with T614 tunnel-required downloads, a
missing/corrupt geo file at cold start dead-locked the core
(setup needs geo, geo download needs the tunnel, the tunnel
needs setup; manual sync is refused while stopped).

- `component/geodata/init.go` — new `downloadGeoBootstrap` for
  the `Init*` invalid-file branches: the replacement downloads
  to a temp file and renames over the invalid copy only on
  success; on failure the invalid copy is removed so the app
  re-seeds the bundled geo file on next start, and the error
  states that recovery explicitly. Direct download is never
  the bootstrap fallback (no-silent-direct preserved).

### T614 — geo downloads never fall back to direct; provider watcher lifecycle (2026-12-10)

Finding A of the 2026-12-10 device log: geo/MMDB downloads went through
the proxy but the paths kept failing, downloads retried at a ~2–3 s
cadence, and rule provider init hit `fswatch: create fsnotify watcher
too many open files`.

- `component/http/http.go` — new `WithTunnelRequired()` option. The
  upstream `Transport.DialContext` silently fell back to a direct dial
  whenever the tunnel (`inner.HandleTcp`) failed; with this option the
  tunnel error is returned instead
  (`tunnel-required: direct fallback refused for <addr>: <err>`).
  Callers without the option, and callers passing their own
  `WithDialer`, are unchanged. The option is only applied where a
  running core is the expected transport — before the tunnel exists,
  `HandleTcp` can never succeed.
- Applied at every geo-data download call site:
  `component/geodata/init.go` (`downloadToPath`, covering GeoSite.dat,
  GeoIP.dat, MMDB and ASN `Init*` downloads);
  `component/resource/vehicle.go` (`HTTPVehicle.SetTunnelRequired`,
  set by the four geo vehicles in
  `component/updater/update_geo.go`, which is where
  `updateGeoDatabases` bottoms out — generic rule/proxy provider
  vehicles do not set it);
  `component/updater/utils.go` + `component/updater/patch.go`
  (`downloadGeoForBytes` for the `Update*WithPath` geo entry points;
  the external-UI download keeps the default behavior).
  Deliberately unchanged: core self-update downloads
  (`component/updater/update_core.go`, carries its own CA option and is
  not geo traffic) and all rule/proxy provider fetches (they may run
  during initial config load, before the tunnel is usable).
- `hub/executor/executor.go` — `updateProxies`/`updateRules` now close
  providers replaced by a config reload. Previously
  `tunnel.UpdateProxies`/`UpdateRules` only swapped the maps and the
  old providers were never closed; a file-type provider's fsnotify
  watcher goroutine roots its fetcher, so the finalizer never ran and
  every reload leaked one inotify fd per file provider until provider
  init failed with EMFILE.
- `component/resource/fetcher.go` — `startPullLoop` closes a previous
  watcher before creating a new one and closes the watcher when
  `Start()` fails, so a re-`Initial` cannot stack or leak watchers.
- Tests: `component/http/http_test.go`,
  `component/resource/fetcher_test.go`.
- Not fixed in the core (evidence in the T614 Go report): the ~2–3 s
  download retry cadence is not produced by any core loop — core geo
  paths are single-shot per call, the geo updater ticks hourly, and the
  provider pull loop's fastest backoff is 10 s; the logged attempts are
  `[core/TCP]` listener entries tagged with the app process, i.e.
  re-triggers from the Dart side.

### T619 — provider UpdatedAt stability (2026-12-10)

Device recording: every file-vehicle rule provider's age label on the
providers page alternated between its true age and "just now" across
refresh cycles.

- `component/resource/fetcher.go` — a same-content file-vehicle load
  (watcher callback, repeated `Initial` on config reload) no longer
  moves `UpdatedAt` to "now"; `Initial` stamps the load with the
  file's modTime inside the load lock instead of stamping "now" and
  resetting afterwards (the reset left a window where a concurrent
  read reported "just now"). HTTP loads keep the check-time bump the
  pull loop's scheduling reads. `UpdatedAt()` now reads under the
  load lock.
- `adapter/provider/provider.go` — `inlineProvider.UpdatedAt()` exposes
  the payload build time; the app bridge (`core/common.go`) used to
  stamp `time.Now()` on every read, so an inline provider's age never
  aged and every refresh looked like a change.
- Tests: `component/resource/fetcher_test.go`
  (`TestFetcherFileUpdatedAtStableAcrossUnchangedUpdate`).

### T639 — manual provider update stamps check time (2026-12-10)

Device recording: after a manual rule-set update succeeded
(success toast, 40 items), every item still showed its old age
("23 hours ago") — seeded rule providers are local files, so
the T619 no-stamp rule made the feedback look fake.

- `component/resource/fetcher.go` — new `Fetcher.ManualUpdate`:
  an explicit user-triggered update stamps the successful check
  time (and touches the file mtime, so reloads report the same
  age) even when content is unchanged. Background loads
  (watcher, pull loop, `Initial`) keep T619 semantics and never
  stamp unchanged content; a failed manual update stamps
  nothing.
- `adapter/provider/provider.go`, `rules/provider/provider.go` —
  provider-level `ManualUpdate()` wrappers.
- `hub/route/provider.go` — API-triggered provider updates use
  the manual path too. The app bridge (`core/common.go`,
  `core/hub.go`) routes batch / single / sync-all / side-load
  reload through it.
- Tests: `component/resource/fetcher_test.go`
  (`TestFetcherManualUpdateStampsUnchanged`).

### T644 — manual update reports changed vs verified (2026-12-10)

Device feedback: manual rule update finished instantly yet
claimed "40 rule sets updated" — seeded sets only verified
locally against the bundle (T609 pinned them as file
providers), so the copy overclaimed and freshness was frozen
at the shipped bundle.

- `adapter/provider/provider.go`, `rules/provider/provider.go`
  — `ManualUpdate()` now returns `(changed bool, error)` from
  the fetcher's same-content flag (covers local verify, HTTP
  304, and identical downloads).
- `hub/route/provider.go` — API manual path adapted.
- App bridge (`core/common.go`, `core/hub.go`) returns
  `changed`/`unchanged` markers; Dart counts both buckets and
  words the toast honestly. Genuine freshness is restored on
  the Dart side: a manual batch containing rule providers
  first refreshes BundleMRS.7z from the signed core-bundle
  channel (tunnel-required, digest-verified, atomic swap,
  failure keeps the old bundle), then the seeded preload
  adopts the new generation and reloads report real changes.
- Tests: fetcher same-content flag
  (`component/resource/fetcher_test.go`), Dart
  `test/views/t644_update_honesty_test.dart`,
  `test/common/data_integrity_test.dart` refresh group.

### T628 — ip version error names the family mismatch (2026-12-10)

Device log: 465 `dns resolve failed: ip version error` lines with
no indication of cause. The error fires when a node's literal
server address contradicts its `ip-version` setting (e.g.
`ipv6-only` with an IPv4 literal): the dial fails closed, health
checks keep retrying it, and the bare wording gave the user
nothing to fix.

- `component/resolver/resolver.go` — `LookupIPv4WithResolver` /
  `LookupIPv6WithResolver` wrap `ErrIPVersion` with the literal
  and the requested family (`ip version error: 1.2.3.4 is an
  IPv4 address, IPv6 was requested`). `errors.Is` behavior is
  unchanged, so retry suppression still applies.
- `dns/resolver.go` — `lookupIP` wraps the same way for the
  A/AAAA literal mismatch.
- Disposition: the failure itself is correct fail-closed
  behavior for a contradictory node definition; no dial
  semantics changed. The fix is diagnosability only.
- `log/log.go` — the global log level is now `atomic.Int32`.
  ApplyConfig writes it on every apply while arbitrary
  goroutines log concurrently (finalizer-driven adapter
  Close, health checks); repeat applies raced the plain
  variable under `-race` (found by the T628 skip test).

### Pre-existing — self-hosted geo data URLs

- `config/config.go` — the default `geox-url` values point at this
  project's own geo data repository
  (`dukangalex/angelamihomo-geo`) instead of the upstream defaults.
  (Documented in the T611 verification report, 2026-12-10.)

### T630 — TUN failure visibility + StopListener config reset (2026-12-10)

Platform audit T629 findings C7/M7: desktop TUN creation failure was
only logged, apply/start still succeeded and `is_tun_running=true`
persisted — UI reported TUN on with no TUN or routes (indefinite
silent direct). `StopListener` also kept `LastTunConf`, so a later
same-config `ReCreateTun` matched Equal with no listener and never
recreated the TUN.

- `listener/listener.go` — `ReCreateTun` returns the creation error
  (`tun start failed: ...`), records it in `lastTunErr`
  (`LastTunError()`), exposes real state via `TunRunning()`, and
  records the disabled config on failure so a same-config retry
  attempts creation again. An enabled-but-listenerless Equal match
  now falls through to creation instead of reporting success.
  `Cleanup` clears `LastTunConf`/`lastTunErr` like `StopListener`.
- `listener/patch.go` — `StopListener` clears `LastTunConf` and
  `lastTunErr` under `tunMux` (M7).
- App bridge (`core/common.go`, `core/hub.go`, `core/tun_ipv6.go`,
  not vendored) propagates the error through `updateListeners` into
  setup/update/start, so the Dart side throws and rolls TUN state
  back instead of persisting a false on.
- Tests: `listener/tun_failure_visibility_test.go`
  (`TestStopListenerClearsLastTunConf`,
  `TestReCreateTunFailureIsVisible`).

### T647 slice5-m5 — signed project geo downloads (2026-12-11)

Kernel geo downloads (manual sync, `geo-auto-update`, and the
`Init*` bootstrap path) previously installed project-repository
payloads over HTTPS with no digest or signature check, unlike the
app-side geo channel. Now:

- `component/geodata/verify_patch.go` (new) — project geo URLs
  (`github.com/dukangalex/angelamihomo-geo/releases/download/...`)
  verify the sibling `sha256sums.txt` Ed25519 signature against
  the embedded project data key (same public half as
  `lib/common/data_signature.dart`) and the payload SHA-256
  against the manifest entry, fail-closed. Custom user-chosen
  sources report unsigned and are logged as such (the UI labels
  them); they are not silently treated as signed.
- `component/updater/utils.go`, `component/updater/update_geo.go`,
  `component/geodata/init.go` — all three download paths run the
  gate before any bytes land on disk; manifest fetches ride the
  same tunnel-required transport.
- Tests: `component/geodata/verify_patch_test.go`.

### Geo daily channel — updater registration hardening (2026-12-17)

- `config/config.go` — fallback GeoXUrl defaults moved to the
  `geo-data-2026.12` dated release (runtime consumers resolve
  the newest dated release app-side; see
  `lib/common/geo_release.dart`).
- `component/updater/update_geo.go` — `RegisterGeoUpdater` is
  idempotent, defaults a non-positive interval to 24 hours
  (`DefaultGeoUpdateIntervalHours`, the single interval every
  surface uses), and no longer kills the ticker when no geo
  file exists yet. The embedded app entry still does not
  register it: the app daily data task is the embedded
  scheduler and drives the same signed download paths.

### Second-pass audit — geo download status/truncation (2026-12-11)

`downloadToPath` and the updater byte download accepted HTTP
error pages as payloads (a 404 body was renamed into place and
treated as a complete geo file), and the new buffered read
silently truncated chunked payloads past 128 MiB. Both paths
now reject non-2xx and oversize payloads; the manifest fetch
checks status too. Tests: `TestDownloadToPathHTTPErrorLeavesNoFile`,
`TestDownloadToPathOversizeRejected`.

### Geo download EOF retry (2026-12-19)

Manual geo sync surfaced a bare `EOF` for MMDB, GeoSite and the
ASN manifest signature in one sitting: a single attempt per
download, so a tunnel connection cut mid-handshake failed the
whole item while neighbouring downloads succeeded.

- `component/updater/utils.go` — `downloadForBytesWithOptions`
  retries transient transport failures (EOF/reset/broken pipe,
  handshake or dial timeout, HTTP 429/5xx) up to three attempts
  with 0.8s/2s backoff; deterministic failures (4xx, oversize,
  signature) never retry. Covers the manual geo path, the
  manifest fetches and the external-UI download.
- `component/resource/vehicle.go` — `HTTPVehicle.Read` applies
  the same transient-only retry, covering the kernel auto geo
  update and rule/proxy provider fetches.
- Tests: `component/updater/utils_test.go`,
  `component/resource/vehicle_retry_test.go`.

### WG landing over ws/xhttp entries — UDP entry learning (2026-12-20)

Chained WireGuard landing (WARP) through the auto entry group
failed on device: `read packet: ws closed: 1005`, xhttp
packet-up 400, `couldn't find ip`, `dial tcp … canceled`. Root:
url-test/fallback groups pick by TCP delay only; ws/xhttp entry
nodes claim `udp:true` while their server/CDN refuses UDP
streams, and `ListenPacketContext` succeeds, so no dial-failure
retest ever fired and every WG retry hit the same UDP-dead entry.

- `adapter/outboundgroup/patch_udp.go` — UDP picks skip members
  that do not claim UDP and members learned UDP-dead; the first
  packet outcome teaches the group (transport-closed read/write
  error marks the member for 5 minutes, first read success
  clears). TCP picks unchanged, manual selection never
  overridden, all-dead falls back to the normal pick (honest
  failure, never direct). Wired into `urltest.go`/`fallback.go`
  `ListenPacketContext`. Tests: `patch_udp_test.go`.
- `adapter/outbound/wireguard.go` — entry DNS resolvers race
  concurrently per family (sequential tries cost eight timeouts
  worst case and surfaced as cancellation), transport-closed
  fails fast and retries once on the next entry member, and
  CNAME-only answers are followed through the same entry.
  Tests: `wireguard_resolve_test.go`
  (`TestWireGuardResolveRetriesAfterEntryTransportClosed`,
  `TestWireGuardResolveFollowsCNAMEViaEntry`).

### xhttp auto-mode fallback + first-write rejection (2026-12-21)

Combined11 on device: WG landing through the auto entry group
still died with `xhttp packet-up bad status: 400` and
`read packet: http2: response body closed`. Roots: (1)
`EffectiveMode` guesses packet-up for `mode=auto` without
Reality/download settings, but the endpoint was stream-mode
only, and nothing retried another mode; (2) `PacketUpWriter`
buffered the first write behind its flush timer, so the 400
surfaced only on a later write and neither fallback nor the
group's UDP learning fired on the first packet.

- `transport/xhttp/patch_auto_fallback.go` — auto-mode clients
  whose packet-up guess is rejected retry the same node in
  stream-up, then stream-one, inside the same connection,
  replaying unproven bytes (never bytes a packet-up POST
  already delivered); the accepted mode is learned per client
  for 30 minutes. Explicit modes are never second-guessed.
  Tests: `patch_auto_fallback_test.go` (synthetic stream-up-
  only and stream-one-only echo endpoints).
- `transport/xhttp/client.go` — `PacketUpWriter` flushes the
  first write synchronously (10s bound) so a rejected upload
  is the first write's error; later writes stay buffered.
- `adapter/outboundgroup/patch_udp.go` +
  `adapter/outbound/wireguard.go` — transport-closed
  classification matches any xhttp `bad status` (download and
  stream forms, 403/404/405 included), not only packet-up 400.
- `adapter/outboundgroup/loadbalance.go` — UDP entry learning
  wired in like url-test/fallback: strategy runs over
  UDP-claiming, not-learned-dead members; TCP picks untouched.

### DNS empty-answer race + AAAA rescue (2026-12-22)

Device log (combined16, pure-IPv6 WG landing): 1982 bare
`dns resolve failed: couldn't find ip` lines, mostly double
`connect error` chain wraps, plus ~6000 DIRECT purpose=dns
failures. Roots, all in resolution rather than routing:
(1) `dns/util.go` `batchExchange` raced resolvers
first-success-wins, so an empty NODATA success from one
domestic bootstrap resolver beat a sibling's real answer,
cancelled the rest, and negative-cached; IP queries now race
for the first non-empty answer, empty only as a
grace-bounded (300ms) fallback. (2) `dns/resolver.go`
`LookupIP` waited only 100ms for AAAA after A failed, so a
slow AAAA for an AAAA-only/A-filtered host was discarded;
with no A answer it now waits for AAAA to settle.
(3) `component/resolver/resolver.go` — new
`LookupIPFamilyUngated`; `LookupIPWithResolver` with global
IPv6 off rescues AAAA-only hosts instead of dying, and
`adapter/outbound/wireguard.go` endpoint fallback stages use
the ungated lookup (global IPv6 off previously returned
`ErrIPv6Disabled` before querying, killing AAAA-only
endpoints whenever entry DNS was unavailable). The via-entry
stage is also time-capped (3s) and each resolver stage has
one budget for both families, so a silent entry cannot
starve the fallback stages. Tests:
`dns/patch_empty_answer_test.go`,
`adapter/outbound/wireguard_resolve_test.go`
(`TestWireGuardResolveAAAAOnlyWithGlobalIPv6Off`,
`TestWireGuardResolveSlowEntryDoesNotStarveFallback`).

### DNS direct fallback tier + gate log hygiene (combined53, 2026-12-30)

Device log 2026-12-30: warning 2501, DIRECT purpose=dns
refused 413 / timeout 253 / canceled 212, resolve-failed 526
(burst when the last answering direct DoH endpoint dropped).
The direct/bootstrap slots are one raced DoH batch, so a total
primary failure was a hard "couldn't find ip" even though the
underlying network still resolved. New
`dns.direct-nameserver-fallback` (`config/config.go` RawDNS +
parse, `hub/executor/executor.go` wiring, `dns/resolver.go`
`Resolver.directFallback`): a sequential second tier queried
only after the whole primary batch errors, never raced beside
it, riding only the direct / proxy-server / default-bootstrap
resolvers — never the main proxied resolver, so non-China
names cannot fall back direct; follow-policy direct resolvers
do not fall back on policy matches (private/intranet entries).
Empty (NODATA) answers do not fall back. The patch layer fills
domestic UDP + system and sanitizes subscription-nominated
entries. Gate hygiene (`tunnel/patch_internal_gate.go`):
caller-canceled dials (batch race losers) never log, and
dns-purpose warnings dedupe over 30m instead of 5m; cooldown
and probe cadence unchanged. Tests:
`dns/patch_direct_fallback_test.go`,
`tunnel/patch_internal_gate_test.go`
(`TestInternalGateCanceledNeverLogs`), core
`c53_backend_test.go`. Re-sync: re-apply unless upstream
gains a sequential direct-nameserver fallback tier.

### DNS v6 nameserver via Tailscale exit unreachable (PRE v1.20.4-chain.36-pre1, 2026-12-30)

A v6-literal nameserver dialed through a Tailscale exit node
that cannot carry v6 failed `unreachable` on every query: the
internal dial gate only covered DIRECT, the batch raced v6
beside v4, and the Tailscale dial extended DNS dials to its
12s floor. Three narrow changes, dual-stack untouched (no
ipv4_only; fake-ip/TUN v6 unchanged; v6 nameservers remain):
(1) `dns/util.go` — in a mixed batch an IPv6-literal
nameserver starts after a 300ms stagger, so a prompt IPv4
answer cancels the batch before the v6 dial starts; slow or
failing v4 still gets the v6 attempt, v6-only batches dial
immediately. (2) `tunnel/patch_internal_gate.go` —
DNS-purpose dials through any proxy ride the internal gate
for the unreachable class (incl. single-family-exit family
rejection): cooldown backoff doubling 30s→5m, single-flight
probes, 30m warning dedupe; proxied timeouts do not arm, the
gate key carries the proxy name so switching exit never
inherits a cooldown, other purposes stay DIRECT-only, user
traffic never gated. (3) `adapter/outbound/tailscale.go` —
DNS-purpose dials keep the caller's DNS budget instead of the
12s exit floor, so a dead v6 dial fails inside the exchange
timeout and the batch/gate react fast. Tests:
`dns/patch_dnsv6_test.go`,
`tunnel/patch_internal_gate_test.go`
(`TestInternalGateProxiedDNSUnreachableBackoff`). Re-sync:
re-apply unless upstream gains nameserver family preference
plus proxied-DNS unreachable backoff.

### Unreachable burst: retry stop + hop/family log markers (PRE v1.20.4-chain.36-pre2, 2026-12-30)

2026-12-30 10:00 device log: 495 `unreachable` dial warnings
in one burst. Root cause is not the pre1 DNS path (that gate
held): `tunnel.retry()` re-dialed every user connection up to
10 times on unreachable-class errors (`shouldStopRetry` only
stopped timeouts), each attempt logging, and chain-hop
(dialer-proxy) failures surfaced only as the outer proxy name
plus user destination, so which hop/family had no route was
unreadable. Changes: (1) `tunnel/tunnel.go` — unreachable
class stops the in-connection retry (no route cannot appear
inside slowdown waits; caller backoff owns the next attempt);
dial warning lines carry `(dst=v4|v6|host)`. (2)
`tunnel/patch_internal_gate.go` — user-traffic unreachable
warnings aggregate per (proxy, dst family) over 60s with a
suppressed count on the next visible line; user dialing
itself is never gated or rerouted. (3)
`component/proxydialer` — chain-hop dial failures wrap as
`chain hop via <hop> (dst=v4|v6|host): <err>` (server address
not repeated) and carry InternalPurpose `chain`. Tests:
`tunnel/patch_unreachable_test.go`,
`component/proxydialer/patch_chain_hop_test.go`. Re-sync:
re-apply unless upstream stops retrying unreachable and
marks chain hops.
