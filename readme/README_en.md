<p align="center">
  <img src="../snapshots/hero.png" alt="Angela Mihomo home screens on phone and desktop (sample data)" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <strong>English</strong> · <a href="README_ru.md">Русский</a> · <a href="README_fa.md">فارسی</a> · <a href="README_ja.md">日本語</a> · <a href="README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo</h1>

<p align="center">
  A cross-platform proxy client built on the Mihomo core, for Android, Windows, macOS and Linux. Import a subscription and it runs.<br/>
  Chinese alias 羲和 (Xihe). Design language: the Starry Sea theme family. Default theme: Sagittarius · Indigo Night Arrow.
</p>

<p align="center">
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/v/release/dukangalex/AngelaMihomo?style=flat-square" alt="Release" /></a>
  <!-- Mihomo core badge: keep in sync with core/CORE_VERSION -->
  <a href="https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.36"><img src="https://img.shields.io/badge/Mihomo%20core-v1.19.36-blueviolet?style=flat-square" alt="Mihomo core v1.19.36" /></a>
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/downloads/dukangalex/AngelaMihomo/total?style=flat-square" alt="Downloads" /></a>
  <a href="../LICENSE"><img src="https://img.shields.io/github/license/dukangalex/AngelaMihomo?style=flat-square" alt="License" /></a>
  <a href="https://t.me/AngelaNexus"><img src="https://img.shields.io/badge/Telegram-Channel-blue?style=flat-square&logo=telegram" alt="Telegram channel" /></a>
  <a href="https://t.me/AngelaMihomoGroup"><img src="https://img.shields.io/badge/Telegram-Group-blue?style=flat-square&logo=telegram" alt="Telegram group" /></a>
</p>

<p align="center">
  <a href="https://angeleai.loc.cc">Website</a> · <a href="#download">Download</a> · <a href="https://github.com/dukangalex/AngelaMihomo/releases">Releases</a> · <a href="https://aiangela.kdns.fr">Angela Lab</a> · <a href="#build-from-source">Build from source</a> · <a href="../DEVELOPMENT.md">Development</a>
</p>

## Features

- **One version, four platforms**: the same version and feature set ships on Android, Windows, macOS and Linux; the bundled core tracks official Mihomo releases.
- **Chained proxying**: the entry hop may be a proxy group; the generated chain-landing group lists every landing with manual selection and an automatic best-pick entry; if the entry dies, the whole chain goes down with it — traffic never falls back to a direct connection around the entry.
- **Original routing respected; managed mode rewrites it**: a profile without managed mode routes exactly as its subscription says — the app does not rewrite its rules. With managed mode on, rule mode sends China traffic direct and everything else through the proxy. WebRTC blocking, China public-DNS direct routing, ad blocking and the other user-explicit rules stay in force in rule, global and direct modes alike.
- **DNS arbitration**: with override on, the app's DNS settings win globally; with it off, the subscription profile's own DNS applies. Exactly one rule set is in charge at any moment.
- **Local subscription conversion**: the toolbox converter runs entirely on the device, and the subscription content never leaves it; input may be a single-node link, subscription content, a YAML fragment, a sing-box node array, base64-wrapped content or a WireGuard `.conf` file; node and group counts are previewed before a profile is generated, and information nodes in a subscription are shown as information only, never landing in any proxy group.
- **Managed mode**: turn managed mode on for a profile and the bundled script generates its proxy groups and rules; it is never enabled by default and is strictly opt-in per profile, and the script content stays customizable.
- **Twelve constellation themes**: the Starry Sea family now keeps one series, the Twelve Constellations — twelve themes sharing one design language, dark only, with no light variants; Sagittarius · Indigo Night Arrow is the default; home-screen values and the VPN and system-proxy switch colours follow the active theme.
- **Self-hosted runtime data**: GEO rules, the city database, ASN data, icons, the rule bundle, the built-in script and the dashboard assets are all distributed from this project's own repositories; sources are official releases only, every file carries a SHA-256 manifest and an Ed25519 signature verified before install; GEO data syncs daily and the app checks the rest for updates daily, independent of app releases.
- **Local-first privacy**: the exit IP's country, region, ASN and carrier are resolved from a local database with zero outbound queries; no ads, no telemetry; update checks point only at this project's repositories.
- **Toolbox**: sixteen tools (speed test, traceroute, full IP lookup, MRS quick lookup, DNS query, add rule, rule matching, NAT check, local ping, iPerf3, Age encryption, traffic statistics, INFO, FCM, online dashboard, subscription converter) in a two-column grid that fits one screen, with drag-to-reorder.
- **Page navigation**: every page accepts a horizontal swipe starting anywhere to switch pages, and secondary pages support a full-width swipe back (pages guarded by an unsaved-changes confirmation keep their confirmation flow).
- **Speed tests and fresh delays**: starting the service runs one global delay test automatically — measure only, never changing your node selection; opening the Proxies page or returning to the app refreshes delays, and a one-minute cadence keeps them fresh while the page stays open.
- **Failures explained**: when an operation fails, the notice states the concrete cause and the remedy — a stale chain reference, for example, names which end went stale and where to re-select it.
- **Independent package identity**: the Android application id is `app.angelamihomo`, so the app installs alongside other clients.

