# Rust rule-match engine

Status: default replacement for the Go first-hit scan
(user decision 2026-12-19: default-off could not be verified
on a real device in time). On each config apply the Rust
engine loads the rule set and runs a differential probe
against the Go engine; only a zero-mismatch probe for the
current rule set installs Rust as the real first-hit decider,
under per-decision validation guard. Until the probe passes
(8s idle window after apply) and whenever any guard trips,
the Go engine decides — whole-set, never partial, never
approximate, always logged.

## Switches (default on, kill switch only)

1. Build: `setup.dart` builds the Rust engine with cargo
   for every target, lite builds included, and adds the
   `rustshadow` Go tag; a missing cargo/target fails the
   build loudly instead of silently shipping the Go stub.
   Opt a build out with `ANGELA_RUST_SHADOW_BUILD=0`.
   Android/Linux/macOS link the Rust static library via
   cgo. Windows loads the Rust cdylib (DLL) at runtime
   instead — Go cgo there needs a mingw toolchain and the
   Rust MSVC staticlib cannot link into it — with the
   packaged DLL's SHA-256 injected into the core binary
   at build time and verified before load
   (`core/rust_rule_shadow_windows.go`); a missing or
   mismatched DLL logs the reason and falls back whole-set
   to Go, like every other inactive path.
2. Runtime: shadow probe and hot path are both on by
   default. Kill switches: `ANGELA_RUST_RULE_SHADOW=0` /
   `ANGELA_RUST_RULE_HOT=0`, or files
   `rust-rule-shadow.disable` / `rust-rule-hot.disable` in
   the core home dir. Legacy `.enable` trial files are
   harmless if left behind.
3. Probe: fixed corpus + hosts derived from
   DOMAIN/DOMAIN-SUFFIX payloads, capped at 600, through
   both engines; one summary line logs rules, probes,
   mismatches, load ms, Go/Rust p50. Probe hostnames are
   never logged.

## Fallback contract

Whole-set only: unsupported construct, non-inline
rule-provider payload, missing GEO data, unlinked FFI,
probe mismatch, sub-rule/rematch rule sets, or a
per-decision validation mismatch (the single Go rule Rust
picked must agree) all log the reason and Go decides.
Per-connection guard misses fall back to the Go scan for
that connection only: unresolved host with IP rules
present, unknown process with process/uid rules present,
Pass/Rematch/UDP-unsupported adapters. A config change
clears any hot engine built for the previous rule set
until the new probe passes. Rust panics are caught at the
FFI boundary; the Go hook also recovers. Probes run
delayed (8s idle window), single-flight and coalesced
(only the latest config, identical rule sets skipped),
yield every 50, and cannot delay config apply.

## Real-device acceptance (log evidence)

After installing a combined-batch package and applying a
real subscription, wait ~10s, then the log must show, in
order:

1. `[RUST-SHADOW] rules=<n> probes=<n> mismatches=0 ...`
2. `[RUST-HOT] active rules=<n> (differential probe passed, Rust decides, Go fallback armed)`
3. `[RUST-HOT] decision #1 rule=<i> target=<group> fallbacks=<n>`
   as traffic flows (first 10, then every 1000).

Any `whole-set fallback to Go engine: <reason>`,
`mismatch`, or `[RUST-HOT] disabled` line means Rust is
not deciding; report the reason verbatim. Also verify:
domestic direct / foreign proxy unchanged, true chain
unchanged, subscription switch re-probes and re-activates,
kill switch file + restart returns to pure Go.

## A/B protocol (memory / latency / CPU / battery)

Same device, same profile, two builds from the same base
commit: A = `ANGELA_RUST_SHADOW_BUILD=0`, B = default.
Measure per build, 3 rounds, median:

- Memory: `adb shell dumpsys meminfo <pkg>` TOTAL PSS after
  core start + 60 s idle; also after the shadow summary.
- Latency: shadow log Go/Rust p50 (probe set); plus
  end-to-end first-byte through the tunnel.
- CPU: proc stat delta over a fixed 60 s traffic window.
- Battery: short-window estimate only — CPU time delta ×
  device nominal draw; label as estimate. A qualitative
  claim needs a multi-hour run.

Prior evidence (spare phone, real subscription): 38407
rules × 20000 probes zero mismatches; Rust p50 1.91us vs
Go 41.92us (~22x, ~60x on large rule sets); GEOIP reads
the existing `geoip.metadb`, zero extra volume.

## GEOIP supply

GEOIP rules read the host's existing `geoip.metadb` (MMDB,
file-backed pread + lookup cache, zero extra volume) when
no `GeoIP.dat` is present — the same source Go uses in
default MMDB mode, including its `::/96` IPv4-in-IPv6 tree
walk and record layouts (sing-geoip / Meta-geoip0 /
MaxMind). With `GeoIP.dat` present (geodata-mode) the
interval-set path is used as before. Missing both still
whole-set falls back.
