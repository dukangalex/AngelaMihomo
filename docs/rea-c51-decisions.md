# REA combined51 decisions (10 items, evidence-based do / don't)

Baseline: combined49 `45f82eef`, branch `feat/c51-rea`. Source report:
`workspace/rea-angelamihomo/REPORT.md` (formal v1.20.2-chain.36 arm64 APK).
Gate: do everything with proven benefit in this batch; marginal or
negative items are explicitly not done, with the measured reason.
Guard tests: `test/rea_c51_guard_test.dart`,
`tools/test_android_release_verifier.py`.

| # | Item | Decision | Evidence |
|---|------|----------|----------|
| 1 | geo dedupe (-5~9MB?) | **Don't delete** | BundleMRS.7z = 84,596 entries, all `.mrs` (incl. `geo/geosite/*.mrs`, `asn/AS*.mrs`), consumed only by rule-providers with `path-in-bundle` (`core/bundle.go`). Kernel `GEOIP`/`GEOSITE`/`IP-ASN` rules open `geoip.metadb`/`GeoSite.dat`/`ASN.mmdb` directly (`core/Clash.Meta/rules/common/{geoip,geosite,ipasn}.go` → `geodata.Init*`), seeded at first run by `ClashCore.initGeo`. Missing files trigger a tunnel-required download with **no direct fallback** (`downloadGeoBootstrap`), so deleting the seeds breaks first-run/offline configs that use those rule types — common in real subscriptions. Not redundant. |
| 2 | MLKit barcode slim (-2.8MB) | **Keep bundled** | `mobile_scanner` 7.4.2 (lockfile) offers `useUnbundled` (Play Services model download): removes `libbarhopper_v3.so` 2.1MB compressed + 0.88MB tflite, but needs GMS + a network download before first scan — fails on no-GMS devices and offline first use. ZXing camera replacement: `zxing2` already covers still-image decode; live-camera frame decode success rate is unproven without device A/B, and scan-to-import is a primary path. No proven-benefit swap exists this batch. |
| 3 | extractNativeLibs=false | **Don't switch** | All shipped `.so` already have ≥16KB ELF LOAD alignment (libapp/libflutter 0x10000, rest 0x4000), so it would work on 16KB-page devices either way. But libs are 120.5MB raw vs 45.0MB compressed: APK 75.3MB → ~150.8MB (+100% download on every update) to save ~45MB on-disk extracted copies + one first-install extraction. Download size is the user-facing cost; pinned with rationale in `android/app/build.gradle.kts`. |
| 4 | Signing v3 | **Done** | `enableV2Signing=true` + `enableV3Signing=true` (v1/v4 off), same certificate. `tools/verify-android-release.py` now rejects v2-only production APKs. Test-signed copy proof: v2-only → v2+v3, identical cert digest, apksigner verifies both. Cover-install on a real device still owed to the integration/device batch (no device in this lane). |
| 5 | Rust dep list | **Done** | cargokit builder honours `CARGOKIT_CARGO_AUDITABLE=1` → `cargo auditable build`; CI installs cargo-auditable 0.7.8 (pinned, `--locked`). Local aarch64 build: `.dep-v0` section present (1,553 bytes), libcode_forge +3,032 bytes vs shipped. Zero runtime behaviour change. |
| 6 | BTI/PAC + libapp RELRO | **Don't half-enable** | Rust aarch64-android already emits `bti c`/`paciasp`/`autiasp` by default, but std objects lack `GNU_PROPERTY_AARCH64_FEATURE_1_BTI`; `-z force-bti` would mark the library BTI while parts lack landing pads — dishonest hardening with crash risk if enforced. Go asm in libmeta is not BTI-marked; CGO CFLAGS only cover C parts. libapp RELRO is a Flutter gen_snapshot toolchain default with no supported flag. Mixed marking enforces nothing (libflutter/libbarhopper also unmarked). Recorded as known item; revisit when the whole .so set can be marked. |
| 7 | Bettbox strings | **Keep (compat), documented** | Runtime strings located: `bettbox://` import scheme (manifest/window/iperf), `*_bettbox` rule-set migration keys, `.bettbox_marker`, `Compatible_With_Bettbox`, crypto salt fallback, `Bettbox-`/`AngelaBettbox-` update asset names, notification-channel cleanup in dex, and `bettboxRoutes/Regions/CustomRegions/Order` JS prelude vars consumed by the bundled **and remotely synced** managed.js — renaming the prelude alone breaks the synced script. All are migration/protocol identifiers, none user-visible branding; comments don't reach binaries. Upstream credit stays in the project (README/LICENSE), not the app. |
| 8 | datatransport | **Done (disable upload)** | Real exfiltration path confirmed: merged manifest has TransportBackendDiscovery (CctBackendFactory), JobInfoSchedulerService, AlarmManagerSchedulerBroadcastReceiver; dex has `MLKitLoggingOptions{... enableFirelog=true}`. Manifest now disables both scheduler components (`android:enabled=false`, merge) while keeping classes + discovery so MLKit init is untouched. No scheduler can run, so no event leaves the device. Device-side network capture still owed to integration batch. |
| 9 | route_svg packing | **Don't repack** | 797 files, 4.21MB raw / 1.57MB compressed in APK. Icons are multicolour brand marks (no icon font), referenced by arbitrary route names (subsetting risks missing icons), and APK deflate already compresses them — a zip-in-zip gains ~nothing while adding a runtime unpack path. Bettbox ships 164; ours is the mirrored icon set, coverage is the feature. |
| 10 | vcs.modified gate | **Done** | `setup.dart` `assertCleanCoreTreeIfRequired()`: with `ANGELA_REQUIRE_CLEAN_TREE=1` (CI tag builds + android-apk workflow), a dirty tracked tree under `core/` fails the core build instead of stamping `vcs.modified=true`. Untracked build outputs don't count. `go mod tidy` verified clean on this baseline, so the gate does not false-fire. |