The project rests on six foundation pillars of equal rank, and no trade-off may sacrifice one to serve another: privacy, data security, efficiency, stability, explicit capabilities, and out-of-the-box usability. Privacy details: [PRIVACY-GUIDELINES.md](../PRIVACY-GUIDELINES.md).

### v1.20.3-chain.36 highlights

v1.20.3-chain.36 is formally released (kernel Mihomo v1.19.36), same version on four platforms, 20 release assets; download the topmost release on the Releases page. Routing choice returns to the user: profiles without managed mode run exactly as the subscription says, with no rule rewriting and no prompt; the managed-mode switch sits on the profile card, and when on, China traffic goes direct and other traffic via proxy, with the card noting only that managed mode is current. The autonomous-routing page is removed; the per-app system entry stays. Also: home launch card with Tailscale entry, merged six-tile card, equal-height more-page modules, calmer entrance motion, GEO loader and Android network-reading fixes, Android v3 signing. The chain.38 points below still apply:

### chain.38 release highlights

chain.38 is formally released (kernel Mihomo v1.19.36), same version on four platforms, 20 release assets; download the topmost release on the Releases page. On top of chain.37: fuller, even-toned modules with no light leak on any page, unified homepage margins, a tap-to-run exit health check with disclosed endpoints, storage breakdown fully reconciled with real cleanup reporting freed space, stricter direct-rule correction (only truly-direct foreign traffic, never by policy name, honest counts), and a blank-screen guard. The chain.37 points below still apply:

