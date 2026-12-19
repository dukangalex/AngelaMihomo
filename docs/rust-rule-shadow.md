# Rust rule-match shadow bypass

Status: trial / verification only. Default routing decisions
come from the Go engine; the Rust engine runs beside it for
differential comparison and logging. With the hot switch on
(below) and a zero-mismatch differential probe for the current
rule set, Rust makes the real first-hit decision under guard.

## Switches (both required, default off)

1. Build: prebuild the static library
   (`cd core/rust-rule-match && cargo build --release --target aarch64-linux-android`
   with the NDK clang as linker), then build the core with
   `ANGELA_RUST_SHADOW_BUILD=1 dart run setup.dart android`
   (adds the `rustshadow` Go tag). Default builds link the stub
   and behave exactly as before.
2. Runtime shadow: `ANGELA_RUST_RULE_SHADOW=1` (or file
   `rust-rule-shadow.enable` in the core home dir). On each config apply the
   shadow loads the rule set, runs a deterministic probe set
   (fixed corpus + hosts derived from DOMAIN/DOMAIN-SUFFIX
   payloads, capped at 600) through both engines, and logs one
   summary line: rules, probes, mismatches, load ms, Go/Rust
   p50. Probe hostnames are never logged.

## Fallback contract

Whole-set only, never partial, never approximate: unsupported
construct, non-inline rule-provider payload, missing GEO data,
or unlinked FFI all log `whole-set fallback to Go engine` with
the reason and stop. Rust panics are caught at the FFI boundary;
the Go hook also recovers. Shadow runs delayed (8s idle window), single-flight and
coalesced (only the latest config, identical rule sets
skipped), probes yield every 50, and cannot delay or alter
routing. The apply-path hook is one stat when off
(~2.3us/call measured, 1000 calls 2.29ms).

## A/B protocol (memory / latency / CPU / battery)

Same device, same synthetic/test profile (no real
subscription), two builds from the same base commit:
A = default build, B = rustshadow build with the runtime
switch on. Measure per build, 3 rounds, median:

- Memory: `adb shell dumpsys meminfo <pkg>` TOTAL PSS after
  core start + 60 s idle; also after shadow summary log line.
- Latency: shadow log Go/Rust p50 (probe set); plus end-to-end
  first-byte to a local test target through the tunnel.
- CPU: `adb shell top -b -n 1` / proc stat delta over a fixed
  60 s synthetic traffic window.
- Battery: short-window estimate only — CPU time delta ×
  device nominal draw; label as estimate, not a long-run
  measurement. A qualitative claim needs a multi-hour run.

Promotion gate (all required): differential mismatches = 0 on
real-scale rule sets, memory or latency improvement is
qualitative (multi-fold, not single-digit percent), stable on
device across rounds. Only then discuss moving the hot path.

## GEOIP supply

GEOIP rules read the host's existing `geoip.metadb` (MMDB,
file-backed pread + lookup cache, zero extra volume) when no
`GeoIP.dat` is present — the same source Go uses in default
MMDB mode, including its `::/96` IPv4-in-IPv6 tree walk and
record layouts (sing-geoip / Meta-geoip0 / MaxMind). With
`GeoIP.dat` present (geodata-mode) the interval-set path is
used as before. Missing both still whole-set falls back.

## Hot path (trial, default off)

Runtime: `ANGELA_RUST_RULE_HOT=1` or file
`rust-rule-hot.enable`. The differential probe must pass with
zero mismatches for the current rule set before Rust decides;
config change, load fallback, probe mismatch, or a per-decision
validation mismatch (the single Go rule Rust picked must agree)
disables the hot engine whole-set and Go decides. Per-connection
guard misses fall back to the Go scan for that connection:
unresolved host with IP rules present, unknown process with
process/uid rules present, sub-rule/rematch rule sets (hot
ineligible), Pass/Rematch/UDP-unsupported adapters. Decisions
log rule index + target only (first 10, then every 1000).
