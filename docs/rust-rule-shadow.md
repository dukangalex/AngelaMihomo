# Rust rule-match shadow bypass

Status: trial / verification only. Routing decisions always come
from the Go engine; the Rust engine runs beside it for
differential comparison and logging.

## Switches (both required, default off)

1. Build: prebuild the static library
   (`cd core/rust-rule-match && cargo build --release --target aarch64-linux-android`
   with the NDK clang as linker), then build the core with
   `ANGELA_RUST_SHADOW_BUILD=1 dart run setup.dart android`
   (adds the `rustshadow` Go tag). Default builds link the stub
   and behave exactly as before.
2. Runtime: `ANGELA_RUST_RULE_SHADOW=1`. On each config apply the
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

## Trial package note (2026-12-18 red screen)

The v2 debug trial package showed a Flutter red screen:
`framework.dart` failed assertion `_dependents.isEmpty`
(`InheritedElement.debugDeactivated`). Investigation:

- The shadow branch diff against the chain.36 base
  (`459130c`) contains zero Dart UI changes (only
  `setup.dart` build-tag plumbing plus Go/Rust core files),
  so the assertion is not introduced by the shadow code; it
  is a baseline debug-only assertion in the existing
  page/theme InheritedWidget tree, surfaced because trial
  packages were debug (JIT) builds. Host widget tests for
  page switching (`t590_chain_test.dart`, 23 tests) pass
  without reproducing it; no stack trace was available from
  the device screenshot to pinpoint the exact scope.
- Fix for trials: ship profile (AOT) packages instead of
  debug. Assertions are compiled out, and AOT also removes
  the debug-JIT navigation jank confound from A/B results.
  v3 profile package: same package id
  (`app.angelamihomo.arm64preview`) and same trial signing
  certificate as v2, overlays in place; `libapp.so` AOT,
  no `kernel_blob.bin`, shadow `libmeta.so` unchanged.
- The underlying baseline assertion should still be chased
  on the formal line with a device stack trace; it does not
  block shadow A/B measurement in profile builds.