- **Tailscale networking**: a built-in entry (self-maintained from official Tailscale 1.106.7) joins your own device network without installing the Tailscale app. Off by default and forced off at every launch until you turn it on; direct connection first, with automatic proxy racing fallback if direct has not landed in about 800 ms. Operation is a switch plus pasting an auth key or browser sign-in; rules and the device name are generated automatically. Every setting carries a guide — tap ⓘ to land on its section — and the exit-node authorisation text is copyable. Keys stay on the device only, never enter subscription exports, and are masked in logs.
- **Rust rule matching by default on every platform**: Android, Windows, macOS, Linux and the lite builds alike run first-hit rule decisions on the Rust engine by default. After each config apply, a differential probe runs against the Go engine; only a zero-mismatch probe installs Rust as the hot decider. Any guard trip or probe mismatch falls back whole-set to Go with the reason logged — never partial, never approximate. See [docs/rust-rule-shadow.md](../docs/rust-rule-shadow.md).
- **Twelve constellation dark themes**: dark only, no light variants (a previously chosen light variant migrates to the matching constellation's dark theme); warm frosted-glass surfaces, borderless and shadowless modules separated by lightness.
- **Phone-style bottom bar on desktop, adaptive full display**: desktop navigation matches the phone's bottom bar with full-width content; layouts reflow per screen, the home screen fits one screen, and text is never clipped or hidden — long names shrink and wrap in full.
- **Three-row start card**: one-screen layout; status and runtime form the left column (runtime below the status) with the enlarged start button to the right of the status text, switches in place, multilingual labels shown whole.
- **Four-squares start mark and grid icon**: the home start-card mark is now four squares inside an outer ring (blue, green, red and orange; white while disabled, in its own colours while enabled, flashing on a severely weak network — the tray icon's three states); the header shortcut entry is now a 2×2 grid icon.
- **Proxies page is list-only (behaviour change)**: the tab style is retired and the proxies page is a list on phone and desktop alike; a stored tab-style setting migrates to the list automatically, with sort, layout, card size, icon style and the other settings preserved.
- **Add-rule sheet on one page**: category row, subtype, description, content, target, flags and confirmation are all visible on a single page, so adding a rule finishes in one place.
- 🔴 **Unsupported: a self-built Cloudflare front + a WireGuard/IPv6 exit.** Self-built Cloudflare entries (Workers/Pages) do not forward UDP, so a WireGuard/IPv6 exit's handshake cannot get through and the translation layer cannot fix it; the chain page states "unsupported" in red and stops automatic retries — this combination is not solved. Use an airport / native-UDP entry as the front, or pair the Cloudflare front with a TCP exit; airport ws entries are not affected and still use the WARP relay automatically.
- **Health and advanced settings**: per-node historical health (score, availability, median delay, stored only on-device), sort-by-health, and advanced settings gathered in one place, each item explained.
- **Daily GEO sync**: GEO data follows the official daily cadence, distributed signed through the project's own data repository, with generation and verification state shown on the in-app resources page.
- **Local conversion, every form**: single-node links, subscriptions, YAML fragments, sing-box node arrays, base64-wrapped content and WireGuard `.conf` file imports all run through the same on-device converter; information nodes in a subscription (traffic/expiry announcement lines) are shown as information only and never land in any proxy group.
- **QUIC switch**: "Allow direct QUIC" is on by default, letting overseas QUIC traffic go direct; turning it off restores blocking. QUIC to LAN and private addresses is never blocked.
- **Log redaction**: node names, group names, subscription names and credentials are masked before logs are exported or copied off the device.
- **Privacy scan**: release artifacts pass a full-tree privacy scan; private accounts, tokens, subscription content and private domains never enter public packages.

## Download

One version ships across all four platforms, with 20 release assets in total (18 installers including one Android lite build, plus the `sha256sums.txt` checksum manifest and its signature); the latest version is the topmost release on this repository's [Releases](https://github.com/dukangalex/AngelaMihomo/releases) page (no version number is pinned here, so this page cannot go stale). Packages are distributed only through that page; the app is not listed in any app store.

| Platform | Packages | Notes |
| --- | --- | --- |
| Android | arm64-v8a / universal / armv7 / x86_64 APK, plus a lite arm64-v8a APK (file name contains `lite`) | Android 8.0+; most phones use arm64-v8a, universal covers all architectures, armv7 suits Android TV; the lite build omits the Tailscale networking entry and fixes the TUN stack to mips, with all other proxy features identical to the full build |
| Windows | setup installers for amd64 / amd64-compatible / arm64; a portable build is offered for amd64-compatible only | Windows 8.1+; pick compatible for older CPUs; the installer is not commercially code-signed |
| macOS | arm64 / amd64 dmg | macOS 12.0+; not notarized by Apple — on first launch, right-click the icon in Finder and choose Open |
| Linux | AppImage, deb and rpm for amd64 / amd64-compatible; deb for arm64 | Linux kernel 5.4+ |

**Migrating from another build (Android)**: since v1.19.8-chain.26 this app uses its own package id `app.angelamihomo` and installs alongside other builds; export a backup in the other app first, then import it here. Later releases upgrade in place.

**Run mode**: VPN mode by default; the Root run mode was retired in v1.19.8-chain.32.

## Usage

- **Import a subscription**: paste a subscription link on the Profiles page, or use a deep link for one-tap import: `angelamihomo://install-config?url=<subscription link>`.
- **Local subscription conversion**: the toolbox converter turns subscription content into a chain-structured profile entirely on the device; node and group counts are previewed before anything is generated.
- **Independent nodes**: nodes that belong to no subscription are maintained separately under Independent Nodes on the Profiles page; each can carry its own entry proxy and purpose and can be added to proxy groups.
- **Current node IP details**: tapping the body of the home screen's Current Node row opens the full IP information view for the current exit IP (fraud score, datacenter or residential, blacklist status, proxy type, country/region, province/city, ASN and carrier) — the same source as the toolbox IP lookup.

### Override script declaration

An external override script links to the built-in visual switches by declaring compatibility on its first line; this project's declaration and the generic Mihomo declaration are supported, and an existing declaration format of the same kind is also accepted for compatibility:

```js
const Compatible_With_AngelaMihomo = { ruleOptionsEnable: true };
```

Policy-group switch names can be declared through `policyGroupOptions`; undeclared switches are grouped under the "Other settings" submenu:

```js
const Compatible_With_AngelaMihomo = {
  ruleOptionsEnable: true,
  // Names must match the keys in ruleOptionsEnable exactly
  policyGroupOptions: ['🚀 节点选择', '🛑 广告拦截'],
};
```

## Build from source

The toolchain matches the repository workflows: Flutter 3.47.7 and Go 1.27.x, plus Rust for the rule-match engine and the Code Forge editor component.

```bash
flutter pub get
dart setup.dart windows --arch amd64 --out app
```

Substitute platform and architecture as needed (`--compatible` builds the compatibility variant); output lands in `dist/`. Per-platform dependencies, regression tests and Linux build notes: [DEVELOPMENT.md](../DEVELOPMENT.md).

## Support

- **Website** [angeleai.loc.cc](https://angeleai.loc.cc): download guidance and FAQ.
- **Angela Lab** [aiangela.kdns.fr](https://aiangela.kdns.fr): the project's components in one place; also linked from the in-app About page.
- **Telegram channel** [AngelaNexus](https://t.me/AngelaNexus): release announcements.
- **Telegram group** [AngelaMihomoGroup](https://t.me/AngelaMihomoGroup): discussion and feedback.
- **GitHub Issues**: file bugs and feature requests as Issues, with a debug log attached.

## Acknowledgements

- **[Bettbox](https://github.com/appshubcc/Bettbox)** — the original project this codebase descends from; thanks to appshubcc and all contributors.
- **[FlClash](https://github.com/chen08209/FlClash)** — the lineage origin.
- **[Mihomo](https://github.com/MetaCubeX/mihomo)** — the core engine.
- **[HiClash](https://github.com/dukangalex/HiClash)** — the origin of the built-in managed script; the script's canonical copy now lives in this repository at `assets/scripts/managed.js`, and devices receive updates through the data channel.
- **[Qure icon set](https://github.com/Koolson/Qure)** — the source of the managed mode's routing and service icons; the icons ship bundled in this repository under `assets/route_svg/`. Region flags use the authentic flag artwork of **[flag-icons](https://github.com/lipis/flag-icons)** (MIT, Panayiotis Lipiridis), bundled locally with no network fetch; see `assets/route_svg/FLAG_ICONS_LICENSE.txt`.
- **[MetaCubeX/meta-rules-dat](https://github.com/MetaCubeX/meta-rules-dat)** — the official origin of the GEO rule data (GeoSite, MMDB and related files); the data is distributed, after signature verification, through this project's own data repository.
- **[DB-IP](https://db-ip.com)** — the source of the city-level IP geolocation and ASN data (City Lite / ASN Lite — IP Geolocation by DB-IP, used under CC BY 4.0), distributed through this project's own data repository [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo); the app downloads them automatically and answers all lookups locally afterwards.
- **[Scamalytics](https://scamalytics.com)** — the data reference for the IP risk check feature; the feature is off by default and queries only when the user enables it.
- **hev-socks5-tunnel** — the bundled TUN helper (MIT license).
- **Bundled fonts** — [JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) (SIL Open Font License 1.1); [Noto Sans SC](https://github.com/googlefonts/noto-cjk) (Google/Adobe, SIL Open Font License 1.1; bundled as a subset); [Twemoji](https://github.com/twitter/twemoji) graphics (© Twitter, Inc and other contributors, CC BY 4.0; the bundled COLR font is built by Mozilla's [twemoji-colr](https://github.com/mozilla/twemoji-colr), whose code is Apache-2.0); and the Icons icon font (generated with [IcoMoon](https://icomoon.io), © Keyamoon, CC BY 4.0). Full license texts and attribution files ship in `assets/fonts/licenses/`.

Inspiration and references: [Zashboard](https://github.com/Zephyruso/zashboard), [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid), [Sparkle](https://github.com/xishang0128/sparkle), [SFA](https://github.com/SagerNet/sing-box-for-android), [HUSI](https://github.com/xchacha20-poly1305/husi), [V2rayN](https://github.com/2dust/v2rayN), Xrose, [Roamtty](https://roamtty.com/) and [mosh](https://mosh.org/) (weak-network mechanisms and product expression as inspiration; mechanisms reimplemented in-house, no code used); [tsubasa / yamabiko](https://github.com/AFK-in-RL/tsubasa) (single-ended weak-network mechanism inspiration: path-ledger scoring, loss-nature criteria, death-verdict statistics, make-before-break draining, carrier-probe criteria and size-window diagnosis; mechanisms reimplemented in-house, no code used).

## License

GPL-3.0 — see [LICENSE](../LICENSE). Full source lives in this repository; developed and released independently.