## Peer / upstream absorption (summary)

Full evidence: `workspace/rea-angelamihomo/peer-routing-rea.md` and
`workspace/rea-angelamihomo/upstream-bettbox-flclash-rea.md`.
Formal releases only; prereleases not absorbed; upstream credit retained
in project docs, never in-app branding.

- Karing/Stash (routing): absorb = preview-diff + rollback + change
  history as acceptance bar (already the autonomous-routing design),
  dual-layer rule switches, per-rule disable as differentiator.
  Don't absorb = script/MitM/HTTP-rewrite surface, unbundled-model or
  GMS-dependent paths, iOS-only semantics claimed for Android.
- Bettbox v1.20.2 (main upstream, formal): same mobile_scanner+zxing2,
  same legacy packaging — confirms items 2/3 choices are the mature
  baseline, not lag. Managed-mode mechanics already fused; autonomous
  routing (original/managed/custom, user rules first) is ours on top.
- FlClash v0.9.7 (formal): absorb mechanics = override script sees the
  subscription as downloaded, preview lists keys in applied order with
  rules last, missing-proxy targets refused instead of silent fallback,
  rule-target picker from existing groups, report every wrongly-typed
  key, unchanged resources not re-downloaded. Don't absorb = Concord
  core swap on the formal line (paused prototype's own gate applies),
  MITM module surface.

## Autonomous-routing acceptance checklist (from peer/upstream REA)

1. Three modes (original/managed/custom) × two layers (global/per-profile);
   user rules always first; stored rules dormant, never destroyed, on
   mode switch.
2. Change preview shows applied-order diff (rules last) before commit;
   one-tap rollback; history entries are full snapshots and restorable.
3. Per-rule disable of subscription rules works per rule, not group-level
   None in disguise; dual-layer switches compose predictably.
4. Rule target picker only offers existing groups/proxies; a target that
   names a missing proxy is refused with a visible reason, never a
   silent fallback (and never silent DIRECT for foreign traffic).
5. Override/managed script sees the subscription as downloaded;
   untrusted inbounds stripped after scripts; wrongly-typed keys all
   reported, not first-error-only.
6. Probe （测一测）: rule hit + DNS + exit agree with connection records.
7. SSID/cellular scene: permission purpose stated, denial degrades to
   Wi-Fi/cellular two-state visibly, never silently inert.
8. Unchanged subscription resources are not re-downloaded; switching an
   unrelated group does not re-probe outbound IP.
9. Backup/export covers autonomous-routing + override parameters
   (WebDAV/ZIP gap vs Karing stays on the list until closed).
10. No script/MitM/HTTP-rewrite surface; no GMS-dependent path; formal
    upstream releases only, credit in project docs only.
