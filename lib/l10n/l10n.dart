// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class AppLocalizations {
  AppLocalizations();

  static AppLocalizations? _current;

  static AppLocalizations get current {
    assert(
      _current != null,
      'No instance of AppLocalizations was loaded. Try to initialize the AppLocalizations delegate before accessing AppLocalizations.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<AppLocalizations> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = AppLocalizations();
      AppLocalizations._current = instance;

      return instance;
    });
  }

  static AppLocalizations of(BuildContext context) {
    final instance = AppLocalizations.maybeOf(context);
    assert(
      instance != null,
      'No instance of AppLocalizations present in the widget tree. Did you add AppLocalizations.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static AppLocalizations? maybeOf(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  /// `Show the guardian line-art watermark at the lower-right of each station page.`
  String get backgroundWatermarkDesc {
    return Intl.message(
      'Show the guardian line-art watermark at the lower-right of each station page.',
      name: 'backgroundWatermarkDesc',
      desc: '',
      args: [],
    );
  }

  /// `BPF programs are detached when the proxy stops; the watchdog sweeps leftovers after a crash. The core own traffic is skipped by mark, exactly like the other root modes. This mode and VPN mode never run together.`
  String get bpf2socksGuideNotes {
    return Intl.message(
      'BPF programs are detached when the proxy stops; the watchdog sweeps leftovers after a crash. The core own traffic is skipped by mark, exactly like the other root modes. This mode and VPN mode never run together.',
      name: 'bpf2socksGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `A rooted device with superuser rights granted to this app, and a kernel with eBPF enabled (the mode picker greys this mode out and says why when eBPF is missing).`
  String get bpf2socksGuidePrereq {
    return Intl.message(
      'A rooted device with superuser rights granted to this app, and a kernel with eBPF enabled (the mode picker greys this mode out and says why when eBPF is missing).',
      name: 'bpf2socksGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `The leanest capture path: eBPF programs on the interfaces hand traffic straight to the core SOCKS5 port, with no TUN device and no iptables chains. Pick it for the lowest overhead on kernels that support it.`
  String get bpf2socksGuideScenes {
    return Intl.message(
      'The leanest capture path: eBPF programs on the interfaces hand traffic straight to the core SOCKS5 port, with no TUN device and no iptables chains. Pick it for the lowest overhead on kernels that support it.',
      name: 'bpf2socksGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `1. Open Settings and set Run Mode to BPF2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.`
  String get bpf2socksGuideSteps {
    return Intl.message(
      '1. Open Settings and set Run Mode to BPF2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.',
      name: 'bpf2socksGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `The option is greyed out: your kernel does not expose eBPF — use TPROXY or TUN (Root) instead; there is no app-side fix.\nLoader fails at start: check the app log; some vendor kernels restrict BPF loading even with root.\nTraffic from one interface is not captured: tethering interfaces appear and disappear; the watchdog re-attaches on changes — toggle the watchdog setting if it was off.`
  String get bpf2socksGuideTroubles {
    return Intl.message(
      'The option is greyed out: your kernel does not expose eBPF — use TPROXY or TUN (Root) instead; there is no app-side fix.\nLoader fails at start: check the app log; some vendor kernels restrict BPF loading even with root.\nTraffic from one interface is not captured: tethering interfaces appear and disappear; the watchdog re-attaches on changes — toggle the watchdog setting if it was off.',
      name: 'bpf2socksGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `Adaptive cache that balances recent and frequently used entries.`
  String get cacheAlgorithmArcDesc {
    return Intl.message(
      'Adaptive cache that balances recent and frequently used entries.',
      name: 'cacheAlgorithmArcDesc',
      desc: '',
      args: [],
    );
  }

  /// `Evicts the least recently used entries first.`
  String get cacheAlgorithmLruDesc {
    return Intl.message(
      'Evicts the least recently used entries first.',
      name: 'cacheAlgorithmLruDesc',
      desc: '',
      args: [],
    );
  }

  /// `Newest connections first.`
  String get connectionsSortDefaultDesc {
    return Intl.message(
      'Newest connections first.',
      name: 'connectionsSortDefaultDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fastest connections first, by current speed.`
  String get connectionsSortRealTimeSpeedDesc {
    return Intl.message(
      'Fastest connections first, by current speed.',
      name: 'connectionsSortRealTimeSpeedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connections with the most total traffic first.`
  String get connectionsSortTotalTrafficDesc {
    return Intl.message(
      'Connections with the most total traffic first.',
      name: 'connectionsSortTotalTrafficDesc',
      desc: '',
      args: [],
    );
  }

  /// `Earlier versions of this app could deploy the converter into your own Cloudflare account (one-click deploy). That option has been removed: conversion now runs entirely on this device — no account, no token, and nothing is sent anywhere except fetching your own subscriptions. If you deployed a converter with an earlier version, it keeps running in your own Cloudflare account and this app no longer connects to it. You can keep using its address in other apps, or delete it in the Cloudflare dashboard: Workers & Pages → subscription-chain-converter → Settings → Delete. Local conversion is unchanged.`
  String get converterGuideRemovedBody {
    return Intl.message(
      'Earlier versions of this app could deploy the converter into your own Cloudflare account (one-click deploy). That option has been removed: conversion now runs entirely on this device — no account, no token, and nothing is sent anywhere except fetching your own subscriptions. If you deployed a converter with an earlier version, it keeps running in your own Cloudflare account and this app no longer connects to it. You can keep using its address in other apps, or delete it in the Cloudflare dashboard: Workers & Pages → subscription-chain-converter → Settings → Delete. Local conversion is unchanged.',
      name: 'converterGuideRemovedBody',
      desc: '',
      args: [],
    );
  }

  /// `Cloud deployment (removed)`
  String get converterGuideRemovedTitle {
    return Intl.message(
      'Cloud deployment (removed)',
      name: 'converterGuideRemovedTitle',
      desc: '',
      args: [],
    );
  }

  /// `The watchdog only ever touches this app own chains, rules and programs; it never edits other apps firewall state. It stops together with the proxy.`
  String get daemonGuideNotes {
    return Intl.message(
      'The watchdog only ever touches this app own chains, rules and programs; it never edits other apps firewall state. It stops together with the proxy.',
      name: 'daemonGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `Only a root mode running: the watchdog is part of every root mode and does nothing in VPN mode. No extra install.`
  String get daemonGuidePrereq {
    return Intl.message(
      'Only a root mode running: the watchdog is part of every root mode and does nothing in VPN mode. No extra install.',
      name: 'daemonGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `Leave it on whenever you use tethering or switch networks often: hotspot interfaces come and go, and without the watchdog the capture rules would silently miss the new interface.`
  String get daemonGuideScenes {
    return Intl.message(
      'Leave it on whenever you use tethering or switch networks often: hotspot interfaces come and go, and without the watchdog the capture rules would silently miss the new interface.',
      name: 'daemonGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `1. It is on by default (Settings: Rule Watchdog).\n2. While a root mode runs, it watches local addresses and tethering interfaces and re-applies the mode rules when they change.\n3. Turn it off only for debugging; the mode keeps working, but rule refresh on network changes stops.`
  String get daemonGuideSteps {
    return Intl.message(
      '1. It is on by default (Settings: Rule Watchdog).\n2. While a root mode runs, it watches local addresses and tethering interfaces and re-applies the mode rules when they change.\n3. Turn it off only for debugging; the mode keeps working, but rule refresh on network changes stops.',
      name: 'daemonGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Rules look stale after a network change: check the watchdog is on, then stop and start the proxy once.\nLeftovers after a crash: the watchdog runs the mode cleanup at the next start; if anything still remains, stopping the proxy from the dashboard runs the same cleanup.`
  String get daemonGuideTroubles {
    return Intl.message(
      'Rules look stale after a network change: check the watchdog is on, then stop and start the proxy once.\nLeftovers after a crash: the watchdog runs the mode cleanup at the next start; if anything still remains, stopping the proxy from the dashboard runs the same cleanup.',
      name: 'daemonGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `Hand out fake IPs and match rules by domain name. This is the default.`
  String get dnsModeFakeIpDesc {
    return Intl.message(
      'Hand out fake IPs and match rules by domain name. This is the default.',
      name: 'dnsModeFakeIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resolve names from the hosts configuration.`
  String get dnsModeHostsDesc {
    return Intl.message(
      'Resolve names from the hosts configuration.',
      name: 'dnsModeHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Answer with real IPs and match rules by IP.`
  String get dnsModeNormalDesc {
    return Intl.message(
      'Answer with real IPs and match rules by IP.',
      name: 'dnsModeNormalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Match rules by domain name like fake-ip, but answer with real IPs.`
  String get dnsModeRedirHostDesc {
    return Intl.message(
      'Match rules by domain name like fake-ip, but answer with real IPs.',
      name: 'dnsModeRedirHostDesc',
      desc: '',
      args: [],
    );
  }

  /// `Listed domains get real IPs; all others get fake IPs.`
  String get fakeIpFilterBlacklistDesc {
    return Intl.message(
      'Listed domains get real IPs; all others get fake IPs.',
      name: 'fakeIpFilterBlacklistDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use the filter list as rules to decide domain by domain.`
  String get fakeIpFilterRuleDesc {
    return Intl.message(
      'Use the filter list as rules to decide domain by domain.',
      name: 'fakeIpFilterRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Only listed domains get fake IPs; all others get real IPs.`
  String get fakeIpFilterWhitelistDesc {
    return Intl.message(
      'Only listed domains get fake IPs; all others get real IPs.',
      name: 'fakeIpFilterWhitelistDesc',
      desc: '',
      args: [],
    );
  }

  /// `Look up the owning process for every connection; process rules match best, at slightly higher cost.`
  String get findProcessAlwaysDesc {
    return Intl.message(
      'Look up the owning process for every connection; process rules match best, at slightly higher cost.',
      name: 'findProcessAlwaysDesc',
      desc: '',
      args: [],
    );
  }

  /// `Never look up processes; process-name rules never match, at the lowest cost.`
  String get findProcessOffDesc {
    return Intl.message(
      'Never look up processes; process-name rules never match, at the lowest cost.',
      name: 'findProcessOffDesc',
      desc: '',
      args: [],
    );
  }

  /// `Look up the process only when a rule needs a process name. This is the default.`
  String get findProcessStrictDesc {
    return Intl.message(
      'Look up the process only when a rule needs a process name. This is the default.',
      name: 'findProcessStrictDesc',
      desc: '',
      args: [],
    );
  }

  /// `The most verbose level, including debug output; for troubleshooting.`
  String get logLevelDebugDesc {
    return Intl.message(
      'The most verbose level, including debug output; for troubleshooting.',
      name: 'logLevelDebugDesc',
      desc: '',
      args: [],
    );
  }

  /// `Errors only.`
  String get logLevelErrorDesc {
    return Intl.message(
      'Errors only.',
      name: 'logLevelErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `Routine running records and anything more severe.`
  String get logLevelInfoDesc {
    return Intl.message(
      'Routine running records and anything more severe.',
      name: 'logLevelInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `No core logs at all.`
  String get logLevelSilentDesc {
    return Intl.message(
      'No core logs at all.',
      name: 'logLevelSilentDesc',
      desc: '',
      args: [],
    );
  }

  /// `Warnings and errors only.`
  String get logLevelWarningDesc {
    return Intl.message(
      'Warnings and errors only.',
      name: 'logLevelWarningDesc',
      desc: '',
      args: [],
    );
  }

  /// `Show platform icons in brand colors instead of monochrome.`
  String get mediaUnlockColorfulIconsDesc {
    return Intl.message(
      'Show platform icons in brand colors instead of monochrome.',
      name: 'mediaUnlockColorfulIconsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Show extra details for each platform in the results, such as region and IP type.`
  String get mediaUnlockExtraDetailsDesc {
    return Intl.message(
      'Show extra details for each platform in the results, such as region and IP type.',
      name: 'mediaUnlockExtraDetailsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Also check the extended streaming list, beyond the common platforms.`
  String get mediaUnlockMoreStreamingPlatformsDesc {
    return Intl.message(
      'Also check the extended streaming list, beyond the common platforms.',
      name: 'mediaUnlockMoreStreamingPlatformsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Refresh one category at a time instead of all platforms at once.`
  String get mediaUnlockRefreshByCategoryDesc {
    return Intl.message(
      'Refresh one category at a time instead of all platforms at once.',
      name: 'mediaUnlockRefreshByCategoryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Re-run the unlock checks automatically when the selected node changes.`
  String get mediaUnlockRefreshOnNodeChangeDesc {
    return Intl.message(
      'Re-run the unlock checks automatically when the selected node changes.',
      name: 'mediaUnlockRefreshOnNodeChangeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Send all traffic directly without any proxy.`
  String get modeDirectDesc {
    return Intl.message(
      'Send all traffic directly without any proxy.',
      name: 'modeDirectDesc',
      desc: '',
      args: [],
    );
  }

  /// `Send all traffic through the selected proxy group.`
  String get modeGlobalDesc {
    return Intl.message(
      'Send all traffic through the selected proxy group.',
      name: 'modeGlobalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Route by rules: each connection follows the rule it matches.`
  String get modeRuleDesc {
    return Intl.message(
      'Route by rules: each connection follows the rule it matches.',
      name: 'modeRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enter an MTU value manually.`
  String get mtuCustomDesc {
    return Intl.message(
      'Enter an MTU value manually.',
      name: 'mtuCustomDesc',
      desc: '',
      args: [],
    );
  }

  /// `Jumbo frames: fewer packets, but the whole link must support 9000.`
  String get mtuJumboDesc {
    return Intl.message(
      'Jumbo frames: fewer packets, but the whole link must support 9000.',
      name: 'mtuJumboDesc',
      desc: '',
      args: [],
    );
  }

  /// `A larger MTU that balances overhead and compatibility.`
  String get mtuMediumDesc {
    return Intl.message(
      'A larger MTU that balances overhead and compatibility.',
      name: 'mtuMediumDesc',
      desc: '',
      args: [],
    );
  }

  /// `Merge the backup into the current data, keeping what can be kept.`
  String get recoveryStrategyCompatibleDesc {
    return Intl.message(
      'Merge the backup into the current data, keeping what can be kept.',
      name: 'recoveryStrategyCompatibleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Replace the current data with the backup entirely.`
  String get recoveryStrategyOverrideDesc {
    return Intl.message(
      'Replace the current data with the backup entirely.',
      name: 'recoveryStrategyOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rule Watchdog`
  String get rootDaemonWatch {
    return Intl.message(
      'Rule Watchdog',
      name: 'rootDaemonWatch',
      desc: '',
      args: [],
    );
  }

  /// `While a root mode runs, re-apply its rules when addresses or tethering interfaces change, and sweep leftovers after a crash.`
  String get rootDaemonWatchDesc {
    return Intl.message(
      'While a root mode runs, re-apply its rules when addresses or tethering interfaces change, and sweep leftovers after a crash.',
      name: 'rootDaemonWatchDesc',
      desc: '',
      args: [],
    );
  }

  /// `This kernel does not expose eBPF, so BPF2SOCKS cannot run. Pick another root mode, or use a kernel with eBPF enabled.`
  String get rootEbpfHelp {
    return Intl.message(
      'This kernel does not expose eBPF, so BPF2SOCKS cannot run. Pick another root mode, or use a kernel with eBPF enabled.',
      name: 'rootEbpfHelp',
      desc: '',
      args: [],
    );
  }

  /// `Operation Guide`
  String get rootGuide {
    return Intl.message(
      'Operation Guide',
      name: 'rootGuide',
      desc: '',
      args: [],
    );
  }

  /// `Notes`
  String get rootGuideNotes {
    return Intl.message('Notes', name: 'rootGuideNotes', desc: '', args: []);
  }

  /// `Prerequisites`
  String get rootGuidePrereq {
    return Intl.message(
      'Prerequisites',
      name: 'rootGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `When to use it`
  String get rootGuideScenes {
    return Intl.message(
      'When to use it',
      name: 'rootGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `How to enable and switch`
  String get rootGuideSteps {
    return Intl.message(
      'How to enable and switch',
      name: 'rootGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Troubleshooting`
  String get rootGuideTroubles {
    return Intl.message(
      'Troubleshooting',
      name: 'rootGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `No root access: grant this app superuser rights in your root manager (Magisk, KernelSU or APatch), then try again.`
  String get rootNoRootHelp {
    return Intl.message(
      'No root access: grant this app superuser rights in your root manager (Magisk, KernelSU or APatch), then try again.',
      name: 'rootNoRootHelp',
      desc: '',
      args: [],
    );
  }

  /// `eBPF: not supported`
  String get rootStatusEbpfNo {
    return Intl.message(
      'eBPF: not supported',
      name: 'rootStatusEbpfNo',
      desc: '',
      args: [],
    );
  }

  /// `eBPF: supported`
  String get rootStatusEbpfOk {
    return Intl.message(
      'eBPF: supported',
      name: 'rootStatusEbpfOk',
      desc: '',
      args: [],
    );
  }

  /// `Root access: not available`
  String get rootStatusNoRoot {
    return Intl.message(
      'Root access: not available',
      name: 'rootStatusNoRoot',
      desc: '',
      args: [],
    );
  }

  /// `Root access: granted`
  String get rootStatusRooted {
    return Intl.message(
      'Root access: granted',
      name: 'rootStatusRooted',
      desc: '',
      args: [],
    );
  }

  /// `Rule`
  String get rule {
    return Intl.message('Rule', name: 'rule', desc: '', args: []);
  }

  /// `Global`
  String get global {
    return Intl.message('Global', name: 'global', desc: '', args: []);
  }

  /// `Direct`
  String get direct {
    return Intl.message('Direct', name: 'direct', desc: '', args: []);
  }

  /// `Home`
  String get dashboard {
    return Intl.message('Home', name: 'dashboard', desc: '', args: []);
  }

  /// `Custom Title`
  String get customDashboardTitle {
    return Intl.message(
      'Custom Title',
      name: 'customDashboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `Run Mode`
  String get runMode {
    return Intl.message('Run Mode', name: 'runMode', desc: '', args: []);
  }

  /// `BPF2SOCKS (Root)`
  String get runModeBpf2socks {
    return Intl.message(
      'BPF2SOCKS (Root)',
      name: 'runModeBpf2socks',
      desc: '',
      args: [],
    );
  }

  /// `eBPF captures traffic into the core SOCKS5 port at low overhead. Needs an eBPF-capable kernel.`
  String get runModeBpf2socksDesc {
    return Intl.message(
      'eBPF captures traffic into the core SOCKS5 port at low overhead. Needs an eBPF-capable kernel.',
      name: 'runModeBpf2socksDesc',
      desc: '',
      args: [],
    );
  }

  /// `How the proxy runs on Android. VPN mode needs no root; the other modes run the core as root and must be picked explicitly.`
  String get runModeDesc {
    return Intl.message(
      'How the proxy runs on Android. VPN mode needs no root; the other modes run the core as root and must be picked explicitly.',
      name: 'runModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `TPROXY (Root)`
  String get runModeTproxy {
    return Intl.message(
      'TPROXY (Root)',
      name: 'runModeTproxy',
      desc: '',
      args: [],
    );
  }

  /// `The core runs as root and iptables steers traffic to it transparently. Does not use the VPN slot.`
  String get runModeTproxyDesc {
    return Intl.message(
      'The core runs as root and iptables steers traffic to it transparently. Does not use the VPN slot.',
      name: 'runModeTproxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN2SOCKS (Root)`
  String get runModeTun2socks {
    return Intl.message(
      'TUN2SOCKS (Root)',
      name: 'runModeTun2socks',
      desc: '',
      args: [],
    );
  }

  /// `A TUN device feeds traffic into the core SOCKS5 port. A fallback when TUN mode misbehaves.`
  String get runModeTun2socksDesc {
    return Intl.message(
      'A TUN device feeds traffic into the core SOCKS5 port. A fallback when TUN mode misbehaves.',
      name: 'runModeTun2socksDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN (Root)`
  String get runModeTunRoot {
    return Intl.message(
      'TUN (Root)',
      name: 'runModeTunRoot',
      desc: '',
      args: [],
    );
  }

  /// `The core runs as root and manages its own TUN device and routes.`
  String get runModeTunRootDesc {
    return Intl.message(
      'The core runs as root and manages its own TUN device and routes.',
      name: 'runModeTunRootDesc',
      desc: '',
      args: [],
    );
  }

  /// `VPN Mode`
  String get runModeVpn {
    return Intl.message('VPN Mode', name: 'runModeVpn', desc: '', args: []);
  }

  /// `Runs through the Android VPN service. No root needed; this is the default.`
  String get runModeVpnDesc {
    return Intl.message(
      'Runs through the Android VPN service. No root needed; this is the default.',
      name: 'runModeVpnDesc',
      desc: '',
      args: [],
    );
  }

  /// `How long the pointer hovers over the navigation before the flyout opens.`
  String get sidebarFlyoutDelayDesc {
    return Intl.message(
      'How long the pointer hovers over the navigation before the flyout opens.',
      name: 'sidebarFlyoutDelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `Scale the text size across the app; 100% is the design size.`
  String get textScaleDesc {
    return Intl.message(
      'Scale the text size across the app; 100% is the design size.',
      name: 'textScaleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Title is too long, maximum 20 characters supported`
  String get titleTooLong {
    return Intl.message(
      'Title is too long, maximum 20 characters supported',
      name: 'titleTooLong',
      desc: '',
      args: [],
    );
  }

  /// `Proxies`
  String get proxies {
    return Intl.message('Proxies', name: 'proxies', desc: '', args: []);
  }

  /// `Proxy traffic`
  String get proxyTraffic {
    return Intl.message(
      'Proxy traffic',
      name: 'proxyTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Download speed`
  String get downloadSpeed {
    return Intl.message(
      'Download speed',
      name: 'downloadSpeed',
      desc: '',
      args: [],
    );
  }

  /// `TPROXY and VPN mode never run at the same time; switching modes always goes through a full stop first. Stopping the proxy removes every ANGELA chain, rule and route this mode added — nothing is left behind. LAN and private addresses are never captured.`
  String get tproxyGuideNotes {
    return Intl.message(
      'TPROXY and VPN mode never run at the same time; switching modes always goes through a full stop first. Stopping the proxy removes every ANGELA chain, rule and route this mode added — nothing is left behind. LAN and private addresses are never captured.',
      name: 'tproxyGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `A rooted device (Magisk, KernelSU or APatch) with superuser rights granted to this app, and iptables with the TPROXY target in the kernel (most modern kernels have it). No extra module is needed.`
  String get tproxyGuidePrereq {
    return Intl.message(
      'A rooted device (Magisk, KernelSU or APatch) with superuser rights granted to this app, and iptables with the TPROXY target in the kernel (most modern kernels have it). No extra module is needed.',
      name: 'tproxyGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `Pick TPROXY when another app already holds the VPN slot, or when you share the proxy through tethering. It captures both this device and forwarded (hotspot) traffic without a TUN device.`
  String get tproxyGuideScenes {
    return Intl.message(
      'Pick TPROXY when another app already holds the VPN slot, or when you share the proxy through tethering. It captures both this device and forwarded (hotspot) traffic without a TUN device.',
      name: 'tproxyGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `1. Open Settings and set Run Mode to TPROXY (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.`
  String get tproxyGuideSteps {
    return Intl.message(
      '1. Open Settings and set Run Mode to TPROXY (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.',
      name: 'tproxyGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Start fails with a root error: the superuser grant is missing or was denied — re-grant it in your root manager.\nConnected but no traffic: some kernels or other firewall apps rewrite the mangle table; stop other proxy/firewall tools and retry.\nA few apps detect the transparent path and refuse to connect: exclude them in your rules, or use TUN (Root) instead.`
  String get tproxyGuideTroubles {
    return Intl.message(
      'Start fails with a root error: the superuser grant is missing or was denied — re-grant it in your root manager.\nConnected but no traffic: some kernels or other firewall apps rewrite the mangle table; stop other proxy/firewall tools and retry.\nA few apps detect the transparent path and refuse to connect: exclude them in your rules, or use TUN (Root) instead.',
      name: 'tproxyGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `Only the core SOCKS5 port is used for capture; the rest of the core config is unchanged. Stopping the proxy stops the helper and removes its TUN device. This mode and VPN mode never run together.`
  String get tun2socksGuideNotes {
    return Intl.message(
      'Only the core SOCKS5 port is used for capture; the rest of the core config is unchanged. Stopping the proxy stops the helper and removes its TUN device. This mode and VPN mode never run together.',
      name: 'tun2socksGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `A rooted device with superuser rights granted to this app. The bundled hev-socks5-tunnel helper (MIT licensed) creates the TUN device; nothing else to install.`
  String get tun2socksGuidePrereq {
    return Intl.message(
      'A rooted device with superuser rights granted to this app. The bundled hev-socks5-tunnel helper (MIT licensed) creates the TUN device; nothing else to install.',
      name: 'tun2socksGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `A compatibility fallback: the TUN device is provided by hev-socks5-tunnel and traffic enters the core through its SOCKS5 port. Pick it when TUN (Root) behaves badly on your kernel, or when you specifically want capture decoupled from the core.`
  String get tun2socksGuideScenes {
    return Intl.message(
      'A compatibility fallback: the TUN device is provided by hev-socks5-tunnel and traffic enters the core through its SOCKS5 port. Pick it when TUN (Root) behaves badly on your kernel, or when you specifically want capture decoupled from the core.',
      name: 'tun2socksGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `1. Open Settings and set Run Mode to TUN2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.`
  String get tun2socksGuideSteps {
    return Intl.message(
      '1. Open Settings and set Run Mode to TUN2SOCKS (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.',
      name: 'tun2socksGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Helper exits at start: check the app log for the hev-socks5-tunnel message; usually a stale TUN device from a crashed run — the watchdog removes it, then start again.\nUDP-heavy apps (games, calls) feel laggy: this path adds one extra hop; TUN (Root) or TPROXY is leaner.\nStart fails with a root error: re-grant superuser rights.`
  String get tun2socksGuideTroubles {
    return Intl.message(
      'Helper exits at start: check the app log for the hev-socks5-tunnel message; usually a stale TUN device from a crashed run — the watchdog removes it, then start again.\nUDP-heavy apps (games, calls) feel laggy: this path adds one extra hop; TUN (Root) or TPROXY is leaner.\nStart fails with a root error: re-grant superuser rights.',
      name: 'tun2socksGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `TUN (Root) and VPN mode never run at the same time. Because the core runs as root, the Android VPN icon and per-app VPN controls do not apply. Stopping the proxy lets the core tear down its device and routes; the watchdog sweeps anything left after a crash.`
  String get tunRootGuideNotes {
    return Intl.message(
      'TUN (Root) and VPN mode never run at the same time. Because the core runs as root, the Android VPN icon and per-app VPN controls do not apply. Stopping the proxy lets the core tear down its device and routes; the watchdog sweeps anything left after a crash.',
      name: 'tunRootGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `A rooted device with superuser rights granted to this app. The core creates its TUN device itself, so no VPN permission dialog is involved.`
  String get tunRootGuidePrereq {
    return Intl.message(
      'A rooted device with superuser rights granted to this app. The core creates its TUN device itself, so no VPN permission dialog is involved.',
      name: 'tunRootGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `The closest root equivalent of VPN mode: full-device capture with the core managing routes itself (auto-route and auto-redirect). Pick it when VPN mode conflicts with another VPN app, or when you want the core — not Android — to own routing.`
  String get tunRootGuideScenes {
    return Intl.message(
      'The closest root equivalent of VPN mode: full-device capture with the core managing routes itself (auto-route and auto-redirect). Pick it when VPN mode conflicts with another VPN app, or when you want the core — not Android — to own routing.',
      name: 'tunRootGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `1. Open Settings and set Run Mode to TUN (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.`
  String get tunRootGuideSteps {
    return Intl.message(
      '1. Open Settings and set Run Mode to TUN (Root).\n2. Go back and start the proxy as usual; grant the superuser prompt if one appears.\n3. To switch away, stop the proxy first, then pick another mode and start again.',
      name: 'tunRootGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Start fails with a root error: re-grant superuser rights in your root manager.\nSome traffic bypasses the proxy: check that no other tool holds a conflicting route; strict-route in TUN settings tightens this.\nIPv6 leaks: enable IPv6 in settings, or exclude IPv6 routes in the TUN settings.`
  String get tunRootGuideTroubles {
    return Intl.message(
      'Start fails with a root error: re-grant superuser rights in your root manager.\nSome traffic bypasses the proxy: check that no other tool holds a conflicting route; strict-route in TUN settings tightens this.\nIPv6 leaks: enable IPv6 in settings, or exclude IPv6 routes in the TUN settings.',
      name: 'tunRootGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `The gVisor user-space stack: full-featured and well isolated.`
  String get tunStackGvisorDesc {
    return Intl.message(
      'The gVisor user-space stack: full-featured and well isolated.',
      name: 'tunStackGvisorDesc',
      desc: '',
      args: [],
    );
  }

  /// `A lightweight user-space stack with low overhead. This is the default.`
  String get tunStackMipsDesc {
    return Intl.message(
      'A lightweight user-space stack with low overhead. This is the default.',
      name: 'tunStackMipsDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP through the system stack, UDP through gVisor.`
  String get tunStackMixedDesc {
    return Intl.message(
      'TCP through the system stack, UDP through gVisor.',
      name: 'tunStackMixedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use the network stack built into the operating system.`
  String get tunStackSystemDesc {
    return Intl.message(
      'Use the network stack built into the operating system.',
      name: 'tunStackSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Upload speed`
  String get uploadSpeed {
    return Intl.message(
      'Upload speed',
      name: 'uploadSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Today's traffic`
  String get todayTraffic {
    return Intl.message(
      'Today\'s traffic',
      name: 'todayTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Subscription remaining`
  String get subscriptionRemaining {
    return Intl.message(
      'Subscription remaining',
      name: 'subscriptionRemaining',
      desc: '',
      args: [],
    );
  }

  /// `Current theme`
  String get currentTheme {
    return Intl.message(
      'Current theme',
      name: 'currentTheme',
      desc: '',
      args: [],
    );
  }

  /// `Appearance`
  String get toolsSectionAppearance {
    return Intl.message(
      'Appearance',
      name: 'toolsSectionAppearance',
      desc: '',
      args: [],
    );
  }

  /// `Data & Privacy`
  String get toolsSectionDataPrivacy {
    return Intl.message(
      'Data & Privacy',
      name: 'toolsSectionDataPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Mesh Networking`
  String get toolsSectionMesh {
    return Intl.message(
      'Mesh Networking',
      name: 'toolsSectionMesh',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get toolsSectionApp {
    return Intl.message('App', name: 'toolsSectionApp', desc: '', args: []);
  }

  /// `Profile`
  String get profile {
    return Intl.message('Profile', name: 'profile', desc: '', args: []);
  }

  /// `Profile management`
  String get profileManage {
    return Intl.message(
      'Profile management',
      name: 'profileManage',
      desc: '',
      args: [],
    );
  }

  /// `Profiles`
  String get profiles {
    return Intl.message('Profiles', name: 'profiles', desc: '', args: []);
  }

  /// `Tools`
  String get tools {
    return Intl.message('Tools', name: 'tools', desc: '', args: []);
  }

  /// `Logs`
  String get logs {
    return Intl.message('Logs', name: 'logs', desc: '', args: []);
  }

  /// `View captured logs`
  String get logsDesc {
    return Intl.message(
      'View captured logs',
      name: 'logsDesc',
      desc: '',
      args: [],
    );
  }

  /// `External Resources`
  String get resources {
    return Intl.message(
      'External Resources',
      name: 'resources',
      desc: '',
      args: [],
    );
  }

  /// `Sync All`
  String get syncAll {
    return Intl.message('Sync All', name: 'syncAll', desc: '', args: []);
  }

  /// `Sync failed. Check the network and the WebDAV address, user name and password, then try again.`
  String get syncFailed {
    return Intl.message(
      'Sync failed. Check the network and the WebDAV address, user name and password, then try again.',
      name: 'syncFailed',
      desc: '',
      args: [],
    );
  }

  /// `Geo data sync failed`
  String get geoSyncFailed {
    return Intl.message(
      'Geo data sync failed',
      name: 'geoSyncFailed',
      desc: '',
      args: [],
    );
  }

  /// `The items above could not be downloaded. Check that the proxy connection is working, then try again.`
  String get geoSyncFailedRemedy {
    return Intl.message(
      'The items above could not be downloaded. Check that the proxy connection is working, then try again.',
      name: 'geoSyncFailedRemedy',
      desc: '',
      args: [],
    );
  }

  /// `View external resources and rule sets`
  String get resourcesDesc {
    return Intl.message(
      'View external resources and rule sets',
      name: 'resourcesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Configure JavaScript override scripts`
  String get scriptDesc {
    return Intl.message(
      'Configure JavaScript override scripts',
      name: 'scriptDesc',
      desc: '',
      args: [],
    );
  }

  /// `A script runs only for profiles you assign it to (none by default). It can read and rewrite that profile's whole configuration, including node credentials, but has no network or file access. Only assign scripts you trust.`
  String get scriptPermissionDesc {
    return Intl.message(
      'A script runs only for profiles you assign it to (none by default). It can read and rewrite that profile\'s whole configuration, including node credentials, but has no network or file access. Only assign scripts you trust.',
      name: 'scriptPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Traffic Usage`
  String get trafficUsage {
    return Intl.message(
      'Traffic Usage',
      name: 'trafficUsage',
      desc: '',
      args: [],
    );
  }

  /// `Core Info`
  String get coreInfo {
    return Intl.message('Core Info', name: 'coreInfo', desc: '', args: []);
  }

  /// `Network Speed`
  String get networkSpeed {
    return Intl.message(
      'Network Speed',
      name: 'networkSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Real-time Speed`
  String get realTimeSpeed {
    return Intl.message(
      'Real-time Speed',
      name: 'realTimeSpeed',
      desc: '',
      args: [],
    );
  }

  /// `Connections Sort`
  String get connectionsSort {
    return Intl.message(
      'Connections Sort',
      name: 'connectionsSort',
      desc: '',
      args: [],
    );
  }

  /// `Total Traffic`
  String get totalTraffic {
    return Intl.message(
      'Total Traffic',
      name: 'totalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Restart App`
  String get restartApp {
    return Intl.message('Restart App', name: 'restartApp', desc: '', args: []);
  }

  /// `Background Watermark`
  String get backgroundWatermark {
    return Intl.message(
      'Background Watermark',
      name: 'backgroundWatermark',
      desc: '',
      args: [],
    );
  }

  /// `Outbound Mode`
  String get outboundMode {
    return Intl.message(
      'Outbound Mode',
      name: 'outboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Running Mode`
  String get runningMode {
    return Intl.message(
      'Running Mode',
      name: 'runningMode',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get networkDetection {
    return Intl.message(
      'Network',
      name: 'networkDetection',
      desc: '',
      args: [],
    );
  }

  /// `Uplink`
  String get upload {
    return Intl.message('Uplink', name: 'upload', desc: '', args: []);
  }

  /// `Downlink`
  String get download {
    return Intl.message('Downlink', name: 'download', desc: '', args: []);
  }

  /// `No Proxy`
  String get noProxy {
    return Intl.message('No Proxy', name: 'noProxy', desc: '', args: []);
  }

  /// `Please create or add a valid profile`
  String get noProxyDesc {
    return Intl.message(
      'Please create or add a valid profile',
      name: 'noProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `No profile. Please add one.`
  String get nullProfileDesc {
    return Intl.message(
      'No profile. Please add one.',
      name: 'nullProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `Default`
  String get defaultText {
    return Intl.message('Default', name: 'defaultText', desc: '', args: []);
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Other`
  String get other {
    return Intl.message('Other', name: 'other', desc: '', args: []);
  }

  /// `Enhanced Tools`
  String get otherSettings {
    return Intl.message(
      'Enhanced Tools',
      name: 'otherSettings',
      desc: '',
      args: [],
    );
  }

  /// `Modify enhanced tool settings`
  String get otherSettingsDesc {
    return Intl.message(
      'Modify enhanced tool settings',
      name: 'otherSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Smart Auto-Stop`
  String get smartAutoStop {
    return Intl.message(
      'Smart Auto-Stop',
      name: 'smartAutoStop',
      desc: '',
      args: [],
    );
  }

  /// `Stop VPN on specific networks`
  String get smartAutoStopDesc {
    return Intl.message(
      'Stop VPN on specific networks',
      name: 'smartAutoStopDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network Match`
  String get networkMatch {
    return Intl.message(
      'Network Match',
      name: 'networkMatch',
      desc: '',
      args: [],
    );
  }

  /// `Enter IP, CIDR or Gateway:IP/CIDR`
  String get networkMatchHint {
    return Intl.message(
      'Enter IP, CIDR or Gateway:IP/CIDR',
      name: 'networkMatchHint',
      desc: '',
      args: [],
    );
  }

  /// `Smart Auto-Stop running`
  String get smartAutoStopServiceRunning {
    return Intl.message(
      'Smart Auto-Stop running',
      name: 'smartAutoStopServiceRunning',
      desc: '',
      args: [],
    );
  }

  /// `Service Running`
  String get serviceRunning {
    return Intl.message(
      'Service Running',
      name: 'serviceRunning',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get coreConnected {
    return Intl.message('Connected', name: 'coreConnected', desc: '', args: []);
  }

  /// `Suspended`
  String get coreSuspended {
    return Intl.message('Suspended', name: 'coreSuspended', desc: '', args: []);
  }

  /// `Invalid IP or CIDR format. Enter an address like 192.168.1.1 or a range like 192.168.1.0/24.`
  String get invalidIpFormat {
    return Intl.message(
      'Invalid IP or CIDR format. Enter an address like 192.168.1.1 or a range like 192.168.1.0/24.',
      name: 'invalidIpFormat',
      desc: '',
      args: [],
    );
  }

  /// `Max 5 rules allowed`
  String get tooManyRules {
    return Intl.message(
      'Max 5 rules allowed',
      name: 'tooManyRules',
      desc: '',
      args: [],
    );
  }

  /// `Doze Support`
  String get dozeSuspend {
    return Intl.message(
      'Doze Support',
      name: 'dozeSuspend',
      desc: '',
      args: [],
    );
  }

  /// `Sync with system Doze mode`
  String get dozeSuspendDesc {
    return Intl.message(
      'Sync with system Doze mode',
      name: 'dozeSuspendDesc',
      desc: '',
      args: [],
    );
  }

  /// `Store Fix`
  String get storeFix {
    return Intl.message('Store Fix', name: 'storeFix', desc: '', args: []);
  }

  /// `Fix Play Store download issues`
  String get storeFixDesc {
    return Intl.message(
      'Fix Play Store download issues',
      name: 'storeFixDesc',
      desc: '',
      args: [],
    );
  }

  /// `Loopback Protection`
  String get loopbackProtection {
    return Intl.message(
      'Loopback Protection',
      name: 'loopbackProtection',
      desc: '',
      args: [],
    );
  }

  /// `Block loopback traffic from errors`
  String get loopbackProtectionDesc {
    return Intl.message(
      'Block loopback traffic from errors',
      name: 'loopbackProtectionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC`
  String get disableQuic {
    return Intl.message(
      'Disable QUIC',
      name: 'disableQuic',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC to mitigate specific network issues`
  String get disableQuicDesc {
    return Intl.message(
      'Disable QUIC to mitigate specific network issues',
      name: 'disableQuicDesc',
      desc: '',
      args: [],
    );
  }

  /// `Allow direct QUIC`
  String get allowDirectQuic {
    return Intl.message(
      'Allow direct QUIC',
      name: 'allowDirectQuic',
      desc: '',
      args: [],
    );
  }

  /// `Allow direct QUIC, block proxied QUIC`
  String get allowDirectQuicDesc {
    return Intl.message(
      'Allow direct QUIC, block proxied QUIC',
      name: 'allowDirectQuicDesc',
      desc: '',
      args: [],
    );
  }

  /// `High Priority`
  String get notificationHighPriority {
    return Intl.message(
      'High Priority',
      name: 'notificationHighPriority',
      desc: '',
      args: [],
    );
  }

  /// `Foreground high-priority notification`
  String get notificationHighPriorityDesc {
    return Intl.message(
      'Foreground high-priority notification',
      name: 'notificationHighPriorityDesc',
      desc: '',
      args: [],
    );
  }

  /// `High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?`
  String get notificationHighPriorityTip {
    return Intl.message(
      'High-priority notifications can alleviate background core keep-alive issues on some customized systems. If your VPN service is currently running normally, it is recommended to keep this option disabled. Are you sure you want to enable it?',
      name: 'notificationHighPriorityTip',
      desc: '',
      args: [],
    );
  }

  /// `Speed in Notification`
  String get networkSpeedNotification {
    return Intl.message(
      'Speed in Notification',
      name: 'networkSpeedNotification',
      desc: '',
      args: [],
    );
  }

  /// `Show speed and subscription info in notification bar`
  String get networkSpeedNotificationDesc {
    return Intl.message(
      'Show speed and subscription info in notification bar',
      name: 'networkSpeedNotificationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Title Buttons`
  String get alwaysShowTitleBar {
    return Intl.message(
      'Title Buttons',
      name: 'alwaysShowTitleBar',
      desc: '',
      args: [],
    );
  }

  /// `Always show top-right title bar buttons`
  String get alwaysShowTitleBarDesc {
    return Intl.message(
      'Always show top-right title bar buttons',
      name: 'alwaysShowTitleBarDesc',
      desc: '',
      args: [],
    );
  }

  /// `Keep in Dock`
  String get keepDockIcon {
    return Intl.message(
      'Keep in Dock',
      name: 'keepDockIcon',
      desc: '',
      args: [],
    );
  }

  /// `Keep the app icon in the Dock`
  String get keepDockIconDesc {
    return Intl.message(
      'Keep the app icon in the Dock',
      name: 'keepDockIconDesc',
      desc: '',
      args: [],
    );
  }

  /// `Tray Enhancement`
  String get trayEnhancement {
    return Intl.message(
      'Tray Enhancement',
      name: 'trayEnhancement',
      desc: '',
      args: [],
    );
  }

  /// `Control proxy groups via tray menu`
  String get trayEnhancementDesc {
    return Intl.message(
      'Control proxy groups via tray menu',
      name: 'trayEnhancementDesc',
      desc: '',
      args: [],
    );
  }

  /// `Tray Click Behavior`
  String get trayClickBehavior {
    return Intl.message(
      'Tray Click Behavior',
      name: 'trayClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Left Click`
  String get leftClickBehavior {
    return Intl.message(
      'Left Click',
      name: 'leftClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Right Click`
  String get rightClickBehavior {
    return Intl.message(
      'Right Click',
      name: 'rightClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Show Window`
  String get showPanel {
    return Intl.message('Show Window', name: 'showPanel', desc: '', args: []);
  }

  /// `Open Menu`
  String get showMenu {
    return Intl.message('Open Menu', name: 'showMenu', desc: '', args: []);
  }

  /// `Tray Speed`
  String get enableTraySpeed {
    return Intl.message(
      'Tray Speed',
      name: 'enableTraySpeed',
      desc: '',
      args: [],
    );
  }

  /// `Show network speed in menu bar`
  String get enableTraySpeedDesc {
    return Intl.message(
      'Show network speed in menu bar',
      name: 'enableTraySpeedDesc',
      desc: '',
      args: [],
    );
  }

  /// `FCM Optimization`
  String get fcmOptimization {
    return Intl.message(
      'FCM Optimization',
      name: 'fcmOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Enhance FCM connection stability`
  String get fcmOptimizationDesc {
    return Intl.message(
      'Enhance FCM connection stability',
      name: 'fcmOptimizationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Quick Response`
  String get quickResponse {
    return Intl.message(
      'Quick Response',
      name: 'quickResponse',
      desc: '',
      args: [],
    );
  }

  /// `Close connections on network change or node switch`
  String get quickResponseDesc {
    return Intl.message(
      'Close connections on network change or node switch',
      name: 'quickResponseDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network Fix`
  String get networkFix {
    return Intl.message('Network Fix', name: 'networkFix', desc: '', args: []);
  }

  /// `Fix system network globe icon issue`
  String get networkFixDesc {
    return Intl.message(
      'Fix system network globe icon issue',
      name: 'networkFixDesc',
      desc: '',
      args: [],
    );
  }

  /// `High Priority`
  String get highPriority {
    return Intl.message(
      'High Priority',
      name: 'highPriority',
      desc: '',
      args: [],
    );
  }

  /// `Elevate app & core process priority`
  String get highPriorityDesc {
    return Intl.message(
      'Elevate app & core process priority',
      name: 'highPriorityDesc',
      desc: '',
      args: [],
    );
  }

  /// `Battery Optimization`
  String get batteryOptimization {
    return Intl.message(
      'Battery Optimization',
      name: 'batteryOptimization',
      desc: '',
      args: [],
    );
  }

  /// `Request battery optimization whitelist`
  String get batteryOptimizationDesc {
    return Intl.message(
      'Request battery optimization whitelist',
      name: 'batteryOptimizationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Already in whitelist`
  String get alreadyInWhitelist {
    return Intl.message(
      'Already in whitelist',
      name: 'alreadyInWhitelist',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Theme`
  String get theme {
    return Intl.message('Theme', name: 'theme', desc: '', args: []);
  }

  /// `Set theme color options`
  String get themeDesc {
    return Intl.message(
      'Set theme color options',
      name: 'themeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get override {
    return Intl.message('Override', name: 'override', desc: '', args: []);
  }

  /// `Override proxy configurations`
  String get overrideDesc {
    return Intl.message(
      'Override proxy configurations',
      name: 'overrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Allow LAN`
  String get allowLan {
    return Intl.message('Allow LAN', name: 'allowLan', desc: '', args: []);
  }

  /// `Allow LAN access to proxy`
  String get allowLanDesc {
    return Intl.message(
      'Allow LAN access to proxy',
      name: 'allowLanDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get tun {
    return Intl.message('TUN', name: 'tun', desc: '', args: []);
  }

  /// `VPN`
  String get vpn {
    return Intl.message('VPN', name: 'vpn', desc: '', args: []);
  }

  /// `On with system proxy by default`
  String get tunDesc {
    return Intl.message(
      'On with system proxy by default',
      name: 'tunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Minimize on Exit`
  String get minimizeOnExit {
    return Intl.message(
      'Minimize on Exit',
      name: 'minimizeOnExit',
      desc: '',
      args: [],
    );
  }

  /// `Override default exit behavior`
  String get minimizeOnExitDesc {
    return Intl.message(
      'Override default exit behavior',
      name: 'minimizeOnExitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Launch`
  String get autoLaunch {
    return Intl.message('Auto Launch', name: 'autoLaunch', desc: '', args: []);
  }

  /// `Launch on system startup`
  String get autoLaunchDesc {
    return Intl.message(
      'Launch on system startup',
      name: 'autoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Smart Delay`
  String get smartDelayLaunch {
    return Intl.message(
      'Smart Delay',
      name: 'smartDelayLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Launch after network connected`
  String get smartDelayLaunchDesc {
    return Intl.message(
      'Launch after network connected',
      name: 'smartDelayLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Silent Launch`
  String get silentLaunch {
    return Intl.message(
      'Silent Launch',
      name: 'silentLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Start in the background`
  String get silentLaunchDesc {
    return Intl.message(
      'Start in the background',
      name: 'silentLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Run`
  String get autoRun {
    return Intl.message('Auto Run', name: 'autoRun', desc: '', args: []);
  }

  /// `Connect on app launch`
  String get autoRunDesc {
    return Intl.message(
      'Connect on app launch',
      name: 'autoRunDesc',
      desc: '',
      args: [],
    );
  }

  /// `Log Capture`
  String get logcat {
    return Intl.message('Log Capture', name: 'logcat', desc: '', args: []);
  }

  /// `Show log capture entry`
  String get logcatDesc {
    return Intl.message(
      'Show log capture entry',
      name: 'logcatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Check Updates`
  String get autoCheckUpdate {
    return Intl.message(
      'Auto Check Updates',
      name: 'autoCheckUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Check updates on app launch`
  String get autoCheckUpdateDesc {
    return Intl.message(
      'Check updates on app launch',
      name: 'autoCheckUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Access Control`
  String get accessControl {
    return Intl.message(
      'Access Control',
      name: 'accessControl',
      desc: '',
      args: [],
    );
  }

  /// `App allowlist and blocklist`
  String get accessControlDesc {
    return Intl.message(
      'App allowlist and blocklist',
      name: 'accessControlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Clear Cache`
  String get clearCacheTitle {
    return Intl.message(
      'Clear Cache',
      name: 'clearCacheTitle',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP and DNS cache cleared`
  String get dnsCacheCleared {
    return Intl.message(
      'FakeIP and DNS cache cleared',
      name: 'dnsCacheCleared',
      desc: '',
      args: [],
    );
  }

  /// `Force Garbage Collection`
  String get forceGCTitle {
    return Intl.message(
      'Force Garbage Collection',
      name: 'forceGCTitle',
      desc: '',
      args: [],
    );
  }

  /// `Firebase Cloud Messaging (FCM) is a cross-platform messaging solution. Its connection support depends on the device and network, so the results are for reference only.`
  String get fcmTip {
    return Intl.message(
      'Firebase Cloud Messaging (FCM) is a cross-platform messaging solution. Its connection support depends on the device and network, so the results are for reference only.',
      name: 'fcmTip',
      desc: '',
      args: [],
    );
  }

  /// ` Due to system permission reasons, on Android you may need to disable "Allow bypass VPN" in network settings to get more accurate results`
  String get fcmAndroidTip {
    return Intl.message(
      ' Due to system permission reasons, on Android you may need to disable "Allow bypass VPN" in network settings to get more accurate results',
      name: 'fcmAndroidTip',
      desc: '',
      args: [],
    );
  }

  /// `Application`
  String get application {
    return Intl.message('Application', name: 'application', desc: '', args: []);
  }

  /// `Modify application settings`
  String get applicationDesc {
    return Intl.message(
      'Modify application settings',
      name: 'applicationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Update`
  String get update {
    return Intl.message('Update', name: 'update', desc: '', args: []);
  }

  /// `Add`
  String get add {
    return Intl.message('Add', name: 'add', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Show subscription usage as a progress bar.`
  String get usageStyleBarDesc {
    return Intl.message(
      'Show subscription usage as a progress bar.',
      name: 'usageStyleBarDesc',
      desc: '',
      args: [],
    );
  }

  /// `Show subscription usage as concentric rings.`
  String get usageStyleConcentricDesc {
    return Intl.message(
      'Show subscription usage as concentric rings.',
      name: 'usageStyleConcentricDesc',
      desc: '',
      args: [],
    );
  }

  /// `Show subscription usage as a single ring.`
  String get usageStyleRingDesc {
    return Intl.message(
      'Show subscription usage as a single ring.',
      name: 'usageStyleRingDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{year} other{years}}`
  String years(num count) {
    return Intl.plural(
      count,
      one: 'year',
      other: 'years',
      name: 'years',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{month} other{months}}`
  String months(num count) {
    return Intl.plural(
      count,
      one: 'month',
      other: 'months',
      name: 'months',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{hour} other{hours}}`
  String hours(num count) {
    return Intl.plural(
      count,
      one: 'hour',
      other: 'hours',
      name: 'hours',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{day} other{days}}`
  String days(num count) {
    return Intl.plural(
      count,
      one: 'day',
      other: 'days',
      name: 'days',
      desc: '',
      args: [count],
    );
  }

  /// `{count, plural, one{minute} other{minutes}}`
  String minutes(num count) {
    return Intl.plural(
      count,
      one: 'minute',
      other: 'minutes',
      name: 'minutes',
      desc: '',
      args: [count],
    );
  }

  /// `Seconds`
  String get seconds {
    return Intl.message('Seconds', name: 'seconds', desc: '', args: []);
  }

  /// ` ago`
  String get ago {
    return Intl.message(' ago', name: 'ago', desc: '', args: []);
  }

  /// `Please close TUN first`
  String get pleaseCloseTunFirst {
    return Intl.message(
      'Please close TUN first',
      name: 'pleaseCloseTunFirst',
      desc: '',
      args: [],
    );
  }

  /// `Please close System Proxy first`
  String get pleaseCloseSystemProxyFirst {
    return Intl.message(
      'Please close System Proxy first',
      name: 'pleaseCloseSystemProxyFirst',
      desc: '',
      args: [],
    );
  }

  /// `Just now`
  String get just {
    return Intl.message('Just now', name: 'just', desc: '', args: []);
  }

  /// `QR Code`
  String get qrcode {
    return Intl.message('QR Code', name: 'qrcode', desc: '', args: []);
  }

  /// `Scan QR code to import profile`
  String get qrcodeDesc {
    return Intl.message(
      'Scan QR code to import profile',
      name: 'qrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Clipboard`
  String get clipboard {
    return Intl.message('Clipboard', name: 'clipboard', desc: '', args: []);
  }

  /// `Get profile link from clipboard`
  String get clipboardDesc {
    return Intl.message(
      'Get profile link from clipboard',
      name: 'clipboardDesc',
      desc: '',
      args: [],
    );
  }

  /// `URL`
  String get url {
    return Intl.message('URL', name: 'url', desc: '', args: []);
  }

  /// `Get profile via URL`
  String get urlDesc {
    return Intl.message(
      'Get profile via URL',
      name: 'urlDesc',
      desc: '',
      args: [],
    );
  }

  /// `File`
  String get file {
    return Intl.message('File', name: 'file', desc: '', args: []);
  }

  /// `Upload profile file`
  String get fileDesc {
    return Intl.message(
      'Upload profile file',
      name: 'fileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `Please enter a profile name`
  String get profileNameNullValidationDesc {
    return Intl.message(
      'Please enter a profile name',
      name: 'profileNameNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a profile URL`
  String get profileUrlNullValidationDesc {
    return Intl.message(
      'Please enter a profile URL',
      name: 'profileUrlNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enter a complete URL starting with http:// or https://.`
  String get profileUrlInvalidValidationDesc {
    return Intl.message(
      'Enter a complete URL starting with http:// or https://.',
      name: 'profileUrlInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Update`
  String get autoUpdate {
    return Intl.message('Auto Update', name: 'autoUpdate', desc: '', args: []);
  }

  /// `Auto-update at the set interval`
  String get autoUpdateDesc {
    return Intl.message(
      'Auto-update at the set interval',
      name: 'autoUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto update interval (min)`
  String get autoUpdateInterval {
    return Intl.message(
      'Auto update interval (min)',
      name: 'autoUpdateInterval',
      desc: '',
      args: [],
    );
  }

  /// `Please enter update interval`
  String get profileAutoUpdateIntervalNullValidationDesc {
    return Intl.message(
      'Please enter update interval',
      name: 'profileAutoUpdateIntervalNullValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid interval`
  String get profileAutoUpdateIntervalInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid interval',
      name: 'profileAutoUpdateIntervalInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Theme Mode`
  String get themeMode {
    return Intl.message('Theme Mode', name: 'themeMode', desc: '', args: []);
  }

  /// `Theme Color`
  String get themeColor {
    return Intl.message('Theme Color', name: 'themeColor', desc: '', args: []);
  }

  /// `Dynamic color`
  String get dynamicColor {
    return Intl.message(
      'Dynamic color',
      name: 'dynamicColor',
      desc: '',
      args: [],
    );
  }

  /// `Preview`
  String get preview {
    return Intl.message('Preview', name: 'preview', desc: '', args: []);
  }

  /// `Runtime Config`
  String get runtimeConfig {
    return Intl.message(
      'Runtime Config',
      name: 'runtimeConfig',
      desc: '',
      args: [],
    );
  }

  /// `Camera permission is off. Allow camera access for this app in system settings, then try scanning again.`
  String get cameraPermissionDenied {
    return Intl.message(
      'Camera permission is off. Allow camera access for this app in system settings, then try scanning again.',
      name: 'cameraPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Camera permission is required to scan QR codes. Please grant it in settings.`
  String get cameraPermissionDesc {
    return Intl.message(
      'Camera permission is required to scan QR codes. Please grant it in settings.',
      name: 'cameraPermissionDesc',
      desc: '',
      args: [],
    );
  }

  /// `Open Settings`
  String get openSettings {
    return Intl.message(
      'Open Settings',
      name: 'openSettings',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Permission to access installed apps is required. Grant now?`
  String get packageListPermissionRequired {
    return Intl.message(
      'Permission to access installed apps is required. Grant now?',
      name: 'packageListPermissionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Permission denied. Cannot access app list.`
  String get packageListPermissionDenied {
    return Intl.message(
      'Permission denied. Cannot access app list.',
      name: 'packageListPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Auto`
  String get auto {
    return Intl.message('Auto', name: 'auto', desc: '', args: []);
  }

  /// `Light`
  String get light {
    return Intl.message('Light', name: 'light', desc: '', args: []);
  }

  /// `Dark`
  String get dark {
    return Intl.message('Dark', name: 'dark', desc: '', args: []);
  }

  /// `Import from URL`
  String get importFromURL {
    return Intl.message(
      'Import from URL',
      name: 'importFromURL',
      desc: '',
      args: [],
    );
  }

  /// `Submit`
  String get submit {
    return Intl.message('Submit', name: 'submit', desc: '', args: []);
  }

  /// `Do you want to pass`
  String get doYouWantToPass {
    return Intl.message(
      'Do you want to pass',
      name: 'doYouWantToPass',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create {
    return Intl.message('Create', name: 'create', desc: '', args: []);
  }

  /// `Default Sort`
  String get defaultSort {
    return Intl.message(
      'Default Sort',
      name: 'defaultSort',
      desc: '',
      args: [],
    );
  }

  /// `Sort by Delay`
  String get delaySort {
    return Intl.message('Sort by Delay', name: 'delaySort', desc: '', args: []);
  }

  /// `Sort by Name`
  String get nameSort {
    return Intl.message('Sort by Name', name: 'nameSort', desc: '', args: []);
  }

  /// `Sort by Health`
  String get healthSort {
    return Intl.message(
      'Sort by Health',
      name: 'healthSort',
      desc: '',
      args: [],
    );
  }

  /// `Please upload a file`
  String get pleaseUploadFile {
    return Intl.message(
      'Please upload a file',
      name: 'pleaseUploadFile',
      desc: '',
      args: [],
    );
  }

  /// `Please upload a valid QR code`
  String get pleaseUploadValidQrcode {
    return Intl.message(
      'Please upload a valid QR code',
      name: 'pleaseUploadValidQrcode',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist Mode`
  String get blacklistMode {
    return Intl.message(
      'Blacklist Mode',
      name: 'blacklistMode',
      desc: '',
      args: [],
    );
  }

  /// `Whitelist Mode`
  String get whitelistMode {
    return Intl.message(
      'Whitelist Mode',
      name: 'whitelistMode',
      desc: '',
      args: [],
    );
  }

  /// `Filter System Apps`
  String get filterSystemApp {
    return Intl.message(
      'Filter System Apps',
      name: 'filterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Show System Apps`
  String get cancelFilterSystemApp {
    return Intl.message(
      'Show System Apps',
      name: 'cancelFilterSystemApp',
      desc: '',
      args: [],
    );
  }

  /// `Select All`
  String get selectAll {
    return Intl.message('Select All', name: 'selectAll', desc: '', args: []);
  }

  /// `Deselect All`
  String get cancelSelectAll {
    return Intl.message(
      'Deselect All',
      name: 'cancelSelectAll',
      desc: '',
      args: [],
    );
  }

  /// `App Access Control`
  String get appAccessControl {
    return Intl.message(
      'App Access Control',
      name: 'appAccessControl',
      desc: '',
      args: [],
    );
  }

  /// `Choose per app whether it goes through the proxy or direct`
  String get appAccessControlDesc {
    return Intl.message(
      'Choose per app whether it goes through the proxy or direct',
      name: 'appAccessControlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Changes take effect after reconnecting`
  String get accessPendingReconnect {
    return Intl.message(
      'Changes take effect after reconnecting',
      name: 'accessPendingReconnect',
      desc: '',
      args: [],
    );
  }

  /// `Reconnect now`
  String get accessReconnectNow {
    return Intl.message(
      'Reconnect now',
      name: 'accessReconnectNow',
      desc: '',
      args: [],
    );
  }

  /// `Per-App Routing Guide`
  String get accessGuideTitle {
    return Intl.message(
      'Per-App Routing Guide',
      name: 'accessGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `What is per-app routing?`
  String get accessGuideWhatTitle {
    return Intl.message(
      'What is per-app routing?',
      name: 'accessGuideWhatTitle',
      desc: '',
      args: [],
    );
  }

  /// `Per-app routing lets you choose, app by app, whether an app's traffic goes through the proxy or connects directly. Turn on App Access Control, pick a mode — Allow list (only the apps you select use the VPN tunnel) or Block list (every app except the ones you select) — then tick the apps. Apps you do not select follow the mode's default. If the VPN is already running, changes to the switch, mode or lists take effect only after you reconnect — the page shows a reminder with a one-tap reconnect.`
  String get accessGuideWhatBody {
    return Intl.message(
      'Per-app routing lets you choose, app by app, whether an app\'s traffic goes through the proxy or connects directly. Turn on App Access Control, pick a mode — Allow list (only the apps you select use the VPN tunnel) or Block list (every app except the ones you select) — then tick the apps. Apps you do not select follow the mode\'s default. If the VPN is already running, changes to the switch, mode or lists take effect only after you reconnect — the page shows a reminder with a one-tap reconnect.',
      name: 'accessGuideWhatBody',
      desc: '',
      args: [],
    );
  }

  /// `Why this app can see your installed apps`
  String get accessGuideAppListTitle {
    return Intl.message(
      'Why this app can see your installed apps',
      name: 'accessGuideAppListTitle',
      desc: '',
      args: [],
    );
  }

  /// `To build the app list on the previous screen, this app declares Android's QUERY_ALL_PACKAGES permission, which lets it enumerate the apps installed on this device — their names and package names, nothing more. Per-app routing cannot work without it: the app has to know which apps exist before you can pick them, and the core has to match each connection to the app that made it. The installed-app list is read and used only on this device, for this feature alone. It is never uploaded, shared, or written into backups or logs.`
  String get accessGuideAppListBody {
    return Intl.message(
      'To build the app list on the previous screen, this app declares Android\'s QUERY_ALL_PACKAGES permission, which lets it enumerate the apps installed on this device — their names and package names, nothing more. Per-app routing cannot work without it: the app has to know which apps exist before you can pick them, and the core has to match each connection to the app that made it. The installed-app list is read and used only on this device, for this feature alone. It is never uploaded, shared, or written into backups or logs.',
      name: 'accessGuideAppListBody',
      desc: '',
      args: [],
    );
  }

  /// `Permissions`
  String get privacyPermissionsTitle {
    return Intl.message(
      'Permissions',
      name: 'privacyPermissionsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Install updates (Android)`
  String get privacyPermInstallTitle {
    return Intl.message(
      'Install updates (Android)',
      name: 'privacyPermInstallTitle',
      desc: '',
      args: [],
    );
  }

  /// `This app declares Android's REQUEST_INSTALL_PACKAGES permission only so it can hand a downloaded, verified update package to the system installer when you choose to update in the app. It never installs anything silently: Android shows its own confirmation, and you can decline. No other package is installed by this permission.`
  String get privacyPermInstallBody {
    return Intl.message(
      'This app declares Android\'s REQUEST_INSTALL_PACKAGES permission only so it can hand a downloaded, verified update package to the system installer when you choose to update in the app. It never installs anything silently: Android shows its own confirmation, and you can decline. No other package is installed by this permission.',
      name: 'privacyPermInstallBody',
      desc: '',
      args: [],
    );
  }

  /// `Local network access (Android)`
  String get privacyPermLocalNetworkTitle {
    return Intl.message(
      'Local network access (Android)',
      name: 'privacyPermLocalNetworkTitle',
      desc: '',
      args: [],
    );
  }

  /// `This app declares Android's ACCESS_LOCAL_NETWORK permission so the core can reach devices on your own local network — for example a home router, NAS, printer or another device on your tailnet — when your rules send that traffic direct or through the built-in Tailscale entry. It is not used to scan or inventory your network, and nothing about your local devices is uploaded or written into backups or logs.`
  String get privacyPermLocalNetworkBody {
    return Intl.message(
      'This app declares Android\'s ACCESS_LOCAL_NETWORK permission so the core can reach devices on your own local network — for example a home router, NAS, printer or another device on your tailnet — when your rules send that traffic direct or through the built-in Tailscale entry. It is not used to scan or inventory your network, and nothing about your local devices is uploaded or written into backups or logs.',
      name: 'privacyPermLocalNetworkBody',
      desc: '',
      args: [],
    );
  }

  /// `Only route selected apps through VPN`
  String get accessControlAllowDesc {
    return Intl.message(
      'Only route selected apps through VPN',
      name: 'accessControlAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exclude selected apps from VPN`
  String get accessControlNotAllowDesc {
    return Intl.message(
      'Exclude selected apps from VPN',
      name: 'accessControlNotAllowDesc',
      desc: '',
      args: [],
    );
  }

  /// `Selected`
  String get selected {
    return Intl.message('Selected', name: 'selected', desc: '', args: []);
  }

  /// `Current`
  String get currentSelection {
    return Intl.message(
      'Current',
      name: 'currentSelection',
      desc: '',
      args: [],
    );
  }

  /// `Unable to update the current profile. Check the network and that the subscription link has not expired, then tap update again.`
  String get unableToUpdateCurrentProfileDesc {
    return Intl.message(
      'Unable to update the current profile. Check the network and that the subscription link has not expired, then tap update again.',
      name: 'unableToUpdateCurrentProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `No more info`
  String get noMoreInfoDesc {
    return Intl.message(
      'No more info',
      name: 'noMoreInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `The profile could not be parsed. Its content may be damaged or in an unsupported format; re-import it, or get a fresh copy from your provider.`
  String get profileParseErrorDesc {
    return Intl.message(
      'The profile could not be parsed. Its content may be damaged or in an unsupported format; re-import it, or get a fresh copy from your provider.',
      name: 'profileParseErrorDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Port`
  String get proxyPort {
    return Intl.message('Proxy Port', name: 'proxyPort', desc: '', args: []);
  }

  /// `Set the Clash listening port`
  String get proxyPortDesc {
    return Intl.message(
      'Set the Clash listening port',
      name: 'proxyPortDesc',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get port {
    return Intl.message('Port', name: 'port', desc: '', args: []);
  }

  /// `Log Level`
  String get logLevel {
    return Intl.message('Log Level', name: 'logLevel', desc: '', args: []);
  }

  /// `Show`
  String get show {
    return Intl.message('Show', name: 'show', desc: '', args: []);
  }

  /// `Exit`
  String get exit {
    return Intl.message('Exit', name: 'exit', desc: '', args: []);
  }

  /// `System Proxy`
  String get systemProxy {
    return Intl.message(
      'System Proxy',
      name: 'systemProxy',
      desc: '',
      args: [],
    );
  }

  /// `Project`
  String get project {
    return Intl.message('Project', name: 'project', desc: '', args: []);
  }

  /// `Core`
  String get core {
    return Intl.message('Core', name: 'core', desc: '', args: []);
  }

  /// `Linkage Switch`
  String get showStartSwitch {
    return Intl.message(
      'Linkage Switch',
      name: 'showStartSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Show standalone switch on homepage`
  String get showStartSwitchDesc {
    return Intl.message(
      'Show standalone switch on homepage',
      name: 'showStartSwitchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Style`
  String get startSwitchStyle {
    return Intl.message('Style', name: 'startSwitchStyle', desc: '', args: []);
  }

  /// `Tonal`
  String get startSwitchTonal {
    return Intl.message('Tonal', name: 'startSwitchTonal', desc: '', args: []);
  }

  /// `Outlined`
  String get startSwitchOutlined {
    return Intl.message(
      'Outlined',
      name: 'startSwitchOutlined',
      desc: '',
      args: [],
    );
  }

  /// `Personalized Display`
  String get startSwitchPersonalized {
    return Intl.message(
      'Personalized Display',
      name: 'startSwitchPersonalized',
      desc: '',
      args: [],
    );
  }

  /// `Text when on`
  String get startSwitchOnLabel {
    return Intl.message(
      'Text when on',
      name: 'startSwitchOnLabel',
      desc: '',
      args: [],
    );
  }

  /// `Text when off`
  String get startSwitchOffLabel {
    return Intl.message(
      'Text when off',
      name: 'startSwitchOffLabel',
      desc: '',
      args: [],
    );
  }

  /// `Hover Panel`
  String get sidebarFlyout {
    return Intl.message(
      'Hover Panel',
      name: 'sidebarFlyout',
      desc: '',
      args: [],
    );
  }

  /// `Show navigation settings hover card`
  String get sidebarFlyoutDesc {
    return Intl.message(
      'Show navigation settings hover card',
      name: 'sidebarFlyoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Only show outside the “Tools” page`
  String get sidebarFlyoutOutsideTools {
    return Intl.message(
      'Only show outside the “Tools” page',
      name: 'sidebarFlyoutOutsideTools',
      desc: '',
      args: [],
    );
  }

  /// `Trigger Delay`
  String get sidebarFlyoutDelay {
    return Intl.message(
      'Trigger Delay',
      name: 'sidebarFlyoutDelay',
      desc: '',
      args: [],
    );
  }

  /// `Entries`
  String get sidebarFlyoutEntries {
    return Intl.message(
      'Entries',
      name: 'sidebarFlyoutEntries',
      desc: '',
      args: [],
    );
  }

  /// `Fast`
  String get fast {
    return Intl.message('Fast', name: 'fast', desc: '', args: []);
  }

  /// `Slow`
  String get slow {
    return Intl.message('Slow', name: 'slow', desc: '', args: []);
  }

  /// `Angela Mihomo is a cross-platform proxy client built on the Mihomo core, focused on chain proxying, system-level leak prevention, and an out-of-the-box experience. Open-sourced under GPL-3.0 and independently developed and released.`
  String get desc {
    return Intl.message(
      'Angela Mihomo is a cross-platform proxy client built on the Mihomo core, focused on chain proxying, system-level leak prevention, and an out-of-the-box experience. Open-sourced under GPL-3.0 and independently developed and released.',
      name: 'desc',
      desc: '',
      args: [],
    );
  }

  /// `Project Links`
  String get projectLinks {
    return Intl.message(
      'Project Links',
      name: 'projectLinks',
      desc: '',
      args: [],
    );
  }

  /// `Starting...`
  String get startVpn {
    return Intl.message('Starting...', name: 'startVpn', desc: '', args: []);
  }

  /// `Stopping...`
  String get stopVpn {
    return Intl.message('Stopping...', name: 'stopVpn', desc: '', args: []);
  }

  /// `New Version Found`
  String get discovery {
    return Intl.message(
      'New Version Found',
      name: 'discovery',
      desc: '',
      args: [],
    );
  }

  /// `Compatible Mode`
  String get compatible {
    return Intl.message(
      'Compatible Mode',
      name: 'compatible',
      desc: '',
      args: [],
    );
  }

  /// `Enabling this mode may limit some features, but provides full Clash support`
  String get compatibleDesc {
    return Intl.message(
      'Enabling this mode may limit some features, but provides full Clash support',
      name: 'compatibleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Current proxy group cannot be selected.`
  String get notSelectedTip {
    return Intl.message(
      'Current proxy group cannot be selected.',
      name: 'notSelectedTip',
      desc: '',
      args: [],
    );
  }

  /// `Tip`
  String get tip {
    return Intl.message('Tip', name: 'tip', desc: '', args: []);
  }

  /// `Backup & Restore`
  String get backupAndRecovery {
    return Intl.message(
      'Backup & Restore',
      name: 'backupAndRecovery',
      desc: '',
      args: [],
    );
  }

  /// `Sync data via WebDAV or locally`
  String get backupAndRecoveryDesc {
    return Intl.message(
      'Sync data via WebDAV or locally',
      name: 'backupAndRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Account`
  String get account {
    return Intl.message('Account', name: 'account', desc: '', args: []);
  }

  /// `Backup`
  String get backup {
    return Intl.message('Backup', name: 'backup', desc: '', args: []);
  }

  /// `Restore`
  String get recovery {
    return Intl.message('Restore', name: 'recovery', desc: '', args: []);
  }

  /// `Restore Profiles Only`
  String get recoveryProfiles {
    return Intl.message(
      'Restore Profiles Only',
      name: 'recoveryProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Restore All Data`
  String get recoveryAll {
    return Intl.message(
      'Restore All Data',
      name: 'recoveryAll',
      desc: '',
      args: [],
    );
  }

  /// `Select Backup Version`
  String get selectBackupVersion {
    return Intl.message(
      'Select Backup Version',
      name: 'selectBackupVersion',
      desc: '',
      args: [],
    );
  }

  /// `No backup file found`
  String get noBackupFileFound {
    return Intl.message(
      'No backup file found',
      name: 'noBackupFileFound',
      desc: '',
      args: [],
    );
  }

  /// `Restore Successful`
  String get recoverySuccess {
    return Intl.message(
      'Restore Successful',
      name: 'recoverySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Fetching the backup list from the server…`
  String get restoreStageListing {
    return Intl.message(
      'Fetching the backup list from the server…',
      name: 'restoreStageListing',
      desc: '',
      args: [],
    );
  }

  /// `Downloading the backup ({size})…`
  String restoreStageDownloading(Object size) {
    return Intl.message(
      'Downloading the backup ($size)…',
      name: 'restoreStageDownloading',
      desc: '',
      args: [size],
    );
  }

  /// `Decrypting and reading the backup…`
  String get restoreStageDecrypting {
    return Intl.message(
      'Decrypting and reading the backup…',
      name: 'restoreStageDecrypting',
      desc: '',
      args: [],
    );
  }

  /// `Applying the backup, please keep the app open…`
  String get restoreStageApplying {
    return Intl.message(
      'Applying the backup, please keep the app open…',
      name: 'restoreStageApplying',
      desc: '',
      args: [],
    );
  }

  /// `A restore is already in progress. Please wait for it to finish.`
  String get restoreInProgress {
    return Intl.message(
      'A restore is already in progress. Please wait for it to finish.',
      name: 'restoreInProgress',
      desc: '',
      args: [],
    );
  }

  /// `Backup Successful`
  String get backupSuccess {
    return Intl.message(
      'Backup Successful',
      name: 'backupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Backup Password`
  String get backupPassword {
    return Intl.message(
      'Backup Password',
      name: 'backupPassword',
      desc: '',
      args: [],
    );
  }

  /// `AES-256 encrypted; blank for none`
  String get backupPasswordDesc {
    return Intl.message(
      'AES-256 encrypted; blank for none',
      name: 'backupPasswordDesc',
      desc: '',
      args: [],
    );
  }

  /// `This backup is encrypted, please enter the password`
  String get backupPasswordRequired {
    return Intl.message(
      'This backup is encrypted, please enter the password',
      name: 'backupPasswordRequired',
      desc: '',
      args: [],
    );
  }

  /// `Incorrect backup password. Check the password and try again; without the password set when the backup was created, it cannot be restored.`
  String get backupPasswordWrong {
    return Intl.message(
      'Incorrect backup password. Check the password and try again; without the password set when the backup was created, it cannot be restored.',
      name: 'backupPasswordWrong',
      desc: '',
      args: [],
    );
  }

  /// `The WebDAV user name and password in this backup could not be decrypted (the backup may come from another device or install). They were left empty; enter them again in the backup settings.`
  String get davCredentialsNotRestored {
    return Intl.message(
      'The WebDAV user name and password in this backup could not be decrypted (the backup may come from another device or install). They were left empty; enter them again in the backup settings.',
      name: 'davCredentialsNotRestored',
      desc: '',
      args: [],
    );
  }

  /// `Downloading the update`
  String get updateDownloading {
    return Intl.message(
      'Downloading the update',
      name: 'updateDownloading',
      desc: '',
      args: [],
    );
  }

  /// `Verifying the downloaded file`
  String get updateVerifying {
    return Intl.message(
      'Verifying the downloaded file',
      name: 'updateVerifying',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded file failed verification and was deleted. Download it again; if it keeps failing, get the package from the GitHub release page.`
  String get updateVerifyFailed {
    return Intl.message(
      'The downloaded file failed verification and was deleted. Download it again; if it keeps failing, get the package from the GitHub release page.',
      name: 'updateVerifyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Unverified Download`
  String get updateUnverifiedDownloadTitle {
    return Intl.message(
      'Unverified Download',
      name: 'updateUnverifiedDownloadTitle',
      desc: '',
      args: [],
    );
  }

  /// `The app could not verify this release: the signed checksum manifest or the package digest needed for in-app verification is missing, so the file's integrity cannot be checked the way an in-app update is. Downloading in the browser means trust rests only on the GitHub website and the TLS connection — the app cannot guarantee the downloaded file has not been tampered with. If you do not fully trust the current network or source, cancel and check for updates again later. If you continue, the browser download page will open; check the source yourself before installing.`
  String get updateUnverifiedDownloadWarning {
    return Intl.message(
      'The app could not verify this release: the signed checksum manifest or the package digest needed for in-app verification is missing, so the file\'s integrity cannot be checked the way an in-app update is. Downloading in the browser means trust rests only on the GitHub website and the TLS connection — the app cannot guarantee the downloaded file has not been tampered with. If you do not fully trust the current network or source, cancel and check for updates again later. If you continue, the browser download page will open; check the source yourself before installing.',
      name: 'updateUnverifiedDownloadWarning',
      desc: '',
      args: [],
    );
  }

  /// `Download in Browser Anyway`
  String get updateUnverifiedDownloadAnyway {
    return Intl.message(
      'Download in Browser Anyway',
      name: 'updateUnverifiedDownloadAnyway',
      desc: '',
      args: [],
    );
  }

  /// `The unverified-download warning could not be shown, so the download page was not opened — this avoids downloading an unverified file without any warning. Check for updates again later; if it keeps failing, get the package from the GitHub release page yourself and check the source before installing.`
  String get updateUnverifiedDownloadUnavailable {
    return Intl.message(
      'The unverified-download warning could not be shown, so the download page was not opened — this avoids downloading an unverified file without any warning. Check for updates again later; if it keeps failing, get the package from the GitHub release page yourself and check the source before installing.',
      name: 'updateUnverifiedDownloadUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The update download failed. Reason: {reason}. What to do: check the network, then try again from Check for updates; if it keeps failing, download the package from the GitHub release page instead.`
  String updateDownloadFailedReason(String reason) {
    return Intl.message(
      'The update download failed. Reason: $reason. What to do: check the network, then try again from Check for updates; if it keeps failing, download the package from the GitHub release page instead.',
      name: 'updateDownloadFailedReason',
      desc: '',
      args: [reason],
    );
  }

  /// `The installer could not be started. Reason: {reason}. What to do: open the downloaded file yourself from the app cache folder, or download the package from the GitHub release page and install it manually.`
  String updateInstallLaunchFailed(String reason) {
    return Intl.message(
      'The installer could not be started. Reason: $reason. What to do: open the downloaded file yourself from the app cache folder, or download the package from the GitHub release page and install it manually.',
      name: 'updateInstallLaunchFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `At least 12 characters; only English letters, digits and symbols are supported`
  String get backupPasswordTip {
    return Intl.message(
      'At least 12 characters; only English letters, digits and symbols are supported',
      name: 'backupPasswordTip',
      desc: '',
      args: [],
    );
  }

  /// `Backup encrypted with AES-256`
  String get backupEncryptedTip {
    return Intl.message(
      'Backup encrypted with AES-256',
      name: 'backupEncryptedTip',
      desc: '',
      args: [],
    );
  }

  /// `Unencrypted Backup`
  String get backupUnencryptedTitle {
    return Intl.message(
      'Unencrypted Backup',
      name: 'backupUnencryptedTitle',
      desc: '',
      args: [],
    );
  }

  /// `No backup password is set, so this backup will be sent without encryption. The backup contains your subscription URLs and account credentials — anyone able to read the file on the server can read them. If the storage is not fully trusted, cancel and set a backup password first.`
  String get backupUnencryptedWarning {
    return Intl.message(
      'No backup password is set, so this backup will be sent without encryption. The backup contains your subscription URLs and account credentials — anyone able to read the file on the server can read them. If the storage is not fully trusted, cancel and set a backup password first.',
      name: 'backupUnencryptedWarning',
      desc: '',
      args: [],
    );
  }

  /// `This backup was not encrypted (no backup password set)`
  String get backupUnencryptedTip {
    return Intl.message(
      'This backup was not encrypted (no backup password set)',
      name: 'backupUnencryptedTip',
      desc: '',
      args: [],
    );
  }

  /// `Upload Anyway`
  String get backupUploadAnyway {
    return Intl.message(
      'Upload Anyway',
      name: 'backupUploadAnyway',
      desc: '',
      args: [],
    );
  }

  /// `Your credentials could not be encrypted for storage, so the configuration was not saved. The previously saved configuration is unchanged. Check that the system secure storage (keychain) is available, then try again.`
  String get configProtectionFailed {
    return Intl.message(
      'Your credentials could not be encrypted for storage, so the configuration was not saved. The previously saved configuration is unchanged. Check that the system secure storage (keychain) is available, then try again.',
      name: 'configProtectionFailed',
      desc: '',
      args: [],
    );
  }

  /// `This backup comes from an older version: the WebDAV credentials in it were only lightly obscured, not really encrypted, so anyone who can read the backup file can recover them. Treat old backup files like plaintext passwords — keep them private or delete them, and change the WebDAV password if an old backup may have been shared.`
  String get legacyBackupCredentialsWarning {
    return Intl.message(
      'This backup comes from an older version: the WebDAV credentials in it were only lightly obscured, not really encrypted, so anyone who can read the backup file can recover them. Treat old backup files like plaintext passwords — keep them private or delete them, and change the WebDAV password if an old backup may have been shared.',
      name: 'legacyBackupCredentialsWarning',
      desc: '',
      args: [],
    );
  }

  /// `This WebDAV address uses unencrypted HTTP: your user name, password and backup data would travel in plain text and could be read by others on the network path. Use an HTTPS address instead, or continue only on a network you fully trust.`
  String get davHttpWarning {
    return Intl.message(
      'This WebDAV address uses unencrypted HTTP: your user name, password and backup data would travel in plain text and could be read by others on the network path. Use an HTTPS address instead, or continue only on a network you fully trust.',
      name: 'davHttpWarning',
      desc: '',
      args: [],
    );
  }

  /// `Use HTTP Anyway`
  String get davUseHttpAnyway {
    return Intl.message(
      'Use HTTP Anyway',
      name: 'davUseHttpAnyway',
      desc: '',
      args: [],
    );
  }

  /// `Enable Anyway`
  String get backupEnableAnyway {
    return Intl.message(
      'Enable Anyway',
      name: 'backupEnableAnyway',
      desc: '',
      args: [],
    );
  }

  /// `Export Anyway`
  String get backupExportAnyway {
    return Intl.message(
      'Export Anyway',
      name: 'backupExportAnyway',
      desc: '',
      args: [],
    );
  }

  /// `No backup password is set, so this backup file will not be encrypted. The backup contains your subscription URLs and account credentials — anyone who can read the file can read them. If the file may leave this device or be stored somewhere not fully trusted, cancel and set a backup password first.`
  String get backupUnencryptedLocalWarning {
    return Intl.message(
      'No backup password is set, so this backup file will not be encrypted. The backup contains your subscription URLs and account credentials — anyone who can read the file can read them. If the file may leave this device or be stored somewhere not fully trusted, cancel and set a backup password first.',
      name: 'backupUnencryptedLocalWarning',
      desc: '',
      args: [],
    );
  }

  /// `Decrypted and restored with the current password`
  String get recoveryDecryptedTip {
    return Intl.message(
      'Decrypted and restored with the current password',
      name: 'recoveryDecryptedTip',
      desc: '',
      args: [],
    );
  }

  /// `No Info`
  String get noInfo {
    return Intl.message('No Info', name: 'noInfo', desc: '', args: []);
  }

  /// `Please bind WebDAV`
  String get pleaseBindWebDAV {
    return Intl.message(
      'Please bind WebDAV',
      name: 'pleaseBindWebDAV',
      desc: '',
      args: [],
    );
  }

  /// `Bind`
  String get bind {
    return Intl.message('Bind', name: 'bind', desc: '', args: []);
  }

  /// `Connectivity:`
  String get connectivity {
    return Intl.message(
      'Connectivity:',
      name: 'connectivity',
      desc: '',
      args: [],
    );
  }

  /// `WebDAV Configuration`
  String get webDAVConfiguration {
    return Intl.message(
      'WebDAV Configuration',
      name: 'webDAVConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `WebDAV server address`
  String get addressHelp {
    return Intl.message(
      'WebDAV server address',
      name: 'addressHelp',
      desc: '',
      args: [],
    );
  }

  /// `Enter a complete WebDAV address starting with http:// or https://.`
  String get addressTip {
    return Intl.message(
      'Enter a complete WebDAV address starting with http:// or https://.',
      name: 'addressTip',
      desc: '',
      args: [],
    );
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Check for Updates`
  String get checkUpdate {
    return Intl.message(
      'Check for Updates',
      name: 'checkUpdate',
      desc: '',
      args: [],
    );
  }

  /// `New Version Available`
  String get discoverNewVersion {
    return Intl.message(
      'New Version Available',
      name: 'discoverNewVersion',
      desc: '',
      args: [],
    );
  }

  /// `Already on the latest version`
  String get checkUpdateError {
    return Intl.message(
      'Already on the latest version',
      name: 'checkUpdateError',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't check for updates. Check your network connection and try again.`
  String get checkUpdateFailed {
    return Intl.message(
      'Couldn\'t check for updates. Check your network connection and try again.',
      name: 'checkUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Download Now`
  String get goDownload {
    return Intl.message('Download Now', name: 'goDownload', desc: '', args: []);
  }

  /// `Unknown`
  String get unknown {
    return Intl.message('Unknown', name: 'unknown', desc: '', args: []);
  }

  /// `GeoData`
  String get geoData {
    return Intl.message('GeoData', name: 'geoData', desc: '', args: []);
  }

  /// `Not downloaded yet`
  String get geoDataNotDownloaded {
    return Intl.message(
      'Not downloaded yet',
      name: 'geoDataNotDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `Update geo data`
  String get geoDataUpdate {
    return Intl.message(
      'Update geo data',
      name: 'geoDataUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Geo data updated`
  String get geoDataUpdated {
    return Intl.message(
      'Geo data updated',
      name: 'geoDataUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Geo data is up to date`
  String get geoDataUpToDate {
    return Intl.message(
      'Geo data is up to date',
      name: 'geoDataUpToDate',
      desc: '',
      args: [],
    );
  }

  /// `Geo data update failed. Check your network and try again.`
  String get geoDataUpdateFailed {
    return Intl.message(
      'Geo data update failed. Check your network and try again.',
      name: 'geoDataUpdateFailed',
      desc: '',
      args: [],
    );
  }

  /// `Bundle check failed`
  String get bundleCheckFailed {
    return Intl.message(
      'Bundle check failed',
      name: 'bundleCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `Ruleset check failed`
  String get rulesetCheckFailed {
    return Intl.message(
      'Ruleset check failed',
      name: 'rulesetCheckFailed',
      desc: '',
      args: [],
    );
  }

  /// `The downloaded geo data failed verification and was discarded. Please try again.`
  String get geoDataVerifyFailed {
    return Intl.message(
      'The downloaded geo data failed verification and was discarded. Please try again.',
      name: 'geoDataVerifyFailed',
      desc: '',
      args: [],
    );
  }

  /// `Data auto-update`
  String get dataAutoUpdate {
    return Intl.message(
      'Data auto-update',
      name: 'dataAutoUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Update geo data and the built-in script daily`
  String get dataAutoUpdateDesc {
    return Intl.message(
      'Update geo data and the built-in script daily',
      name: 'dataAutoUpdateDesc',
      desc: '',
      args: [],
    );
  }

  /// `External Resources`
  String get externalResources {
    return Intl.message(
      'External Resources',
      name: 'externalResources',
      desc: '',
      args: [],
    );
  }

  /// `Checking...`
  String get checking {
    return Intl.message('Checking...', name: 'checking', desc: '', args: []);
  }

  /// `Country`
  String get country {
    return Intl.message('Country', name: 'country', desc: '', args: []);
  }

  /// `Check Failed`
  String get checkError {
    return Intl.message('Check Failed', name: 'checkError', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `Replace`
  String get replace {
    return Intl.message('Replace', name: 'replace', desc: '', args: []);
  }

  /// `Replace All`
  String get replaceAll {
    return Intl.message('Replace All', name: 'replaceAll', desc: '', args: []);
  }

  /// `Allow Bypassing VPN`
  String get allowBypass {
    return Intl.message(
      'Allow Bypassing VPN',
      name: 'allowBypass',
      desc: '',
      args: [],
    );
  }

  /// `Allow specific apps to bypass VPN`
  String get allowBypassDesc {
    return Intl.message(
      'Allow specific apps to bypass VPN',
      name: 'allowBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `External Controller`
  String get externalController {
    return Intl.message(
      'External Controller',
      name: 'externalController',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. When on, listens on 127.0.0.1 only and requires the secret below; other devices cannot connect.`
  String get externalControllerDesc {
    return Intl.message(
      'Off by default. When on, listens on 127.0.0.1 only and requires the secret below; other devices cannot connect.',
      name: 'externalControllerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Control Secret`
  String get controlSecret {
    return Intl.message(
      'Control Secret',
      name: 'controlSecret',
      desc: '',
      args: [],
    );
  }

  /// `RESTful API access password`
  String get controlSecretDesc {
    return Intl.message(
      'RESTful API access password',
      name: 'controlSecretDesc',
      desc: '',
      args: [],
    );
  }

  /// `Generate`
  String get generateSecret {
    return Intl.message('Generate', name: 'generateSecret', desc: '', args: []);
  }

  /// `Secret copied to clipboard`
  String get secretCopied {
    return Intl.message(
      'Secret copied to clipboard',
      name: 'secretCopied',
      desc: '',
      args: [],
    );
  }

  /// `Enable IPv6 traffic routing`
  String get ipv6Desc {
    return Intl.message(
      'Enable IPv6 traffic routing',
      name: 'ipv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `Allow IPv6 addresses in DNS answers`
  String get dnsIpv6Desc {
    return Intl.message(
      'Allow IPv6 addresses in DNS answers',
      name: 'dnsIpv6Desc',
      desc: '',
      args: [],
    );
  }

  /// `App`
  String get app {
    return Intl.message('App', name: 'app', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `On with VPN by default`
  String get vpnSystemProxyDesc {
    return Intl.message(
      'On with VPN by default',
      name: 'vpnSystemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `System proxy on Android`
  String get vpnSystemProxyGuideTitle {
    return Intl.message(
      'System proxy on Android',
      name: 'vpnSystemProxyGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `On a phone, VPN and system proxy on together is the normal default — they are not alternatives.\n\nVPN routes app traffic into the core. System proxy additionally attaches an HTTP proxy (this device's mixed port) to the VPN, so apps that read the system HTTP proxy hand their requests to the core that way; apps may ignore it, and those still go through the VPN. Turning it off does not turn the VPN off — traffic still follows the VPN and its rules.\n\nAndroid 10+ only. With the VPN off and system proxy on, a route-less VPN service advertises the proxy without capturing traffic (the VPN icon still shows): proxy-aware apps use the core, the rest go direct. Changing it while running needs a restart to apply.`
  String get vpnSystemProxyGuideBody {
    return Intl.message(
      'On a phone, VPN and system proxy on together is the normal default — they are not alternatives.\n\nVPN routes app traffic into the core. System proxy additionally attaches an HTTP proxy (this device\'s mixed port) to the VPN, so apps that read the system HTTP proxy hand their requests to the core that way; apps may ignore it, and those still go through the VPN. Turning it off does not turn the VPN off — traffic still follows the VPN and its rules.\n\nAndroid 10+ only. With the VPN off and system proxy on, a route-less VPN service advertises the proxy without capturing traffic (the VPN icon still shows): proxy-aware apps use the core, the rest go direct. Changing it while running needs a restart to apply.',
      name: 'vpnSystemProxyGuideBody',
      desc: '',
      args: [],
    );
  }

  /// `On with TUN by default`
  String get systemProxyDesc {
    return Intl.message(
      'On with TUN by default',
      name: 'systemProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN and system proxy: why both on`
  String get dualSwitchGuideTitle {
    return Intl.message(
      'TUN and system proxy: why both on',
      name: 'dualSwitchGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `On desktop, both on together is the normal default — a division of labour, not duplication.\n\nApps that honour the system proxy connect straight to this device's mixed port, so the core receives the full domain name. Apps that ignore the proxy (games, UDP, their own network stack) are caught by TUN at the IP layer. Loopback traffic back to the local port does not enter TUN, so nothing circles or gets handled twice.\n\nSystem proxy only: apps that ignore the proxy bypass the core and go direct — they leak. TUN only: it works, but loses the direct-domain path; domains can only be recovered from the fake-ip mapping or sniffing, so rule matching is a notch less precise.\n\nAndroid differs: the system proxy can only be handed to apps through a VPN service (VpnService). With system proxy on and VPN off, a route-less VPN service is established just to advertise the proxy — it captures no traffic (the VPN icon still shows); proxy-aware apps use the core and the rest leak direct, the same as system-proxy-only on desktop. Not supported below Android 10.`
  String get dualSwitchGuideBody {
    return Intl.message(
      'On desktop, both on together is the normal default — a division of labour, not duplication.\n\nApps that honour the system proxy connect straight to this device\'s mixed port, so the core receives the full domain name. Apps that ignore the proxy (games, UDP, their own network stack) are caught by TUN at the IP layer. Loopback traffic back to the local port does not enter TUN, so nothing circles or gets handled twice.\n\nSystem proxy only: apps that ignore the proxy bypass the core and go direct — they leak. TUN only: it works, but loses the direct-domain path; domains can only be recovered from the fake-ip mapping or sniffing, so rule matching is a notch less precise.\n\nAndroid differs: the system proxy can only be handed to apps through a VPN service (VpnService). With system proxy on and VPN off, a route-less VPN service is established just to advertise the proxy — it captures no traffic (the VPN icon still shows); proxy-aware apps use the core and the rest leak direct, the same as system-proxy-only on desktop. Not supported below Android 10.',
      name: 'dualSwitchGuideBody',
      desc: '',
      args: [],
    );
  }

  /// `Unified Delay`
  String get unifiedDelay {
    return Intl.message(
      'Unified Delay',
      name: 'unifiedDelay',
      desc: '',
      args: [],
    );
  }

  /// `Exclude handshake delays from testing`
  String get unifiedDelayDesc {
    return Intl.message(
      'Exclude handshake delays from testing',
      name: 'unifiedDelayDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP Concurrent`
  String get tcpConcurrent {
    return Intl.message(
      'TCP Concurrent',
      name: 'tcpConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Allow concurrent TCP connections`
  String get tcpConcurrentDesc {
    return Intl.message(
      'Allow concurrent TCP connections',
      name: 'tcpConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `GEO Low Memory`
  String get geodataLoader {
    return Intl.message(
      'GEO Low Memory',
      name: 'geodataLoader',
      desc: '',
      args: [],
    );
  }

  /// `Use GEO low memory loader`
  String get geodataLoaderDesc {
    return Intl.message(
      'Use GEO low memory loader',
      name: 'geodataLoaderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Find Process`
  String get findProcessMode {
    return Intl.message(
      'Find Process',
      name: 'findProcessMode',
      desc: '',
      args: [],
    );
  }

  /// `Init`
  String get init {
    return Intl.message('Init', name: 'init', desc: '', args: []);
  }

  /// `Never Expires`
  String get infiniteTime {
    return Intl.message(
      'Never Expires',
      name: 'infiniteTime',
      desc: '',
      args: [],
    );
  }

  /// `Expiration Time`
  String get expirationTime {
    return Intl.message(
      'Expiration Time',
      name: 'expirationTime',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get connections {
    return Intl.message('Connections', name: 'connections', desc: '', args: []);
  }

  /// `View active and closed connections`
  String get connectionsDesc {
    return Intl.message(
      'View active and closed connections',
      name: 'connectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get connectionsActive {
    return Intl.message(
      'Active',
      name: 'connectionsActive',
      desc: '',
      args: [],
    );
  }

  /// `Closed`
  String get connectionsClosed {
    return Intl.message(
      'Closed',
      name: 'connectionsClosed',
      desc: '',
      args: [],
    );
  }

  /// `Local IP`
  String get intranetIP {
    return Intl.message('Local IP', name: 'intranetIP', desc: '', args: []);
  }

  /// `View`
  String get view {
    return Intl.message('View', name: 'view', desc: '', args: []);
  }

  /// `Cut`
  String get cut {
    return Intl.message('Cut', name: 'cut', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Paste`
  String get paste {
    return Intl.message('Paste', name: 'paste', desc: '', args: []);
  }

  /// `Test URL`
  String get testUrl {
    return Intl.message('Test URL', name: 'testUrl', desc: '', args: []);
  }

  /// `Delay Test`
  String get startTest {
    return Intl.message('Delay Test', name: 'startTest', desc: '', args: []);
  }

  /// `Global Linked Delay Test`
  String get globalDelayTest {
    return Intl.message(
      'Global Linked Delay Test',
      name: 'globalDelayTest',
      desc: '',
      args: [],
    );
  }

  /// `Testing`
  String get globalDelayTesting {
    return Intl.message(
      'Testing',
      name: 'globalDelayTesting',
      desc: '',
      args: [],
    );
  }

  /// `Test complete`
  String get globalDelayTestDone {
    return Intl.message(
      'Test complete',
      name: 'globalDelayTestDone',
      desc: '',
      args: [],
    );
  }

  /// `Failed`
  String get globalDelayTestFailed {
    return Intl.message(
      'Failed',
      name: 'globalDelayTestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Current node available`
  String get currentNodeAvailable {
    return Intl.message(
      'Current node available',
      name: 'currentNodeAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Current`
  String get profileCurrent {
    return Intl.message('Current', name: 'profileCurrent', desc: '', args: []);
  }

  /// `Current node unavailable`
  String get currentNodeUnavailable {
    return Intl.message(
      'Current node unavailable',
      name: 'currentNodeUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Node status unknown`
  String get currentNodeUnknown {
    return Intl.message(
      'Node status unknown',
      name: 'currentNodeUnknown',
      desc: '',
      args: [],
    );
  }

  /// `{count} nodes`
  String groupNodeCount(Object count) {
    return Intl.message(
      '$count nodes',
      name: 'groupNodeCount',
      desc: '',
      args: [count],
    );
  }

  /// `Current rules: managed mode`
  String get currentRulesManaged {
    return Intl.message(
      'Current rules: managed mode',
      name: 'currentRulesManaged',
      desc: '',
      args: [],
    );
  }

  /// `Current rules: autonomous routing`
  String get currentRulesAutonomous {
    return Intl.message(
      'Current rules: autonomous routing',
      name: 'currentRulesAutonomous',
      desc: '',
      args: [],
    );
  }

  /// `Add Profile`
  String get addProfile {
    return Intl.message('Add Profile', name: 'addProfile', desc: '', args: []);
  }

  /// `Custom URL`
  String get customUrl {
    return Intl.message('Custom URL', name: 'customUrl', desc: '', args: []);
  }

  /// `Sync`
  String get sync {
    return Intl.message('Sync', name: 'sync', desc: '', args: []);
  }

  /// `Hide from Recents`
  String get exclude {
    return Intl.message(
      'Hide from Recents',
      name: 'exclude',
      desc: '',
      args: [],
    );
  }

  /// `Hide app from recent tasks list`
  String get excludeDesc {
    return Intl.message(
      'Hide app from recent tasks list',
      name: 'excludeDesc',
      desc: '',
      args: [],
    );
  }

  /// `1 Column`
  String get oneColumn {
    return Intl.message('1 Column', name: 'oneColumn', desc: '', args: []);
  }

  /// `2 Columns`
  String get twoColumns {
    return Intl.message('2 Columns', name: 'twoColumns', desc: '', args: []);
  }

  /// `3 Columns`
  String get threeColumns {
    return Intl.message('3 Columns', name: 'threeColumns', desc: '', args: []);
  }

  /// `4 Columns`
  String get fourColumns {
    return Intl.message('4 Columns', name: 'fourColumns', desc: '', args: []);
  }

  /// `Standard`
  String get expand {
    return Intl.message('Standard', name: 'expand', desc: '', args: []);
  }

  /// `Compact`
  String get shrink {
    return Intl.message('Compact', name: 'shrink', desc: '', args: []);
  }

  /// `Min`
  String get min {
    return Intl.message('Min', name: 'min', desc: '', args: []);
  }

  /// `Delay`
  String get delay {
    return Intl.message('Delay', name: 'delay', desc: '', args: []);
  }

  /// `Health`
  String get health {
    return Intl.message('Health', name: 'health', desc: '', args: []);
  }

  /// `Size`
  String get size {
    return Intl.message('Size', name: 'size', desc: '', args: []);
  }

  /// `Delay Animation`
  String get delayAnimation {
    return Intl.message(
      'Delay Animation',
      name: 'delayAnimation',
      desc: '',
      args: [],
    );
  }

  /// `Customize animation during delay testing`
  String get delayAnimationDesc {
    return Intl.message(
      'Customize animation during delay testing',
      name: 'delayAnimationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Sync animation to other pages`
  String get syncDelayAnimation {
    return Intl.message(
      'Sync animation to other pages',
      name: 'syncDelayAnimation',
      desc: '',
      args: [],
    );
  }

  /// `Default`
  String get noAnimation {
    return Intl.message('Default', name: 'noAnimation', desc: '', args: []);
  }

  /// `Rotating Circle`
  String get rotatingCircle {
    return Intl.message(
      'Rotating Circle',
      name: 'rotatingCircle',
      desc: '',
      args: [],
    );
  }

  /// `Pulse`
  String get pulse {
    return Intl.message('Pulse', name: 'pulse', desc: '', args: []);
  }

  /// `Spinning Lines`
  String get spinningLines {
    return Intl.message(
      'Spinning Lines',
      name: 'spinningLines',
      desc: '',
      args: [],
    );
  }

  /// `Three In Out`
  String get threeInOut {
    return Intl.message('Three In Out', name: 'threeInOut', desc: '', args: []);
  }

  /// `Three Bounce`
  String get threeBounce {
    return Intl.message(
      'Three Bounce',
      name: 'threeBounce',
      desc: '',
      args: [],
    );
  }

  /// `Circle`
  String get circle {
    return Intl.message('Circle', name: 'circle', desc: '', args: []);
  }

  /// `Fading Circle`
  String get fadingCircle {
    return Intl.message(
      'Fading Circle',
      name: 'fadingCircle',
      desc: '',
      args: [],
    );
  }

  /// `Fading Four`
  String get fadingFour {
    return Intl.message('Fading Four', name: 'fadingFour', desc: '', args: []);
  }

  /// `Wave`
  String get wave {
    return Intl.message('Wave', name: 'wave', desc: '', args: []);
  }

  /// `Double Bounce`
  String get doubleBounce {
    return Intl.message(
      'Double Bounce',
      name: 'doubleBounce',
      desc: '',
      args: [],
    );
  }

  /// `Chasing Dots`
  String get chasingDots {
    return Intl.message(
      'Chasing Dots',
      name: 'chasingDots',
      desc: '',
      args: [],
    );
  }

  /// `Cube Grid`
  String get cubeGrid {
    return Intl.message('Cube Grid', name: 'cubeGrid', desc: '', args: []);
  }

  /// `Dancing Square`
  String get dancingSquare {
    return Intl.message(
      'Dancing Square',
      name: 'dancingSquare',
      desc: '',
      args: [],
    );
  }

  /// `Dual Ring`
  String get dualRing {
    return Intl.message('Dual Ring', name: 'dualRing', desc: '', args: []);
  }

  /// `Fading Cube`
  String get fadingCube {
    return Intl.message('Fading Cube', name: 'fadingCube', desc: '', args: []);
  }

  /// `Fading Grid`
  String get fadingGrid {
    return Intl.message('Fading Grid', name: 'fadingGrid', desc: '', args: []);
  }

  /// `Folding Cube`
  String get foldingCube {
    return Intl.message(
      'Folding Cube',
      name: 'foldingCube',
      desc: '',
      args: [],
    );
  }

  /// `Hourglass`
  String get hourGlass {
    return Intl.message('Hourglass', name: 'hourGlass', desc: '', args: []);
  }

  /// `Piano Wave`
  String get pianoWave {
    return Intl.message('Piano Wave', name: 'pianoWave', desc: '', args: []);
  }

  /// `Pouring Hourglass`
  String get pouringHourGlass {
    return Intl.message(
      'Pouring Hourglass',
      name: 'pouringHourGlass',
      desc: '',
      args: [],
    );
  }

  /// `Refined Hourglass`
  String get pouringHourGlassRefined {
    return Intl.message(
      'Refined Hourglass',
      name: 'pouringHourGlassRefined',
      desc: '',
      args: [],
    );
  }

  /// `Pulsing Grid`
  String get pulsingGrid {
    return Intl.message(
      'Pulsing Grid',
      name: 'pulsingGrid',
      desc: '',
      args: [],
    );
  }

  /// `Pumping Heart`
  String get pumpingHeart {
    return Intl.message(
      'Pumping Heart',
      name: 'pumpingHeart',
      desc: '',
      args: [],
    );
  }

  /// `Ring`
  String get ring {
    return Intl.message('Ring', name: 'ring', desc: '', args: []);
  }

  /// `Ripple`
  String get ripple {
    return Intl.message('Ripple', name: 'ripple', desc: '', args: []);
  }

  /// `Rotating Plain`
  String get rotatingPlain {
    return Intl.message(
      'Rotating Plain',
      name: 'rotatingPlain',
      desc: '',
      args: [],
    );
  }

  /// `Spinning Circle`
  String get spinningCircle {
    return Intl.message(
      'Spinning Circle',
      name: 'spinningCircle',
      desc: '',
      args: [],
    );
  }

  /// `Square Circle`
  String get squareCircle {
    return Intl.message(
      'Square Circle',
      name: 'squareCircle',
      desc: '',
      args: [],
    );
  }

  /// `Wandering Cubes`
  String get wanderingCubes {
    return Intl.message(
      'Wandering Cubes',
      name: 'wanderingCubes',
      desc: '',
      args: [],
    );
  }

  /// `Wave Spinner`
  String get waveSpinner {
    return Intl.message(
      'Wave Spinner',
      name: 'waveSpinner',
      desc: '',
      args: [],
    );
  }

  /// `Sort`
  String get sort {
    return Intl.message('Sort', name: 'sort', desc: '', args: []);
  }

  /// `Columns`
  String get columns {
    return Intl.message('Columns', name: 'columns', desc: '', args: []);
  }

  /// `Proxy Settings`
  String get proxiesSetting {
    return Intl.message(
      'Proxy Settings',
      name: 'proxiesSetting',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Group`
  String get proxyGroup {
    return Intl.message('Proxy Group', name: 'proxyGroup', desc: '', args: []);
  }

  /// `Go`
  String get go {
    return Intl.message('Go', name: 'go', desc: '', args: []);
  }

  /// `External Link`
  String get externalLink {
    return Intl.message(
      'External Link',
      name: 'externalLink',
      desc: '',
      args: [],
    );
  }

  /// `Auto-Close Connections`
  String get autoCloseConnections {
    return Intl.message(
      'Auto-Close Connections',
      name: 'autoCloseConnections',
      desc: '',
      args: [],
    );
  }

  /// `Close connections when switching nodes`
  String get autoCloseConnectionsDesc {
    return Intl.message(
      'Close connections when switching nodes',
      name: 'autoCloseConnectionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Traffic Only`
  String get onlyStatisticsProxy {
    return Intl.message(
      'Proxy Traffic Only',
      name: 'onlyStatisticsProxy',
      desc: '',
      args: [],
    );
  }

  /// `Only record proxy traffic`
  String get onlyStatisticsProxyDesc {
    return Intl.message(
      'Only record proxy traffic',
      name: 'onlyStatisticsProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `TCP keep-alive interval`
  String get keepAliveIntervalDesc {
    return Intl.message(
      'TCP keep-alive interval',
      name: 'keepAliveIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// ` entries`
  String get entries {
    return Intl.message(' entries', name: 'entries', desc: '', args: []);
  }

  /// `Local`
  String get local {
    return Intl.message('Local', name: 'local', desc: '', args: []);
  }

  /// `Remote`
  String get remote {
    return Intl.message('Remote', name: 'remote', desc: '', args: []);
  }

  /// `Backup data to WebDAV`
  String get remoteBackupDesc {
    return Intl.message(
      'Backup data to WebDAV',
      name: 'remoteBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore data from WebDAV`
  String get remoteRecoveryDesc {
    return Intl.message(
      'Restore data from WebDAV',
      name: 'remoteRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto Backup`
  String get autoBackup {
    return Intl.message('Auto Backup', name: 'autoBackup', desc: '', args: []);
  }

  /// `Auto back up on profile changes`
  String get autoBackupDesc {
    return Intl.message(
      'Auto back up on profile changes',
      name: 'autoBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auto backed up to WebDAV`
  String get autoBackupSuccess {
    return Intl.message(
      'Auto backed up to WebDAV',
      name: 'autoBackupSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Auto backup skipped: set a backup password first (unencrypted uploads are blocked)`
  String get autoBackupNeedsPassword {
    return Intl.message(
      'Auto backup skipped: set a backup password first (unencrypted uploads are blocked)',
      name: 'autoBackupNeedsPassword',
      desc: '',
      args: [],
    );
  }

  /// `Auto backup failed: {error}`
  String autoBackupFailed(Object error) {
    return Intl.message(
      'Auto backup failed: $error',
      name: 'autoBackupFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Backup data locally`
  String get localBackupDesc {
    return Intl.message(
      'Backup data locally',
      name: 'localBackupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore data from file`
  String get localRecoveryDesc {
    return Intl.message(
      'Restore data from file',
      name: 'localRecoveryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Mode`
  String get mode {
    return Intl.message('Mode', name: 'mode', desc: '', args: []);
  }

  /// `Time`
  String get time {
    return Intl.message('Time', name: 'time', desc: '', args: []);
  }

  /// `Source`
  String get source {
    return Intl.message('Source', name: 'source', desc: '', args: []);
  }

  /// `All Apps`
  String get allApps {
    return Intl.message('All Apps', name: 'allApps', desc: '', args: []);
  }

  /// `Third-Party Apps Only`
  String get onlyOtherApps {
    return Intl.message(
      'Third-Party Apps Only',
      name: 'onlyOtherApps',
      desc: '',
      args: [],
    );
  }

  /// `Action`
  String get action {
    return Intl.message('Action', name: 'action', desc: '', args: []);
  }

  /// `Smart Select`
  String get intelligentSelected {
    return Intl.message(
      'Smart Select',
      name: 'intelligentSelected',
      desc: '',
      args: [],
    );
  }

  /// `Import from Clipboard`
  String get clipboardImport {
    return Intl.message(
      'Import from Clipboard',
      name: 'clipboardImport',
      desc: '',
      args: [],
    );
  }

  /// `Export to Clipboard`
  String get clipboardExport {
    return Intl.message(
      'Export to Clipboard',
      name: 'clipboardExport',
      desc: '',
      args: [],
    );
  }

  /// `Layout`
  String get layout {
    return Intl.message('Layout', name: 'layout', desc: '', args: []);
  }

  /// `Compact`
  String get tight {
    return Intl.message('Compact', name: 'tight', desc: '', args: []);
  }

  /// `Standard`
  String get standard {
    return Intl.message('Standard', name: 'standard', desc: '', args: []);
  }

  /// `Loose`
  String get loose {
    return Intl.message('Loose', name: 'loose', desc: '', args: []);
  }

  /// `Profile Sorting`
  String get profilesSort {
    return Intl.message(
      'Profile Sorting',
      name: 'profilesSort',
      desc: '',
      args: [],
    );
  }

  /// `Start`
  String get start {
    return Intl.message('Start', name: 'start', desc: '', args: []);
  }

  /// `No usage data`
  String get noUsageData {
    return Intl.message(
      'No usage data',
      name: 'noUsageData',
      desc: '',
      args: [],
    );
  }

  /// `Local File`
  String get localFile {
    return Intl.message('Local File', name: 'localFile', desc: '', args: []);
  }

  /// `Expired`
  String get expired {
    return Intl.message('Expired', name: 'expired', desc: '', args: []);
  }

  /// `Last edited`
  String get lastEdit {
    return Intl.message('Last edited', name: 'lastEdit', desc: '', args: []);
  }

  /// `Stop`
  String get stop {
    return Intl.message('Stop', name: 'stop', desc: '', args: []);
  }

  /// `Power`
  String get powerSwitch {
    return Intl.message('Power', name: 'powerSwitch', desc: '', args: []);
  }

  /// `Uptime`
  String get runTime {
    return Intl.message('Uptime', name: 'runTime', desc: '', args: []);
  }

  /// `Please add a profile first`
  String get checkOrAddProfile {
    return Intl.message(
      'Please add a profile first',
      name: 'checkOrAddProfile',
      desc: '',
      args: [],
    );
  }

  /// `Service Ready`
  String get serviceReady {
    return Intl.message(
      'Service Ready',
      name: 'serviceReady',
      desc: '',
      args: [],
    );
  }

  /// `App-related settings`
  String get appDesc {
    return Intl.message(
      'App-related settings',
      name: 'appDesc',
      desc: '',
      args: [],
    );
  }

  /// `VPN-related settings`
  String get vpnDesc {
    return Intl.message(
      'VPN-related settings',
      name: 'vpnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Key`
  String get key {
    return Intl.message('Key', name: 'key', desc: '', args: []);
  }

  /// `Value`
  String get value {
    return Intl.message('Value', name: 'value', desc: '', args: []);
  }

  /// `Append hosts to current config`
  String get hostsDesc {
    return Intl.message(
      'Append hosts to current config',
      name: 'hostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restart VPN to apply changes`
  String get vpnTip {
    return Intl.message(
      'Restart VPN to apply changes',
      name: 'vpnTip',
      desc: '',
      args: [],
    );
  }

  /// `Route traffic via VpnService`
  String get vpnEnableDesc {
    return Intl.message(
      'Route traffic via VpnService',
      name: 'vpnEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Options`
  String get options {
    return Intl.message('Options', name: 'options', desc: '', args: []);
  }

  /// `Loopback Unlock`
  String get loopback {
    return Intl.message(
      'Loopback Unlock',
      name: 'loopback',
      desc: '',
      args: [],
    );
  }

  /// `UWP loopback unlocking tool`
  String get loopbackDesc {
    return Intl.message(
      'UWP loopback unlocking tool',
      name: 'loopbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Providers`
  String get providers {
    return Intl.message('Providers', name: 'providers', desc: '', args: []);
  }

  /// `Proxy Providers`
  String get proxyProviders {
    return Intl.message(
      'Proxy Providers',
      name: 'proxyProviders',
      desc: '',
      args: [],
    );
  }

  /// `Rule Providers`
  String get ruleProviders {
    return Intl.message(
      'Rule Providers',
      name: 'ruleProviders',
      desc: '',
      args: [],
    );
  }

  /// `No rule sets to update`
  String get providersNoneToUpdateRule {
    return Intl.message(
      'No rule sets to update',
      name: 'providersNoneToUpdateRule',
      desc: '',
      args: [],
    );
  }

  /// `No proxy sets to update`
  String get providersNoneToUpdateProxy {
    return Intl.message(
      'No proxy sets to update',
      name: 'providersNoneToUpdateProxy',
      desc: '',
      args: [],
    );
  }

  /// `No providers to update`
  String get providersNoneToUpdate {
    return Intl.message(
      'No providers to update',
      name: 'providersNoneToUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Rule sets updated ({count})`
  String providersUpdatedRule(Object count) {
    return Intl.message(
      'Rule sets updated ($count)',
      name: 'providersUpdatedRule',
      desc: '',
      args: [count],
    );
  }

  /// `Proxy sets updated ({count})`
  String providersUpdatedProxy(Object count) {
    return Intl.message(
      'Proxy sets updated ($count)',
      name: 'providersUpdatedProxy',
      desc: '',
      args: [count],
    );
  }

  /// `Providers updated ({count})`
  String providersUpdated(Object count) {
    return Intl.message(
      'Providers updated ($count)',
      name: 'providersUpdated',
      desc: '',
      args: [count],
    );
  }

  /// `Update finished: {success} succeeded, {failed} failed`
  String updatePartialSummary(Object success, Object failed) {
    return Intl.message(
      'Update finished: $success succeeded, $failed failed',
      name: 'updatePartialSummary',
      desc: '',
      args: [success, failed],
    );
  }

  /// `{name} updated`
  String providerUpdated(Object name) {
    return Intl.message(
      '$name updated',
      name: 'providerUpdated',
      desc: '',
      args: [name],
    );
  }

  /// `Verified {count} rule sets, all up to date`
  String providersVerifiedRule(Object count) {
    return Intl.message(
      'Verified $count rule sets, all up to date',
      name: 'providersVerifiedRule',
      desc: '',
      args: [count],
    );
  }

  /// `Verified {count} proxy sets, all up to date`
  String providersVerifiedProxy(Object count) {
    return Intl.message(
      'Verified $count proxy sets, all up to date',
      name: 'providersVerifiedProxy',
      desc: '',
      args: [count],
    );
  }

  /// `Verified {count} providers, all up to date`
  String providersVerified(Object count) {
    return Intl.message(
      'Verified $count providers, all up to date',
      name: 'providersVerified',
      desc: '',
      args: [count],
    );
  }

  /// `Updated {changed} rule sets, verified {verified} up to date`
  String providersUpdatedVerifiedRule(Object changed, Object verified) {
    return Intl.message(
      'Updated $changed rule sets, verified $verified up to date',
      name: 'providersUpdatedVerifiedRule',
      desc: '',
      args: [changed, verified],
    );
  }

  /// `Updated {changed} proxy sets, verified {verified} up to date`
  String providersUpdatedVerifiedProxy(Object changed, Object verified) {
    return Intl.message(
      'Updated $changed proxy sets, verified $verified up to date',
      name: 'providersUpdatedVerifiedProxy',
      desc: '',
      args: [changed, verified],
    );
  }

  /// `Updated {changed} providers, verified {verified} up to date`
  String providersUpdatedVerified(Object changed, Object verified) {
    return Intl.message(
      'Updated $changed providers, verified $verified up to date',
      name: 'providersUpdatedVerified',
      desc: '',
      args: [changed, verified],
    );
  }

  /// `Update finished: {changed} updated, {verified} verified up to date, {failed} failed`
  String updatePartialSummaryDetailed(
    Object changed,
    Object verified,
    Object failed,
  ) {
    return Intl.message(
      'Update finished: $changed updated, $verified verified up to date, $failed failed',
      name: 'updatePartialSummaryDetailed',
      desc: '',
      args: [changed, verified, failed],
    );
  }

  /// `{name} is already up to date`
  String providerVerifiedLatest(Object name) {
    return Intl.message(
      '$name is already up to date',
      name: 'providerVerifiedLatest',
      desc: '',
      args: [name],
    );
  }

  /// `{label} updated`
  String geoItemUpdated(Object label) {
    return Intl.message(
      '$label updated',
      name: 'geoItemUpdated',
      desc: '',
      args: [label],
    );
  }

  /// `All geo data synced`
  String get geoSyncAllDone {
    return Intl.message(
      'All geo data synced',
      name: 'geoSyncAllDone',
      desc: '',
      args: [],
    );
  }

  /// `Memory cleanup ran but the result could not be confirmed`
  String get memoryGcUnknown {
    return Intl.message(
      'Memory cleanup ran but the result could not be confirmed',
      name: 'memoryGcUnknown',
      desc: '',
      args: [],
    );
  }

  /// `{name} loaded`
  String providerSideLoaded(Object name) {
    return Intl.message(
      '$name loaded',
      name: 'providerSideLoaded',
      desc: '',
      args: [name],
    );
  }

  /// `{name} is a signed-bundle rule set; the uploaded content was not used and the signed version remains in effect`
  String providerSideLoadSeeded(Object name) {
    return Intl.message(
      '$name is a signed-bundle rule set; the uploaded content was not used and the signed version remains in effect',
      name: 'providerSideLoadSeeded',
      desc: '',
      args: [name],
    );
  }

  /// `The selected file is empty; nothing was loaded`
  String get providerSideLoadEmpty {
    return Intl.message(
      'The selected file is empty; nothing was loaded',
      name: 'providerSideLoadEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Failed to close the connection. Please retry.`
  String get connectionCloseFailed {
    return Intl.message(
      'Failed to close the connection. Please retry.',
      name: 'connectionCloseFailed',
      desc: '',
      args: [],
    );
  }

  /// `Logs could not be fully cleared and may reappear after restart`
  String get logClearFailed {
    return Intl.message(
      'Logs could not be fully cleared and may reappear after restart',
      name: 'logClearFailed',
      desc: '',
      args: [],
    );
  }

  /// `The auto-launch setting did not take effect and was restored to the actual state`
  String get autoLaunchFailed {
    return Intl.message(
      'The auto-launch setting did not take effect and was restored to the actual state',
      name: 'autoLaunchFailed',
      desc: '',
      args: [],
    );
  }

  /// `The auto-launch task still points at the old path and could not repair itself; toggle auto-launch off and on in settings and allow the prompt`
  String get autoLaunchStaleFailed {
    return Intl.message(
      'The auto-launch task still points at the old path and could not repair itself; toggle auto-launch off and on in settings and allow the prompt',
      name: 'autoLaunchStaleFailed',
      desc: '',
      args: [],
    );
  }

  /// `Failed to toggle the wake lock; the state is unchanged`
  String get wakelockToggleFailed {
    return Intl.message(
      'Failed to toggle the wake lock; the state is unchanged',
      name: 'wakelockToggleFailed',
      desc: '',
      args: [],
    );
  }

  /// `The loopback unlock tool could not start. Please run as administrator and retry.`
  String get loopbackLaunchFailed {
    return Intl.message(
      'The loopback unlock tool could not start. Please run as administrator and retry.',
      name: 'loopbackLaunchFailed',
      desc: '',
      args: [],
    );
  }

  /// `Subscription sync finished: {changed} updated, {unchanged} already up to date, {skipped} skipped`
  String profileSyncSummary(Object changed, Object unchanged, Object skipped) {
    return Intl.message(
      'Subscription sync finished: $changed updated, $unchanged already up to date, $skipped skipped',
      name: 'profileSyncSummary',
      desc: '',
      args: [changed, unchanged, skipped],
    );
  }

  /// `Subscription sync finished: {changed} updated, {unchanged} already up to date, {skipped} skipped, {failed} failed`
  String profileSyncSummaryWithFailures(
    Object changed,
    Object unchanged,
    Object skipped,
    Object failed,
  ) {
    return Intl.message(
      'Subscription sync finished: $changed updated, $unchanged already up to date, $skipped skipped, $failed failed',
      name: 'profileSyncSummaryWithFailures',
      desc: '',
      args: [changed, unchanged, skipped, failed],
    );
  }

  /// `City data sync was cancelled`
  String get geoSyncCancelled {
    return Intl.message(
      'City data sync was cancelled',
      name: 'geoSyncCancelled',
      desc: '',
      args: [],
    );
  }

  /// `The check channel could not start; nothing was checked this round`
  String get mediaUnlockProxyFailed {
    return Intl.message(
      'The check channel could not start; nothing was checked this round',
      name: 'mediaUnlockProxyFailed',
      desc: '',
      args: [],
    );
  }

  /// `DNS cache could not be cleared; the core is not ready or refused the request`
  String get dnsCacheClearFailed {
    return Intl.message(
      'DNS cache could not be cleared; the core is not ready or refused the request',
      name: 'dnsCacheClearFailed',
      desc: '',
      args: [],
    );
  }

  /// `App settings cleared (subscription files kept)`
  String get clearDataDone {
    return Intl.message(
      'App settings cleared (subscription files kept)',
      name: 'clearDataDone',
      desc: '',
      args: [],
    );
  }

  /// `Failed to stop the iperf server; the port may still be in use`
  String get iperfStopFailed {
    return Intl.message(
      'Failed to stop the iperf server; the port may still be in use',
      name: 'iperfStopFailed',
      desc: '',
      args: [],
    );
  }

  /// `Advanced Settings`
  String get advancedSettings {
    return Intl.message(
      'Advanced Settings',
      name: 'advancedSettings',
      desc: '',
      args: [],
    );
  }

  /// `Node Exclusion`
  String get nodeExclusion {
    return Intl.message(
      'Node Exclusion',
      name: 'nodeExclusion',
      desc: '',
      args: [],
    );
  }

  /// `Exclude all matched nodes`
  String get nodeExclusionDesc {
    return Intl.message(
      'Exclude all matched nodes',
      name: 'nodeExclusionDesc',
      desc: '',
      args: [],
    );
  }

  /// `HK|Hong Kong|🇭🇰`
  String get nodeExclusionPlaceholder {
    return Intl.message(
      'HK|Hong Kong|🇭🇰',
      name: 'nodeExclusionPlaceholder',
      desc: '',
      args: [],
    );
  }

  /// `Invalid format. Check the field against its hint, fix it, and try again.`
  String get formatError {
    return Intl.message(
      'Invalid format. Check the field against its hint, fix it, and try again.',
      name: 'formatError',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get healthCheckTimeout {
    return Intl.message(
      'Timeout',
      name: 'healthCheckTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Node health check timeout`
  String get healthCheckTimeoutDesc {
    return Intl.message(
      'Node health check timeout',
      name: 'healthCheckTimeoutDesc',
      desc: '',
      args: [],
    );
  }

  /// `Concurrency Limit`
  String get concurrencyLimit {
    return Intl.message(
      'Concurrency Limit',
      name: 'concurrencyLimit',
      desc: '',
      args: [],
    );
  }

  /// `Maximum concurrent delay tests`
  String get concurrencyLimitDesc {
    return Intl.message(
      'Maximum concurrent delay tests',
      name: 'concurrencyLimitDesc',
      desc: '',
      args: [],
    );
  }

  /// `Not Recommended`
  String get notRecommended {
    return Intl.message(
      'Not Recommended',
      name: 'notRecommended',
      desc: '',
      args: [],
    );
  }

  /// `NTP`
  String get ntp {
    return Intl.message('NTP', name: 'ntp', desc: '', args: []);
  }

  /// `Use NTP time service`
  String get ntpDesc {
    return Intl.message(
      'Use NTP time service',
      name: 'ntpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override NTP`
  String get overrideNtp {
    return Intl.message(
      'Override NTP',
      name: 'overrideNtp',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's NTP settings`
  String get overrideNtpDesc {
    return Intl.message(
      'Override profile\'s NTP settings',
      name: 'overrideNtpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get ntpStatus {
    return Intl.message('Status', name: 'ntpStatus', desc: '', args: []);
  }

  /// `Enable NTP time service`
  String get ntpStatusDesc {
    return Intl.message(
      'Enable NTP time service',
      name: 'ntpStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Write to System`
  String get writeToSystem {
    return Intl.message(
      'Write to System',
      name: 'writeToSystem',
      desc: '',
      args: [],
    );
  }

  /// `Requires administrator privileges`
  String get writeToSystemDesc {
    return Intl.message(
      'Requires administrator privileges',
      name: 'writeToSystemDesc',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get ntpServer {
    return Intl.message('Server', name: 'ntpServer', desc: '', args: []);
  }

  /// `Port`
  String get ntpPort {
    return Intl.message('Port', name: 'ntpPort', desc: '', args: []);
  }

  /// `Update Interval`
  String get ntpInterval {
    return Intl.message(
      'Update Interval',
      name: 'ntpInterval',
      desc: '',
      args: [],
    );
  }

  /// `Sniffer`
  String get sniffer {
    return Intl.message('Sniffer', name: 'sniffer', desc: '', args: []);
  }

  /// `Modify domain sniffer config`
  String get snifferDesc {
    return Intl.message(
      'Modify domain sniffer config',
      name: 'snifferDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Sniffer`
  String get overrideSniffer {
    return Intl.message(
      'Override Sniffer',
      name: 'overrideSniffer',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Sniffer settings`
  String get overrideSnifferDesc {
    return Intl.message(
      'Override profile\'s Sniffer settings',
      name: 'overrideSnifferDesc',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get snifferStatus {
    return Intl.message('Status', name: 'snifferStatus', desc: '', args: []);
  }

  /// `Enable Sniffer service`
  String get snifferStatusDesc {
    return Intl.message(
      'Enable Sniffer service',
      name: 'snifferStatusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force DNS Mapping`
  String get forceDnsMapping {
    return Intl.message(
      'Force DNS Mapping',
      name: 'forceDnsMapping',
      desc: '',
      args: [],
    );
  }

  /// `Map domains back to connections via DNS`
  String get forceDnsMappingDesc {
    return Intl.message(
      'Map domains back to connections via DNS',
      name: 'forceDnsMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Parse Pure IP`
  String get parsePureIp {
    return Intl.message(
      'Parse Pure IP',
      name: 'parsePureIp',
      desc: '',
      args: [],
    );
  }

  /// `Identify targets even with IP only`
  String get parsePureIpDesc {
    return Intl.message(
      'Identify targets even with IP only',
      name: 'parsePureIpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Destination`
  String get overrideDestination {
    return Intl.message(
      'Override Destination',
      name: 'overrideDestination',
      desc: '',
      args: [],
    );
  }

  /// `Route by the sniffed real domain`
  String get overrideDestinationDesc {
    return Intl.message(
      'Route by the sniffed real domain',
      name: 'overrideDestinationDesc',
      desc: '',
      args: [],
    );
  }

  /// `HTTP Port Sniffing`
  String get httpPortSniffer {
    return Intl.message(
      'HTTP Port Sniffing',
      name: 'httpPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `TLS Port Sniffing`
  String get tlsPortSniffer {
    return Intl.message(
      'TLS Port Sniffing',
      name: 'tlsPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `QUIC Port Sniffing`
  String get quicPortSniffer {
    return Intl.message(
      'QUIC Port Sniffing',
      name: 'quicPortSniffer',
      desc: '',
      args: [],
    );
  }

  /// `Force Sniff Domain`
  String get forceDomain {
    return Intl.message(
      'Force Sniff Domain',
      name: 'forceDomain',
      desc: '',
      args: [],
    );
  }

  /// `Always inspect listed domains`
  String get forceDomainDesc {
    return Intl.message(
      'Always inspect listed domains',
      name: 'forceDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip Domain`
  String get skipDomain {
    return Intl.message('Skip Domain', name: 'skipDomain', desc: '', args: []);
  }

  /// `Traffic for these domains is not inspected and passes as-is`
  String get skipDomainDesc {
    return Intl.message(
      'Traffic for these domains is not inspected and passes as-is',
      name: 'skipDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip Source IP`
  String get skipSrcAddress {
    return Intl.message(
      'Skip Source IP',
      name: 'skipSrcAddress',
      desc: '',
      args: [],
    );
  }

  /// `Connections from these IPs are not inspected`
  String get skipSrcAddressDesc {
    return Intl.message(
      'Connections from these IPs are not inspected',
      name: 'skipSrcAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Skip Destination IP`
  String get skipDstAddress {
    return Intl.message(
      'Skip Destination IP',
      name: 'skipDstAddress',
      desc: '',
      args: [],
    );
  }

  /// `Connections to these IPs are not inspected`
  String get skipDstAddressDesc {
    return Intl.message(
      'Connections to these IPs are not inspected',
      name: 'skipDstAddressDesc',
      desc: '',
      args: [],
    );
  }

  /// `Ports`
  String get snifferPorts {
    return Intl.message('Ports', name: 'snifferPorts', desc: '', args: []);
  }

  /// `e.g.: 80, 8080-8880`
  String get snifferPortsHint {
    return Intl.message(
      'e.g.: 80, 8080-8880',
      name: 'snifferPortsHint',
      desc: '',
      args: [],
    );
  }

  /// `One domain per line`
  String get snifferDomainHint {
    return Intl.message(
      'One domain per line',
      name: 'snifferDomainHint',
      desc: '',
      args: [],
    );
  }

  /// `One address per line`
  String get snifferAddressHint {
    return Intl.message(
      'One address per line',
      name: 'snifferAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Tunnel`
  String get tunnel {
    return Intl.message('Tunnel', name: 'tunnel', desc: '', args: []);
  }

  /// `Use traffic forwarding tunnel`
  String get tunnelDesc {
    return Intl.message(
      'Use traffic forwarding tunnel',
      name: 'tunnelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Tunnel`
  String get overrideTunnel {
    return Intl.message(
      'Override Tunnel',
      name: 'overrideTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Tunnel settings`
  String get overrideTunnelDesc {
    return Intl.message(
      'Override profile\'s Tunnel settings',
      name: 'overrideTunnelDesc',
      desc: '',
      args: [],
    );
  }

  /// `Forwarding List`
  String get tunnelList {
    return Intl.message(
      'Forwarding List',
      name: 'tunnelList',
      desc: '',
      args: [],
    );
  }

  /// `Add Forwarding`
  String get addTunnel {
    return Intl.message(
      'Add Forwarding',
      name: 'addTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Edit Forwarding`
  String get editTunnel {
    return Intl.message(
      'Edit Forwarding',
      name: 'editTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Delete Forwarding`
  String get deleteTunnel {
    return Intl.message(
      'Delete Forwarding',
      name: 'deleteTunnel',
      desc: '',
      args: [],
    );
  }

  /// `Network Protocol`
  String get tunnelNetwork {
    return Intl.message(
      'Network Protocol',
      name: 'tunnelNetwork',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: tcp, udp`
  String get tunnelNetworkHint {
    return Intl.message(
      'e.g.: tcp, udp',
      name: 'tunnelNetworkHint',
      desc: '',
      args: [],
    );
  }

  /// `Listen Address`
  String get tunnelAddress {
    return Intl.message(
      'Listen Address',
      name: 'tunnelAddress',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: 127.0.0.1:6553`
  String get tunnelAddressHint {
    return Intl.message(
      'e.g.: 127.0.0.1:6553',
      name: 'tunnelAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Target Address`
  String get tunnelTarget {
    return Intl.message(
      'Target Address',
      name: 'tunnelTarget',
      desc: '',
      args: [],
    );
  }

  /// `e.g.: 114.114.114.114:53`
  String get tunnelTargetHint {
    return Intl.message(
      'e.g.: 114.114.114.114:53',
      name: 'tunnelTargetHint',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Name`
  String get tunnelProxy {
    return Intl.message('Proxy Name', name: 'tunnelProxy', desc: '', args: []);
  }

  /// `e.g.: proxy (optional)`
  String get tunnelProxyHint {
    return Intl.message(
      'e.g.: proxy (optional)',
      name: 'tunnelProxyHint',
      desc: '',
      args: [],
    );
  }

  /// `Experimental`
  String get experimental {
    return Intl.message(
      'Experimental',
      name: 'experimental',
      desc: '',
      args: [],
    );
  }

  /// `Use with caution`
  String get experimentalDesc {
    return Intl.message(
      'Use with caution',
      name: 'experimentalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Experimental`
  String get overrideExperimental {
    return Intl.message(
      'Override Experimental',
      name: 'overrideExperimental',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's Experimental settings`
  String get overrideExperimentalDesc {
    return Intl.message(
      'Override profile\'s Experimental settings',
      name: 'overrideExperimentalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC GSO`
  String get quicGoDisableGso {
    return Intl.message(
      'Disable QUIC GSO',
      name: 'quicGoDisableGso',
      desc: '',
      args: [],
    );
  }

  /// `QUIC without segmentation offload`
  String get quicGoDisableGsoDesc {
    return Intl.message(
      'QUIC without segmentation offload',
      name: 'quicGoDisableGsoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC ECN`
  String get quicGoDisableEcn {
    return Intl.message(
      'Disable QUIC ECN',
      name: 'quicGoDisableEcn',
      desc: '',
      args: [],
    );
  }

  /// `QUIC without congestion marks`
  String get quicGoDisableEcnDesc {
    return Intl.message(
      'QUIC without congestion marks',
      name: 'quicGoDisableEcnDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enable Dialer IP4P Conversion`
  String get dialerIp4pConvert {
    return Intl.message(
      'Enable Dialer IP4P Conversion',
      name: 'dialerIp4pConvert',
      desc: '',
      args: [],
    );
  }

  /// `Convert IP4P addresses to plain IPv6`
  String get dialerIp4pConvertDesc {
    return Intl.message(
      'Convert IP4P addresses to plain IPv6',
      name: 'dialerIp4pConvertDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS Mode`
  String get dnsMode {
    return Intl.message('DNS Mode', name: 'dnsMode', desc: '', args: []);
  }

  /// `Specify FakeIP filter mode`
  String get fakeIpFilterModeDesc {
    return Intl.message(
      'Specify FakeIP filter mode',
      name: 'fakeIpFilterModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `IP/CIDR`
  String get ipcidr {
    return Intl.message('IP/CIDR', name: 'ipcidr', desc: '', args: []);
  }

  /// `These ranges count as polluted; use fallback DNS`
  String get fallbackIpcidrDesc {
    return Intl.message(
      'These ranges count as polluted; use fallback DNS',
      name: 'fallbackIpcidrDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get domain {
    return Intl.message('Domain', name: 'domain', desc: '', args: []);
  }

  /// `Domains on this list are always resolved with the fallback DNS`
  String get fallbackDomainDesc {
    return Intl.message(
      'Domains on this list are always resolved with the fallback DNS',
      name: 'fallbackDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get reset {
    return Intl.message('Reset', name: 'reset', desc: '', args: []);
  }

  /// `Show/Hide`
  String get action_view {
    return Intl.message('Show/Hide', name: 'action_view', desc: '', args: []);
  }

  /// `Start/Stop`
  String get action_start {
    return Intl.message('Start/Stop', name: 'action_start', desc: '', args: []);
  }

  /// `Switch Mode`
  String get action_mode {
    return Intl.message('Switch Mode', name: 'action_mode', desc: '', args: []);
  }

  /// `System Proxy`
  String get action_proxy {
    return Intl.message(
      'System Proxy',
      name: 'action_proxy',
      desc: '',
      args: [],
    );
  }

  /// `TUN`
  String get action_tun {
    return Intl.message('TUN', name: 'action_tun', desc: '', args: []);
  }

  /// `Disclaimer`
  String get disclaimer {
    return Intl.message('Disclaimer', name: 'disclaimer', desc: '', args: []);
  }

  /// `This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.`
  String get disclaimerDesc {
    return Intl.message(
      'This free open-source software is for non-commercial learning and personal use only. Proxy services are independent of this software. By agreeing, you acknowledge this; otherwise, please exit.',
      name: 'disclaimerDesc',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get agree {
    return Intl.message('Agree', name: 'agree', desc: '', args: []);
  }

  /// `Hotkey Management`
  String get hotkeyManagement {
    return Intl.message(
      'Hotkey Management',
      name: 'hotkeyManagement',
      desc: '',
      args: [],
    );
  }

  /// `Control app via keyboard`
  String get hotkeyManagementDesc {
    return Intl.message(
      'Control app via keyboard',
      name: 'hotkeyManagementDesc',
      desc: '',
      args: [],
    );
  }

  /// `Press a key`
  String get pressKeyboard {
    return Intl.message(
      'Press a key',
      name: 'pressKeyboard',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid hotkey`
  String get inputCorrectHotkey {
    return Intl.message(
      'Enter a valid hotkey',
      name: 'inputCorrectHotkey',
      desc: '',
      args: [],
    );
  }

  /// `Hotkey Conflict`
  String get hotkeyConflict {
    return Intl.message(
      'Hotkey Conflict',
      name: 'hotkeyConflict',
      desc: '',
      args: [],
    );
  }

  /// `Remove`
  String get remove {
    return Intl.message('Remove', name: 'remove', desc: '', args: []);
  }

  /// `No Hotkeys`
  String get noHotKey {
    return Intl.message('No Hotkeys', name: 'noHotKey', desc: '', args: []);
  }

  /// `No Network`
  String get noNetwork {
    return Intl.message('No Network', name: 'noNetwork', desc: '', args: []);
  }

  /// `Allow IPv6 inbound`
  String get ipv6InboundDesc {
    return Intl.message(
      'Allow IPv6 inbound',
      name: 'ipv6InboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Export Logs`
  String get exportLogs {
    return Intl.message('Export Logs', name: 'exportLogs', desc: '', args: []);
  }

  /// `Export Successful`
  String get exportSuccess {
    return Intl.message(
      'Export Successful',
      name: 'exportSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Icon Style`
  String get iconStyle {
    return Intl.message('Icon Style', name: 'iconStyle', desc: '', args: []);
  }

  /// `Icon Only`
  String get onlyIcon {
    return Intl.message('Icon Only', name: 'onlyIcon', desc: '', args: []);
  }

  /// `No Icon`
  String get noIcon {
    return Intl.message('No Icon', name: 'noIcon', desc: '', args: []);
  }

  /// `Network Interface`
  String get networkInterface {
    return Intl.message(
      'Network Interface',
      name: 'networkInterface',
      desc: '',
      args: [],
    );
  }

  /// `Stack Mode`
  String get stackMode {
    return Intl.message('Stack Mode', name: 'stackMode', desc: '', args: []);
  }

  /// `Strict Route`
  String get strictRoute {
    return Intl.message(
      'Strict Route',
      name: 'strictRoute',
      desc: '',
      args: [],
    );
  }

  /// `Use TUN strict routing mode`
  String get strictRouteDesc {
    return Intl.message(
      'Use TUN strict routing mode',
      name: 'strictRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `ICMP Forwarding`
  String get icmpForwarding {
    return Intl.message(
      'ICMP Forwarding',
      name: 'icmpForwarding',
      desc: '',
      args: [],
    );
  }

  /// `Enable ICMP Ping`
  String get icmpForwardingDesc {
    return Intl.message(
      'Enable ICMP Ping',
      name: 'icmpForwardingDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS Hijack`
  String get dnsHijack {
    return Intl.message('DNS Hijack', name: 'dnsHijack', desc: '', args: []);
  }

  /// `Take over system DNS and route it to the core`
  String get dnsHijackDesc {
    return Intl.message(
      'Take over system DNS and route it to the core',
      name: 'dnsHijackDesc',
      desc: '',
      args: [],
    );
  }

  /// `NAT Enhancement`
  String get endpointIndependentNat {
    return Intl.message(
      'NAT Enhancement',
      name: 'endpointIndependentNat',
      desc: '',
      args: [],
    );
  }

  /// `Optimize UDP/P2P application experience`
  String get endpointIndependentNatDesc {
    return Intl.message(
      'Optimize UDP/P2P application experience',
      name: 'endpointIndependentNatDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.`
  String get endpointIndependentNatConfirmDesc {
    return Intl.message(
      'Enabling Endpoint-Independent NAT feature may slightly degrade performance. It is recommended to enable it only if necessary and you are familiar with it.',
      name: 'endpointIndependentNatConfirmDesc',
      desc: '',
      args: [],
    );
  }

  /// `Network`
  String get network {
    return Intl.message('Network', name: 'network', desc: '', args: []);
  }

  /// `Modify network-related settings`
  String get networkDesc {
    return Intl.message(
      'Modify network-related settings',
      name: 'networkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Built-in script`
  String get builtInScript {
    return Intl.message(
      'Built-in script',
      name: 'builtInScript',
      desc: '',
      args: [],
    );
  }

  /// `Bypass Domain`
  String get bypassDomain {
    return Intl.message(
      'Bypass Domain',
      name: 'bypassDomain',
      desc: '',
      args: [],
    );
  }

  /// `Active only when System Proxy is on`
  String get bypassDomainDesc {
    return Intl.message(
      'Active only when System Proxy is on',
      name: 'bypassDomainDesc',
      desc: '',
      args: [],
    );
  }

  /// `No bypass domains. Matching hosts will go through the system proxy. Tap below to restore the built-in defaults, or add your own with +.`
  String get bypassDomainEmptyDesc {
    return Intl.message(
      'No bypass domains. Matching hosts will go through the system proxy. Tap below to restore the built-in defaults, or add your own with +.',
      name: 'bypassDomainEmptyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Hosts listed here skip the system proxy and connect directly; this only applies while System Proxy is on. The built-in defaults cover localhost and private LAN ranges so local services keep working. Use * as a wildcard, e.g. *.example.com. Clearing the list is respected and never refilled automatically; use Restore defaults to bring the built-in list back.`
  String get bypassDomainGuideBody {
    return Intl.message(
      'Hosts listed here skip the system proxy and connect directly; this only applies while System Proxy is on. The built-in defaults cover localhost and private LAN ranges so local services keep working. Use * as a wildcard, e.g. *.example.com. Clearing the list is respected and never refilled automatically; use Restore defaults to bring the built-in list back.',
      name: 'bypassDomainGuideBody',
      desc: '',
      args: [],
    );
  }

  /// `Restore defaults`
  String get restoreDefaults {
    return Intl.message(
      'Restore defaults',
      name: 'restoreDefaults',
      desc: '',
      args: [],
    );
  }

  /// `This list is empty. Tap + at the bottom right to add an entry.`
  String get listEmptyDesc {
    return Intl.message(
      'This list is empty. Tap + at the bottom right to add an entry.',
      name: 'listEmptyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to reset?`
  String get resetTip {
    return Intl.message(
      'Are you sure you want to reset?',
      name: 'resetTip',
      desc: '',
      args: [],
    );
  }

  /// `RegExp`
  String get regExp {
    return Intl.message('RegExp', name: 'regExp', desc: '', args: []);
  }

  /// `Icon`
  String get icon {
    return Intl.message('Icon', name: 'icon', desc: '', args: []);
  }

  /// `Icon Settings`
  String get iconConfiguration {
    return Intl.message(
      'Icon Settings',
      name: 'iconConfiguration',
      desc: '',
      args: [],
    );
  }

  /// `Customize proxy group ICON icons`
  String get iconConfigurationDesc {
    return Intl.message(
      'Customize proxy group ICON icons',
      name: 'iconConfigurationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reset Icon Cache`
  String get resetIconCache {
    return Intl.message(
      'Reset Icon Cache',
      name: 'resetIconCache',
      desc: '',
      args: [],
    );
  }

  /// `Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.`
  String get resetIconCacheDesc {
    return Intl.message(
      'Reset the local icon cache? This is safe, the app will fetch icons from their remote links again automatically.',
      name: 'resetIconCacheDesc',
      desc: '',
      args: [],
    );
  }

  /// `No Data`
  String get noData {
    return Intl.message('No Data', name: 'noData', desc: '', args: []);
  }

  /// `Admin Auto-Launch`
  String get adminAutoLaunch {
    return Intl.message(
      'Admin Auto-Launch',
      name: 'adminAutoLaunch',
      desc: '',
      args: [],
    );
  }

  /// `Auto-start with admin privileges`
  String get adminAutoLaunchDesc {
    return Intl.message(
      'Auto-start with admin privileges',
      name: 'adminAutoLaunchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Font`
  String get fontFamily {
    return Intl.message('Font', name: 'fontFamily', desc: '', args: []);
  }

  /// `System Font`
  String get systemFont {
    return Intl.message('System Font', name: 'systemFont', desc: '', args: []);
  }

  /// `Toggle`
  String get toggle {
    return Intl.message('Toggle', name: 'toggle', desc: '', args: []);
  }

  /// `System`
  String get system {
    return Intl.message('System', name: 'system', desc: '', args: []);
  }

  /// `Bypass Private Network`
  String get bypassPrivateRoute {
    return Intl.message(
      'Bypass Private Network',
      name: 'bypassPrivateRoute',
      desc: '',
      args: [],
    );
  }

  /// `Automatically bypass private network IP addresses`
  String get bypassPrivateRouteDesc {
    return Intl.message(
      'Automatically bypass private network IP addresses',
      name: 'bypassPrivateRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Profile Switching`
  String get profileSwitchMode {
    return Intl.message(
      'Profile Switching',
      name: 'profileSwitchMode',
      desc: '',
      args: [],
    );
  }

  /// `Hot Reload`
  String get hotReload {
    return Intl.message('Hot Reload', name: 'hotReload', desc: '', args: []);
  }

  /// `Keeps the core running for faster profile switching`
  String get hotReloadDesc {
    return Intl.message(
      'Keeps the core running for faster profile switching',
      name: 'hotReloadDesc',
      desc: '',
      args: [],
    );
  }

  /// `Cold Restart`
  String get fullRestart {
    return Intl.message(
      'Cold Restart',
      name: 'fullRestart',
      desc: '',
      args: [],
    );
  }

  /// `Fully restarts the core for more thorough memory release`
  String get fullRestartDesc {
    return Intl.message(
      'Fully restarts the core for more thorough memory release',
      name: 'fullRestartDesc',
      desc: '',
      args: [],
    );
  }

  /// `Please enter the admin password`
  String get pleaseInputAdminPassword {
    return Intl.message(
      'Please enter the admin password',
      name: 'pleaseInputAdminPassword',
      desc: '',
      args: [],
    );
  }

  /// `Copy Environment Variable`
  String get copyEnvVar {
    return Intl.message(
      'Copy Environment Variable',
      name: 'copyEnvVar',
      desc: '',
      args: [],
    );
  }

  /// `Memory`
  String get memoryInfo {
    return Intl.message('Memory', name: 'memoryInfo', desc: '', args: []);
  }

  /// `The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.`
  String get memoryInfoDesc {
    return Intl.message(
      'The current memory information value displayed is the dynamic stack memory usage of the core during runtime, not the complete APP memory statistics, for reference only.',
      name: 'memoryInfoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `File modified. Save changes?`
  String get fileIsUpdate {
    return Intl.message(
      'File modified. Save changes?',
      name: 'fileIsUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Profile modified. Disable auto-update?`
  String get profileHasUpdate {
    return Intl.message(
      'Profile modified. Disable auto-update?',
      name: 'profileHasUpdate',
      desc: '',
      args: [],
    );
  }

  /// `Cache modifications?`
  String get hasCacheChange {
    return Intl.message(
      'Cache modifications?',
      name: 'hasCacheChange',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get navConnections {
    return Intl.message(
      'Connections',
      name: 'navConnections',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get navTools {
    return Intl.message('More', name: 'navTools', desc: '', args: []);
  }

  /// `Home`
  String get navHome {
    return Intl.message('Home', name: 'navHome', desc: '', args: []);
  }

  /// `Theme`
  String get navPalace {
    return Intl.message('Theme', name: 'navPalace', desc: '', args: []);
  }

  /// `Copy Successful`
  String get copySuccess {
    return Intl.message(
      'Copy Successful',
      name: 'copySuccess',
      desc: '',
      args: [],
    );
  }

  /// `Success`
  String get success {
    return Intl.message('Success', name: 'success', desc: '', args: []);
  }

  /// `Copy Link`
  String get copyLink {
    return Intl.message('Copy Link', name: 'copyLink', desc: '', args: []);
  }

  /// `Export File`
  String get exportFile {
    return Intl.message('Export File', name: 'exportFile', desc: '', args: []);
  }

  /// `Cache corrupted. Clear it?`
  String get cacheCorrupt {
    return Intl.message(
      'Cache corrupted. Clear it?',
      name: 'cacheCorrupt',
      desc: '',
      args: [],
    );
  }

  /// `Third-party API result (for reference only)`
  String get detectionTip {
    return Intl.message(
      'Third-party API result (for reference only)',
      name: 'detectionTip',
      desc: '',
      args: [],
    );
  }

  /// `Toggle Display`
  String get ipClickBehavior {
    return Intl.message(
      'Toggle Display',
      name: 'ipClickBehavior',
      desc: '',
      args: [],
    );
  }

  /// `Hide IP Display`
  String get ipPrivacyProtection {
    return Intl.message(
      'Hide IP Display',
      name: 'ipPrivacyProtection',
      desc: '',
      args: [],
    );
  }

  /// `Refresh IP`
  String get manualRefreshIp {
    return Intl.message(
      'Refresh IP',
      name: 'manualRefreshIp',
      desc: '',
      args: [],
    );
  }

  /// `Please try manual refresh`
  String get tryManualRefresh {
    return Intl.message(
      'Please try manual refresh',
      name: 'tryManualRefresh',
      desc: '',
      args: [],
    );
  }

  /// `Refresh App List`
  String get refreshAppList {
    return Intl.message(
      'Refresh App List',
      name: 'refreshAppList',
      desc: '',
      args: [],
    );
  }

  /// `Refresh the app list?`
  String get refreshAppListConfirm {
    return Intl.message(
      'Refresh the app list?',
      name: 'refreshAppListConfirm',
      desc: '',
      args: [],
    );
  }

  /// `IP Risk Alert`
  String get ipRiskAlert {
    return Intl.message(
      'IP Risk Alert',
      name: 'ipRiskAlert',
      desc: '',
      args: [],
    );
  }

  /// `Undo`
  String get undo {
    return Intl.message('Undo', name: 'undo', desc: '', args: []);
  }

  /// `Redo`
  String get redo {
    return Intl.message('Redo', name: 'redo', desc: '', args: []);
  }

  /// `None`
  String get none {
    return Intl.message('None', name: 'none', desc: '', args: []);
  }

  /// `Core Configuration`
  String get basicConfig {
    return Intl.message(
      'Core Configuration',
      name: 'basicConfig',
      desc: '',
      args: [],
    );
  }

  /// `Global core settings`
  String get basicConfigDesc {
    return Intl.message(
      'Global core settings',
      name: 'basicConfigDesc',
      desc: '',
      args: [],
    );
  }

  /// `{count} items selected`
  String selectedCountTitle(Object count) {
    return Intl.message(
      '$count items selected',
      name: 'selectedCountTitle',
      desc: '',
      args: [count],
    );
  }

  /// `Add Rule`
  String get addRule {
    return Intl.message('Add Rule', name: 'addRule', desc: '', args: []);
  }

  /// `Rule Name`
  String get ruleName {
    return Intl.message('Rule Name', name: 'ruleName', desc: '', args: []);
  }

  /// `Content`
  String get content {
    return Intl.message('Content', name: 'content', desc: '', args: []);
  }

  /// `Sub Rule`
  String get subRule {
    return Intl.message('Sub Rule', name: 'subRule', desc: '', args: []);
  }

  /// `Rule Target`
  String get ruleTarget {
    return Intl.message('Rule Target', name: 'ruleTarget', desc: '', args: []);
  }

  /// `Source IP`
  String get sourceIp {
    return Intl.message('Source IP', name: 'sourceIp', desc: '', args: []);
  }

  /// `No Resolve`
  String get noResolve {
    return Intl.message('No Resolve', name: 'noResolve', desc: '', args: []);
  }

  /// `Append to Original Rules`
  String get addedOriginRules {
    return Intl.message(
      'Append to Original Rules',
      name: 'addedOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Enable Override`
  String get enableOverride {
    return Intl.message(
      'Enable Override',
      name: 'enableOverride',
      desc: '',
      args: [],
    );
  }

  /// `Apply overrides before the core runs`
  String get enableOverrideDesc {
    return Intl.message(
      'Apply overrides before the core runs',
      name: 'enableOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Save changes?`
  String get saveChanges {
    return Intl.message(
      'Save changes?',
      name: 'saveChanges',
      desc: '',
      args: [],
    );
  }

  /// `Modify global settings`
  String get generalDesc {
    return Intl.message(
      'Modify global settings',
      name: 'generalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enable process matching`
  String get findProcessModeDesc {
    return Intl.message(
      'Enable process matching',
      name: 'findProcessModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Motion Feedback`
  String get navBarHapticFeedback {
    return Intl.message(
      'Motion Feedback',
      name: 'navBarHapticFeedback',
      desc: '',
      args: [],
    );
  }

  /// `Bottom navigation bar animation and haptic feedback`
  String get navBarHapticFeedbackDesc {
    return Intl.message(
      'Bottom navigation bar animation and haptic feedback',
      name: 'navBarHapticFeedbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to save?`
  String get saveTip {
    return Intl.message(
      'Are you sure you want to save?',
      name: 'saveTip',
      desc: '',
      args: [],
    );
  }

  /// `Color Schemes`
  String get colorSchemes {
    return Intl.message(
      'Color Schemes',
      name: 'colorSchemes',
      desc: '',
      args: [],
    );
  }

  /// `Palette`
  String get palette {
    return Intl.message('Palette', name: 'palette', desc: '', args: []);
  }

  /// `Tonal Spot`
  String get tonalSpotScheme {
    return Intl.message(
      'Tonal Spot',
      name: 'tonalSpotScheme',
      desc: '',
      args: [],
    );
  }

  /// `Fidelity`
  String get fidelityScheme {
    return Intl.message('Fidelity', name: 'fidelityScheme', desc: '', args: []);
  }

  /// `Monochrome`
  String get monochromeScheme {
    return Intl.message(
      'Monochrome',
      name: 'monochromeScheme',
      desc: '',
      args: [],
    );
  }

  /// `Neutral`
  String get neutralScheme {
    return Intl.message('Neutral', name: 'neutralScheme', desc: '', args: []);
  }

  /// `Vibrant`
  String get vibrantScheme {
    return Intl.message('Vibrant', name: 'vibrantScheme', desc: '', args: []);
  }

  /// `Expressive`
  String get expressiveScheme {
    return Intl.message(
      'Expressive',
      name: 'expressiveScheme',
      desc: '',
      args: [],
    );
  }

  /// `Content`
  String get contentScheme {
    return Intl.message('Content', name: 'contentScheme', desc: '', args: []);
  }

  /// `Rainbow`
  String get rainbowScheme {
    return Intl.message('Rainbow', name: 'rainbowScheme', desc: '', args: []);
  }

  /// `Fruit Salad`
  String get fruitSaladScheme {
    return Intl.message(
      'Fruit Salad',
      name: 'fruitSaladScheme',
      desc: '',
      args: [],
    );
  }

  /// `Developer Mode`
  String get developerMode {
    return Intl.message(
      'Developer Mode',
      name: 'developerMode',
      desc: '',
      args: [],
    );
  }

  /// `Shows extra logging and debugging options; most people never need this`
  String get developerModeDesc {
    return Intl.message(
      'Shows extra logging and debugging options; most people never need this',
      name: 'developerModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Developer mode is enabled.`
  String get developerModeEnableTip {
    return Intl.message(
      'Developer mode is enabled.',
      name: 'developerModeEnableTip',
      desc: '',
      args: [],
    );
  }

  /// `Message Test`
  String get messageTest {
    return Intl.message(
      'Message Test',
      name: 'messageTest',
      desc: '',
      args: [],
    );
  }

  /// `This is a message.`
  String get messageTestTip {
    return Intl.message(
      'This is a message.',
      name: 'messageTestTip',
      desc: '',
      args: [],
    );
  }

  /// `Crash Test`
  String get crashTest {
    return Intl.message('Crash Test', name: 'crashTest', desc: '', args: []);
  }

  /// `Clear app settings`
  String get clearData {
    return Intl.message(
      'Clear app settings',
      name: 'clearData',
      desc: '',
      args: [],
    );
  }

  /// `Dangerous Operation`
  String get clearDataTipTitle {
    return Intl.message(
      'Dangerous Operation',
      name: 'clearDataTipTitle',
      desc: '',
      args: [],
    );
  }

  /// `This resets all app settings to their defaults. Subscriptions, scripts and nodes are kept. Continue?`
  String get clearDataTipDesc {
    return Intl.message(
      'This resets all app settings to their defaults. Subscriptions, scripts and nodes are kept. Continue?',
      name: 'clearDataTipDesc',
      desc: '',
      args: [],
    );
  }

  /// `Text Scaling`
  String get textScale {
    return Intl.message('Text Scaling', name: 'textScale', desc: '', args: []);
  }

  /// `Invert Tray Icon`
  String get trayIconInvert {
    return Intl.message(
      'Invert Tray Icon',
      name: 'trayIconInvert',
      desc: '',
      args: [],
    );
  }

  /// `Invert the current tray icon color`
  String get trayIconInvertDesc {
    return Intl.message(
      'Invert the current tray icon color',
      name: 'trayIconInvertDesc',
      desc: '',
      args: [],
    );
  }

  /// `Dark Icon`
  String get darkIcon {
    return Intl.message('Dark Icon', name: 'darkIcon', desc: '', args: []);
  }

  /// `Manually switch dark app icon`
  String get darkIconDesc {
    return Intl.message(
      'Manually switch dark app icon',
      name: 'darkIconDesc',
      desc: '',
      args: [],
    );
  }

  /// `Font Fix`
  String get harmonyFont {
    return Intl.message('Font Fix', name: 'harmonyFont', desc: '', args: []);
  }

  /// `Use built-in font to fix display issues`
  String get harmonyFontDesc {
    return Intl.message(
      'Use built-in font to fix display issues',
      name: 'harmonyFontDesc',
      desc: '',
      args: [],
    );
  }

  /// `Internet`
  String get internet {
    return Intl.message('Internet', name: 'internet', desc: '', args: []);
  }

  /// `System App`
  String get systemApp {
    return Intl.message('System App', name: 'systemApp', desc: '', args: []);
  }

  /// `No Network App`
  String get noNetworkApp {
    return Intl.message(
      'No Network App',
      name: 'noNetworkApp',
      desc: '',
      args: [],
    );
  }

  /// `Contact Me`
  String get contactMe {
    return Intl.message('Contact Me', name: 'contactMe', desc: '', args: []);
  }

  /// `Recovery Strategy`
  String get recoveryStrategy {
    return Intl.message(
      'Recovery Strategy',
      name: 'recoveryStrategy',
      desc: '',
      args: [],
    );
  }

  /// `Override`
  String get recoveryStrategy_override {
    return Intl.message(
      'Override',
      name: 'recoveryStrategy_override',
      desc: '',
      args: [],
    );
  }

  /// `Compatible`
  String get recoveryStrategy_compatible {
    return Intl.message(
      'Compatible',
      name: 'recoveryStrategy_compatible',
      desc: '',
      args: [],
    );
  }

  /// `Keep local items, merge backup by ID`
  String get recoveryStrategyDesc_compatible {
    return Intl.message(
      'Keep local items, merge backup by ID',
      name: 'recoveryStrategyDesc_compatible',
      desc: '',
      args: [],
    );
  }

  /// `Clear local items and replace with backup`
  String get recoveryStrategyDesc_override {
    return Intl.message(
      'Clear local items and replace with backup',
      name: 'recoveryStrategyDesc_override',
      desc: '',
      args: [],
    );
  }

  /// `Logs Test`
  String get logsTest {
    return Intl.message('Logs Test', name: 'logsTest', desc: '', args: []);
  }

  /// `{label} cannot be empty`
  String emptyTip(Object label) {
    return Intl.message(
      '$label cannot be empty',
      name: 'emptyTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a URL`
  String urlTip(Object label) {
    return Intl.message(
      '$label must be a URL',
      name: 'urlTip',
      desc: '',
      args: [label],
    );
  }

  /// `{label} must be a number`
  String numberTip(Object label) {
    return Intl.message(
      '$label must be a number',
      name: 'numberTip',
      desc: '',
      args: [label],
    );
  }

  /// `Interval`
  String get interval {
    return Intl.message('Interval', name: 'interval', desc: '', args: []);
  }

  /// `{label} already exists`
  String existsTip(Object label) {
    return Intl.message(
      '$label already exists',
      name: 'existsTip',
      desc: '',
      args: [label],
    );
  }

  /// `Delete current {label}?`
  String deleteTip(Object label) {
    return Intl.message(
      'Delete current $label?',
      name: 'deleteTip',
      desc: '',
      args: [label],
    );
  }

  /// `Delete selected {label}?`
  String deleteMultipTip(Object label) {
    return Intl.message(
      'Delete selected $label?',
      name: 'deleteMultipTip',
      desc: '',
      args: [label],
    );
  }

  /// `No {label}`
  String nullTip(Object label) {
    return Intl.message('No $label', name: 'nullTip', desc: '', args: [label]);
  }

  /// `No UDP connections`
  String get nullUdpConnections {
    return Intl.message(
      'No UDP connections',
      name: 'nullUdpConnections',
      desc: '',
      args: [],
    );
  }

  /// `Override Script`
  String get script {
    return Intl.message('Override Script', name: 'script', desc: '', args: []);
  }

  /// `Color`
  String get color {
    return Intl.message('Color', name: 'color', desc: '', args: []);
  }

  /// `Rename`
  String get rename {
    return Intl.message('Rename', name: 'rename', desc: '', args: []);
  }

  /// `Unnamed`
  String get unnamed {
    return Intl.message('Unnamed', name: 'unnamed', desc: '', args: []);
  }

  /// `Please enter a script name`
  String get pleaseEnterScriptName {
    return Intl.message(
      'Please enter a script name',
      name: 'pleaseEnterScriptName',
      desc: '',
      args: [],
    );
  }

  /// `Mixed Port`
  String get mixedPort {
    return Intl.message('Mixed Port', name: 'mixedPort', desc: '', args: []);
  }

  /// `Socks Port`
  String get socksPort {
    return Intl.message('Socks Port', name: 'socksPort', desc: '', args: []);
  }

  /// `Redir Port`
  String get redirPort {
    return Intl.message('Redir Port', name: 'redirPort', desc: '', args: []);
  }

  /// `Tproxy Port`
  String get tproxyPort {
    return Intl.message('Tproxy Port', name: 'tproxyPort', desc: '', args: []);
  }

  /// `{label} must be between 1024 and 49151, 0 to disable`
  String portTip(Object label) {
    return Intl.message(
      '$label must be between 1024 and 49151, 0 to disable',
      name: 'portTip',
      desc: '',
      args: [label],
    );
  }

  /// `Please enter a different port`
  String get portConflictTip {
    return Intl.message(
      'Please enter a different port',
      name: 'portConflictTip',
      desc: '',
      args: [],
    );
  }

  /// `Import`
  String get import {
    return Intl.message('Import', name: 'import', desc: '', args: []);
  }

  /// `Import from Code`
  String get importFromCode {
    return Intl.message(
      'Import from Code',
      name: 'importFromCode',
      desc: '',
      args: [],
    );
  }

  /// `Import failed. Check that the content is complete and in a supported format, then try again.`
  String get importFailed {
    return Intl.message(
      'Import failed. Check that the content is complete and in a supported format, then try again.',
      name: 'importFailed',
      desc: '',
      args: [],
    );
  }

  /// `Import from File`
  String get importFile {
    return Intl.message(
      'Import from File',
      name: 'importFile',
      desc: '',
      args: [],
    );
  }

  /// `Import from URL`
  String get importUrl {
    return Intl.message(
      'Import from URL',
      name: 'importUrl',
      desc: '',
      args: [],
    );
  }

  /// `Details`
  String get details {
    return Intl.message('Details', name: 'details', desc: '', args: []);
  }

  /// `Creation Time`
  String get creationTime {
    return Intl.message(
      'Creation Time',
      name: 'creationTime',
      desc: '',
      args: [],
    );
  }

  /// `Progress`
  String get progress {
    return Intl.message('Progress', name: 'progress', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Destination`
  String get destination {
    return Intl.message('Destination', name: 'destination', desc: '', args: []);
  }

  /// `Destination GeoIP`
  String get destinationGeoIP {
    return Intl.message(
      'Destination GeoIP',
      name: 'destinationGeoIP',
      desc: '',
      args: [],
    );
  }

  /// `Destination IP ASN`
  String get destinationIPASN {
    return Intl.message(
      'Destination IP ASN',
      name: 'destinationIPASN',
      desc: '',
      args: [],
    );
  }

  /// `Special Proxy`
  String get specialProxy {
    return Intl.message(
      'Special Proxy',
      name: 'specialProxy',
      desc: '',
      args: [],
    );
  }

  /// `Special Rules`
  String get specialRules {
    return Intl.message(
      'Special Rules',
      name: 'specialRules',
      desc: '',
      args: [],
    );
  }

  /// `Remote Destination`
  String get remoteDestination {
    return Intl.message(
      'Remote Destination',
      name: 'remoteDestination',
      desc: '',
      args: [],
    );
  }

  /// `Inbound`
  String get inbound {
    return Intl.message('Inbound', name: 'inbound', desc: '', args: []);
  }

  /// `{inbound} (user {user})`
  String inboundWithUser(Object inbound, Object user) {
    return Intl.message(
      '$inbound (user $user)',
      name: 'inboundWithUser',
      desc: '',
      args: [inbound, user],
    );
  }

  /// `Internal traffic`
  String get internalTraffic {
    return Intl.message(
      'Internal traffic',
      name: 'internalTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Sniffed Host`
  String get sniffHost {
    return Intl.message('Sniffed Host', name: 'sniffHost', desc: '', args: []);
  }

  /// `Process Path`
  String get processPath {
    return Intl.message(
      'Process Path',
      name: 'processPath',
      desc: '',
      args: [],
    );
  }

  /// `Network Type`
  String get networkType {
    return Intl.message(
      'Network Type',
      name: 'networkType',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Chains`
  String get proxyChains {
    return Intl.message(
      'Proxy Chains',
      name: 'proxyChains',
      desc: '',
      args: [],
    );
  }

  /// `Log`
  String get log {
    return Intl.message('Log', name: 'log', desc: '', args: []);
  }

  /// `Active`
  String get connection {
    return Intl.message('Active', name: 'connection', desc: '', args: []);
  }

  /// `Request`
  String get request {
    return Intl.message('Request', name: 'request', desc: '', args: []);
  }

  /// `Switch`
  String get switchLabel {
    return Intl.message('Switch', name: 'switchLabel', desc: '', args: []);
  }

  /// `No Status`
  String get noStatusAvailable {
    return Intl.message(
      'No Status',
      name: 'noStatusAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Online Panel`
  String get onlinePanel {
    return Intl.message(
      'Online Panel',
      name: 'onlinePanel',
      desc: '',
      args: [],
    );
  }

  /// `Open Zashboard`
  String get openDashboard {
    return Intl.message(
      'Open Zashboard',
      name: 'openDashboard',
      desc: '',
      args: [],
    );
  }

  /// `Custom`
  String get custom {
    return Intl.message('Custom', name: 'custom', desc: '', args: []);
  }

  /// `Custom Rule Switch`
  String get customScriptOptions {
    return Intl.message(
      'Custom Rule Switch',
      name: 'customScriptOptions',
      desc: '',
      args: [],
    );
  }

  /// `Other Settings`
  String get scriptOtherOptions {
    return Intl.message(
      'Other Settings',
      name: 'scriptOtherOptions',
      desc: '',
      args: [],
    );
  }

  /// `Wakelock`
  String get wakelock {
    return Intl.message('Wakelock', name: 'wakelock', desc: '', args: []);
  }

  /// `Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.`
  String get wakelockDescription {
    return Intl.message(
      'Keeps the screen on and app active in the background without requiring special CPU wakelock permissions.',
      name: 'wakelockDescription',
      desc: '',
      args: [],
    );
  }

  /// `Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.`
  String get tunEnableRequireAdmin {
    return Intl.message(
      'Enabling the TUN virtual network adapter requires Administrator or ROOT privileges.',
      name: 'tunEnableRequireAdmin',
      desc: '',
      args: [],
    );
  }

  /// `Restart TUN for changes to take effect`
  String get restartTip {
    return Intl.message(
      'Restart TUN for changes to take effect',
      name: 'restartTip',
      desc: '',
      args: [],
    );
  }

  /// `Restart`
  String get restart {
    return Intl.message('Restart', name: 'restart', desc: '', args: []);
  }

  /// `Restart Core`
  String get restartCoreTitle {
    return Intl.message(
      'Restart Core',
      name: 'restartCoreTitle',
      desc: '',
      args: [],
    );
  }

  /// `Manually restart the core?`
  String get restartCoreDesc {
    return Intl.message(
      'Manually restart the core?',
      name: 'restartCoreDesc',
      desc: '',
      args: [],
    );
  }

  /// `High Refresh Rate`
  String get highRefreshRate {
    return Intl.message(
      'High Refresh Rate',
      name: 'highRefreshRate',
      desc: '',
      args: [],
    );
  }

  /// `Enable max refresh rate`
  String get highRefreshRateDesc {
    return Intl.message(
      'Enable max refresh rate',
      name: 'highRefreshRateDesc',
      desc: '',
      args: [],
    );
  }

  /// `Script per Profile`
  String get useGlobalScriptOverride {
    return Intl.message(
      'Script per Profile',
      name: 'useGlobalScriptOverride',
      desc: '',
      args: [],
    );
  }

  /// `Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: {statusCode} )`
  String profileImportFailed(Object statusCode) {
    return Intl.message(
      'Failed to import profile. Please check your network status or try resetting the subscription link ( HTTP error code: $statusCode )',
      name: 'profileImportFailed',
      desc: '',
      args: [statusCode],
    );
  }

  /// `Authorized`
  String get authorized {
    return Intl.message('Authorized', name: 'authorized', desc: '', args: []);
  }

  /// `Unauthorized`
  String get unauthorized {
    return Intl.message(
      'Unauthorized',
      name: 'unauthorized',
      desc: '',
      args: [],
    );
  }

  /// `Age Secret Key (Optional)`
  String get ageSecretKeyOptional {
    return Intl.message(
      'Age Secret Key (Optional)',
      name: 'ageSecretKeyOptional',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)`
  String get ageSecretKeyInvalidValidationDesc {
    return Intl.message(
      'Please enter a valid Age secret key (must start with AGE-SECRET-KEY-)',
      name: 'ageSecretKeyInvalidValidationDesc',
      desc: '',
      args: [],
    );
  }

  /// `Age Key Generation`
  String get ageKeyGenerateTitle {
    return Intl.message(
      'Age Key Generation',
      name: 'ageKeyGenerateTitle',
      desc: '',
      args: [],
    );
  }

  /// `Age Private Key`
  String get agePrivateKeyLabel {
    return Intl.message(
      'Age Private Key',
      name: 'agePrivateKeyLabel',
      desc: '',
      args: [],
    );
  }

  /// `Age Public Key`
  String get agePublicKeyLabel {
    return Intl.message(
      'Age Public Key',
      name: 'agePublicKeyLabel',
      desc: '',
      args: [],
    );
  }

  /// `Generate from private key`
  String get generateFromPrivateKey {
    return Intl.message(
      'Generate from private key',
      name: 'generateFromPrivateKey',
      desc: '',
      args: [],
    );
  }

  /// `X25519 Key pair generated, please keep it safe`
  String get ageKeyPairGeneratedSuccess {
    return Intl.message(
      'X25519 Key pair generated, please keep it safe',
      name: 'ageKeyPairGeneratedSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a correct Age private key first`
  String get agePrivateKeyRequired {
    return Intl.message(
      'Please enter a correct Age private key first',
      name: 'agePrivateKeyRequired',
      desc: '',
      args: [],
    );
  }

  /// `Wrap Lines`
  String get lineWrap {
    return Intl.message('Wrap Lines', name: 'lineWrap', desc: '', args: []);
  }

  /// `Pin Expanded`
  String get autoStickyHeader {
    return Intl.message(
      'Pin Expanded',
      name: 'autoStickyHeader',
      desc: '',
      args: [],
    );
  }

  /// `Show Hidden Groups`
  String get showHiddenItems {
    return Intl.message(
      'Show Hidden Groups',
      name: 'showHiddenItems',
      desc: '',
      args: [],
    );
  }

  /// `Hide Unavailable Proxies`
  String get hideTimeoutProxies {
    return Intl.message(
      'Hide Unavailable Proxies',
      name: 'hideTimeoutProxies',
      desc: '',
      args: [],
    );
  }

  /// `Comment`
  String get blockComment {
    return Intl.message('Comment', name: 'blockComment', desc: '', args: []);
  }

  /// `Locate`
  String get locate {
    return Intl.message('Locate', name: 'locate', desc: '', args: []);
  }

  /// `Minimize`
  String get minimize {
    return Intl.message('Minimize', name: 'minimize', desc: '', args: []);
  }

  /// `Maximize`
  String get maximize {
    return Intl.message('Maximize', name: 'maximize', desc: '', args: []);
  }

  /// `Restore`
  String get restore {
    return Intl.message('Restore', name: 'restore', desc: '', args: []);
  }

  /// `Pin`
  String get pin {
    return Intl.message('Pin', name: 'pin', desc: '', args: []);
  }

  /// `Unpin`
  String get unpin {
    return Intl.message('Unpin', name: 'unpin', desc: '', args: []);
  }

  /// `Close`
  String get close {
    return Intl.message('Close', name: 'close', desc: '', args: []);
  }

  /// `Auto Scroll`
  String get autoScroll {
    return Intl.message('Auto Scroll', name: 'autoScroll', desc: '', args: []);
  }

  /// `Export`
  String get export {
    return Intl.message('Export', name: 'export', desc: '', args: []);
  }

  /// `Clear`
  String get clear {
    return Intl.message('Clear', name: 'clear', desc: '', args: []);
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Close All`
  String get closeAll {
    return Intl.message('Close All', name: 'closeAll', desc: '', args: []);
  }

  /// `More IP Information`
  String get moreIpInfo {
    return Intl.message(
      'More IP Information',
      name: 'moreIpInfo',
      desc: '',
      args: [],
    );
  }

  /// `View Detailed IP Data`
  String get viewDetailedIpData {
    return Intl.message(
      'View Detailed IP Data',
      name: 'viewDetailedIpData',
      desc: '',
      args: [],
    );
  }

  /// `IP Address`
  String get ipAddress {
    return Intl.message('IP Address', name: 'ipAddress', desc: '', args: []);
  }

  /// `Country / Region`
  String get countryOrRegion {
    return Intl.message(
      'Country / Region',
      name: 'countryOrRegion',
      desc: '',
      args: [],
    );
  }

  /// `Province / City`
  String get provinceAndCity {
    return Intl.message(
      'Province / City',
      name: 'provinceAndCity',
      desc: '',
      args: [],
    );
  }

  /// `Organization / ASN`
  String get operatorOrAsn {
    return Intl.message(
      'Organization / ASN',
      name: 'operatorOrAsn',
      desc: '',
      args: [],
    );
  }

  /// `Continent`
  String get continent {
    return Intl.message('Continent', name: 'continent', desc: '', args: []);
  }

  /// `Organization / Domain`
  String get organizationDomain {
    return Intl.message(
      'Organization / Domain',
      name: 'organizationDomain',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get copiedToClipboard {
    return Intl.message(
      'Copied to clipboard',
      name: 'copiedToClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Private / LAN IP Address`
  String get privateIp {
    return Intl.message(
      'Private / LAN IP Address',
      name: 'privateIp',
      desc: '',
      args: [],
    );
  }

  /// `ISP`
  String get isp {
    return Intl.message('ISP', name: 'isp', desc: '', args: []);
  }

  /// `Network error, please try again later`
  String get networkErrorRetryLater {
    return Intl.message(
      'Network error, please try again later',
      name: 'networkErrorRetryLater',
      desc: '',
      args: [],
    );
  }

  /// `TUN Virtual Network Adapter`
  String get tunVirtualAddress {
    return Intl.message(
      'TUN Virtual Network Adapter',
      name: 'tunVirtualAddress',
      desc: '',
      args: [],
    );
  }

  /// `Install Time`
  String get installTime {
    return Intl.message(
      'Install Time',
      name: 'installTime',
      desc: '',
      args: [],
    );
  }

  /// `Update Time`
  String get updateTime {
    return Intl.message('Update Time', name: 'updateTime', desc: '', args: []);
  }

  /// `Core Status`
  String get coreStatus {
    return Intl.message('Core Status', name: 'coreStatus', desc: '', args: []);
  }

  /// `Memory & Runtime`
  String get memoryAndRuntime {
    return Intl.message(
      'Memory & Runtime',
      name: 'memoryAndRuntime',
      desc: '',
      args: [],
    );
  }

  /// `Allocated`
  String get allocatedMemory {
    return Intl.message(
      'Allocated',
      name: 'allocatedMemory',
      desc: '',
      args: [],
    );
  }

  /// `Reclaimable`
  String get reclaimableMemory {
    return Intl.message(
      'Reclaimable',
      name: 'reclaimableMemory',
      desc: '',
      args: [],
    );
  }

  /// `Goroutines`
  String get activeGoroutines {
    return Intl.message(
      'Goroutines',
      name: 'activeGoroutines',
      desc: '',
      args: [],
    );
  }

  /// `Heap Objects`
  String get heapObjects {
    return Intl.message(
      'Heap Objects',
      name: 'heapObjects',
      desc: '',
      args: [],
    );
  }

  /// `Live Heap`
  String get liveHeap {
    return Intl.message('Live Heap', name: 'liveHeap', desc: '', args: []);
  }

  /// `GC Runs / CPU`
  String get gcStats {
    return Intl.message('GC Runs / CPU', name: 'gcStats', desc: '', args: []);
  }

  /// `Freed {size}`
  String memoryFreed(Object size) {
    return Intl.message(
      'Freed $size',
      name: 'memoryFreed',
      desc: '',
      args: [size],
    );
  }

  /// `Memory already optimal`
  String get memoryAlreadyOptimal {
    return Intl.message(
      'Memory already optimal',
      name: 'memoryAlreadyOptimal',
      desc: '',
      args: [],
    );
  }

  /// `Profile & Rules`
  String get profileAndRules {
    return Intl.message(
      'Profile & Rules',
      name: 'profileAndRules',
      desc: '',
      args: [],
    );
  }

  /// `Rules`
  String get rulesCount {
    return Intl.message('Rules', name: 'rulesCount', desc: '', args: []);
  }

  /// `Proxies`
  String get proxiesCount {
    return Intl.message('Proxies', name: 'proxiesCount', desc: '', args: []);
  }

  /// `Proxy Groups`
  String get proxyGroupsCount {
    return Intl.message(
      'Proxy Groups',
      name: 'proxyGroupsCount',
      desc: '',
      args: [],
    );
  }

  /// `Rule Providers`
  String get ruleProvidersCount {
    return Intl.message(
      'Rule Providers',
      name: 'ruleProvidersCount',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Providers`
  String get proxyProvidersCount {
    return Intl.message(
      'Proxy Providers',
      name: 'proxyProvidersCount',
      desc: '',
      args: [],
    );
  }

  /// `GEO Load`
  String get geodataUse {
    return Intl.message('GEO Load', name: 'geodataUse', desc: '', args: []);
  }

  /// `Rule Entries`
  String get ruleProviderEntries {
    return Intl.message(
      'Rule Entries',
      name: 'ruleProviderEntries',
      desc: '',
      args: [],
    );
  }

  /// `Provider Nodes`
  String get proxyProviderNodes {
    return Intl.message(
      'Provider Nodes',
      name: 'proxyProviderNodes',
      desc: '',
      args: [],
    );
  }

  /// `Live Connections`
  String get liveConnections {
    return Intl.message(
      'Live Connections',
      name: 'liveConnections',
      desc: '',
      args: [],
    );
  }

  /// `Log / Request History`
  String get historyEntries {
    return Intl.message(
      'Log / Request History',
      name: 'historyEntries',
      desc: '',
      args: [],
    );
  }

  /// `{count}`
  String itemsCount(Object count) {
    return Intl.message('$count', name: 'itemsCount', desc: '', args: [count]);
  }

  /// `All`
  String get categoryAll {
    return Intl.message('All', name: 'categoryAll', desc: '', args: []);
  }

  /// `The check could not be completed. The network or the current outbound may be unavailable; wait a moment and try again.`
  String get checkFailed {
    return Intl.message(
      'The check could not be completed. The network or the current outbound may be unavailable; wait a moment and try again.',
      name: 'checkFailed',
      desc: '',
      args: [],
    );
  }

  /// `Scan / LAN Import`
  String get tvScanImport {
    return Intl.message(
      'Scan / LAN Import',
      name: 'tvScanImport',
      desc: '',
      args: [],
    );
  }

  /// `Scan QR or push profile to TV via LAN`
  String get tvScanImportDesc {
    return Intl.message(
      'Scan QR or push profile to TV via LAN',
      name: 'tvScanImportDesc',
      desc: '',
      args: [],
    );
  }

  /// `Ensure phone and TV are on the same Wi-Fi network`
  String get tvScanStep1 {
    return Intl.message(
      'Ensure phone and TV are on the same Wi-Fi network',
      name: 'tvScanStep1',
      desc: '',
      args: [],
    );
  }

  /// `Scan the QR code with a supported camera or browser`
  String get tvScanStep2 {
    return Intl.message(
      'Scan the QR code with a supported camera or browser',
      name: 'tvScanStep2',
      desc: '',
      args: [],
    );
  }

  /// `Paste subscription URL or upload profile on the webpage and push`
  String get tvScanStep3 {
    return Intl.message(
      'Paste subscription URL or upload profile on the webpage and push',
      name: 'tvScanStep3',
      desc: '',
      args: [],
    );
  }

  /// `Or enter directly in phone browser:`
  String get tvScanManualUrl {
    return Intl.message(
      'Or enter directly in phone browser:',
      name: 'tvScanManualUrl',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for profile from phone...`
  String get tvScanWaiting {
    return Intl.message(
      'Waiting for profile from phone...',
      name: 'tvScanWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Profile received, importing...`
  String get tvScanSuccess {
    return Intl.message(
      'Profile received, importing...',
      name: 'tvScanSuccess',
      desc: '',
      args: [],
    );
  }

  /// `No available LAN detected, please check Wi-Fi`
  String get tvScanNoNetwork {
    return Intl.message(
      'No available LAN detected, please check Wi-Fi',
      name: 'tvScanNoNetwork',
      desc: '',
      args: [],
    );
  }

  /// `User Authentication`
  String get userAuth {
    return Intl.message(
      'User Authentication',
      name: 'userAuth',
      desc: '',
      args: [],
    );
  }

  /// `Skip Local Authentication`
  String get skipLocalAuth {
    return Intl.message(
      'Skip Local Authentication',
      name: 'skipLocalAuth',
      desc: '',
      args: [],
    );
  }

  /// `Allow local access without credentials`
  String get skipLocalAuthDesc {
    return Intl.message(
      'Allow local access without credentials',
      name: 'skipLocalAuthDesc',
      desc: '',
      args: [],
    );
  }

  /// `Username`
  String get username {
    return Intl.message('Username', name: 'username', desc: '', args: []);
  }

  /// `Add User`
  String get addUser {
    return Intl.message('Add User', name: 'addUser', desc: '', args: []);
  }

  /// `Edit User`
  String get editUser {
    return Intl.message('Edit User', name: 'editUser', desc: '', args: []);
  }

  /// `No authentication configured, LAN connections do not require credentials`
  String get userAuthEmpty {
    return Intl.message(
      'No authentication configured, LAN connections do not require credentials',
      name: 'userAuthEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Username cannot contain colons`
  String get usernameCannotContainColon {
    return Intl.message(
      'Username cannot contain colons',
      name: 'usernameCannotContainColon',
      desc: '',
      args: [],
    );
  }

  /// `LAN & Gateway`
  String get intranetAndGateway {
    return Intl.message(
      'LAN & Gateway',
      name: 'intranetAndGateway',
      desc: '',
      args: [],
    );
  }

  /// `Gateway`
  String get defaultGateway {
    return Intl.message('Gateway', name: 'defaultGateway', desc: '', args: []);
  }

  /// `LAN Sharing`
  String get lanSharing {
    return Intl.message('LAN Sharing', name: 'lanSharing', desc: '', args: []);
  }

  /// `Shared Address`
  String get sharedAddress {
    return Intl.message(
      'Shared Address',
      name: 'sharedAddress',
      desc: '',
      args: [],
    );
  }

  /// `DNS Resolution`
  String get dnsResolution {
    return Intl.message(
      'DNS Resolution',
      name: 'dnsResolution',
      desc: '',
      args: [],
    );
  }

  /// `DNS`
  String get systemDns {
    return Intl.message('DNS', name: 'systemDns', desc: '', args: []);
  }

  /// `Enabled`
  String get enabled {
    return Intl.message('Enabled', name: 'enabled', desc: '', args: []);
  }

  /// `Disabled`
  String get disabled {
    return Intl.message('Disabled', name: 'disabled', desc: '', args: []);
  }

  /// `Open Gateway`
  String get openRouterAdmin {
    return Intl.message(
      'Open Gateway',
      name: 'openRouterAdmin',
      desc: '',
      args: [],
    );
  }

  /// `{count} new logs`
  String newLogsCount(Object count) {
    return Intl.message(
      '$count new logs',
      name: 'newLogsCount',
      desc: '',
      args: [count],
    );
  }

  /// `No matching logs`
  String get noMatchedLogs {
    return Intl.message(
      'No matching logs',
      name: 'noMatchedLogs',
      desc: '',
      args: [],
    );
  }

  /// `Clear filters`
  String get clearFilter {
    return Intl.message(
      'Clear filters',
      name: 'clearFilter',
      desc: '',
      args: [],
    );
  }

  /// `Only {label}`
  String onlyShow(Object label) {
    return Intl.message(
      'Only $label',
      name: 'onlyShow',
      desc: '',
      args: [label],
    );
  }

  /// `{level} mode is for network debugging; turn it off for daily use`
  String logLevelDebugHint(Object level) {
    return Intl.message(
      '$level mode is for network debugging; turn it off for daily use',
      name: 'logLevelDebugHint',
      desc: '',
      args: [level],
    );
  }

  /// `Collapse`
  String get collapse {
    return Intl.message('Collapse', name: 'collapse', desc: '', args: []);
  }

  /// `Analyze Angela Mihomo (Mihomo) log: {log}`
  String analyzeLogPrompt(Object log) {
    return Intl.message(
      'Analyze Angela Mihomo (Mihomo) log: $log',
      name: 'analyzeLogPrompt',
      desc: '',
      args: [log],
    );
  }

  /// `GEO Built-in Resources`
  String get geoBuiltInResources {
    return Intl.message(
      'GEO Built-in Resources',
      name: 'geoBuiltInResources',
      desc: '',
      args: [],
    );
  }

  /// `setcap is not installed, falling back to setuid`
  String get setcapNotInstalledFallback {
    return Intl.message(
      'setcap is not installed, falling back to setuid',
      name: 'setcapNotInstalledFallback',
      desc: '',
      args: [],
    );
  }

  /// `The filesystem does not support file capabilities, falling back to setuid`
  String get xattrUnsupportedFallback {
    return Intl.message(
      'The filesystem does not support file capabilities, falling back to setuid',
      name: 'xattrUnsupportedFallback',
      desc: '',
      args: [],
    );
  }

  /// `Could not grant file capabilities, falling back to setuid`
  String get setcapFailedFallback {
    return Intl.message(
      'Could not grant file capabilities, falling back to setuid',
      name: 'setcapFailedFallback',
      desc: '',
      args: [],
    );
  }

  /// `The core is on a filesystem mounted with nosuid, so file capabilities and setuid cannot take effect`
  String get coreMountNosuid {
    return Intl.message(
      'The core is on a filesystem mounted with nosuid, so file capabilities and setuid cannot take effect',
      name: 'coreMountNosuid',
      desc: '',
      args: [],
    );
  }

  /// `Core authorization did not take effect: the running core lacks CAP_NET_ADMIN, TUN may fail`
  String get coreCapabilityNotEffective {
    return Intl.message(
      'Core authorization did not take effect: the running core lacks CAP_NET_ADMIN, TUN may fail',
      name: 'coreCapabilityNotEffective',
      desc: '',
      args: [],
    );
  }

  /// `Speed Test`
  String get speedTest {
    return Intl.message('Speed Test', name: 'speedTest', desc: '', args: []);
  }

  /// `Current Node`
  String get currentNode {
    return Intl.message(
      'Current Node',
      name: 'currentNode',
      desc: '',
      args: [],
    );
  }

  /// `Start Test`
  String get speedTestStart {
    return Intl.message(
      'Start Test',
      name: 'speedTestStart',
      desc: '',
      args: [],
    );
  }

  /// `Test Again`
  String get speedTestAgain {
    return Intl.message(
      'Test Again',
      name: 'speedTestAgain',
      desc: '',
      args: [],
    );
  }

  /// `Test History`
  String get speedTestHistory {
    return Intl.message(
      'Test History',
      name: 'speedTestHistory',
      desc: '',
      args: [],
    );
  }

  /// `No test history yet`
  String get speedTestHistoryEmpty {
    return Intl.message(
      'No test history yet',
      name: 'speedTestHistoryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Kept for 14 days`
  String get speedTestHistoryRetention {
    return Intl.message(
      'Kept for 14 days',
      name: 'speedTestHistoryRetention',
      desc: '',
      args: [],
    );
  }

  /// `Clear all speed test history?`
  String get speedTestClearHistoryTip {
    return Intl.message(
      'Clear all speed test history?',
      name: 'speedTestClearHistoryTip',
      desc: '',
      args: [],
    );
  }

  /// `Follow Rules`
  String get speedTestFollowRules {
    return Intl.message(
      'Follow Rules',
      name: 'speedTestFollowRules',
      desc: '',
      args: [],
    );
  }

  /// `Outbound`
  String get speedTestOutbound {
    return Intl.message(
      'Outbound',
      name: 'speedTestOutbound',
      desc: '',
      args: [],
    );
  }

  /// `Not started · Direct test`
  String get speedTestCoreStopped {
    return Intl.message(
      'Not started · Direct test',
      name: 'speedTestCoreStopped',
      desc: '',
      args: [],
    );
  }

  /// `Ready`
  String get speedTestReady {
    return Intl.message('Ready', name: 'speedTestReady', desc: '', args: []);
  }

  /// `Connecting`
  String get speedTestConnecting {
    return Intl.message(
      'Connecting',
      name: 'speedTestConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Packet Loss`
  String get speedTestPacketLoss {
    return Intl.message(
      'Packet Loss',
      name: 'speedTestPacketLoss',
      desc: '',
      args: [],
    );
  }

  /// `Jitter`
  String get speedTestJitter {
    return Intl.message('Jitter', name: 'speedTestJitter', desc: '', args: []);
  }

  /// `Loaded Latency`
  String get speedTestLoadedLatency {
    return Intl.message(
      'Loaded Latency',
      name: 'speedTestLoadedLatency',
      desc: '',
      args: [],
    );
  }

  /// `Responsiveness`
  String get speedTestResponsiveness {
    return Intl.message(
      'Responsiveness',
      name: 'speedTestResponsiveness',
      desc: '',
      args: [],
    );
  }

  /// `Data Used`
  String get speedTestDataUsed {
    return Intl.message(
      'Data Used',
      name: 'speedTestDataUsed',
      desc: '',
      args: [],
    );
  }

  /// `Test Server`
  String get speedTestServer {
    return Intl.message(
      'Test Server',
      name: 'speedTestServer',
      desc: '',
      args: [],
    );
  }

  /// `Automatically select Speedtest server`
  String get speedTestServerAutoDesc {
    return Intl.message(
      'Automatically select Speedtest server',
      name: 'speedTestServerAutoDesc',
      desc: '',
      args: [],
    );
  }

  /// `Protocol`
  String get speedTestProtocol {
    return Intl.message(
      'Protocol',
      name: 'speedTestProtocol',
      desc: '',
      args: [],
    );
  }

  /// `You are on mobile data. One test may use hundreds of MB. Continue?`
  String get speedTestMobileDataTip {
    return Intl.message(
      'You are on mobile data. One test may use hundreds of MB. Continue?',
      name: 'speedTestMobileDataTip',
      desc: '',
      args: [],
    );
  }

  /// `Blocked by rules`
  String get speedTestErrorRejected {
    return Intl.message(
      'Blocked by rules',
      name: 'speedTestErrorRejected',
      desc: '',
      args: [],
    );
  }

  /// `The current rules route the test domain to REJECT. Choose another outbound and retry.`
  String get speedTestErrorRejectedDesc {
    return Intl.message(
      'The current rules route the test domain to REJECT. Choose another outbound and retry.',
      name: 'speedTestErrorRejectedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Speed test unavailable`
  String get speedTestErrorBlocked {
    return Intl.message(
      'Speed test unavailable',
      name: 'speedTestErrorBlocked',
      desc: '',
      args: [],
    );
  }

  /// `The outbound may be blocking {provider} speed tests. Switch the test source or the outbound.`
  String speedTestErrorBlockedDesc(Object provider) {
    return Intl.message(
      'The outbound may be blocking $provider speed tests. Switch the test source or the outbound.',
      name: 'speedTestErrorBlockedDesc',
      desc: '',
      args: [provider],
    );
  }

  /// `Cannot reach the speed test service`
  String get speedTestErrorUnavailable {
    return Intl.message(
      'Cannot reach the speed test service',
      name: 'speedTestErrorUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Speed test timed out`
  String get speedTestErrorTimeout {
    return Intl.message(
      'Speed test timed out',
      name: 'speedTestErrorTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Check whether the outbound is available, then retry.`
  String get speedTestErrorNetworkDesc {
    return Intl.message(
      'Check whether the outbound is available, then retry.',
      name: 'speedTestErrorNetworkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Switch to {provider}`
  String speedTestSwitchProvider(Object provider) {
    return Intl.message(
      'Switch to $provider',
      name: 'speedTestSwitchProvider',
      desc: '',
      args: [provider],
    );
  }

  /// `Change Outbound`
  String get speedTestChangeOutbound {
    return Intl.message(
      'Change Outbound',
      name: 'speedTestChangeOutbound',
      desc: '',
      args: [],
    );
  }

  /// `Speed Test Settings`
  String get speedTestSettings {
    return Intl.message(
      'Speed Test Settings',
      name: 'speedTestSettings',
      desc: '',
      args: [],
    );
  }

  /// `Test Duration`
  String get speedTestDuration {
    return Intl.message(
      'Test Duration',
      name: 'speedTestDuration',
      desc: '',
      args: [],
    );
  }

  /// `Connections`
  String get speedTestConnections {
    return Intl.message(
      'Connections',
      name: 'speedTestConnections',
      desc: '',
      args: [],
    );
  }

  /// `Single`
  String get speedTestSingleThread {
    return Intl.message(
      'Single',
      name: 'speedTestSingleThread',
      desc: '',
      args: [],
    );
  }

  /// `Multi`
  String get speedTestMultiThread {
    return Intl.message(
      'Multi',
      name: 'speedTestMultiThread',
      desc: '',
      args: [],
    );
  }

  /// `Multi uses {count} parallel connections to saturate bandwidth`
  String speedTestConnectionsDesc(Object count) {
    return Intl.message(
      'Multi uses $count parallel connections to saturate bandwidth',
      name: 'speedTestConnectionsDesc',
      desc: '',
      args: [count],
    );
  }

  /// `HTTP/3 runs over QUIC (UDP); if unavailable it falls back to HTTP/2, and to HTTP/1.1 if HTTP/2 is unavailable too`
  String get speedTestProtocolDesc {
    return Intl.message(
      'HTTP/3 runs over QUIC (UDP); if unavailable it falls back to HTTP/2, and to HTTP/1.1 if HTTP/2 is unavailable too',
      name: 'speedTestProtocolDesc',
      desc: '',
      args: [],
    );
  }

  /// `{protocol} unavailable, fell back to {fallback}`
  String speedTestProtocolFallback(Object protocol, Object fallback) {
    return Intl.message(
      '$protocol unavailable, fell back to $fallback',
      name: 'speedTestProtocolFallback',
      desc: '',
      args: [protocol, fallback],
    );
  }

  /// `Detecting outbound…`
  String get speedTestProbing {
    return Intl.message(
      'Detecting outbound…',
      name: 'speedTestProbing',
      desc: '',
      args: [],
    );
  }

  /// `Realtime Throughput`
  String get speedTestRealtime {
    return Intl.message(
      'Realtime Throughput',
      name: 'speedTestRealtime',
      desc: '',
      args: [],
    );
  }

  /// `Network Quality`
  String get speedTestQuality {
    return Intl.message(
      'Network Quality',
      name: 'speedTestQuality',
      desc: '',
      args: [],
    );
  }

  /// `{count} connections`
  String speedTestStreams(Object count) {
    return Intl.message(
      '$count connections',
      name: 'speedTestStreams',
      desc: '',
      args: [count],
    );
  }

  /// `Manual`
  String get speedTestManual {
    return Intl.message('Manual', name: 'speedTestManual', desc: '', args: []);
  }

  /// `Exit Node`
  String get speedTestExitNode {
    return Intl.message(
      'Exit Node',
      name: 'speedTestExitNode',
      desc: '',
      args: [],
    );
  }

  /// `Route Rule`
  String get speedTestRoute {
    return Intl.message(
      'Route Rule',
      name: 'speedTestRoute',
      desc: '',
      args: [],
    );
  }

  /// `Resolve with System DNS`
  String get speedTestUseSystemDns {
    return Intl.message(
      'Resolve with System DNS',
      name: 'speedTestUseSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `When enabled, the selected speed test server is always resolved with system DNS, which can help in some cases`
  String get speedTestUseSystemDnsDesc {
    return Intl.message(
      'When enabled, the selected speed test server is always resolved with system DNS, which can help in some cases',
      name: 'speedTestUseSystemDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Speed test servers are provided by public third parties. Special thanks to Apple, Cloudflare and Speedtest by Ookla.`
  String get speedTestCredit {
    return Intl.message(
      'Speed test servers are provided by public third parties. Special thanks to Apple, Cloudflare and Speedtest by Ookla.',
      name: 'speedTestCredit',
      desc: '',
      args: [],
    );
  }

  /// `Toolbox`
  String get toolbox {
    return Intl.message('Toolbox', name: 'toolbox', desc: '', args: []);
  }

  /// `AI`
  String get categoryAi {
    return Intl.message('AI', name: 'categoryAi', desc: '', args: []);
  }

  /// `Streaming`
  String get categoryStreaming {
    return Intl.message(
      'Streaming',
      name: 'categoryStreaming',
      desc: '',
      args: [],
    );
  }

  /// `China Direct`
  String get categoryChina {
    return Intl.message(
      'China Direct',
      name: 'categoryChina',
      desc: '',
      args: [],
    );
  }

  /// `Social Platforms`
  String get categorySocial {
    return Intl.message(
      'Social Platforms',
      name: 'categorySocial',
      desc: '',
      args: [],
    );
  }

  /// `Developer`
  String get categoryDeveloper {
    return Intl.message(
      'Developer',
      name: 'categoryDeveloper',
      desc: '',
      args: [],
    );
  }

  /// `Gaming Center`
  String get categoryGaming {
    return Intl.message(
      'Gaming Center',
      name: 'categoryGaming',
      desc: '',
      args: [],
    );
  }

  /// `Crypto`
  String get categoryCrypto {
    return Intl.message('Crypto', name: 'categoryCrypto', desc: '', args: []);
  }

  /// `Completed`
  String get unlocked {
    return Intl.message('Completed', name: 'unlocked', desc: '', args: []);
  }

  /// `Unlocked`
  String get mediaUnlocked {
    return Intl.message('Unlocked', name: 'mediaUnlocked', desc: '', args: []);
  }

  /// `Originals Only`
  String get limitedUnlock {
    return Intl.message(
      'Originals Only',
      name: 'limitedUnlock',
      desc: '',
      args: [],
    );
  }

  /// `Not Unlocked`
  String get notUnlocked {
    return Intl.message(
      'Not Unlocked',
      name: 'notUnlocked',
      desc: '',
      args: [],
    );
  }

  /// `Testing`
  String get testing {
    return Intl.message('Testing', name: 'testing', desc: '', args: []);
  }

  /// `Flagged`
  String get flagged {
    return Intl.message('Flagged', name: 'flagged', desc: '', args: []);
  }

  /// `Unlock Check`
  String get mediaUnlockTitle {
    return Intl.message(
      'Unlock Check',
      name: 'mediaUnlockTitle',
      desc: '',
      args: [],
    );
  }

  /// `Test All`
  String get mediaUnlockRunAll {
    return Intl.message(
      'Test All',
      name: 'mediaUnlockRunAll',
      desc: '',
      args: [],
    );
  }

  /// `Check failed`
  String get mediaUnlockFailed {
    return Intl.message(
      'Check failed',
      name: 'mediaUnlockFailed',
      desc: '',
      args: [],
    );
  }

  /// `Network diagnostics, debugging and utilities`
  String get toolboxDesc {
    return Intl.message(
      'Network diagnostics, debugging and utilities',
      name: 'toolboxDesc',
      desc: '',
      args: [],
    );
  }

  /// `NAT Detection`
  String get natTest {
    return Intl.message('NAT Detection', name: 'natTest', desc: '', args: []);
  }

  /// `Find your NAT type — it decides whether games and P2P can connect directly`
  String get natTestDesc {
    return Intl.message(
      'Find your NAT type — it decides whether games and P2P can connect directly',
      name: 'natTestDesc',
      desc: '',
      args: [],
    );
  }

  /// `NAT type and UDP connectivity`
  String get natTestDescShort {
    return Intl.message(
      'NAT type and UDP connectivity',
      name: 'natTestDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Start Detection`
  String get natStart {
    return Intl.message(
      'Start Detection',
      name: 'natStart',
      desc: '',
      args: [],
    );
  }

  /// `Detect Again`
  String get natRetest {
    return Intl.message('Detect Again', name: 'natRetest', desc: '', args: []);
  }

  /// `Result`
  String get natResult {
    return Intl.message('Result', name: 'natResult', desc: '', args: []);
  }

  /// `STUN Server`
  String get natServer {
    return Intl.message('STUN Server', name: 'natServer', desc: '', args: []);
  }

  /// `Custom Server`
  String get natServerCustom {
    return Intl.message(
      'Custom Server',
      name: 'natServerCustom',
      desc: '',
      args: [],
    );
  }

  /// `host:port, e.g. stun.example.com:3478`
  String get natServerHint {
    return Intl.message(
      'host:port, e.g. stun.example.com:3478',
      name: 'natServerHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid host:port`
  String get natServerInvalid {
    return Intl.message(
      'Enter a valid host:port',
      name: 'natServerInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Tap the button below to start`
  String get natReady {
    return Intl.message(
      'Tap the button below to start',
      name: 'natReady',
      desc: '',
      args: [],
    );
  }

  /// `Binding`
  String get natPhaseBinding {
    return Intl.message('Binding', name: 'natPhaseBinding', desc: '', args: []);
  }

  /// `Filtering`
  String get natPhaseFiltering {
    return Intl.message(
      'Filtering',
      name: 'natPhaseFiltering',
      desc: '',
      args: [],
    );
  }

  /// `Mapping`
  String get natPhaseMapping {
    return Intl.message('Mapping', name: 'natPhaseMapping', desc: '', args: []);
  }

  /// `Open Internet`
  String get natTypeOpen {
    return Intl.message(
      'Open Internet',
      name: 'natTypeOpen',
      desc: '',
      args: [],
    );
  }

  /// `Full Cone NAT`
  String get natTypeFullCone {
    return Intl.message(
      'Full Cone NAT',
      name: 'natTypeFullCone',
      desc: '',
      args: [],
    );
  }

  /// `Restricted Cone NAT`
  String get natTypeRestricted {
    return Intl.message(
      'Restricted Cone NAT',
      name: 'natTypeRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Port Restricted Cone NAT`
  String get natTypePortRestricted {
    return Intl.message(
      'Port Restricted Cone NAT',
      name: 'natTypePortRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Symmetric NAT`
  String get natTypeSymmetric {
    return Intl.message(
      'Symmetric NAT',
      name: 'natTypeSymmetric',
      desc: '',
      args: [],
    );
  }

  /// `Cone NAT`
  String get natTypeCone {
    return Intl.message('Cone NAT', name: 'natTypeCone', desc: '', args: []);
  }

  /// `UDP Blocked`
  String get natTypeBlocked {
    return Intl.message(
      'UDP Blocked',
      name: 'natTypeBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get natTypeUnknown {
    return Intl.message('Unknown', name: 'natTypeUnknown', desc: '', args: []);
  }

  /// `No NAT in between. Peers can reach you directly, which is ideal for P2P and gaming.`
  String get natDescOpen {
    return Intl.message(
      'No NAT in between. Peers can reach you directly, which is ideal for P2P and gaming.',
      name: 'natDescOpen',
      desc: '',
      args: [],
    );
  }

  /// `NAT1: any external host can reach you. Best for P2P, gaming and voice calls.`
  String get natDescFullCone {
    return Intl.message(
      'NAT1: any external host can reach you. Best for P2P, gaming and voice calls.',
      name: 'natDescFullCone',
      desc: '',
      args: [],
    );
  }

  /// `NAT2: only addresses you contacted can reply. Most P2P and games work well.`
  String get natDescRestricted {
    return Intl.message(
      'NAT2: only addresses you contacted can reply. Most P2P and games work well.',
      name: 'natDescRestricted',
      desc: '',
      args: [],
    );
  }

  /// `NAT3: only the exact address and port you contacted can reply. Some P2P or gaming may need a relay.`
  String get natDescPortRestricted {
    return Intl.message(
      'NAT3: only the exact address and port you contacted can reply. Some P2P or gaming may need a relay.',
      name: 'natDescPortRestricted',
      desc: '',
      args: [],
    );
  }

  /// `NAT4: every destination gets a different mapped port. P2P is hard and usually needs a relay.`
  String get natDescSymmetric {
    return Intl.message(
      'NAT4: every destination gets a different mapped port. P2P is hard and usually needs a relay.',
      name: 'natDescSymmetric',
      desc: '',
      args: [],
    );
  }

  /// `Most P2P and online games work fine. This server can't tell exactly which of NAT1–3 you have; try another server for a precise result.`
  String get natDescCone {
    return Intl.message(
      'Most P2P and online games work fine. This server can\'t tell exactly which of NAT1–3 you have; try another server for a precise result.',
      name: 'natDescCone',
      desc: '',
      args: [],
    );
  }

  /// `No STUN reply. UDP may be blocked by a firewall, your ISP or the outbound node.`
  String get natDescBlocked {
    return Intl.message(
      'No STUN reply. UDP may be blocked by a firewall, your ISP or the outbound node.',
      name: 'natDescBlocked',
      desc: '',
      args: [],
    );
  }

  /// `Unable to determine the NAT type.`
  String get natDescUnknown {
    return Intl.message(
      'Unable to determine the NAT type.',
      name: 'natDescUnknown',
      desc: '',
      args: [],
    );
  }

  /// `External IP`
  String get natExternalIp {
    return Intl.message(
      'External IP',
      name: 'natExternalIp',
      desc: '',
      args: [],
    );
  }

  /// `External Port`
  String get natExternalPort {
    return Intl.message(
      'External Port',
      name: 'natExternalPort',
      desc: '',
      args: [],
    );
  }

  /// `Local IP`
  String get natLocalIp {
    return Intl.message('Local IP', name: 'natLocalIp', desc: '', args: []);
  }

  /// `Mapping`
  String get natMapping {
    return Intl.message('Mapping', name: 'natMapping', desc: '', args: []);
  }

  /// `Filtering`
  String get natFiltering {
    return Intl.message('Filtering', name: 'natFiltering', desc: '', args: []);
  }

  /// `Port Preservation`
  String get natPortPreserve {
    return Intl.message(
      'Port Preservation',
      name: 'natPortPreserve',
      desc: '',
      args: [],
    );
  }

  /// `Endpoint-independent`
  String get natMappingIndependent {
    return Intl.message(
      'Endpoint-independent',
      name: 'natMappingIndependent',
      desc: '',
      args: [],
    );
  }

  /// `Address-dependent`
  String get natMappingAddress {
    return Intl.message(
      'Address-dependent',
      name: 'natMappingAddress',
      desc: '',
      args: [],
    );
  }

  /// `Address and port-dependent`
  String get natMappingAddressPort {
    return Intl.message(
      'Address and port-dependent',
      name: 'natMappingAddressPort',
      desc: '',
      args: [],
    );
  }

  /// `Destination-dependent`
  String get natMappingDependent {
    return Intl.message(
      'Destination-dependent',
      name: 'natMappingDependent',
      desc: '',
      args: [],
    );
  }

  /// `Preserved`
  String get natPreserved {
    return Intl.message('Preserved', name: 'natPreserved', desc: '', args: []);
  }

  /// `Randomized`
  String get natRandomized {
    return Intl.message(
      'Randomized',
      name: 'natRandomized',
      desc: '',
      args: [],
    );
  }

  /// `Through a proxy, the result reflects the outbound node side NAT, not your local network.`
  String get natProxyTip {
    return Intl.message(
      'Through a proxy, the result reflects the outbound node side NAT, not your local network.',
      name: 'natProxyTip',
      desc: '',
      args: [],
    );
  }

  /// `The selected outbound does not support UDP`
  String get natErrorUnsupported {
    return Intl.message(
      'The selected outbound does not support UDP',
      name: 'natErrorUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Unable to reach the STUN server`
  String get natErrorUnavailable {
    return Intl.message(
      'Unable to reach the STUN server',
      name: 'natErrorUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Copy Result`
  String get natCopyResult {
    return Intl.message(
      'Copy Result',
      name: 'natCopyResult',
      desc: '',
      args: [],
    );
  }

  /// `NAT Type`
  String get natType {
    return Intl.message('NAT Type', name: 'natType', desc: '', args: []);
  }

  /// `Measure download, upload and latency`
  String get toolSpeedTestDesc {
    return Intl.message(
      'Measure download, upload and latency',
      name: 'toolSpeedTestDesc',
      desc: '',
      args: [],
    );
  }

  /// `Download, upload, latency`
  String get toolSpeedTestDescShort {
    return Intl.message(
      'Download, upload, latency',
      name: 'toolSpeedTestDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Route Trace`
  String get routeTrace {
    return Intl.message('Route Trace', name: 'routeTrace', desc: '', args: []);
  }

  /// `Trace a domain through the app: how it resolves, which rule it hits, and whether it ends up proxied or direct`
  String get routeTraceDesc {
    return Intl.message(
      'Trace a domain through the app: how it resolves, which rule it hits, and whether it ends up proxied or direct',
      name: 'routeTraceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Trace how a domain resolves and routes`
  String get routeTraceDescShort {
    return Intl.message(
      'Trace how a domain resolves and routes',
      name: 'routeTraceDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Domain, IP or URL`
  String get routeTraceHint {
    return Intl.message(
      'Domain, IP or URL',
      name: 'routeTraceHint',
      desc: '',
      args: [],
    );
  }

  /// `Proxy is not running, route trace is unavailable`
  String get routeTraceStopped {
    return Intl.message(
      'Proxy is not running, route trace is unavailable',
      name: 'routeTraceStopped',
      desc: '',
      args: [],
    );
  }

  /// `Target`
  String get routeTraceInput {
    return Intl.message('Target', name: 'routeTraceInput', desc: '', args: []);
  }

  /// `DNS Resolution`
  String get routeTraceDns {
    return Intl.message(
      'DNS Resolution',
      name: 'routeTraceDns',
      desc: '',
      args: [],
    );
  }

  /// `Hosts hit: {ips}`
  String routeTraceHostsHit(Object ips) {
    return Intl.message(
      'Hosts hit: $ips',
      name: 'routeTraceHostsHit',
      desc: '',
      args: [ips],
    );
  }

  /// `Resolved by rule #{index} · {time} ms`
  String routeTraceDnsBy(Object index, Object time) {
    return Intl.message(
      'Resolved by rule #$index · $time ms',
      name: 'routeTraceDnsBy',
      desc: '',
      args: [index, time],
    );
  }

  /// `No IP resolution was needed while matching`
  String get routeTraceDnsSkipped {
    return Intl.message(
      'No IP resolution was needed while matching',
      name: 'routeTraceDnsSkipped',
      desc: '',
      args: [],
    );
  }

  /// `The target is an IP, no resolution needed`
  String get routeTraceDnsIp {
    return Intl.message(
      'The target is an IP, no resolution needed',
      name: 'routeTraceDnsIp',
      desc: '',
      args: [],
    );
  }

  /// `Rule Matching`
  String get routeTraceRules {
    return Intl.message(
      'Rule Matching',
      name: 'routeTraceRules',
      desc: '',
      args: [],
    );
  }

  /// `{total} rules, matched #{index}`
  String routeTraceRulesSummary(Object total, Object index) {
    return Intl.message(
      '$total rules, matched #$index',
      name: 'routeTraceRulesSummary',
      desc: '',
      args: [total, index],
    );
  }

  /// `{total} rules`
  String routeTraceRulesTotal(Object total) {
    return Intl.message(
      '$total rules',
      name: 'routeTraceRulesTotal',
      desc: '',
      args: [total],
    );
  }

  /// `No rule matched, using DIRECT`
  String get routeTraceNoMatch {
    return Intl.message(
      'No rule matched, using DIRECT',
      name: 'routeTraceNoMatch',
      desc: '',
      args: [],
    );
  }

  /// `Global mode: all traffic uses GLOBAL`
  String get routeTraceModeGlobal {
    return Intl.message(
      'Global mode: all traffic uses GLOBAL',
      name: 'routeTraceModeGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Direct mode: all traffic goes direct`
  String get routeTraceModeDirect {
    return Intl.message(
      'Direct mode: all traffic goes direct',
      name: 'routeTraceModeDirect',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Chain`
  String get routeTraceChain {
    return Intl.message(
      'Proxy Chain',
      name: 'routeTraceChain',
      desc: '',
      args: [],
    );
  }

  /// `Final Outbound`
  String get routeTraceFinal {
    return Intl.message(
      'Final Outbound',
      name: 'routeTraceFinal',
      desc: '',
      args: [],
    );
  }

  /// `View checked rules`
  String get routeTraceViewRules {
    return Intl.message(
      'View checked rules',
      name: 'routeTraceViewRules',
      desc: '',
      args: [],
    );
  }

  /// `Checked Rules`
  String get routeTraceCheckedRules {
    return Intl.message(
      'Checked Rules',
      name: 'routeTraceCheckedRules',
      desc: '',
      args: [],
    );
  }

  /// `Skipped by PASS`
  String get routeTraceSkipPass {
    return Intl.message(
      'Skipped by PASS',
      name: 'routeTraceSkipPass',
      desc: '',
      args: [],
    );
  }

  /// `Skipped, no UDP support`
  String get routeTraceSkipUdp {
    return Intl.message(
      'Skipped, no UDP support',
      name: 'routeTraceSkipUdp',
      desc: '',
      args: [],
    );
  }

  /// `Skipped, target not found`
  String get routeTraceSkipMissing {
    return Intl.message(
      'Skipped, target not found',
      name: 'routeTraceSkipMissing',
      desc: '',
      args: [],
    );
  }

  /// `Triggered DNS`
  String get routeTraceTrigger {
    return Intl.message(
      'Triggered DNS',
      name: 'routeTraceTrigger',
      desc: '',
      args: [],
    );
  }

  /// `This outbound does not support UDP`
  String get routeTraceUdpUnsupported {
    return Intl.message(
      'This outbound does not support UDP',
      name: 'routeTraceUdpUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Only the first 3000 rules are shown`
  String get routeTraceTruncated {
    return Intl.message(
      'Only the first 3000 rules are shown',
      name: 'routeTraceTruncated',
      desc: '',
      args: [],
    );
  }

  /// `IP Lookup`
  String get ipLookup {
    return Intl.message('IP Lookup', name: 'ipLookup', desc: '', args: []);
  }

  /// `See which city and provider your current exit IP belongs to, or look up any IP or domain`
  String get ipLookupDesc {
    return Intl.message(
      'See which city and provider your current exit IP belongs to, or look up any IP or domain',
      name: 'ipLookupDesc',
      desc: '',
      args: [],
    );
  }

  /// `Locate your exit IP or any address`
  String get ipLookupDescShort {
    return Intl.message(
      'Locate your exit IP or any address',
      name: 'ipLookupDescShort',
      desc: '',
      args: [],
    );
  }

  /// `IP or domain`
  String get ipLookupHint {
    return Intl.message(
      'IP or domain',
      name: 'ipLookupHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid IP or domain`
  String get ipLookupInvalid {
    return Intl.message(
      'Enter a valid IP or domain',
      name: 'ipLookupInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Unable to resolve this domain`
  String get ipLookupResolveFailed {
    return Intl.message(
      'Unable to resolve this domain',
      name: 'ipLookupResolveFailed',
      desc: '',
      args: [],
    );
  }

  /// `Query failed. Check your network and try again.`
  String get ipQueryFailed {
    return Intl.message(
      'Query failed. Check your network and try again.',
      name: 'ipQueryFailed',
      desc: '',
      args: [],
    );
  }

  /// `The risk result could not be read. Please try again later.`
  String get ipRiskParseFailed {
    return Intl.message(
      'The risk result could not be read. Please try again later.',
      name: 'ipRiskParseFailed',
      desc: '',
      args: [],
    );
  }

  /// `My IP`
  String get ipLookupMine {
    return Intl.message('My IP', name: 'ipLookupMine', desc: '', args: []);
  }

  /// `Default Node IP`
  String get ipLookupProxyExit {
    return Intl.message(
      'Default Node IP',
      name: 'ipLookupProxyExit',
      desc: '',
      args: [],
    );
  }

  /// `Domestic Local IP`
  String get ipLookupDomesticExit {
    return Intl.message(
      'Domestic Local IP',
      name: 'ipLookupDomesticExit',
      desc: '',
      args: [],
    );
  }

  /// `Local Network`
  String get ipLookupLocal {
    return Intl.message(
      'Local Network',
      name: 'ipLookupLocal',
      desc: '',
      args: [],
    );
  }

  /// `Results`
  String get ipLookupResult {
    return Intl.message('Results', name: 'ipLookupResult', desc: '', args: []);
  }

  /// `MRS Lookup`
  String get mrsLookup {
    return Intl.message('MRS Lookup', name: 'mrsLookup', desc: '', args: []);
  }

  /// `Enter a domain or IP to see which routing rule sets cover it — and why a site goes via proxy or direct`
  String get mrsLookupDesc {
    return Intl.message(
      'Enter a domain or IP to see which routing rule sets cover it — and why a site goes via proxy or direct',
      name: 'mrsLookupDesc',
      desc: '',
      args: [],
    );
  }

  /// `See which rule sets cover a domain`
  String get mrsLookupDescShort {
    return Intl.message(
      'See which rule sets cover a domain',
      name: 'mrsLookupDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Domain or IP`
  String get mrsLookupHint {
    return Intl.message(
      'Domain or IP',
      name: 'mrsLookupHint',
      desc: '',
      args: [],
    );
  }

  /// `Failed to load the bundled rule sets. Restart the app and try again.`
  String get mrsPrepareFailed {
    return Intl.message(
      'Failed to load the bundled rule sets. Restart the app and try again.',
      name: 'mrsPrepareFailed',
      desc: '',
      args: [],
    );
  }

  /// `Bundled BundleMRS not found`
  String get mrsMissing {
    return Intl.message(
      'Bundled BundleMRS not found',
      name: 'mrsMissing',
      desc: '',
      args: [],
    );
  }

  /// `No rule set matched`
  String get mrsNoMatch {
    return Intl.message(
      'No rule set matched',
      name: 'mrsNoMatch',
      desc: '',
      args: [],
    );
  }

  /// `In use`
  String get mrsReferenced {
    return Intl.message('In use', name: 'mrsReferenced', desc: '', args: []);
  }

  /// `{count} entries`
  String mrsRules(Object count) {
    return Intl.message(
      '$count entries',
      name: 'mrsRules',
      desc: '',
      args: [count],
    );
  }

  /// `via {ip}`
  String mrsVia(Object ip) {
    return Intl.message('via $ip', name: 'mrsVia', desc: '', args: [ip]);
  }

  /// `Tap action`
  String get mrsTapAction {
    return Intl.message('Tap action', name: 'mrsTapAction', desc: '', args: []);
  }

  /// `View rules`
  String get mrsViewRules {
    return Intl.message('View rules', name: 'mrsViewRules', desc: '', args: []);
  }

  /// `Copy URL`
  String get mrsCopyUrl {
    return Intl.message('Copy URL', name: 'mrsCopyUrl', desc: '', args: []);
  }

  /// `Resolve domains with DNS rules`
  String get mrsResolveDns {
    return Intl.message(
      'Resolve domains with DNS rules',
      name: 'mrsResolveDns',
      desc: '',
      args: [],
    );
  }

  /// `When on, domains are resolved to IPs with the current DNS config and the IPs are matched too`
  String get mrsResolveDnsDesc {
    return Intl.message(
      'When on, domains are resolved to IPs with the current DNS config and the IPs are matched too',
      name: 'mrsResolveDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS Lookup`
  String get dnsQuery {
    return Intl.message('DNS Lookup', name: 'dnsQuery', desc: '', args: []);
  }

  /// `Find which IP a domain really resolves to and compare DNS servers to spot pollution`
  String get dnsQueryDesc {
    return Intl.message(
      'Find which IP a domain really resolves to and compare DNS servers to spot pollution',
      name: 'dnsQueryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Resolve a domain and compare DNS`
  String get dnsQueryDescShort {
    return Intl.message(
      'Resolve a domain and compare DNS',
      name: 'dnsQueryDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Add your own routing rule, all on one page`
  String get toolAddRuleDesc {
    return Intl.message(
      'Add your own routing rule, all on one page',
      name: 'toolAddRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add a routing rule`
  String get toolAddRuleDescShort {
    return Intl.message(
      'Add a routing rule',
      name: 'toolAddRuleDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Which rule a domain hits, and its exit`
  String get toolRuleMatchDesc {
    return Intl.message(
      'Which rule a domain hits, and its exit',
      name: 'toolRuleMatchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rule and exit for a domain`
  String get toolRuleMatchDescShort {
    return Intl.message(
      'Rule and exit for a domain',
      name: 'toolRuleMatchDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get dnsQueryHint {
    return Intl.message('Domain', name: 'dnsQueryHint', desc: '', args: []);
  }

  /// `System DNS`
  String get dnsQuerySystem {
    return Intl.message(
      'System DNS',
      name: 'dnsQuerySystem',
      desc: '',
      args: [],
    );
  }

  /// `DNS Server`
  String get dnsQueryServer {
    return Intl.message(
      'DNS Server',
      name: 'dnsQueryServer',
      desc: '',
      args: [],
    );
  }

  /// `e.g. 1.1.1.1, https://cloudflare-dns.com/dns-query`
  String get dnsQueryServerHint {
    return Intl.message(
      'e.g. 1.1.1.1, https://cloudflare-dns.com/dns-query',
      name: 'dnsQueryServerHint',
      desc: '',
      args: [],
    );
  }

  /// `Invalid DNS server`
  String get dnsQueryServerInvalid {
    return Intl.message(
      'Invalid DNS server',
      name: 'dnsQueryServerInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Compare`
  String get dnsQueryCompare {
    return Intl.message('Compare', name: 'dnsQueryCompare', desc: '', args: []);
  }

  /// `Resolve with rules, system DNS and the chosen server side by side to spot pollution or routing differences`
  String get dnsQueryCompareDesc {
    return Intl.message(
      'Resolve with rules, system DNS and the chosen server side by side to spot pollution or routing differences',
      name: 'dnsQueryCompareDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy is not running, "Follow Rules" is unavailable`
  String get dnsQueryStopped {
    return Intl.message(
      'Proxy is not running, "Follow Rules" is unavailable',
      name: 'dnsQueryStopped',
      desc: '',
      args: [],
    );
  }

  /// `No records`
  String get dnsQueryNoRecords {
    return Intl.message(
      'No records',
      name: 'dnsQueryNoRecords',
      desc: '',
      args: [],
    );
  }

  /// `Fake-IP · {reason}: will return a virtual address from {range}`
  String dnsQueryFakeIpOn(Object reason, Object range) {
    return Intl.message(
      'Fake-IP · $reason: will return a virtual address from $range',
      name: 'dnsQueryFakeIpOn',
      desc: '',
      args: [reason, range],
    );
  }

  /// `Fake-IP · {reason}: will return the real IP`
  String dnsQueryFakeIpOff(Object reason) {
    return Intl.message(
      'Fake-IP · $reason: will return the real IP',
      name: 'dnsQueryFakeIpOff',
      desc: '',
      args: [reason],
    );
  }

  /// `not in blacklist`
  String get dnsQueryFilterBlackMiss {
    return Intl.message(
      'not in blacklist',
      name: 'dnsQueryFilterBlackMiss',
      desc: '',
      args: [],
    );
  }

  /// `in blacklist`
  String get dnsQueryFilterBlackHit {
    return Intl.message(
      'in blacklist',
      name: 'dnsQueryFilterBlackHit',
      desc: '',
      args: [],
    );
  }

  /// `in whitelist`
  String get dnsQueryFilterWhiteHit {
    return Intl.message(
      'in whitelist',
      name: 'dnsQueryFilterWhiteHit',
      desc: '',
      args: [],
    );
  }

  /// `not in whitelist`
  String get dnsQueryFilterWhiteMiss {
    return Intl.message(
      'not in whitelist',
      name: 'dnsQueryFilterWhiteMiss',
      desc: '',
      args: [],
    );
  }

  /// `rule says fake-ip`
  String get dnsQueryFilterRuleFake {
    return Intl.message(
      'rule says fake-ip',
      name: 'dnsQueryFilterRuleFake',
      desc: '',
      args: [],
    );
  }

  /// `rule says real-ip`
  String get dnsQueryFilterRuleReal {
    return Intl.message(
      'rule says real-ip',
      name: 'dnsQueryFilterRuleReal',
      desc: '',
      args: [],
    );
  }

  /// `Redir-Host: will return the real IP, domain restored on connect`
  String get dnsQueryRedirHost {
    return Intl.message(
      'Redir-Host: will return the real IP, domain restored on connect',
      name: 'dnsQueryRedirHost',
      desc: '',
      args: [],
    );
  }

  /// `Normal: will return the real IP, rules match by IP`
  String get dnsQueryNormalMode {
    return Intl.message(
      'Normal: will return the real IP, rules match by IP',
      name: 'dnsQueryNormalMode',
      desc: '',
      args: [],
    );
  }

  /// `Matched Hosts: will return {ips}`
  String dnsQueryHostsHit(Object ips) {
    return Intl.message(
      'Matched Hosts: will return $ips',
      name: 'dnsQueryHostsHit',
      desc: '',
      args: [ips],
    );
  }

  /// `Final outbound "{outbound}", the node resolves the domain`
  String dnsQueryViaProxy(Object outbound) {
    return Intl.message(
      'Final outbound "$outbound", the node resolves the domain',
      name: 'dnsQueryViaProxy',
      desc: '',
      args: [outbound],
    );
  }

  /// `Final outbound "{outbound}", the node resolves the domain; Hosts not applied`
  String dnsQueryViaProxyHosts(Object outbound) {
    return Intl.message(
      'Final outbound "$outbound", the node resolves the domain; Hosts not applied',
      name: 'dnsQueryViaProxyHosts',
      desc: '',
      args: [outbound],
    );
  }

  /// `Final outbound DIRECT, resolved locally by the core and connected directly`
  String get dnsQueryViaDirect {
    return Intl.message(
      'Final outbound DIRECT, resolved locally by the core and connected directly',
      name: 'dnsQueryViaDirect',
      desc: '',
      args: [],
    );
  }

  /// `Final outbound DIRECT, connects to the Hosts address`
  String get dnsQueryViaDirectHosts {
    return Intl.message(
      'Final outbound DIRECT, connects to the Hosts address',
      name: 'dnsQueryViaDirectHosts',
      desc: '',
      args: [],
    );
  }

  /// `Rejected by rules`
  String get dnsQueryViaReject {
    return Intl.message(
      'Rejected by rules',
      name: 'dnsQueryViaReject',
      desc: '',
      args: [],
    );
  }

  /// `Age Encrypt / Decrypt`
  String get ageTool {
    return Intl.message(
      'Age Encrypt / Decrypt',
      name: 'ageTool',
      desc: '',
      args: [],
    );
  }

  /// `Generate Age keys, encrypt text or configs for a chosen recipient, and decrypt what you receive`
  String get ageToolDesc {
    return Intl.message(
      'Generate Age keys, encrypt text or configs for a chosen recipient, and decrypt what you receive',
      name: 'ageToolDesc',
      desc: '',
      args: [],
    );
  }

  /// `Keys to encrypt text and configs`
  String get ageToolDescShort {
    return Intl.message(
      'Keys to encrypt text and configs',
      name: 'ageToolDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Keys`
  String get ageTabKeys {
    return Intl.message('Keys', name: 'ageTabKeys', desc: '', args: []);
  }

  /// `Key type`
  String get ageKeyType {
    return Intl.message('Key type', name: 'ageKeyType', desc: '', args: []);
  }

  /// `Post-quantum hybrid key. Stronger, but the public key is much longer and requires age v1.3 or later.`
  String get ageKeyHybridTip {
    return Intl.message(
      'Post-quantum hybrid key. Stronger, but the public key is much longer and requires age v1.3 or later.',
      name: 'ageKeyHybridTip',
      desc: '',
      args: [],
    );
  }

  /// `Encrypt`
  String get ageTabEncrypt {
    return Intl.message('Encrypt', name: 'ageTabEncrypt', desc: '', args: []);
  }

  /// `Decrypt`
  String get ageTabDecrypt {
    return Intl.message('Decrypt', name: 'ageTabDecrypt', desc: '', args: []);
  }

  /// `New Key Pair`
  String get ageGenerateKeyPair {
    return Intl.message(
      'New Key Pair',
      name: 'ageGenerateKeyPair',
      desc: '',
      args: [],
    );
  }

  /// `Use to Encrypt`
  String get ageUseForEncrypt {
    return Intl.message(
      'Use to Encrypt',
      name: 'ageUseForEncrypt',
      desc: '',
      args: [],
    );
  }

  /// `Plain Text`
  String get agePlainText {
    return Intl.message('Plain Text', name: 'agePlainText', desc: '', args: []);
  }

  /// `Cipher Text (-----BEGIN AGE ENCRYPTED FILE-----)`
  String get ageCipherText {
    return Intl.message(
      'Cipher Text (-----BEGIN AGE ENCRYPTED FILE-----)',
      name: 'ageCipherText',
      desc: '',
      args: [],
    );
  }

  /// `Recipient Public Keys`
  String get ageRecipients {
    return Intl.message(
      'Recipient Public Keys',
      name: 'ageRecipients',
      desc: '',
      args: [],
    );
  }

  /// `One age1… key per line, multiple allowed`
  String get ageRecipientsHint {
    return Intl.message(
      'One age1… key per line, multiple allowed',
      name: 'ageRecipientsHint',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one recipient public key`
  String get ageRecipientRequired {
    return Intl.message(
      'Add at least one recipient public key',
      name: 'ageRecipientRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter content or choose a file`
  String get ageInputRequired {
    return Intl.message(
      'Enter content or choose a file',
      name: 'ageInputRequired',
      desc: '',
      args: [],
    );
  }

  /// `Result`
  String get ageOutput {
    return Intl.message('Result', name: 'ageOutput', desc: '', args: []);
  }

  /// `Encryption failed. Check that each recipient public key is complete and valid, then try again.`
  String get ageEncryptFailed {
    return Intl.message(
      'Encryption failed. Check that each recipient public key is complete and valid, then try again.',
      name: 'ageEncryptFailed',
      desc: '',
      args: [],
    );
  }

  /// `Decryption failed. Check that the secret key matches this data and is complete, then try again.`
  String get ageDecryptFailed {
    return Intl.message(
      'Decryption failed. Check that the secret key matches this data and is complete, then try again.',
      name: 'ageDecryptFailed',
      desc: '',
      args: [],
    );
  }

  /// `Content is not Age encrypted`
  String get ageNotEncrypted {
    return Intl.message(
      'Content is not Age encrypted',
      name: 'ageNotEncrypted',
      desc: '',
      args: [],
    );
  }

  /// `File too large (8 MB max)`
  String get ageFileTooLarge {
    return Intl.message(
      'File too large (8 MB max)',
      name: 'ageFileTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Use Current Profile Key`
  String get ageUseProfileKey {
    return Intl.message(
      'Use Current Profile Key',
      name: 'ageUseProfileKey',
      desc: '',
      args: [],
    );
  }

  /// `Everything runs locally. Private keys are never stored or uploaded.`
  String get ageToolTip {
    return Intl.message(
      'Everything runs locally. Private keys are never stored or uploaded.',
      name: 'ageToolTip',
      desc: '',
      args: [],
    );
  }

  /// `Clear history`
  String get toolHistoryClear {
    return Intl.message(
      'Clear history',
      name: 'toolHistoryClear',
      desc: '',
      args: [],
    );
  }

  /// `Choose what to test`
  String get mediaBatchScope {
    return Intl.message(
      'Choose what to test',
      name: 'mediaBatchScope',
      desc: '',
      args: [],
    );
  }

  /// `All nodes`
  String get mediaBatchAll {
    return Intl.message('All nodes', name: 'mediaBatchAll', desc: '', args: []);
  }

  /// `Every node, excluding DIRECT`
  String get mediaBatchAllDesc {
    return Intl.message(
      'Every node, excluding DIRECT',
      name: 'mediaBatchAllDesc',
      desc: '',
      args: [],
    );
  }

  /// `Test`
  String get mediaBatchGroup {
    return Intl.message('Test', name: 'mediaBatchGroup', desc: '', args: []);
  }

  /// `Drag the handle on a card to rearrange`
  String get toolboxEditTip {
    return Intl.message(
      'Drag the handle on a card to rearrange',
      name: 'toolboxEditTip',
      desc: '',
      args: [],
    );
  }

  /// `Drag the handle to rearrange`
  String get toolboxEditTipDesktop {
    return Intl.message(
      'Drag the handle to rearrange',
      name: 'toolboxEditTipDesktop',
      desc: '',
      args: [],
    );
  }

  /// `Drag to rearrange`
  String get toolboxEditTipTv {
    return Intl.message(
      'Drag to rearrange',
      name: 'toolboxEditTipTv',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get dashboardTotal {
    return Intl.message('Total', name: 'dashboardTotal', desc: '', args: []);
  }

  /// `Avg {value}`
  String dashboardAverage(Object value) {
    return Intl.message(
      'Avg $value',
      name: 'dashboardAverage',
      desc: '',
      args: [value],
    );
  }

  /// `iPerf3 Tool`
  String get iperfTest {
    return Intl.message('iPerf3 Tool', name: 'iperfTest', desc: '', args: []);
  }

  /// `Measure the real speed between two devices, e.g. phone and PC on your LAN (iperf3 compatible)`
  String get iperfTestDesc {
    return Intl.message(
      'Measure the real speed between two devices, e.g. phone and PC on your LAN (iperf3 compatible)',
      name: 'iperfTestDesc',
      desc: '',
      args: [],
    );
  }

  /// `Real speed between two devices`
  String get iperfTestDescShort {
    return Intl.message(
      'Real speed between two devices',
      name: 'iperfTestDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get iperfServer {
    return Intl.message('Server', name: 'iperfServer', desc: '', args: []);
  }

  /// `Client`
  String get iperfClient {
    return Intl.message('Client', name: 'iperfClient', desc: '', args: []);
  }

  /// `Start server`
  String get iperfServerStart {
    return Intl.message(
      'Start server',
      name: 'iperfServerStart',
      desc: '',
      args: [],
    );
  }

  /// `Stop server`
  String get iperfServerStop {
    return Intl.message(
      'Stop server',
      name: 'iperfServerStop',
      desc: '',
      args: [],
    );
  }

  /// `Server is not running`
  String get iperfServerOff {
    return Intl.message(
      'Server is not running',
      name: 'iperfServerOff',
      desc: '',
      args: [],
    );
  }

  /// `Listening on port {port}`
  String iperfServerListening(Object port) {
    return Intl.message(
      'Listening on port $port',
      name: 'iperfServerListening',
      desc: '',
      args: [port],
    );
  }

  /// `Once started, other devices can scan the QR code or enter this device's address to connect`
  String get iperfServerOffHint {
    return Intl.message(
      'Once started, other devices can scan the QR code or enter this device\'s address to connect',
      name: 'iperfServerOffHint',
      desc: '',
      args: [],
    );
  }

  /// `Scan with Angela Mihomo on another device to connect in one tap`
  String get iperfScanHint {
    return Intl.message(
      'Scan with Angela Mihomo on another device to connect in one tap',
      name: 'iperfScanHint',
      desc: '',
      args: [],
    );
  }

  /// `This device`
  String get iperfAddresses {
    return Intl.message(
      'This device',
      name: 'iperfAddresses',
      desc: '',
      args: [],
    );
  }

  /// `iperf3 commands`
  String get iperfCommands {
    return Intl.message(
      'iperf3 commands',
      name: 'iperfCommands',
      desc: '',
      args: [],
    );
  }

  /// `No LAN address found. Make sure Wi-Fi or Ethernet is connected`
  String get iperfNoAddress {
    return Intl.message(
      'No LAN address found. Make sure Wi-Fi or Ethernet is connected',
      name: 'iperfNoAddress',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get iperfPort {
    return Intl.message('Port', name: 'iperfPort', desc: '', args: []);
  }

  /// `Enter a port between 1 and 65535`
  String get iperfPortInvalid {
    return Intl.message(
      'Enter a port between 1 and 65535',
      name: 'iperfPortInvalid',
      desc: '',
      args: [],
    );
  }

  /// `The server only runs while this page is open and stops when you leave. The screen stays on while it runs.`
  String get iperfServerTip {
    return Intl.message(
      'The server only runs while this page is open and stops when you leave. The screen stays on while it runs.',
      name: 'iperfServerTip',
      desc: '',
      args: [],
    );
  }

  /// `If other devices can't connect, allow incoming connections for the AngelaMihomo core in your system firewall.`
  String get iperfFirewallTip {
    return Intl.message(
      'If other devices can\'t connect, allow incoming connections for the AngelaMihomo core in your system firewall.',
      name: 'iperfFirewallTip',
      desc: '',
      args: [],
    );
  }

  /// `The UDP port is in use, so only TCP tests are available.`
  String get iperfUdpUnavailable {
    return Intl.message(
      'The UDP port is in use, so only TCP tests are available.',
      name: 'iperfUdpUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Server address, e.g. 192.168.1.5`
  String get iperfAddressHint {
    return Intl.message(
      'Server address, e.g. 192.168.1.5',
      name: 'iperfAddressHint',
      desc: '',
      args: [],
    );
  }

  /// `Scan to connect`
  String get iperfScan {
    return Intl.message(
      'Scan to connect',
      name: 'iperfScan',
      desc: '',
      args: [],
    );
  }

  /// `Scanned: {name}`
  String iperfScanned(Object name) {
    return Intl.message(
      'Scanned: $name',
      name: 'iperfScanned',
      desc: '',
      args: [name],
    );
  }

  /// `This isn't an iPerf3 connection QR code`
  String get iperfScanInvalid {
    return Intl.message(
      'This isn\'t an iPerf3 connection QR code',
      name: 'iperfScanInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Enter a server address`
  String get iperfAddressRequired {
    return Intl.message(
      'Enter a server address',
      name: 'iperfAddressRequired',
      desc: '',
      args: [],
    );
  }

  /// `Protocol`
  String get iperfProtocol {
    return Intl.message('Protocol', name: 'iperfProtocol', desc: '', args: []);
  }

  /// `Direction`
  String get iperfDirection {
    return Intl.message(
      'Direction',
      name: 'iperfDirection',
      desc: '',
      args: [],
    );
  }

  /// `Streams`
  String get iperfParallel {
    return Intl.message('Streams', name: 'iperfParallel', desc: '', args: []);
  }

  /// `Duration`
  String get iperfDuration {
    return Intl.message('Duration', name: 'iperfDuration', desc: '', args: []);
  }

  /// `Send rate`
  String get iperfBandwidth {
    return Intl.message(
      'Send rate',
      name: 'iperfBandwidth',
      desc: '',
      args: [],
    );
  }

  /// `Both`
  String get iperfBidir {
    return Intl.message('Both', name: 'iperfBidir', desc: '', args: []);
  }

  /// `Receive`
  String get iperfReceive {
    return Intl.message('Receive', name: 'iperfReceive', desc: '', args: []);
  }

  /// `Send`
  String get iperfSend {
    return Intl.message('Send', name: 'iperfSend', desc: '', args: []);
  }

  /// `Start test`
  String get iperfStart {
    return Intl.message('Start test', name: 'iperfStart', desc: '', args: []);
  }

  /// `Test again`
  String get iperfRetest {
    return Intl.message('Test again', name: 'iperfRetest', desc: '', args: []);
  }

  /// `Enter a server address or scan a QR code to start`
  String get iperfReady {
    return Intl.message(
      'Enter a server address or scan a QR code to start',
      name: 'iperfReady',
      desc: '',
      args: [],
    );
  }

  /// `Connecting…`
  String get iperfConnecting {
    return Intl.message(
      'Connecting…',
      name: 'iperfConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Testing`
  String get iperfRunning {
    return Intl.message('Testing', name: 'iperfRunning', desc: '', args: []);
  }

  /// `Test complete`
  String get iperfDone {
    return Intl.message('Test complete', name: 'iperfDone', desc: '', args: []);
  }

  /// `Waiting for a client`
  String get iperfWaiting {
    return Intl.message(
      'Waiting for a client',
      name: 'iperfWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Throughput`
  String get iperfThroughput {
    return Intl.message(
      'Throughput',
      name: 'iperfThroughput',
      desc: '',
      args: [],
    );
  }

  /// `Retransmits`
  String get iperfRetransmits {
    return Intl.message(
      'Retransmits',
      name: 'iperfRetransmits',
      desc: '',
      args: [],
    );
  }

  /// `RTT`
  String get iperfRtt {
    return Intl.message('RTT', name: 'iperfRtt', desc: '', args: []);
  }

  /// `Enter a whole number from {min} to {max}`
  String numberRangeInvalid(Object min, Object max) {
    return Intl.message(
      'Enter a whole number from $min to $max',
      name: 'numberRangeInvalid',
      desc: '',
      args: [min, max],
    );
  }

  /// `Local Ping`
  String get localPing {
    return Intl.message('Local Ping', name: 'localPing', desc: '', args: []);
  }

  /// `Without the proxy, test whether an address answers, its latency and packet loss`
  String get localPingDesc {
    return Intl.message(
      'Without the proxy, test whether an address answers, its latency and packet loss',
      name: 'localPingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Direct latency and packet loss`
  String get localPingDescShort {
    return Intl.message(
      'Direct latency and packet loss',
      name: 'localPingDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Domain or IP address`
  String get localPingTargetHint {
    return Intl.message(
      'Domain or IP address',
      name: 'localPingTargetHint',
      desc: '',
      args: [],
    );
  }

  /// `Gateway`
  String get localPingGateway {
    return Intl.message(
      'Gateway',
      name: 'localPingGateway',
      desc: '',
      args: [],
    );
  }

  /// `Count`
  String get localPingCount {
    return Intl.message('Count', name: 'localPingCount', desc: '', args: []);
  }

  /// `Packet size`
  String get localPingSize {
    return Intl.message(
      'Packet size',
      name: 'localPingSize',
      desc: '',
      args: [],
    );
  }

  /// `Choose a target to start`
  String get localPingReady {
    return Intl.message(
      'Choose a target to start',
      name: 'localPingReady',
      desc: '',
      args: [],
    );
  }

  /// `Resolving`
  String get localPingResolving {
    return Intl.message(
      'Resolving',
      name: 'localPingResolving',
      desc: '',
      args: [],
    );
  }

  /// `Pinging`
  String get localPingRunning {
    return Intl.message(
      'Pinging',
      name: 'localPingRunning',
      desc: '',
      args: [],
    );
  }

  /// `Ping finished`
  String get localPingDone {
    return Intl.message(
      'Ping finished',
      name: 'localPingDone',
      desc: '',
      args: [],
    );
  }

  /// `Ping result`
  String get localPingResult {
    return Intl.message(
      'Ping result',
      name: 'localPingResult',
      desc: '',
      args: [],
    );
  }

  /// `Start ping`
  String get localPingStart {
    return Intl.message(
      'Start ping',
      name: 'localPingStart',
      desc: '',
      args: [],
    );
  }

  /// `Sent`
  String get localPingSent {
    return Intl.message('Sent', name: 'localPingSent', desc: '', args: []);
  }

  /// `Received`
  String get localPingReceived {
    return Intl.message(
      'Received',
      name: 'localPingReceived',
      desc: '',
      args: [],
    );
  }

  /// `Average`
  String get localPingAverage {
    return Intl.message(
      'Average',
      name: 'localPingAverage',
      desc: '',
      args: [],
    );
  }

  /// `Min`
  String get localPingMin {
    return Intl.message('Min', name: 'localPingMin', desc: '', args: []);
  }

  /// `Max`
  String get localPingMax {
    return Intl.message('Max', name: 'localPingMax', desc: '', args: []);
  }

  /// `From {address}`
  String localPingFrom(Object address) {
    return Intl.message(
      'From $address',
      name: 'localPingFrom',
      desc: '',
      args: [address],
    );
  }

  /// `{count} bytes`
  String localPingBytes(Object count) {
    return Intl.message(
      '$count bytes',
      name: 'localPingBytes',
      desc: '',
      args: [count],
    );
  }

  /// `Request timed out`
  String get localPingTimeout {
    return Intl.message(
      'Request timed out',
      name: 'localPingTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Port closed`
  String get localPingClosed {
    return Intl.message(
      'Port closed',
      name: 'localPingClosed',
      desc: '',
      args: [],
    );
  }

  /// `Destination unreachable`
  String get localPingUnreachable {
    return Intl.message(
      'Destination unreachable',
      name: 'localPingUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Could not send the ping. Check the network connection, then try again.`
  String get localPingFailed {
    return Intl.message(
      'Could not send the ping. Check the network connection, then try again.',
      name: 'localPingFailed',
      desc: '',
      args: [],
    );
  }

  /// `Could not resolve the domain`
  String get localPingErrorResolve {
    return Intl.message(
      'Could not resolve the domain',
      name: 'localPingErrorResolve',
      desc: '',
      args: [],
    );
  }

  /// `ICMP is not permitted on this system. Try TCP or UDP ping`
  String get localPingErrorDenied {
    return Intl.message(
      'ICMP is not permitted on this system. Try TCP or UDP ping',
      name: 'localPingErrorDenied',
      desc: '',
      args: [],
    );
  }

  /// `Unable to send ping packets`
  String get localPingErrorNetwork {
    return Intl.message(
      'Unable to send ping packets',
      name: 'localPingErrorNetwork',
      desc: '',
      args: [],
    );
  }

  /// `TCP ping measures connection setup time. A refused connection also means the host is reachable`
  String get localPingTcpTip {
    return Intl.message(
      'TCP ping measures connection setup time. A refused connection also means the host is reachable',
      name: 'localPingTcpTip',
      desc: '',
      args: [],
    );
  }

  /// `Port 53 sends a DNS query and waits for the answer. Most other ports never reply, so a timeout does not mean the host is down`
  String get localPingUdpTip {
    return Intl.message(
      'Port 53 sends a DNS query and waits for the answer. Most other ports never reply, so a timeout does not mean the host is down',
      name: 'localPingUdpTip',
      desc: '',
      args: [],
    );
  }

  /// `Showing the latest {count}. Copy the result to see all`
  String localPingListLimit(Object count) {
    return Intl.message(
      'Showing the latest $count. Copy the result to see all',
      name: 'localPingListLimit',
      desc: '',
      args: [count],
    );
  }

  /// `Sent {sent}, received {received}, lost {lost} ({loss}% loss)`
  String localPingSummary(
    Object sent,
    Object received,
    Object lost,
    Object loss,
  ) {
    return Intl.message(
      'Sent $sent, received $received, lost $lost ($loss% loss)',
      name: 'localPingSummary',
      desc: '',
      args: [sent, received, lost, loss],
    );
  }

  /// `Round trip: min {min} / avg {avg} / max {max} / jitter {jitter} ms`
  String localPingRttSummary(
    Object min,
    Object avg,
    Object max,
    Object jitter,
  ) {
    return Intl.message(
      'Round trip: min $min / avg $avg / max $max / jitter $jitter ms',
      name: 'localPingRttSummary',
      desc: '',
      args: [min, avg, max, jitter],
    );
  }

  /// `Ping statistics for {target}`
  String localPingStats(Object target) {
    return Intl.message(
      'Ping statistics for $target',
      name: 'localPingStats',
      desc: '',
      args: [target],
    );
  }

  /// `Data`
  String get iperfTransferred {
    return Intl.message('Data', name: 'iperfTransferred', desc: '', args: []);
  }

  /// `Peer`
  String get iperfPeer {
    return Intl.message('Peer', name: 'iperfPeer', desc: '', args: []);
  }

  /// `{count} streams`
  String iperfStreams(Object count) {
    return Intl.message(
      '$count streams',
      name: 'iperfStreams',
      desc: '',
      args: [count],
    );
  }

  /// `{value} s`
  String iperfSeconds(Object value) {
    return Intl.message(
      '$value s',
      name: 'iperfSeconds',
      desc: '',
      args: [value],
    );
  }

  /// `{lost}/{total} packets`
  String iperfLostPackets(Object lost, Object total) {
    return Intl.message(
      '$lost/$total packets',
      name: 'iperfLostPackets',
      desc: '',
      args: [lost, total],
    );
  }

  /// `The server is busy with another test. Try again later`
  String get iperfErrorBusy {
    return Intl.message(
      'The server is busy with another test. Try again later',
      name: 'iperfErrorBusy',
      desc: '',
      args: [],
    );
  }

  /// `Connection refused. Make sure the iPerf3 server is running`
  String get iperfErrorRefused {
    return Intl.message(
      'Connection refused. Make sure the iPerf3 server is running',
      name: 'iperfErrorRefused',
      desc: '',
      args: [],
    );
  }

  /// `Connection timed out. Check the address and network`
  String get iperfErrorTimeout {
    return Intl.message(
      'Connection timed out. Check the address and network',
      name: 'iperfErrorTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Can't reach the server`
  String get iperfErrorUnreachable {
    return Intl.message(
      'Can\'t reach the server',
      name: 'iperfErrorUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `UDP handshake failed. It may be blocked by a firewall`
  String get iperfErrorUdp {
    return Intl.message(
      'UDP handshake failed. It may be blocked by a firewall',
      name: 'iperfErrorUdp',
      desc: '',
      args: [],
    );
  }

  /// `Unexpected response. The other side may not be an iPerf3 server`
  String get iperfErrorProtocol {
    return Intl.message(
      'Unexpected response. The other side may not be an iPerf3 server',
      name: 'iperfErrorProtocol',
      desc: '',
      args: [],
    );
  }

  /// `The test was interrupted`
  String get iperfErrorInterrupted {
    return Intl.message(
      'The test was interrupted',
      name: 'iperfErrorInterrupted',
      desc: '',
      args: [],
    );
  }

  /// `The server rejected the test (error {code})`
  String iperfErrorServer(Object code) {
    return Intl.message(
      'The server rejected the test (error $code)',
      name: 'iperfErrorServer',
      desc: '',
      args: [code],
    );
  }

  /// `Port {port} is already in use. Try another port`
  String iperfErrorPortInUse(Object port) {
    return Intl.message(
      'Port $port is already in use. Try another port',
      name: 'iperfErrorPortInUse',
      desc: '',
      args: [port],
    );
  }

  /// `Couldn't start the server. Check that no other app is using this port, or pick another port, then try again.`
  String get iperfErrorListen {
    return Intl.message(
      'Couldn\'t start the server. Check that no other app is using this port, or pick another port, then try again.',
      name: 'iperfErrorListen',
      desc: '',
      args: [],
    );
  }

  /// `Result`
  String get iperfResult {
    return Intl.message('Result', name: 'iperfResult', desc: '', args: []);
  }

  /// `See by day, week and month which sites, apps and nodes your traffic went to`
  String get trafficStatsDesc {
    return Intl.message(
      'See by day, week and month which sites, apps and nodes your traffic went to',
      name: 'trafficStatsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Traffic by day, week and month`
  String get trafficStatsDescShort {
    return Intl.message(
      'Traffic by day, week and month',
      name: 'trafficStatsDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Today`
  String get today {
    return Intl.message('Today', name: 'today', desc: '', args: []);
  }

  /// `This Week`
  String get thisWeek {
    return Intl.message('This Week', name: 'thisWeek', desc: '', args: []);
  }

  /// `This Month`
  String get thisMonth {
    return Intl.message('This Month', name: 'thisMonth', desc: '', args: []);
  }

  /// `Trend`
  String get trafficTrend {
    return Intl.message('Trend', name: 'trafficTrend', desc: '', args: []);
  }

  /// `Ranking`
  String get trafficRanking {
    return Intl.message('Ranking', name: 'trafficRanking', desc: '', args: []);
  }

  /// `Rule hits`
  String get ruleHits {
    return Intl.message('Rule hits', name: 'ruleHits', desc: '', args: []);
  }

  /// `{count, plural, one{{count} hit} other{{count} hits}}`
  String hitCount(num count) {
    return Intl.plural(
      count,
      one: '$count hit',
      other: '$count hits',
      name: 'hitCount',
      desc: '',
      args: [count],
    );
  }

  /// `Process`
  String get process {
    return Intl.message('Process', name: 'process', desc: '', args: []);
  }

  /// `Node`
  String get node {
    return Intl.message('Node', name: 'node', desc: '', args: []);
  }

  /// `Independent Nodes`
  String get independentNodes {
    return Intl.message(
      'Independent Nodes',
      name: 'independentNodes',
      desc: '',
      args: [],
    );
  }

  /// `Traffic statistics`
  String get trafficStatsEnable {
    return Intl.message(
      'Traffic statistics',
      name: 'trafficStatsEnable',
      desc: '',
      args: [],
    );
  }

  /// `Record which sites, apps and nodes your traffic goes to; when off, only totals are kept`
  String get trafficStatsEnableDesc {
    return Intl.message(
      'Record which sites, apps and nodes your traffic goes to; when off, only totals are kept',
      name: 'trafficStatsEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Record details`
  String get trafficStatsDetail {
    return Intl.message(
      'Record details',
      name: 'trafficStatsDetail',
      desc: '',
      args: [],
    );
  }

  /// `Record domains, processes, nodes and rules. When off, only totals are kept`
  String get trafficStatsDetailDesc {
    return Intl.message(
      'Record domains, processes, nodes and rules. When off, only totals are kept',
      name: 'trafficStatsDetailDesc',
      desc: '',
      args: [],
    );
  }

  /// `Show site icons`
  String get trafficStatsSiteIcon {
    return Intl.message(
      'Show site icons',
      name: 'trafficStatsSiteIcon',
      desc: '',
      args: [],
    );
  }

  /// `Fetch icons from the sites themselves and cache them locally`
  String get trafficStatsSiteIconDesc {
    return Intl.message(
      'Fetch icons from the sites themselves and cache them locally',
      name: 'trafficStatsSiteIconDesc',
      desc: '',
      args: [],
    );
  }

  /// `Data retention`
  String get trafficStatsRetention {
    return Intl.message(
      'Data retention',
      name: 'trafficStatsRetention',
      desc: '',
      args: [],
    );
  }

  /// `Clear all traffic statistics?`
  String get trafficStatsClearTip {
    return Intl.message(
      'Clear all traffic statistics?',
      name: 'trafficStatsClearTip',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. While off, only totals are kept; when on, the breakdown by site, app and node is recorded. Data is stored on this device only`
  String get trafficStatsDisabledTip {
    return Intl.message(
      'Off by default. While off, only totals are kept; when on, the breakdown by site, app and node is recorded. Data is stored on this device only',
      name: 'trafficStatsDisabledTip',
      desc: '',
      args: [],
    );
  }

  /// `Subdomains`
  String get subdomains {
    return Intl.message('Subdomains', name: 'subdomains', desc: '', args: []);
  }

  /// `Check IP purity`
  String get ipRiskCheck {
    return Intl.message(
      'Check IP purity',
      name: 'ipRiskCheck',
      desc: '',
      args: [],
    );
  }

  /// `Fraud score`
  String get ipRiskScore {
    return Intl.message('Fraud score', name: 'ipRiskScore', desc: '', args: []);
  }

  /// `Low risk`
  String get ipRiskLow {
    return Intl.message('Low risk', name: 'ipRiskLow', desc: '', args: []);
  }

  /// `Medium risk`
  String get ipRiskMedium {
    return Intl.message(
      'Medium risk',
      name: 'ipRiskMedium',
      desc: '',
      args: [],
    );
  }

  /// `High risk`
  String get ipRiskHigh {
    return Intl.message('High risk', name: 'ipRiskHigh', desc: '', args: []);
  }

  /// `Very high risk`
  String get ipRiskVeryHigh {
    return Intl.message(
      'Very high risk',
      name: 'ipRiskVeryHigh',
      desc: '',
      args: [],
    );
  }

  /// `Hosting or proxy`
  String get ipRiskHostingOrProxy {
    return Intl.message(
      'Hosting or proxy',
      name: 'ipRiskHostingOrProxy',
      desc: '',
      args: [],
    );
  }

  /// `Datacenter`
  String get ipRiskDatacenter {
    return Intl.message(
      'Datacenter',
      name: 'ipRiskDatacenter',
      desc: '',
      args: [],
    );
  }

  /// `Residential proxy`
  String get ipRiskResidentialProxy {
    return Intl.message(
      'Residential proxy',
      name: 'ipRiskResidentialProxy',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist flags`
  String get ipRiskBlacklist {
    return Intl.message(
      'Blacklist flags',
      name: 'ipRiskBlacklist',
      desc: '',
      args: [],
    );
  }

  /// `Proxy type`
  String get ipRiskProxyType {
    return Intl.message(
      'Proxy type',
      name: 'ipRiskProxyType',
      desc: '',
      args: [],
    );
  }

  /// `Anonymizing VPN`
  String get ipRiskAnonymousVpn {
    return Intl.message(
      'Anonymizing VPN',
      name: 'ipRiskAnonymousVpn',
      desc: '',
      args: [],
    );
  }

  /// `Tor exit node`
  String get ipRiskTorExit {
    return Intl.message(
      'Tor exit node',
      name: 'ipRiskTorExit',
      desc: '',
      args: [],
    );
  }

  /// `Server`
  String get ipRiskServer {
    return Intl.message('Server', name: 'ipRiskServer', desc: '', args: []);
  }

  /// `Public proxy`
  String get ipRiskPublicProxy {
    return Intl.message(
      'Public proxy',
      name: 'ipRiskPublicProxy',
      desc: '',
      args: [],
    );
  }

  /// `Web proxy`
  String get ipRiskWebProxy {
    return Intl.message(
      'Web proxy',
      name: 'ipRiskWebProxy',
      desc: '',
      args: [],
    );
  }

  /// `Search engine robot`
  String get ipRiskSearchRobot {
    return Intl.message(
      'Search engine robot',
      name: 'ipRiskSearchRobot',
      desc: '',
      args: [],
    );
  }

  /// `Hostname`
  String get ipRiskHostname {
    return Intl.message('Hostname', name: 'ipRiskHostname', desc: '', args: []);
  }

  /// `Enter an IP to check`
  String get ipRiskHint {
    return Intl.message(
      'Enter an IP to check',
      name: 'ipRiskHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid public IP`
  String get ipRiskInvalid {
    return Intl.message(
      'Enter a valid public IP',
      name: 'ipRiskInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Source`
  String get ipRiskSource {
    return Intl.message('Source', name: 'ipRiskSource', desc: '', args: []);
  }

  /// `When on, the app sends your current exit IP to the third-party service Scamalytics for a risk score. Nothing is sent while it is off.`
  String get ipRiskDisclosure {
    return Intl.message(
      'When on, the app sends your current exit IP to the third-party service Scamalytics for a risk score. Nothing is sent while it is off.',
      name: 'ipRiskDisclosure',
      desc: '',
      args: [],
    );
  }

  /// `Premium Residential IP`
  String get ipRiskHomeBroadband {
    return Intl.message(
      'Premium Residential IP',
      name: 'ipRiskHomeBroadband',
      desc: '',
      args: [],
    );
  }

  /// `About the fraud score`
  String get ipRiskNoteTitle {
    return Intl.message(
      'About the fraud score',
      name: 'ipRiskNoteTitle',
      desc: '',
      args: [],
    );
  }

  /// `Scamalytics can see web traffic from this IP directly. The score of {score} reflects the share of that traffic suspected to be fraudulent.`
  String ipRiskNoteDirect(Object score) {
    return Intl.message(
      'Scamalytics can see web traffic from this IP directly. The score of $score reflects the share of that traffic suspected to be fraudulent.',
      name: 'ipRiskNoteDirect',
      desc: '',
      args: [score],
    );
  }

  /// `Scamalytics can't see web traffic from this IP directly. The score of {score} is estimated from the overall risk of IPs operated by {isp}.`
  String ipRiskNoteIndirect(Object score, Object isp) {
    return Intl.message(
      'Scamalytics can\'t see web traffic from this IP directly. The score of $score is estimated from the overall risk of IPs operated by $isp.',
      name: 'ipRiskNoteIndirect',
      desc: '',
      args: [score, isp],
    );
  }

  /// `The fraud score (0–100) reflects the share of web traffic from this IP that Scamalytics suspects to be fraudulent.`
  String get ipRiskNoteGeneric {
    return Intl.message(
      'The fraud score (0–100) reflects the share of web traffic from this IP that Scamalytics suspects to be fraudulent.',
      name: 'ipRiskNoteGeneric',
      desc: '',
      args: [],
    );
  }

  /// `Observed traffic`
  String get ipRiskNoteAmount {
    return Intl.message(
      'Observed traffic',
      name: 'ipRiskNoteAmount',
      desc: '',
      args: [],
    );
  }

  /// `Operator traffic`
  String get ipRiskNoteAmountIsp {
    return Intl.message(
      'Operator traffic',
      name: 'ipRiskNoteAmountIsp',
      desc: '',
      args: [],
    );
  }

  /// `Suspected fraud`
  String get ipRiskNoteShare {
    return Intl.message(
      'Suspected fraud',
      name: 'ipRiskNoteShare',
      desc: '',
      args: [],
    );
  }

  /// `Low`
  String get ipRiskAmountLow {
    return Intl.message('Low', name: 'ipRiskAmountLow', desc: '', args: []);
  }

  /// `Medium`
  String get ipRiskAmountMedium {
    return Intl.message(
      'Medium',
      name: 'ipRiskAmountMedium',
      desc: '',
      args: [],
    );
  }

  /// `High`
  String get ipRiskAmountHigh {
    return Intl.message('High', name: 'ipRiskAmountHigh', desc: '', args: []);
  }

  /// `Very little`
  String get ipRiskShareLittle {
    return Intl.message(
      'Very little',
      name: 'ipRiskShareLittle',
      desc: '',
      args: [],
    );
  }

  /// `Some`
  String get ipRiskShareSome {
    return Intl.message('Some', name: 'ipRiskShareSome', desc: '', args: []);
  }

  /// `Almost all`
  String get ipRiskShareAlmostAll {
    return Intl.message(
      'Almost all',
      name: 'ipRiskShareAlmostAll',
      desc: '',
      args: [],
    );
  }

  /// `Owner`
  String get ipRiskNoteOwner {
    return Intl.message('Owner', name: 'ipRiskNoteOwner', desc: '', args: []);
  }

  /// `Connection`
  String get ipRiskNoteConnection {
    return Intl.message(
      'Connection',
      name: 'ipRiskNoteConnection',
      desc: '',
      args: [],
    );
  }

  /// `Commercial server`
  String get ipRiskCommercialServer {
    return Intl.message(
      'Commercial server',
      name: 'ipRiskCommercialServer',
      desc: '',
      args: [],
    );
  }

  /// `May be relaying traffic from elsewhere; the actual user could be anywhere`
  String get ipRiskNoteProxying {
    return Intl.message(
      'May be relaying traffic from elsewhere; the actual user could be anywhere',
      name: 'ipRiskNoteProxying',
      desc: '',
      args: [],
    );
  }

  /// `Web traffic from this IP is likely to come from fraudsters.`
  String get ipRiskNoteWarningHigh {
    return Intl.message(
      'Web traffic from this IP is likely to come from fraudsters.',
      name: 'ipRiskNoteWarningHigh',
      desc: '',
      args: [],
    );
  }

  /// `Web traffic from this IP is very likely to come from fraudsters.`
  String get ipRiskNoteWarningVeryHigh {
    return Intl.message(
      'Web traffic from this IP is very likely to come from fraudsters.',
      name: 'ipRiskNoteWarningVeryHigh',
      desc: '',
      args: [],
    );
  }

  /// `This assessment covers web traffic only; other traffic may carry a different risk.`
  String get ipRiskNoteFootnote {
    return Intl.message(
      'This assessment covers web traffic only; other traffic may carry a different risk.',
      name: 'ipRiskNoteFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Remaining`
  String get remainingTraffic {
    return Intl.message(
      'Remaining',
      name: 'remainingTraffic',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{{count} provider} other{{count} providers}}`
  String providersCount(num count) {
    return Intl.plural(
      count,
      one: '$count provider',
      other: '$count providers',
      name: 'providersCount',
      desc: '',
      args: [count],
    );
  }

  /// `Usage Style`
  String get usageStyle {
    return Intl.message('Usage Style', name: 'usageStyle', desc: '', args: []);
  }

  /// `Bars`
  String get usageStyleBar {
    return Intl.message('Bars', name: 'usageStyleBar', desc: '', args: []);
  }

  /// `Rings`
  String get usageStyleRing {
    return Intl.message('Rings', name: 'usageStyleRing', desc: '', args: []);
  }

  /// `Concentric Rings`
  String get usageStyleConcentric {
    return Intl.message(
      'Concentric Rings',
      name: 'usageStyleConcentric',
      desc: '',
      args: [],
    );
  }

  /// `Subscription merge`
  String get mergeProfile {
    return Intl.message(
      'Subscription merge',
      name: 'mergeProfile',
      desc: '',
      args: [],
    );
  }

  /// `Merge multiple subscriptions and manage routing in one place`
  String get mergeProfileDesc {
    return Intl.message(
      'Merge multiple subscriptions and manage routing in one place',
      name: 'mergeProfileDesc',
      desc: '',
      args: [],
    );
  }

  /// `At least two profiles are needed to merge`
  String get mergeProfileUnavailable {
    return Intl.message(
      'At least two profiles are needed to merge',
      name: 'mergeProfileUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Members`
  String get bundleMembers {
    return Intl.message('Members', name: 'bundleMembers', desc: '', args: []);
  }

  /// `Tap to change the node prefix, drag to reorder`
  String get bundleMembersDesc {
    return Intl.message(
      'Tap to change the node prefix, drag to reorder',
      name: 'bundleMembersDesc',
      desc: '',
      args: [],
    );
  }

  /// `Identical nodes are kept once, earlier members first`
  String get bundleDedupTip {
    return Intl.message(
      'Identical nodes are kept once, earlier members first',
      name: 'bundleDedupTip',
      desc: '',
      args: [],
    );
  }

  /// `Add members`
  String get addBundleMember {
    return Intl.message(
      'Add members',
      name: 'addBundleMember',
      desc: '',
      args: [],
    );
  }

  /// `Node prefix`
  String get nodePrefix {
    return Intl.message('Node prefix', name: 'nodePrefix', desc: '', args: []);
  }

  /// `Node prefix: {prefix}`
  String nodePrefixValue(Object prefix) {
    return Intl.message(
      'Node prefix: $prefix',
      name: 'nodePrefixValue',
      desc: '',
      args: [prefix],
    );
  }

  /// `No prefix`
  String get noNodePrefix {
    return Intl.message('No prefix', name: 'noNodePrefix', desc: '', args: []);
  }

  /// `Last generation failed: {message}`
  String bundleMemberFailed(Object message) {
    return Intl.message(
      'Last generation failed: $message',
      name: 'bundleMemberFailed',
      desc: '',
      args: [message],
    );
  }

  /// `Zeus`
  String get guardianZeus {
    return Intl.message('Zeus', name: 'guardianZeus', desc: '', args: []);
  }

  /// `Ares`
  String get guardianAres {
    return Intl.message('Ares', name: 'guardianAres', desc: '', args: []);
  }

  /// `Aphrodite`
  String get guardianAphrodite {
    return Intl.message(
      'Aphrodite',
      name: 'guardianAphrodite',
      desc: '',
      args: [],
    );
  }

  /// `Hermes`
  String get guardianHermes {
    return Intl.message('Hermes', name: 'guardianHermes', desc: '', args: []);
  }

  /// `Artemis`
  String get guardianArtemis {
    return Intl.message('Artemis', name: 'guardianArtemis', desc: '', args: []);
  }

  /// `Apollo`
  String get guardianApollo {
    return Intl.message('Apollo', name: 'guardianApollo', desc: '', args: []);
  }

  /// `Astraea`
  String get guardianAstraea {
    return Intl.message('Astraea', name: 'guardianAstraea', desc: '', args: []);
  }

  /// `Themis`
  String get guardianThemis {
    return Intl.message('Themis', name: 'guardianThemis', desc: '', args: []);
  }

  /// `Hades`
  String get guardianHades {
    return Intl.message('Hades', name: 'guardianHades', desc: '', args: []);
  }

  /// `Kronos`
  String get guardianKronos {
    return Intl.message('Kronos', name: 'guardianKronos', desc: '', args: []);
  }

  /// `Uranus`
  String get guardianUranus {
    return Intl.message('Uranus', name: 'guardianUranus', desc: '', args: []);
  }

  /// `Poseidon`
  String get guardianPoseidon {
    return Intl.message(
      'Poseidon',
      name: 'guardianPoseidon',
      desc: '',
      args: [],
    );
  }

  /// `{latin} · Guardian of {sign}`
  String guardianLine(Object latin, Object sign) {
    return Intl.message(
      '$latin · Guardian of $sign',
      name: 'guardianLine',
      desc: '',
      args: [latin, sign],
    );
  }

  /// `Managed mode`
  String get managedMode {
    return Intl.message(
      'Managed mode',
      name: 'managedMode',
      desc: '',
      args: [],
    );
  }

  /// `Default options`
  String get managedOptions {
    return Intl.message(
      'Default options',
      name: 'managedOptions',
      desc: '',
      args: [],
    );
  }

  /// `{enabled} of {total} enabled`
  String managedOptionsDesc(Object enabled, Object total) {
    return Intl.message(
      '$enabled of $total enabled',
      name: 'managedOptionsDesc',
      desc: '',
      args: [enabled, total],
    );
  }

  /// `Version`
  String get managedVersion {
    return Intl.message('Version', name: 'managedVersion', desc: '', args: []);
  }

  /// `Built-in {version}`
  String managedBundled(Object version) {
    return Intl.message(
      'Built-in $version',
      name: 'managedBundled',
      desc: '',
      args: [version],
    );
  }

  /// `Restore built-in version`
  String get restoreBundled {
    return Intl.message(
      'Restore built-in version',
      name: 'restoreBundled',
      desc: '',
      args: [],
    );
  }

  /// `Restore the built-in script and regenerate all merged subscriptions?`
  String get managedRestoreTip {
    return Intl.message(
      'Restore the built-in script and regenerate all merged subscriptions?',
      name: 'managedRestoreTip',
      desc: '',
      args: [],
    );
  }

  /// `Last generated`
  String get lastGenerated {
    return Intl.message(
      'Last generated',
      name: 'lastGenerated',
      desc: '',
      args: [],
    );
  }

  /// `{proxies} nodes · {duplicates} duplicates removed · {time}`
  String bundleReportDesc(Object proxies, Object duplicates, Object time) {
    return Intl.message(
      '$proxies nodes · $duplicates duplicates removed · $time',
      name: 'bundleReportDesc',
      desc: '',
      args: [proxies, duplicates, time],
    );
  }

  /// `{count} unparseable nodes dropped`
  String bundleDroppedDesc(Object count) {
    return Intl.message(
      '$count unparseable nodes dropped',
      name: 'bundleDroppedDesc',
      desc: '',
      args: [count],
    );
  }

  /// `Regenerate`
  String get regenerate {
    return Intl.message('Regenerate', name: 'regenerate', desc: '', args: []);
  }

  /// `Generate`
  String get generate {
    return Intl.message('Generate', name: 'generate', desc: '', args: []);
  }

  /// `{count} profiles merged`
  String bundleSummary(Object count) {
    return Intl.message(
      '$count profiles merged',
      name: 'bundleSummary',
      desc: '',
      args: [count],
    );
  }

  /// `{count} nodes`
  String bundleProxies(Object count) {
    return Intl.message(
      '$count nodes',
      name: 'bundleProxies',
      desc: '',
      args: [count],
    );
  }

  /// `{count} failed`
  String bundleFailures(Object count) {
    return Intl.message(
      '$count failed',
      name: 'bundleFailures',
      desc: '',
      args: [count],
    );
  }

  /// `Merged`
  String get merged {
    return Intl.message('Merged', name: 'merged', desc: '', args: []);
  }

  /// `This profile is part of "{label}". Deleting it removes it from the merged subscription.`
  String deleteMemberTip(Object label) {
    return Intl.message(
      'This profile is part of "$label". Deleting it removes it from the merged subscription.',
      name: 'deleteMemberTip',
      desc: '',
      args: [label],
    );
  }

  /// `Add at least one member`
  String get bundleNoMembers {
    return Intl.message(
      'Add at least one member',
      name: 'bundleNoMembers',
      desc: '',
      args: [],
    );
  }

  /// `You can merge up to {count} subscriptions`
  String bundleMemberLimit(Object count) {
    return Intl.message(
      'You can merge up to $count subscriptions',
      name: 'bundleMemberLimit',
      desc: '',
      args: [count],
    );
  }

  /// `Merged subscription {index}`
  String mergedSubscriptionName(Object index) {
    return Intl.message(
      'Merged subscription $index',
      name: 'mergedSubscriptionName',
      desc: '',
      args: [index],
    );
  }

  /// `Subscription link`
  String get bundleAddUrl {
    return Intl.message(
      'Subscription link',
      name: 'bundleAddUrl',
      desc: '',
      args: [],
    );
  }

  /// `Import as a new subscription and add it`
  String get bundleAddUrlDesc {
    return Intl.message(
      'Import as a new subscription and add it',
      name: 'bundleAddUrlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pending import`
  String get bundlePendingImport {
    return Intl.message(
      'Pending import',
      name: 'bundlePendingImport',
      desc: '',
      args: [],
    );
  }

  /// `Collapse members`
  String get bundleCollapse {
    return Intl.message(
      'Collapse members',
      name: 'bundleCollapse',
      desc: '',
      args: [],
    );
  }

  /// `When enabled, only merged subscription info is shown in the list; tap the bottom-right corner of the card to expand or collapse`
  String get bundleCollapseDesc {
    return Intl.message(
      'When enabled, only merged subscription info is shown in the list; tap the bottom-right corner of the card to expand or collapse',
      name: 'bundleCollapseDesc',
      desc: '',
      args: [],
    );
  }

  /// `Expand`
  String get bundleExpand {
    return Intl.message('Expand', name: 'bundleExpand', desc: '', args: []);
  }

  /// `Generate proxy groups and rules with the built-in script; when off, routing follows the subscription as written`
  String get managedModeDesc {
    return Intl.message(
      'Generate proxy groups and rules with the built-in script; when off, routing follows the subscription as written',
      name: 'managedModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable QUIC has no effect with scripts enabled`
  String get disableQuicManagedDesc {
    return Intl.message(
      'Disable QUIC has no effect with scripts enabled',
      name: 'disableQuicManagedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Manage routes`
  String get addRoute {
    return Intl.message('Manage routes', name: 'addRoute', desc: '', args: []);
  }

  /// `Edit route`
  String get editRoute {
    return Intl.message('Edit route', name: 'editRoute', desc: '', args: []);
  }

  /// `Rule sets`
  String get ruleSets {
    return Intl.message('Rule sets', name: 'ruleSets', desc: '', args: []);
  }

  /// `Add rule set`
  String get addRuleSet {
    return Intl.message('Add rule set', name: 'addRuleSet', desc: '', args: []);
  }

  /// `Search rule sets`
  String get searchRuleSets {
    return Intl.message(
      'Search rule sets',
      name: 'searchRuleSets',
      desc: '',
      args: [],
    );
  }

  /// `Default target`
  String get routeTarget {
    return Intl.message(
      'Default target',
      name: 'routeTarget',
      desc: '',
      args: [],
    );
  }

  /// `Block`
  String get reject {
    return Intl.message('Block', name: 'reject', desc: '', args: []);
  }

  /// `{count} rules`
  String ruleCount(Object count) {
    return Intl.message(
      '$count rules',
      name: 'ruleCount',
      desc: '',
      args: [count],
    );
  }

  /// `Large rule sets use more memory`
  String get largeRuleSetTip {
    return Intl.message(
      'Large rule sets use more memory',
      name: 'largeRuleSetTip',
      desc: '',
      args: [],
    );
  }

  /// `Select icon`
  String get selectIcon {
    return Intl.message('Select icon', name: 'selectIcon', desc: '', args: []);
  }

  /// `Search icons`
  String get searchIcons {
    return Intl.message(
      'Search icons',
      name: 'searchIcons',
      desc: '',
      args: [],
    );
  }

  /// `Icon URL`
  String get iconUrl {
    return Intl.message('Icon URL', name: 'iconUrl', desc: '', args: []);
  }

  /// `Please check that the URL is correct`
  String get checkUrlTip {
    return Intl.message(
      'Please check that the URL is correct',
      name: 'checkUrlTip',
      desc: '',
      args: [],
    );
  }

  /// `Name cannot contain commas or line breaks`
  String get routeNameInvalid {
    return Intl.message(
      'Name cannot contain commas or line breaks',
      name: 'routeNameInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Matched from top to bottom, drag to reorder`
  String get groupOrderTip {
    return Intl.message(
      'Matched from top to bottom, drag to reorder',
      name: 'groupOrderTip',
      desc: '',
      args: [],
    );
  }

  /// `Region groups`
  String get regionGroups {
    return Intl.message(
      'Region groups',
      name: 'regionGroups',
      desc: '',
      args: [],
    );
  }

  /// `Regions without matching nodes are skipped; nodes that match no region go to 其他节点 (other nodes)`
  String get regionGroupsTip {
    return Intl.message(
      'Regions without matching nodes are skipped; nodes that match no region go to 其他节点 (other nodes)',
      name: 'regionGroupsTip',
      desc: '',
      args: [],
    );
  }

  /// `Search services`
  String get searchServices {
    return Intl.message(
      'Search services',
      name: 'searchServices',
      desc: '',
      args: [],
    );
  }

  /// `Custom rule set URL`
  String get customRuleSetUrl {
    return Intl.message(
      'Custom rule set URL',
      name: 'customRuleSetUrl',
      desc: '',
      args: [],
    );
  }

  /// `Built-in`
  String get builtIn {
    return Intl.message('Built-in', name: 'builtIn', desc: '', args: []);
  }

  /// `Built-in mode`
  String get builtInManagedMode {
    return Intl.message(
      'Built-in mode',
      name: 'builtInManagedMode',
      desc: '',
      args: [],
    );
  }

  /// `Rule Order`
  String get ruleSort {
    return Intl.message('Rule Order', name: 'ruleSort', desc: '', args: []);
  }

  /// `{count} rules, included in the {group} group`
  String ruleCountIncluded(Object count, Object group) {
    return Intl.message(
      '$count rules, included in the $group group',
      name: 'ruleCountIncluded',
      desc: '',
      args: [count, group],
    );
  }

  /// `AI`
  String get routeCategoryAi {
    return Intl.message('AI', name: 'routeCategoryAi', desc: '', args: []);
  }

  /// `Streaming`
  String get routeCategoryStreaming {
    return Intl.message(
      'Streaming',
      name: 'routeCategoryStreaming',
      desc: '',
      args: [],
    );
  }

  /// `Social`
  String get routeCategorySocial {
    return Intl.message(
      'Social',
      name: 'routeCategorySocial',
      desc: '',
      args: [],
    );
  }

  /// `Gaming`
  String get routeCategoryGaming {
    return Intl.message(
      'Gaming',
      name: 'routeCategoryGaming',
      desc: '',
      args: [],
    );
  }

  /// `Developer`
  String get routeCategoryDeveloper {
    return Intl.message(
      'Developer',
      name: 'routeCategoryDeveloper',
      desc: '',
      args: [],
    );
  }

  /// `Finance`
  String get routeCategoryFinance {
    return Intl.message(
      'Finance',
      name: 'routeCategoryFinance',
      desc: '',
      args: [],
    );
  }

  /// `Tech`
  String get routeCategoryTech {
    return Intl.message('Tech', name: 'routeCategoryTech', desc: '', args: []);
  }

  /// `Current`
  String get inUse {
    return Intl.message('Current', name: 'inUse', desc: '', args: []);
  }

  /// `Add {count}`
  String routeAddCount(Object count) {
    return Intl.message(
      'Add $count',
      name: 'routeAddCount',
      desc: '',
      args: [count],
    );
  }

  /// `Remove {count}`
  String routeRemoveCount(Object count) {
    return Intl.message(
      'Remove $count',
      name: 'routeRemoveCount',
      desc: '',
      args: [count],
    );
  }

  /// `Icon Sets`
  String get iconSets {
    return Intl.message('Icon Sets', name: 'iconSets', desc: '', args: []);
  }

  /// `Not a valid icon set`
  String get invalidIconSet {
    return Intl.message(
      'Not a valid icon set',
      name: 'invalidIconSet',
      desc: '',
      args: [],
    );
  }

  /// `{count} icons`
  String iconCount(Object count) {
    return Intl.message(
      '$count icons',
      name: 'iconCount',
      desc: '',
      args: [count],
    );
  }

  /// `Lock Node`
  String get lockProxy {
    return Intl.message('Lock Node', name: 'lockProxy', desc: '', args: []);
  }

  /// `Unlock`
  String get unlockProxy {
    return Intl.message('Unlock', name: 'unlockProxy', desc: '', args: []);
  }

  /// `Add Region`
  String get addRegion {
    return Intl.message('Add Region', name: 'addRegion', desc: '', args: []);
  }

  /// `Region Name`
  String get regionName {
    return Intl.message('Region Name', name: 'regionName', desc: '', args: []);
  }

  /// `Matching Regex`
  String get regionRegex {
    return Intl.message(
      'Matching Regex',
      name: 'regionRegex',
      desc: '',
      args: [],
    );
  }

  /// `Invalid regular expression`
  String get regexInvalid {
    return Intl.message(
      'Invalid regular expression',
      name: 'regexInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Exclude China`
  String get excludeChina {
    return Intl.message(
      'Exclude China',
      name: 'excludeChina',
      desc: '',
      args: [],
    );
  }

  /// `Allow China QUIC instead of blocking all`
  String get excludeChinaDesc {
    return Intl.message(
      'Allow China QUIC instead of blocking all',
      name: 'excludeChinaDesc',
      desc: '',
      args: [],
    );
  }

  /// `Clear FakeIP and DNS cache?`
  String get clearCacheDesc {
    return Intl.message(
      'Clear FakeIP and DNS cache?',
      name: 'clearCacheDesc',
      desc: '',
      args: [],
    );
  }

  /// `Force kernel garbage collection? Experimental, use with caution.`
  String get forceGCDesc {
    return Intl.message(
      'Force kernel garbage collection? Experimental, use with caution.',
      name: 'forceGCDesc',
      desc: '',
      args: [],
    );
  }

  /// `Related Settings`
  String get relatedSettings {
    return Intl.message(
      'Related Settings',
      name: 'relatedSettings',
      desc: '',
      args: [],
    );
  }

  /// `Clear DNS Cache`
  String get flushDnsOnNetworkChange {
    return Intl.message(
      'Clear DNS Cache',
      name: 'flushDnsOnNetworkChange',
      desc: '',
      args: [],
    );
  }

  /// `Clear the DNS cache when the network changes`
  String get flushDnsOnNetworkChangeDesc {
    return Intl.message(
      'Clear the DNS cache when the network changes',
      name: 'flushDnsOnNetworkChangeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Pure Black Mode`
  String get pureBlackMode {
    return Intl.message(
      'Pure Black Mode',
      name: 'pureBlackMode',
      desc: '',
      args: [],
    );
  }

  /// `Pure black page background in dark mode`
  String get pureBlackModeDesc {
    return Intl.message(
      'Pure black page background in dark mode',
      name: 'pureBlackModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `DNS-related settings`
  String get dnsDesc {
    return Intl.message(
      'DNS-related settings',
      name: 'dnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override DNS`
  String get overrideDns {
    return Intl.message(
      'Override DNS',
      name: 'overrideDns',
      desc: '',
      args: [],
    );
  }

  /// `Override profile's DNS settings`
  String get overrideDnsDesc {
    return Intl.message(
      'Override profile\'s DNS settings',
      name: 'overrideDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Override Config`
  String get overrideTestUrl {
    return Intl.message(
      'Override Config',
      name: 'overrideTestUrl',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get status {
    return Intl.message('Status', name: 'status', desc: '', args: []);
  }

  /// `Uses system DNS when disabled`
  String get statusDesc {
    return Intl.message(
      'Uses system DNS when disabled',
      name: 'statusDesc',
      desc: '',
      args: [],
    );
  }

  /// `Prioritize DoH HTTP/3`
  String get preferH3Desc {
    return Intl.message(
      'Prioritize DoH HTTP/3',
      name: 'preferH3Desc',
      desc: '',
      args: [],
    );
  }

  /// `Cache Algorithm`
  String get cacheAlgorithm {
    return Intl.message(
      'Cache Algorithm',
      name: 'cacheAlgorithm',
      desc: '',
      args: [],
    );
  }

  /// `Respect Rules`
  String get respectRules {
    return Intl.message(
      'Respect Rules',
      name: 'respectRules',
      desc: '',
      args: [],
    );
  }

  /// `DNS follows the routing rules too`
  String get respectRulesDesc {
    return Intl.message(
      'DNS follows the routing rules too',
      name: 'respectRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP Range`
  String get fakeipRange {
    return Intl.message(
      'FakeIP Range',
      name: 'fakeipRange',
      desc: '',
      args: [],
    );
  }

  /// `FakeIPv6 Range`
  String get fakeipRangeV6 {
    return Intl.message(
      'FakeIPv6 Range',
      name: 'fakeipRangeV6',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP Filter Mode`
  String get fakeIpFilterMode {
    return Intl.message(
      'FakeIP Filter Mode',
      name: 'fakeIpFilterMode',
      desc: '',
      args: [],
    );
  }

  /// `Disable FakeIP Mapping`
  String get fakeIpDisableMapping {
    return Intl.message(
      'Disable FakeIP Mapping',
      name: 'fakeIpDisableMapping',
      desc: '',
      args: [],
    );
  }

  /// `Stop recording FakeIP domain mapping`
  String get fakeIpDisableMappingDesc {
    return Intl.message(
      'Stop recording FakeIP domain mapping',
      name: 'fakeIpDisableMappingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Blacklist`
  String get blacklist {
    return Intl.message('Blacklist', name: 'blacklist', desc: '', args: []);
  }

  /// `Whitelist`
  String get whitelist {
    return Intl.message('Whitelist', name: 'whitelist', desc: '', args: []);
  }

  /// `FakeIP Filter`
  String get fakeipFilter {
    return Intl.message(
      'FakeIP Filter',
      name: 'fakeipFilter',
      desc: '',
      args: [],
    );
  }

  /// `Listed domains skip FakeIP`
  String get fakeipFilterDesc {
    return Intl.message(
      'Listed domains skip FakeIP',
      name: 'fakeipFilterDesc',
      desc: '',
      args: [],
    );
  }

  /// `FakeIP TTL`
  String get fakeipTtl {
    return Intl.message('FakeIP TTL', name: 'fakeipTtl', desc: '', args: []);
  }

  /// `Default Nameserver`
  String get defaultNameserver {
    return Intl.message(
      'Default Nameserver',
      name: 'defaultNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Resolve DNS servers`
  String get defaultNameserverDesc {
    return Intl.message(
      'Resolve DNS servers',
      name: 'defaultNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver`
  String get nameserver {
    return Intl.message('Nameserver', name: 'nameserver', desc: '', args: []);
  }

  /// `Resolve domain names`
  String get nameserverDesc {
    return Intl.message(
      'Resolve domain names',
      name: 'nameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use Hosts`
  String get useHosts {
    return Intl.message('Use Hosts', name: 'useHosts', desc: '', args: []);
  }

  /// `Check the hosts file first`
  String get useHostsDesc {
    return Intl.message(
      'Check the hosts file first',
      name: 'useHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use System Hosts`
  String get useSystemHosts {
    return Intl.message(
      'Use System Hosts',
      name: 'useSystemHosts',
      desc: '',
      args: [],
    );
  }

  /// `Also apply the operating system's own hosts file`
  String get useSystemHostsDesc {
    return Intl.message(
      'Also apply the operating system\'s own hosts file',
      name: 'useSystemHostsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Nameserver Policy`
  String get nameserverPolicy {
    return Intl.message(
      'Nameserver Policy',
      name: 'nameserverPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Specify domain-specific nameservers`
  String get nameserverPolicyDesc {
    return Intl.message(
      'Specify domain-specific nameservers',
      name: 'nameserverPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy Nameserver`
  String get proxyNameserver {
    return Intl.message(
      'Proxy Nameserver',
      name: 'proxyNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Resolve proxy node domains`
  String get proxyNameserverDesc {
    return Intl.message(
      'Resolve proxy node domains',
      name: 'proxyNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Direct Nameserver`
  String get directNameserver {
    return Intl.message(
      'Direct Nameserver',
      name: 'directNameserver',
      desc: '',
      args: [],
    );
  }

  /// `Resolve direct domains`
  String get directNameserverDesc {
    return Intl.message(
      'Resolve direct domains',
      name: 'directNameserverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Direct DNS Follows Policy`
  String get directNameserverFollowPolicy {
    return Intl.message(
      'Direct DNS Follows Policy',
      name: 'directNameserverFollowPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Direct DNS follows routing rules too`
  String get directNameserverFollowPolicyDesc {
    return Intl.message(
      'Direct DNS follows routing rules too',
      name: 'directNameserverFollowPolicyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fallback`
  String get fallback {
    return Intl.message('Fallback', name: 'fallback', desc: '', args: []);
  }

  /// `Usually offshore DNS`
  String get fallbackDesc {
    return Intl.message(
      'Usually offshore DNS',
      name: 'fallbackDesc',
      desc: '',
      args: [],
    );
  }

  /// `Fallback Filter`
  String get fallbackFilter {
    return Intl.message(
      'Fallback Filter',
      name: 'fallbackFilter',
      desc: '',
      args: [],
    );
  }

  /// `Fallback Concurrent`
  String get fallbackConcurrent {
    return Intl.message(
      'Fallback Concurrent',
      name: 'fallbackConcurrent',
      desc: '',
      args: [],
    );
  }

  /// `Query default DNS and Fallback synchronously`
  String get fallbackConcurrentDesc {
    return Intl.message(
      'Query default DNS and Fallback synchronously',
      name: 'fallbackConcurrentDesc',
      desc: '',
      args: [],
    );
  }

  /// `GeoIP Code`
  String get geoipCode {
    return Intl.message('GeoIP Code', name: 'geoipCode', desc: '', args: []);
  }

  /// `Check fallback DNS by IP location`
  String get geoipFilterDesc {
    return Intl.message(
      'Check fallback DNS by IP location',
      name: 'geoipFilterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Congestion Controller`
  String get congestionController {
    return Intl.message(
      'Congestion Controller',
      name: 'congestionController',
      desc: '',
      args: [],
    );
  }

  /// `Copied package name`
  String get copiedPackageName {
    return Intl.message(
      'Copied package name',
      name: 'copiedPackageName',
      desc: '',
      args: [],
    );
  }

  /// `Get Domestic IP`
  String get switchToDomesticIp {
    return Intl.message(
      'Get Domestic IP',
      name: 'switchToDomesticIp',
      desc: '',
      args: [],
    );
  }

  /// `Listen`
  String get listen {
    return Intl.message('Listen', name: 'listen', desc: '', args: []);
  }

  /// `Original Rules`
  String get getOriginRules {
    return Intl.message(
      'Original Rules',
      name: 'getOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Override Original Rules`
  String get overrideOriginRules {
    return Intl.message(
      'Override Original Rules',
      name: 'overrideOriginRules',
      desc: '',
      args: [],
    );
  }

  /// `Auto Set System DNS`
  String get autoSetSystemDns {
    return Intl.message(
      'Auto Set System DNS',
      name: 'autoSetSystemDns',
      desc: '',
      args: [],
    );
  }

  /// `Copy as GitHub Raw link`
  String get mrsCopyRawLink {
    return Intl.message(
      'Copy as GitHub Raw link',
      name: 'mrsCopyRawLink',
      desc: '',
      args: [],
    );
  }

  /// `Chain settings need attention`
  String get chainAttention {
    return Intl.message(
      'Chain settings need attention',
      name: 'chainAttention',
      desc: '',
      args: [],
    );
  }

  /// `Choose another profile`
  String get chainChooseOtherProfile {
    return Intl.message(
      'Choose another profile',
      name: 'chainChooseOtherProfile',
      desc: '',
      args: [],
    );
  }

  /// `Choose a proxy or group`
  String get chainChooseTarget {
    return Intl.message(
      'Choose a proxy or group',
      name: 'chainChooseTarget',
      desc: '',
      args: [],
    );
  }

  /// `Enable`
  String get chainEnable {
    return Intl.message('Enable', name: 'chainEnable', desc: '', args: []);
  }

  /// `True chained proxy, entry to exit`
  String get chainEnableDesc {
    return Intl.message(
      'True chained proxy, entry to exit',
      name: 'chainEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `IPv4 via public NAT64 gateways`
  String get chainPublicNat64 {
    return Intl.message(
      'IPv4 via public NAT64 gateways',
      name: 'chainPublicNat64',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. When a pure-IPv6 chain exit has no NAT64 of its own, turning this on sends IPv4 destinations through third-party public NAT64 gateways (nat64.net and others), still entirely via the chain exit; the gateway can see the destination IPv4 address and the exit IPv6 address and may keep logs. Leave it off if that matters; IPv4 destinations then stay unreachable.`
  String get chainPublicNat64Desc {
    return Intl.message(
      'Off by default. When a pure-IPv6 chain exit has no NAT64 of its own, turning this on sends IPv4 destinations through third-party public NAT64 gateways (nat64.net and others), still entirely via the chain exit; the gateway can see the destination IPv4 address and the exit IPv6 address and may keep logs. Leave it off if that matters; IPv4 destinations then stay unreachable.',
      name: 'chainPublicNat64Desc',
      desc: '',
      args: [],
    );
  }

  /// `Entry`
  String get chainEntry {
    return Intl.message('Entry', name: 'chainEntry', desc: '', args: []);
  }

  /// `Exit`
  String get chainExit {
    return Intl.message('Exit', name: 'chainExit', desc: '', args: []);
  }

  /// `Add exit`
  String get chainAddExit {
    return Intl.message('Add exit', name: 'chainAddExit', desc: '', args: []);
  }

  /// `Exit profile`
  String get chainExitProfile {
    return Intl.message(
      'Exit profile',
      name: 'chainExitProfile',
      desc: '',
      args: [],
    );
  }

  /// `Choose both an entry and an exit before enabling the chain.`
  String get chainIssueIncomplete {
    return Intl.message(
      'Choose both an entry and an exit before enabling the chain.',
      name: 'chainIssueIncomplete',
      desc: '',
      args: [],
    );
  }

  /// `Choose the exit from a different profile.`
  String get chainIssueOtherProfile {
    return Intl.message(
      'Choose the exit from a different profile.',
      name: 'chainIssueOtherProfile',
      desc: '',
      args: [],
    );
  }

  /// `Entry and exit cannot be the same proxy or group.`
  String get chainIssueSameNode {
    return Intl.message(
      'Entry and exit cannot be the same proxy or group.',
      name: 'chainIssueSameNode',
      desc: '',
      args: [],
    );
  }

  /// `A selected proxy, group, or profile is unavailable. Choose again.`
  String get chainIssueUnavailable {
    return Intl.message(
      'A selected proxy, group, or profile is unavailable. Choose again.',
      name: 'chainIssueUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `No entry choices`
  String get chainNoEntry {
    return Intl.message(
      'No entry choices',
      name: 'chainNoEntry',
      desc: '',
      args: [],
    );
  }

  /// `The current profile has no available proxies or groups.`
  String get chainNoEntryDesc {
    return Intl.message(
      'The current profile has no available proxies or groups.',
      name: 'chainNoEntryDesc',
      desc: '',
      args: [],
    );
  }

  /// `No exit choices`
  String get chainNoExitChoices {
    return Intl.message(
      'No exit choices',
      name: 'chainNoExitChoices',
      desc: '',
      args: [],
    );
  }

  /// `The selected profile has no available proxies or groups.`
  String get chainNoExitChoicesDesc {
    return Intl.message(
      'The selected profile has no available proxies or groups.',
      name: 'chainNoExitChoicesDesc',
      desc: '',
      args: [],
    );
  }

  /// `This profile has no available exits.`
  String get chainNoExits {
    return Intl.message(
      'This profile has no available exits.',
      name: 'chainNoExits',
      desc: '',
      args: [],
    );
  }

  /// `No other profiles`
  String get chainNoOtherProfiles {
    return Intl.message(
      'No other profiles',
      name: 'chainNoOtherProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Exit must come from another profile`
  String get chainNoOtherProfilesDesc {
    return Intl.message(
      'Exit must come from another profile',
      name: 'chainNoOtherProfilesDesc',
      desc: '',
      args: [],
    );
  }

  /// `not found in this profile`
  String get chainNotInProfile {
    return Intl.message(
      'not found in this profile',
      name: 'chainNotInProfile',
      desc: '',
      args: [],
    );
  }

  /// `not found in the selected profile`
  String get chainNotInSelectedProfile {
    return Intl.message(
      'not found in the selected profile',
      name: 'chainNotInSelectedProfile',
      desc: '',
      args: [],
    );
  }

  /// `Group`
  String get chainTargetGroup {
    return Intl.message('Group', name: 'chainTargetGroup', desc: '', args: []);
  }

  /// `Proxy`
  String get chainTargetProxy {
    return Intl.message('Proxy', name: 'chainTargetProxy', desc: '', args: []);
  }

  /// `Chain`
  String get chainTitle {
    return Intl.message('Chain', name: 'chainTitle', desc: '', args: []);
  }

  /// `Adaptive path`
  String get systemExplicitAdapt {
    return Intl.message(
      'Adaptive path',
      name: 'systemExplicitAdapt',
      desc: '',
      args: [],
    );
  }

  /// `If traffic stalls, check immediately and only switch the manual group carrying it. Two failures on different check addresses are required, then stuck connections are released. Automatic groups can no longer fall back to direct. The subscription is not edited.`
  String get systemExplicitAdaptDesc {
    return Intl.message(
      'If traffic stalls, check immediately and only switch the manual group carrying it. Two failures on different check addresses are required, then stuck connections are released. Automatic groups can no longer fall back to direct. The subscription is not edited.',
      name: 'systemExplicitAdaptDesc',
      desc: '',
      args: [],
    );
  }

  /// `Settings application unconfirmed`
  String get systemExplicitApplyState {
    return Intl.message(
      'Settings application unconfirmed',
      name: 'systemExplicitApplyState',
      desc: '',
      args: [],
    );
  }

  /// `Could not confirm these settings were applied to the current profile: {error}`
  String systemExplicitApplyUnconfirmed(Object error) {
    return Intl.message(
      'Could not confirm these settings were applied to the current profile: $error',
      name: 'systemExplicitApplyUnconfirmed',
      desc: '',
      args: [error],
    );
  }

  /// `Block ads`
  String get systemExplicitBlockAds {
    return Intl.message(
      'Block ads',
      name: 'systemExplicitBlockAds',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. Rejects ad domains via the Mihomo GEOSITE category-ads-all category. Replaces only same-category ad rules in the profile; unrelated rules remain.`
  String get systemExplicitBlockAdsDesc {
    return Intl.message(
      'Off by default. Rejects ad domains via the Mihomo GEOSITE category-ads-all category. Replaces only same-category ad rules in the profile; unrelated rules remain.',
      name: 'systemExplicitBlockAdsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Block all UDP inside VPN`
  String get systemExplicitBlockTunUdp {
    return Intl.message(
      'Block all UDP inside VPN',
      name: 'systemExplicitBlockTunUdp',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. Drops IPv4/IPv6 UDP entering this app’s TUN, including UDP DNS, regardless of routing mode. Calls, video, QUIC, games and DNS may fail. TCP/TLS, disguised traffic and traffic outside the VPN are not covered; inactive when VPN is stopped.`
  String get systemExplicitBlockTunUdpDesc {
    return Intl.message(
      'Off by default. Drops IPv4/IPv6 UDP entering this app’s TUN, including UDP DNS, regardless of routing mode. Calls, video, QUIC, games and DNS may fail. TCP/TLS, disguised traffic and traffic outside the VPN are not covered; inactive when VPN is stopped.',
      name: 'systemExplicitBlockTunUdpDesc',
      desc: '',
      args: [],
    );
  }

  /// `Block WebRTC/STUN/TURN`
  String get systemExplicitBlockWebRtc {
    return Intl.message(
      'Block WebRTC/STUN/TURN',
      name: 'systemExplicitBlockWebRtc',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. Rejects hostnames containing stun/turn and Google STUN by domain, plus UDP 3478-3480, 5349-5355 and 19302-19305. May disrupt calls; disguised traffic is not covered, so it cannot block all WebRTC.`
  String get systemExplicitBlockWebRtcDesc {
    return Intl.message(
      'Off by default. Rejects hostnames containing stun/turn and Google STUN by domain, plus UDP 3478-3480, 5349-5355 and 19302-19305. May disrupt calls; disguised traffic is not covered, so it cannot block all WebRTC.',
      name: 'systemExplicitBlockWebRtcDesc',
      desc: '',
      args: [],
    );
  }

  /// `China IPs and domains direct`
  String get systemExplicitChinaDirect {
    return Intl.message(
      'China IPs and domains direct',
      name: 'systemExplicitChinaDirect',
      desc: '',
      args: [],
    );
  }

  /// `Uses Mihomo GEOIP/GEOSITE China rules. Replaces only same-category China IP/domain rules; unrelated rules remain.`
  String get systemExplicitChinaDirectDesc {
    return Intl.message(
      'Uses Mihomo GEOIP/GEOSITE China rules. Replaces only same-category China IP/domain rules; unrelated rules remain.',
      name: 'systemExplicitChinaDirectDesc',
      desc: '',
      args: [],
    );
  }

  /// `Routing options are not active`
  String get systemExplicitInactive {
    return Intl.message(
      'Routing options are not active',
      name: 'systemExplicitInactive',
      desc: '',
      args: [],
    );
  }

  /// `The current mode bypasses these rules. Saved choices resume in rule mode; notification privacy remains enabled.`
  String get systemExplicitInactiveDesc {
    return Intl.message(
      'The current mode bypasses these rules. Saved choices resume in rule mode; notification privacy remains enabled.',
      name: 'systemExplicitInactiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `Applied after scripts and the profile without editing it. Routing options pause in global or direct mode and saved choices resume in rule mode.`
  String get systemExplicitIntro {
    return Intl.message(
      'Applied after scripts and the profile without editing it. Routing options pause in global or direct mode and saved choices resume in rule mode.',
      name: 'systemExplicitIntro',
      desc: '',
      args: [],
    );
  }

  /// `LAN IPs and domains direct`
  String get systemExplicitLanDirect {
    return Intl.message(
      'LAN IPs and domains direct',
      name: 'systemExplicitLanDirect',
      desc: '',
      args: [],
    );
  }

  /// `Matches private, loopback and link-local ranges plus .local, .lan and home.arpa; direct traffic bypasses proxies.`
  String get systemExplicitLanDirectDesc {
    return Intl.message(
      'Matches private, loopback and link-local ranges plus .local, .lan and home.arpa; direct traffic bypasses proxies.',
      name: 'systemExplicitLanDirectDesc',
      desc: '',
      args: [],
    );
  }

  /// `Last switch`
  String get systemExplicitLastSwitch {
    return Intl.message(
      'Last switch',
      name: 'systemExplicitLastSwitch',
      desc: '',
      args: [],
    );
  }

  /// `DNS and VPN-disconnect limits`
  String get systemExplicitLimits {
    return Intl.message(
      'DNS and VPN-disconnect limits',
      name: 'systemExplicitLimits',
      desc: '',
      args: [],
    );
  }

  /// `DNS is handled only for traffic routed through this app’s TUN and core DNS hijack. System VPN exclusions/bypass and app-encrypted DoH/DoT are not universally covered. VPN-disconnect lockdown must be enabled in Android system VPN settings (“Always-on” and “Block connections without VPN”, if offered); this app cannot enforce that system lock.`
  String get systemExplicitLimitsDesc {
    return Intl.message(
      'DNS is handled only for traffic routed through this app’s TUN and core DNS hijack. System VPN exclusions/bypass and app-encrypted DoH/DoT are not universally covered. VPN-disconnect lockdown must be enabled in Android system VPN settings (“Always-on” and “Block connections without VPN”, if offered); this app cannot enforce that system lock.',
      name: 'systemExplicitLimitsDesc',
      desc: '',
      args: [],
    );
  }

  /// `None yet`
  String get systemExplicitNoneYet {
    return Intl.message(
      'None yet',
      name: 'systemExplicitNoneYet',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get systemExplicitPrivacy {
    return Intl.message(
      'Privacy',
      name: 'systemExplicitPrivacy',
      desc: '',
      args: [],
    );
  }

  /// `Hides the profile name in notifications and blocks local discovery.`
  String get systemExplicitPrivacyDesc {
    return Intl.message(
      'Hides the profile name in notifications and blocks local discovery.',
      name: 'systemExplicitPrivacyDesc',
      desc: '',
      args: [],
    );
  }

  /// `This option needs rule mode. Switching restores saved explicit routing choices.`
  String get systemExplicitRuleModeDesc {
    return Intl.message(
      'This option needs rule mode. Switching restores saved explicit routing choices.',
      name: 'systemExplicitRuleModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rule mode was not applied; option not enabled.`
  String get systemExplicitRuleModeNotApplied {
    return Intl.message(
      'Rule mode was not applied; option not enabled.',
      name: 'systemExplicitRuleModeNotApplied',
      desc: '',
      args: [],
    );
  }

  /// `Switch to rule mode?`
  String get systemExplicitRuleModeTitle {
    return Intl.message(
      'Switch to rule mode?',
      name: 'systemExplicitRuleModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Adaptive path, privacy, China direct`
  String get systemExplicitSubtitle {
    return Intl.message(
      'Adaptive path, privacy, China direct',
      name: 'systemExplicitSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch`
  String get systemExplicitSwitch {
    return Intl.message(
      'Switch',
      name: 'systemExplicitSwitch',
      desc: '',
      args: [],
    );
  }

  /// `China adaptation`
  String get systemExplicitTitle {
    return Intl.message(
      'China adaptation',
      name: 'systemExplicitTitle',
      desc: '',
      args: [],
    );
  }

  /// `Recommended combination`
  String get systemExplicitRecommend {
    return Intl.message(
      'Recommended combination',
      name: 'systemExplicitRecommend',
      desc: '',
      args: [],
    );
  }

  /// `One tap turns on the recommended combination: privacy protection, blocking common WebRTC leaks, and ad blocking. Every other option keeps its current state. Auto-set system DNS stays in Settings \u2192 Network and takes effect on desktop only.`
  String get systemExplicitRecommendDesc {
    return Intl.message(
      'One tap turns on the recommended combination: privacy protection, blocking common WebRTC leaks, and ad blocking. Every other option keeps its current state. Auto-set system DNS stays in Settings \\u2192 Network and takes effect on desktop only.',
      name: 'systemExplicitRecommendDesc',
      desc: '',
      args: [],
    );
  }

  /// `Turn on recommended`
  String get systemExplicitTurnOnRecommended {
    return Intl.message(
      'Turn on recommended',
      name: 'systemExplicitTurnOnRecommended',
      desc: '',
      args: [],
    );
  }

  /// `Recommended combination enabled`
  String get systemExplicitRecommendEnabled {
    return Intl.message(
      'Recommended combination enabled',
      name: 'systemExplicitRecommendEnabled',
      desc: '',
      args: [],
    );
  }

  /// `The recommended combination is already fully enabled`
  String get systemExplicitRecommendAlreadyOn {
    return Intl.message(
      'The recommended combination is already fully enabled',
      name: 'systemExplicitRecommendAlreadyOn',
      desc: '',
      args: [],
    );
  }

  /// `China direct and LAN direct only work in rule mode; they contradict global/direct routing. Switching restores your saved choices. Interception options work in every mode and are unaffected.`
  String get systemExplicitDirectExceptionModeDesc {
    return Intl.message(
      'China direct and LAN direct only work in rule mode; they contradict global/direct routing. Switching restores your saved choices. Interception options work in every mode and are unaffected.',
      name: 'systemExplicitDirectExceptionModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Direct exceptions are not active in this mode`
  String get systemExplicitExceptionsInactive {
    return Intl.message(
      'Direct exceptions are not active in this mode',
      name: 'systemExplicitExceptionsInactive',
      desc: '',
      args: [],
    );
  }

  /// `China direct and LAN direct only apply in rule mode. Interception options (privacy, WebRTC, ads) stay active in every mode.`
  String get systemExplicitExceptionsInactiveDesc {
    return Intl.message(
      'China direct and LAN direct only apply in rule mode. Interception options (privacy, WebRTC, ads) stay active in every mode.',
      name: 'systemExplicitExceptionsInactiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `Interception is active in this mode`
  String get systemExplicitInterceptionActive {
    return Intl.message(
      'Interception is active in this mode',
      name: 'systemExplicitInterceptionActive',
      desc: '',
      args: [],
    );
  }

  /// `Privacy, WebRTC and ad blocking keep working in global/direct mode.`
  String get systemExplicitInterceptionActiveDesc {
    return Intl.message(
      'Privacy, WebRTC and ad blocking keep working in global/direct mode.',
      name: 'systemExplicitInterceptionActiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `The profile chosen as the chain exit no longer exists. Please reselect the exit profile in the chain settings.`
  String get chainStaleExitProfile {
    return Intl.message(
      'The profile chosen as the chain exit no longer exists. Please reselect the exit profile in the chain settings.',
      name: 'chainStaleExitProfile',
      desc: '',
      args: [],
    );
  }

  /// `The group or node chosen as the chain exit is no longer in the exit profile. Please reselect the exit in the chain settings.`
  String get chainStaleExitTarget {
    return Intl.message(
      'The group or node chosen as the chain exit is no longer in the exit profile. Please reselect the exit in the chain settings.',
      name: 'chainStaleExitTarget',
      desc: '',
      args: [],
    );
  }

  /// `The group or node chosen as the chain entry is no longer in the current profile. Please reselect the entry in the chain settings.`
  String get chainStaleEntry {
    return Intl.message(
      'The group or node chosen as the chain entry is no longer in the current profile. Please reselect the entry in the chain settings.',
      name: 'chainStaleEntry',
      desc: '',
      args: [],
    );
  }

  /// `The rule-set file served for this rule set does not match the type declared in the profile. The file generated by the subscription or converter is usually at fault. What to do: report it to the source, or switch to another source and sync again.`
  String get ruleSetFileMismatch {
    return Intl.message(
      'The rule-set file served for this rule set does not match the type declared in the profile. The file generated by the subscription or converter is usually at fault. What to do: report it to the source, or switch to another source and sync again.',
      name: 'ruleSetFileMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Some bundled rule files did not match the signed bundle — their contents differed from the verified copy inside the bundle, possibly due to file corruption or tampering — so they were restored from the bundle, and the unverified copies were NOT used. Nothing needs to be done: this protection is automatic. If it keeps happening, reinstall the app from the official release.`
  String get bundledRuleSetsRestored {
    return Intl.message(
      'Some bundled rule files did not match the signed bundle — their contents differed from the verified copy inside the bundle, possibly due to file corruption or tampering — so they were restored from the bundle, and the unverified copies were NOT used. Nothing needs to be done: this protection is automatic. If it keeps happening, reinstall the app from the official release.',
      name: 'bundledRuleSetsRestored',
      desc: '',
      args: [],
    );
  }

  /// `The chain exit must be chosen from another profile. Please reselect the exit in the chain settings.`
  String get chainStaleExitSameProfile {
    return Intl.message(
      'The chain exit must be chosen from another profile. Please reselect the exit in the chain settings.',
      name: 'chainStaleExitSameProfile',
      desc: '',
      args: [],
    );
  }

  /// `The saved chain settings could not be read (the stored data may be corrupted), so chain landing is NOT in effect. What to do: reselect the entry and exit in the chain settings, or clear the chain settings and try again.`
  String get chainSettingsLoadFailed {
    return Intl.message(
      'The saved chain settings could not be read (the stored data may be corrupted), so chain landing is NOT in effect. What to do: reselect the entry and exit in the chain settings, or clear the chain settings and try again.',
      name: 'chainSettingsLoadFailed',
      desc: '',
      args: [],
    );
  }

  /// `Please do not enable a script on the exit profile.`
  String get chainExitScriptHint {
    return Intl.message(
      'Please do not enable a script on the exit profile.',
      name: 'chainExitScriptHint',
      desc: '',
      args: [],
    );
  }

  /// `What to do: wait a few seconds and try again; if it keeps failing, fully quit the app and reopen it; if it still fails, send us a screenshot of this message.`
  String get restartCoreFailedSolution {
    return Intl.message(
      'What to do: wait a few seconds and try again; if it keeps failing, fully quit the app and reopen it; if it still fails, send us a screenshot of this message.',
      name: 'restartCoreFailedSolution',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't switch to the new profile, so the previous profile was restored. Reason: {reason}. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.`
  String profileSwitchFailedRollbackReason(Object reason) {
    return Intl.message(
      'Couldn\'t switch to the new profile, so the previous profile was restored. Reason: $reason. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.',
      name: 'profileSwitchFailedRollbackReason',
      desc: '',
      args: [reason],
    );
  }

  /// `Couldn't switch profiles; the current profile is unchanged. Reason: {reason}. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.`
  String profileSwitchFailedReason(Object reason) {
    return Intl.message(
      'Couldn\'t switch profiles; the current profile is unchanged. Reason: $reason. What to do: re-import this profile, then switch again; for a subscription profile, update it to the latest content first; if it still fails, send us a screenshot of this message.',
      name: 'profileSwitchFailedReason',
      desc: '',
      args: [reason],
    );
  }

  /// `Failed to update profile {name}. Reason: {reason}. What to do: make sure the phone's network can open web pages and the subscription link has not expired (check with your provider), then tap the profile's update button to retry.`
  String profileUpdateFailed(Object name, Object reason) {
    return Intl.message(
      'Failed to update profile $name. Reason: $reason. What to do: make sure the phone\'s network can open web pages and the subscription link has not expired (check with your provider), then tap the profile\'s update button to retry.',
      name: 'profileUpdateFailed',
      desc: '',
      args: [name, reason],
    );
  }

  /// `Profile {name} failed to update automatically. Reason: {reason}. What to do: make sure the phone's network can open web pages and the subscription link has not expired (check with your provider); if you need it now, tap the profile's update button to update manually.`
  String profileAutoUpdateFailed(Object name, Object reason) {
    return Intl.message(
      'Profile $name failed to update automatically. Reason: $reason. What to do: make sure the phone\'s network can open web pages and the subscription link has not expired (check with your provider); if you need it now, tap the profile\'s update button to update manually.',
      name: 'profileAutoUpdateFailed',
      desc: '',
      args: [name, reason],
    );
  }

  /// `And {count} more also failed to update.`
  String profileAutoUpdateFailedMore(Object count) {
    return Intl.message(
      'And $count more also failed to update.',
      name: 'profileAutoUpdateFailedMore',
      desc: '',
      args: [count],
    );
  }

  /// `Couldn't start or stop the service. Reason: {reason}. What to do: if the reason says a port is already in use, close the other proxy app using that port, or pick a different port in More → Core Configuration → General; if the reason points at the profile, switch to a profile that imports cleanly; if it still fails, fully quit the app, reopen it, and try again.`
  String serviceStartStopFailed(Object reason) {
    return Intl.message(
      'Couldn\'t start or stop the service. Reason: $reason. What to do: if the reason says a port is already in use, close the other proxy app using that port, or pick a different port in More → Core Configuration → General; if the reason points at the profile, switch to a profile that imports cleanly; if it still fails, fully quit the app, reopen it, and try again.',
      name: 'serviceStartStopFailed',
      desc: '',
      args: [reason],
    );
  }

  /// `Load failed: the profile references the rule set "{name}", but the final config does not contain it, so the kernel cannot load it. What to do: (1) if the subscription itself carries this reference, ask your provider for a complete config including the full rule-providers section, or import a different complete profile; (2) it may also be a leftover reference in DNS settings — go to More → Core Configuration → DNS, check fake-ip-filter and nameserver-policy, delete any entry containing "{name}", then try again.`
  String ruleSetMissing(Object name) {
    return Intl.message(
      'Load failed: the profile references the rule set "$name", but the final config does not contain it, so the kernel cannot load it. What to do: (1) if the subscription itself carries this reference, ask your provider for a complete config including the full rule-providers section, or import a different complete profile; (2) it may also be a leftover reference in DNS settings — go to More → Core Configuration → DNS, check fake-ip-filter and nameserver-policy, delete any entry containing "$name", then try again.',
      name: 'ruleSetMissing',
      desc: '',
      args: [name],
    );
  }

  /// `Chain`
  String get chainBadge {
    return Intl.message('Chain', name: 'chainBadge', desc: '', args: []);
  }

  /// `Node library`
  String get nodeLibrary {
    return Intl.message(
      'Node library',
      name: 'nodeLibrary',
      desc: '',
      args: [],
    );
  }

  /// `Saved single nodes, front proxies and sharing`
  String get nodeLibraryMountDesc {
    return Intl.message(
      'Saved single nodes, front proxies and sharing',
      name: 'nodeLibraryMountDesc',
      desc: '',
      args: [],
    );
  }

  /// `Import nodes`
  String get nodeImport {
    return Intl.message('Import nodes', name: 'nodeImport', desc: '', args: []);
  }

  /// `From clipboard`
  String get nodeImportClipboard {
    return Intl.message(
      'From clipboard',
      name: 'nodeImportClipboard',
      desc: '',
      args: [],
    );
  }

  /// `Scan QR code`
  String get nodeImportScan {
    return Intl.message(
      'Scan QR code',
      name: 'nodeImportScan',
      desc: '',
      args: [],
    );
  }

  /// `From QR image`
  String get nodeImportImage {
    return Intl.message(
      'From QR image',
      name: 'nodeImportImage',
      desc: '',
      args: [],
    );
  }

  /// `From file`
  String get nodeImportFile {
    return Intl.message(
      'From file',
      name: 'nodeImportFile',
      desc: '',
      args: [],
    );
  }

  /// `Paste text`
  String get nodeImportPaste {
    return Intl.message(
      'Paste text',
      name: 'nodeImportPaste',
      desc: '',
      args: [],
    );
  }

  /// `One link per line, a Base64 blob, or YAML`
  String get nodeImportPasteHint {
    return Intl.message(
      'One link per line, a Base64 blob, or YAML',
      name: 'nodeImportPasteHint',
      desc: '',
      args: [],
    );
  }

  /// `Nothing importable was found`
  String get nodeImportNothing {
    return Intl.message(
      'Nothing importable was found',
      name: 'nodeImportNothing',
      desc: '',
      args: [],
    );
  }

  /// `Import result`
  String get nodeImportResultTitle {
    return Intl.message(
      'Import result',
      name: 'nodeImportResultTitle',
      desc: '',
      args: [],
    );
  }

  /// `{added} added, {skipped} skipped`
  String nodeImportResultDesc(Object added, Object skipped) {
    return Intl.message(
      '$added added, $skipped skipped',
      name: 'nodeImportResultDesc',
      desc: '',
      args: [added, skipped],
    );
  }

  /// `Export all as YAML`
  String get nodeExportAll {
    return Intl.message(
      'Export all as YAML',
      name: 'nodeExportAll',
      desc: '',
      args: [],
    );
  }

  /// `Copy node link`
  String get nodeShareUri {
    return Intl.message(
      'Copy node link',
      name: 'nodeShareUri',
      desc: '',
      args: [],
    );
  }

  /// `Copy YAML`
  String get nodeShareYaml {
    return Intl.message('Copy YAML', name: 'nodeShareYaml', desc: '', args: []);
  }

  /// `This node type has no link form; nothing was copied. Use YAML instead`
  String get nodeShareYamlOnly {
    return Intl.message(
      'This node type has no link form; nothing was copied. Use YAML instead',
      name: 'nodeShareYamlOnly',
      desc: '',
      args: [],
    );
  }

  /// `Copied`
  String get nodeCopied {
    return Intl.message('Copied', name: 'nodeCopied', desc: '', args: []);
  }

  /// `No nodes yet. Import the first one from the + menu`
  String get nodeLibraryEmpty {
    return Intl.message(
      'No nodes yet. Import the first one from the + menu',
      name: 'nodeLibraryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Node name`
  String get nodeName {
    return Intl.message('Node name', name: 'nodeName', desc: '', args: []);
  }

  /// `Front proxy`
  String get nodeFrontProxy {
    return Intl.message(
      'Front proxy',
      name: 'nodeFrontProxy',
      desc: '',
      args: [],
    );
  }

  /// `Landing nodes dial through this proxy or group; empty means direct`
  String get nodeFrontProxyHint {
    return Intl.message(
      'Landing nodes dial through this proxy or group; empty means direct',
      name: 'nodeFrontProxyHint',
      desc: '',
      args: [],
    );
  }

  /// `Node definition (YAML)`
  String get nodeDefinition {
    return Intl.message(
      'Node definition (YAML)',
      name: 'nodeDefinition',
      desc: '',
      args: [],
    );
  }

  /// `Not a complete node: a name, type, server and port are required`
  String get nodeInvalidDefinition {
    return Intl.message(
      'Not a complete node: a name, type, server and port are required',
      name: 'nodeInvalidDefinition',
      desc: '',
      args: [],
    );
  }

  /// `Add node`
  String get nodeAdd {
    return Intl.message('Add node', name: 'nodeAdd', desc: '', args: []);
  }

  /// `Add node`
  String get addNode {
    return Intl.message('Add node', name: 'addNode', desc: '', args: []);
  }

  /// `Share links, Base64 and YAML snippets are supported`
  String get nodeClipboardDesc {
    return Intl.message(
      'Share links, Base64 and YAML snippets are supported',
      name: 'nodeClipboardDesc',
      desc: '',
      args: [],
    );
  }

  /// `Scan a node share QR code`
  String get nodeQrcodeDesc {
    return Intl.message(
      'Scan a node share QR code',
      name: 'nodeQrcodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Read nodes from a file`
  String get nodeFileDesc {
    return Intl.message(
      'Read nodes from a file',
      name: 'nodeFileDesc',
      desc: '',
      args: [],
    );
  }

  /// `Share links, Base64 and YAML are supported`
  String get nodeManualDesc {
    return Intl.message(
      'Share links, Base64 and YAML are supported',
      name: 'nodeManualDesc',
      desc: '',
      args: [],
    );
  }

  /// `Register Cloudflare WARP`
  String get registerWarp {
    return Intl.message(
      'Register Cloudflare WARP',
      name: 'registerWarp',
      desc: '',
      args: [],
    );
  }

  /// `Create a WireGuard landing node`
  String get registerWarpDesc {
    return Intl.message(
      'Create a WireGuard landing node',
      name: 'registerWarpDesc',
      desc: '',
      args: [],
    );
  }

  /// `A new WARP device will be registered with Cloudflare. By continuing you agree to {terms}.`
  String registerWarpTip(Object terms) {
    return Intl.message(
      'A new WARP device will be registered with Cloudflare. By continuing you agree to $terms.',
      name: 'registerWarpTip',
      desc: '',
      args: [terms],
    );
  }

  /// `the Cloudflare Terms of Service`
  String get cloudflareTerms {
    return Intl.message(
      'the Cloudflare Terms of Service',
      name: 'cloudflareTerms',
      desc: '',
      args: [],
    );
  }

  /// `WARP registration failed`
  String get registerWarpFailed {
    return Intl.message(
      'WARP registration failed',
      name: 'registerWarpFailed',
      desc: '',
      args: [],
    );
  }

  /// `Skipped {count} invalid nodes`
  String nodeImportSkipped(Object count) {
    return Intl.message(
      'Skipped $count invalid nodes',
      name: 'nodeImportSkipped',
      desc: '',
      args: [count],
    );
  }

  /// `No valid nodes found`
  String get nodeImportEmpty {
    return Intl.message(
      'No valid nodes found',
      name: 'nodeImportEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Front {name} is missing, connecting directly`
  String frontMissing(Object name) {
    return Intl.message(
      'Front $name is missing, connecting directly',
      name: 'frontMissing',
      desc: '',
      args: [name],
    );
  }

  /// `Front proxy`
  String get frontProxy {
    return Intl.message('Front proxy', name: 'frontProxy', desc: '', args: []);
  }

  /// `Landing node`
  String get landingNode {
    return Intl.message(
      'Landing node',
      name: 'landingNode',
      desc: '',
      args: [],
    );
  }

  /// `Regular node`
  String get regularNode {
    return Intl.message(
      'Regular node',
      name: 'regularNode',
      desc: '',
      args: [],
    );
  }

  /// `Connects through the chosen front proxy and joins the selected proxy groups`
  String get landingNodeDesc {
    return Intl.message(
      'Connects through the chosen front proxy and joins the selected proxy groups',
      name: 'landingNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connects directly and joins the selected proxy groups`
  String get regularNodeDesc {
    return Intl.message(
      'Connects directly and joins the selected proxy groups',
      name: 'regularNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Node role`
  String get nodeRole {
    return Intl.message('Node role', name: 'nodeRole', desc: '', args: []);
  }

  /// `Apply to managed profiles`
  String get applyManaged {
    return Intl.message(
      'Apply to managed profiles',
      name: 'applyManaged',
      desc: '',
      args: [],
    );
  }

  /// `Applies to all profiles in managed mode at the same time`
  String get applyManagedDesc {
    return Intl.message(
      'Applies to all profiles in managed mode at the same time',
      name: 'applyManagedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Inject into this profile`
  String get injectNode {
    return Intl.message(
      'Inject into this profile',
      name: 'injectNode',
      desc: '',
      args: [],
    );
  }

  /// `Only applies to the current profile in non-managed mode`
  String get injectNodeDesc {
    return Intl.message(
      'Only applies to the current profile in non-managed mode',
      name: 'injectNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Proxy groups become selectable after the current profile is loaded`
  String get injectNodeEmpty {
    return Intl.message(
      'Proxy groups become selectable after the current profile is loaded',
      name: 'injectNodeEmpty',
      desc: '',
      args: [],
    );
  }

  /// `When the region group does not exist, the node is used as a regular node.`
  String get managedNodeTip {
    return Intl.message(
      'When the region group does not exist, the node is used as a regular node.',
      name: 'managedNodeTip',
      desc: '',
      args: [],
    );
  }

  /// `The current front node does not support UDP. Please check the configuration.`
  String get frontUdpUnsupported {
    return Intl.message(
      'The current front node does not support UDP. Please check the configuration.',
      name: 'frontUdpUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Add to proxy groups`
  String get joinGroups {
    return Intl.message(
      'Add to proxy groups',
      name: 'joinGroups',
      desc: '',
      args: [],
    );
  }

  /// `Choose a node or group`
  String get chooseFront {
    return Intl.message(
      'Choose a node or group',
      name: 'chooseFront',
      desc: '',
      args: [],
    );
  }

  /// `Connectivity test`
  String get connectivityTest {
    return Intl.message(
      'Connectivity test',
      name: 'connectivityTest',
      desc: '',
      args: [],
    );
  }

  /// `Check whether this node's route is working`
  String get connectivityTestDesc {
    return Intl.message(
      'Check whether this node\'s route is working',
      name: 'connectivityTestDesc',
      desc: '',
      args: [],
    );
  }

  /// `Unreachable`
  String get nodeTestFailed {
    return Intl.message(
      'Unreachable',
      name: 'nodeTestFailed',
      desc: '',
      args: [],
    );
  }

  /// `Clipboard, QR code, file or manual`
  String get addNodeDesc {
    return Intl.message(
      'Clipboard, QR code, file or manual',
      name: 'addNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `No nodes yet, add one first`
  String get nullNodeDesc {
    return Intl.message(
      'No nodes yet, add one first',
      name: 'nullNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Node Sorting`
  String get nodesSort {
    return Intl.message('Node Sorting', name: 'nodesSort', desc: '', args: []);
  }

  /// `Display Settings`
  String get mediaUnlockDisplaySettings {
    return Intl.message(
      'Display Settings',
      name: 'mediaUnlockDisplaySettings',
      desc: '',
      args: [],
    );
  }

  /// `Misc Settings`
  String get mediaUnlockMiscSettings {
    return Intl.message(
      'Misc Settings',
      name: 'mediaUnlockMiscSettings',
      desc: '',
      args: [],
    );
  }

  /// `More Streaming Unlock Items`
  String get mediaUnlockMoreStreamingPlatforms {
    return Intl.message(
      'More Streaming Unlock Items',
      name: 'mediaUnlockMoreStreamingPlatforms',
      desc: '',
      args: [],
    );
  }

  /// `Show more IP details`
  String get mediaUnlockExtraDetails {
    return Intl.message(
      'Show more IP details',
      name: 'mediaUnlockExtraDetails',
      desc: '',
      args: [],
    );
  }

  /// `Auto refresh on node change`
  String get mediaUnlockRefreshOnNodeChange {
    return Intl.message(
      'Auto refresh on node change',
      name: 'mediaUnlockRefreshOnNodeChange',
      desc: '',
      args: [],
    );
  }

  /// `Show colored icons by default`
  String get mediaUnlockColorfulIcons {
    return Intl.message(
      'Show colored icons by default',
      name: 'mediaUnlockColorfulIcons',
      desc: '',
      args: [],
    );
  }

  /// `Partially refresh based on current category`
  String get mediaUnlockRefreshByCategory {
    return Intl.message(
      'Partially refresh based on current category',
      name: 'mediaUnlockRefreshByCategory',
      desc: '',
      args: [],
    );
  }

  /// `Pin up to 3 items on widget`
  String get mediaUnlockPinnedSettingsDesc {
    return Intl.message(
      'Pin up to 3 items on widget',
      name: 'mediaUnlockPinnedSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `You can select up to 3 items`
  String get mediaUnlockSelectLimit {
    return Intl.message(
      'You can select up to 3 items',
      name: 'mediaUnlockSelectLimit',
      desc: '',
      args: [],
    );
  }

  /// `Batch Node Test`
  String get mediaBatchTest {
    return Intl.message(
      'Batch Node Test',
      name: 'mediaBatchTest',
      desc: '',
      args: [],
    );
  }

  /// `{done}/{total} tested · {unlocked} available`
  String mediaBatchSummary(Object done, Object total, Object unlocked) {
    return Intl.message(
      '$done/$total tested · $unlocked available',
      name: 'mediaBatchSummary',
      desc: '',
      args: [done, total, unlocked],
    );
  }

  /// `No nodes to test`
  String get mediaBatchNoNodes {
    return Intl.message(
      'No nodes to test',
      name: 'mediaBatchNoNodes',
      desc: '',
      args: [],
    );
  }

  /// `All reachable`
  String get connectivityAllReachable {
    return Intl.message(
      'All reachable',
      name: 'connectivityAllReachable',
      desc: '',
      args: [],
    );
  }

  /// `Partially reachable`
  String get connectivityPartiallyReachable {
    return Intl.message(
      'Partially reachable',
      name: 'connectivityPartiallyReachable',
      desc: '',
      args: [],
    );
  }

  /// `None reachable`
  String get connectivityNoneReachable {
    return Intl.message(
      'None reachable',
      name: 'connectivityNoneReachable',
      desc: '',
      args: [],
    );
  }

  /// `Not tested yet`
  String get connectivityNotTested {
    return Intl.message(
      'Not tested yet',
      name: 'connectivityNotTested',
      desc: '',
      args: [],
    );
  }

  /// `Testing…`
  String get connectivityTesting {
    return Intl.message(
      'Testing…',
      name: 'connectivityTesting',
      desc: '',
      args: [],
    );
  }

  /// `Unreachable`
  String get connectivityUnreachable {
    return Intl.message(
      'Unreachable',
      name: 'connectivityUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Exit checks`
  String get connectivityExitTargets {
    return Intl.message(
      'Exit checks',
      name: 'connectivityExitTargets',
      desc: '',
      args: [],
    );
  }

  /// `Domestic checks`
  String get connectivityDomesticTargets {
    return Intl.message(
      'Domestic checks',
      name: 'connectivityDomesticTargets',
      desc: '',
      args: [],
    );
  }

  /// `Timed out — check that the current exit node works, or switch nodes and retry`
  String get connectivityTimeoutRemedy {
    return Intl.message(
      'Timed out — check that the current exit node works, or switch nodes and retry',
      name: 'connectivityTimeoutRemedy',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect — check the network and proxy state, make sure the core is running, then retry`
  String get connectivityFailedRemedy {
    return Intl.message(
      'Could not connect — check the network and proxy state, make sure the core is running, then retry',
      name: 'connectivityFailedRemedy',
      desc: '',
      args: [],
    );
  }

  /// `Unlock Check`
  String get mediaUnlock {
    return Intl.message(
      'Unlock Check',
      name: 'mediaUnlock',
      desc: '',
      args: [],
    );
  }

  /// `Manual input`
  String get manualInput {
    return Intl.message(
      'Manual input',
      name: 'manualInput',
      desc: '',
      args: [],
    );
  }

  /// `Zygisk DNS Enhancement`
  String get zygiskEnhance {
    return Intl.message(
      'Zygisk DNS Enhancement',
      name: 'zygiskEnhance',
      desc: '',
      args: [],
    );
  }

  /// `Split system DNS per app and isolate resolver caches. Needs root and Zygisk Next (or Magisk built-in Zygisk) with the enhancement module installed.`
  String get zygiskEnhanceDesc {
    return Intl.message(
      'Split system DNS per app and isolate resolver caches. Needs root and Zygisk Next (or Magisk built-in Zygisk) with the enhancement module installed.',
      name: 'zygiskEnhanceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Zygisk detected`
  String get zygiskStatusOk {
    return Intl.message(
      'Zygisk detected',
      name: 'zygiskStatusOk',
      desc: '',
      args: [],
    );
  }

  /// `Zygisk not detected`
  String get zygiskStatusMissing {
    return Intl.message(
      'Zygisk not detected',
      name: 'zygiskStatusMissing',
      desc: '',
      args: [],
    );
  }

  /// `A rooted device, Zygisk Next installed (or Zygisk enabled in Magisk), the AsteriskEnhance-style module installed and enabled, then a reboot. This app detects the setup; the module itself is installed from your root manager.`
  String get zygiskGuidePrereq {
    return Intl.message(
      'A rooted device, Zygisk Next installed (or Zygisk enabled in Magisk), the AsteriskEnhance-style module installed and enabled, then a reboot. This app detects the setup; the module itself is installed from your root manager.',
      name: 'zygiskGuidePrereq',
      desc: '',
      args: [],
    );
  }

  /// `1. Install Zygisk Next and the enhancement module in your root manager, enable both, and reboot.\n2. Back here, open Settings and turn on Zygisk DNS Enhancement; the status line should say Zygisk detected.\n3. Pick a root run mode (TPROXY, TUN2SOCKS or BPF2SOCKS) and start the proxy.`
  String get zygiskGuideSteps {
    return Intl.message(
      '1. Install Zygisk Next and the enhancement module in your root manager, enable both, and reboot.\n2. Back here, open Settings and turn on Zygisk DNS Enhancement; the status line should say Zygisk detected.\n3. Pick a root run mode (TPROXY, TUN2SOCKS or BPF2SOCKS) and start the proxy.',
      name: 'zygiskGuideSteps',
      desc: '',
      args: [],
    );
  }

  /// `Use it when system DNS leaks or apps bypass the proxy DNS: the enhancement routes the system resolver per app and keeps each app resolver cache separate, so name resolution follows the same split as the traffic.`
  String get zygiskGuideScenes {
    return Intl.message(
      'Use it when system DNS leaks or apps bypass the proxy DNS: the enhancement routes the system resolver per app and keeps each app resolver cache separate, so name resolution follows the same split as the traffic.',
      name: 'zygiskGuideScenes',
      desc: '',
      args: [],
    );
  }

  /// `Status says not detected: the module is not installed/enabled, or the device was not rebooted after installing — reboot and check again.\nEnhancement on but DNS unchanged: it only applies to the root modes listed in step 3; VPN mode and TUN (Root) manage DNS themselves.\nAn app loses network with it on: turn the enhancement off for that app in the module app list, or disable the enhancement entirely.`
  String get zygiskGuideTroubles {
    return Intl.message(
      'Status says not detected: the module is not installed/enabled, or the device was not rebooted after installing — reboot and check again.\nEnhancement on but DNS unchanged: it only applies to the root modes listed in step 3; VPN mode and TUN (Root) manage DNS themselves.\nAn app loses network with it on: turn the enhancement off for that app in the module app list, or disable the enhancement entirely.',
      name: 'zygiskGuideTroubles',
      desc: '',
      args: [],
    );
  }

  /// `The enhancement lives outside the app (a Zygisk module): uninstalling this app does not remove it, and removing it does not affect the app. Changing the toggle takes effect on the next proxy start.`
  String get zygiskGuideNotes {
    return Intl.message(
      'The enhancement lives outside the app (a Zygisk module): uninstalling this app does not remove it, and removing it does not affect the app. Changing the toggle takes effect on the next proxy start.',
      name: 'zygiskGuideNotes',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get usageTotalLabel {
    return Intl.message('Total', name: 'usageTotalLabel', desc: '', args: []);
  }

  /// `Remaining`
  String get usageRemainingLabel {
    return Intl.message(
      'Remaining',
      name: 'usageRemainingLabel',
      desc: '',
      args: [],
    );
  }

  /// `Expires`
  String get usageExpiryLabel {
    return Intl.message(
      'Expires',
      name: 'usageExpiryLabel',
      desc: '',
      args: [],
    );
  }

  /// `Layout Settings`
  String get homeLayoutSettings {
    return Intl.message(
      'Layout Settings',
      name: 'homeLayoutSettings',
      desc: '',
      args: [],
    );
  }

  /// `Panel Opacity`
  String get homeBandOpacity {
    return Intl.message(
      'Panel Opacity',
      name: 'homeBandOpacity',
      desc: '',
      args: [],
    );
  }

  /// `Track Width`
  String get homeTrackWidth {
    return Intl.message(
      'Track Width',
      name: 'homeTrackWidth',
      desc: '',
      args: [],
    );
  }

  /// `Module Spacing`
  String get homeModuleSpacing {
    return Intl.message(
      'Module Spacing',
      name: 'homeModuleSpacing',
      desc: '',
      args: [],
    );
  }

  /// `Connection`
  String get homeStatusLabel {
    return Intl.message(
      'Connection',
      name: 'homeStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Current subscription`
  String get homeSubscriptionLabel {
    return Intl.message(
      'Current subscription',
      name: 'homeSubscriptionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Duration`
  String get homeDurationLabel {
    return Intl.message(
      'Duration',
      name: 'homeDurationLabel',
      desc: '',
      args: [],
    );
  }

  /// `Node`
  String get homeGroupLabel {
    return Intl.message('Node', name: 'homeGroupLabel', desc: '', args: []);
  }

  /// `Running Mode`
  String get homeModeLabel {
    return Intl.message(
      'Running Mode',
      name: 'homeModeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Theme`
  String get homeZodiacLabel {
    return Intl.message('Theme', name: 'homeZodiacLabel', desc: '', args: []);
  }

  /// `Long-press to restart core`
  String get homePowerHint {
    return Intl.message(
      'Long-press to restart core',
      name: 'homePowerHint',
      desc: '',
      args: [],
    );
  }

  /// `On`
  String get homeSwitchOn {
    return Intl.message('On', name: 'homeSwitchOn', desc: '', args: []);
  }

  /// `Off`
  String get homeSwitchOff {
    return Intl.message('Off', name: 'homeSwitchOff', desc: '', args: []);
  }

  /// `Downlink`
  String get homeDownloadLabel {
    return Intl.message(
      'Downlink',
      name: 'homeDownloadLabel',
      desc: '',
      args: [],
    );
  }

  /// `Uplink`
  String get homeUploadLabel {
    return Intl.message('Uplink', name: 'homeUploadLabel', desc: '', args: []);
  }

  /// `Core usage`
  String get homeMemoryFootnote {
    return Intl.message(
      'Core usage',
      name: 'homeMemoryFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Half-masked`
  String get homeIntranetFootnote {
    return Intl.message(
      'Half-masked',
      name: 'homeIntranetFootnote',
      desc: '',
      args: [],
    );
  }

  /// `Used`
  String get usageUsedLabel {
    return Intl.message('Used', name: 'usageUsedLabel', desc: '', args: []);
  }

  /// `Text Size`
  String get homeFontScale {
    return Intl.message('Text Size', name: 'homeFontScale', desc: '', args: []);
  }

  /// `Text Color`
  String get homeLabelColor {
    return Intl.message(
      'Text Color',
      name: 'homeLabelColor',
      desc: '',
      args: [],
    );
  }

  /// `Custom Background`
  String get homeCustomBackground {
    return Intl.message(
      'Custom Background',
      name: 'homeCustomBackground',
      desc: '',
      args: [],
    );
  }

  /// `Choose Image`
  String get homePickImage {
    return Intl.message(
      'Choose Image',
      name: 'homePickImage',
      desc: '',
      args: [],
    );
  }

  /// `Clear`
  String get homeClear {
    return Intl.message('Clear', name: 'homeClear', desc: '', args: []);
  }

  /// `Default`
  String get homeFollowDefault {
    return Intl.message(
      'Default',
      name: 'homeFollowDefault',
      desc: '',
      args: [],
    );
  }

  /// `Reset`
  String get homeResetItem {
    return Intl.message('Reset', name: 'homeResetItem', desc: '', args: []);
  }

  /// `Subscription Converter`
  String get converterTitle {
    return Intl.message(
      'Subscription Converter',
      name: 'converterTitle',
      desc: '',
      args: [],
    );
  }

  /// `Convert subscriptions into ready-to-use configs right on this device — no account, no token, no server in between.`
  String get converterDesc {
    return Intl.message(
      'Convert subscriptions into ready-to-use configs right on this device — no account, no token, no server in between.',
      name: 'converterDesc',
      desc: '',
      args: [],
    );
  }

  /// `Convert subscriptions on this device`
  String get converterDescShort {
    return Intl.message(
      'Convert subscriptions on this device',
      name: 'converterDescShort',
      desc: '',
      args: [],
    );
  }

  /// `Convert & Import`
  String get converterImport {
    return Intl.message(
      'Convert & Import',
      name: 'converterImport',
      desc: '',
      args: [],
    );
  }

  /// `Convert a subscription locally and import it`
  String get converterImportDesc {
    return Intl.message(
      'Convert a subscription locally and import it',
      name: 'converterImportDesc',
      desc: '',
      args: [],
    );
  }

  /// `Converter Guide`
  String get converterGuideTitle {
    return Intl.message(
      'Converter Guide',
      name: 'converterGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `Subscription sources`
  String get converterSourcesLabel {
    return Intl.message(
      'Subscription sources',
      name: 'converterSourcesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Subscription links or node links, one per line or separated by | — several merge into one config`
  String get converterSourcesHint {
    return Intl.message(
      'Subscription links or node links, one per line or separated by | — several merge into one config',
      name: 'converterSourcesHint',
      desc: '',
      args: [],
    );
  }

  /// `Subscription name (optional)`
  String get converterNameLabel {
    return Intl.message(
      'Subscription name (optional)',
      name: 'converterNameLabel',
      desc: '',
      args: [],
    );
  }

  /// `Convert & import`
  String get converterImportButton {
    return Intl.message(
      'Convert & import',
      name: 'converterImportButton',
      desc: '',
      args: [],
    );
  }

  /// `Add at least one subscription source.`
  String get converterErrSourcesRequired {
    return Intl.message(
      'Add at least one subscription source.',
      name: 'converterErrSourcesRequired',
      desc: '',
      args: [],
    );
  }

  /// `What is this?`
  String get converterGuideWhatTitle {
    return Intl.message(
      'What is this?',
      name: 'converterGuideWhatTitle',
      desc: '',
      args: [],
    );
  }

  /// `Some subscriptions need converting before this app can use them: formats differ, nodes need grouping, and traffic and expiry info has to be carried over. This converter runs entirely on this device — the same conversion the standalone converter service performs, done locally. There is no account to create, no token to paste and no server in between: you paste subscription links (or pick a subscription you already have), tap convert, and the result is imported as a normal subscription. Updating that subscription later re-runs the conversion on this device, so fresh nodes arrive with the same groups and rules.`
  String get converterGuideWhatBody {
    return Intl.message(
      'Some subscriptions need converting before this app can use them: formats differ, nodes need grouping, and traffic and expiry info has to be carried over. This converter runs entirely on this device — the same conversion the standalone converter service performs, done locally. There is no account to create, no token to paste and no server in between: you paste subscription links (or pick a subscription you already have), tap convert, and the result is imported as a normal subscription. Updating that subscription later re-runs the conversion on this device, so fresh nodes arrive with the same groups and rules.',
      name: 'converterGuideWhatBody',
      desc: '',
      args: [],
    );
  }

  /// `Convert & import`
  String get converterGuideImportTitle {
    return Intl.message(
      'Convert & import',
      name: 'converterGuideImportTitle',
      desc: '',
      args: [],
    );
  }

  /// `Fill in the sources — subscription links or individual node links, one per line (the | separator also works). Several sources merge into a single config. Or tap “Use an existing subscription” to start from a subscription already in the app. Give it a name if you like, then tap Convert & import. Supported inputs: subscription URLs (Clash YAML, sing-box JSON, base64 lists and proxy-provider documents are all detected automatically) and direct node links (Shadowsocks, VMess, VLESS, Trojan, Hysteria2, TUIC, AnyTLS and HTTP(S) proxy endpoints). The converted config carries the standard layout: region groups that pick automatically, service groups, the rule sets, and the default proxy leading with automatic selection.`
  String get converterGuideImportBody {
    return Intl.message(
      'Fill in the sources — subscription links or individual node links, one per line (the | separator also works). Several sources merge into a single config. Or tap “Use an existing subscription” to start from a subscription already in the app. Give it a name if you like, then tap Convert & import. Supported inputs: subscription URLs (Clash YAML, sing-box JSON, base64 lists and proxy-provider documents are all detected automatically) and direct node links (Shadowsocks, VMess, VLESS, Trojan, Hysteria2, TUIC, AnyTLS and HTTP(S) proxy endpoints). The converted config carries the standard layout: region groups that pick automatically, service groups, the rule sets, and the default proxy leading with automatic selection.',
      name: 'converterGuideImportBody',
      desc: '',
      args: [],
    );
  }

  /// `When something goes wrong`
  String get converterGuideErrorsTitle {
    return Intl.message(
      'When something goes wrong',
      name: 'converterGuideErrorsTitle',
      desc: '',
      args: [],
    );
  }

  /// `No usable nodes: every source failed to produce a node — the links may be incomplete, the subscriptions empty or expired, or in a format the converter does not read. Try opening a source link in a browser to check it answers.\nAddress could not be opened: the device could not fetch a subscription at all. Check the network (the app fetches through the same guarded path as subscription downloads) and the address itself.\nA source that answers with an error page is skipped after several tries with different client identities; if at least one source yields nodes, the conversion still succeeds with those.\nConverted config rejected by the app: report the source to its provider — the converter only emits configs in the standard layout, so a rejection usually means the source itself was malformed.`
  String get converterGuideErrorsBody {
    return Intl.message(
      'No usable nodes: every source failed to produce a node — the links may be incomplete, the subscriptions empty or expired, or in a format the converter does not read. Try opening a source link in a browser to check it answers.\\nAddress could not be opened: the device could not fetch a subscription at all. Check the network (the app fetches through the same guarded path as subscription downloads) and the address itself.\\nA source that answers with an error page is skipped after several tries with different client identities; if at least one source yields nodes, the conversion still succeeds with those.\\nConverted config rejected by the app: report the source to its provider — the converter only emits configs in the standard layout, so a rejection usually means the source itself was malformed.',
      name: 'converterGuideErrorsBody',
      desc: '',
      args: [],
    );
  }

  /// `Privacy & your data`
  String get converterGuideDataTitle {
    return Intl.message(
      'Privacy & your data',
      name: 'converterGuideDataTitle',
      desc: '',
      args: [],
    );
  }

  /// `Everything happens on this device. The sources you paste, the nodes they contain and the converted config never leave the device, except for one thing: fetching your own subscription addresses, which is the same request any subscription update makes. No account, no token and no third-party service is involved, and nothing about your subscriptions is sent to the developer. The imported subscription stores its sources on the device so updates can re-convert locally; delete the subscription and its sources go with it.`
  String get converterGuideDataBody {
    return Intl.message(
      'Everything happens on this device. The sources you paste, the nodes they contain and the converted config never leave the device, except for one thing: fetching your own subscription addresses, which is the same request any subscription update makes. No account, no token and no third-party service is involved, and nothing about your subscriptions is sent to the developer. The imported subscription stores its sources on the device so updates can re-convert locally; delete the subscription and its sources go with it.',
      name: 'converterGuideDataBody',
      desc: '',
      args: [],
    );
  }

  /// `No usable nodes were found. Check that the sources are valid subscriptions and that the links are complete.`
  String get converterErrNoNodes {
    return Intl.message(
      'No usable nodes were found. Check that the sources are valid subscriptions and that the links are complete.',
      name: 'converterErrNoNodes',
      desc: '',
      args: [],
    );
  }

  /// `The subscription address could not be opened. Check the network connection and the address, then try again.`
  String get converterErrFetchFailed {
    return Intl.message(
      'The subscription address could not be opened. Check the network connection and the address, then try again.',
      name: 'converterErrFetchFailed',
      desc: '',
      args: [],
    );
  }

  /// `This content could not be recognized as a subscription. Paste a subscription link, a Clash or sing-box document, or node links.`
  String get converterErrUnrecognized {
    return Intl.message(
      'This content could not be recognized as a subscription. Paste a subscription link, a Clash or sing-box document, or node links.',
      name: 'converterErrUnrecognized',
      desc: '',
      args: [],
    );
  }

  /// `The subscription content is too large to convert on this device (limits: 32 MB per source, 64 MB in total). Remove some sources and try again.`
  String get converterErrTooBig {
    return Intl.message(
      'The subscription content is too large to convert on this device (limits: 32 MB per source, 64 MB in total). Remove some sources and try again.',
      name: 'converterErrTooBig',
      desc: '',
      args: [],
    );
  }

  /// `Too many nodes (over 20,000). Split the sources and convert them separately.`
  String get converterErrTooManyNodes {
    return Intl.message(
      'Too many nodes (over 20,000). Split the sources and convert them separately.',
      name: 'converterErrTooManyNodes',
      desc: '',
      args: [],
    );
  }

  /// `Use an existing subscription`
  String get converterPickExisting {
    return Intl.message(
      'Use an existing subscription',
      name: 'converterPickExisting',
      desc: '',
      args: [],
    );
  }

  /// `Total traffic (optional)`
  String get converterTrafficLabel {
    return Intl.message(
      'Total traffic (optional)',
      name: 'converterTrafficLabel',
      desc: '',
      args: [],
    );
  }

  /// `Used traffic (optional)`
  String get converterUsedLabel {
    return Intl.message(
      'Used traffic (optional)',
      name: 'converterUsedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Expiry date (optional)`
  String get converterExpireLabel {
    return Intl.message(
      'Expiry date (optional)',
      name: 'converterExpireLabel',
      desc: '',
      args: [],
    );
  }

  /// `Only used when a source does not report usage itself — e.g. total 1.5TB, used 200GB, expiry 2027-01-01.`
  String get converterUsageHint {
    return Intl.message(
      'Only used when a source does not report usage itself — e.g. total 1.5TB, used 200GB, expiry 2027-01-01.',
      name: 'converterUsageHint',
      desc: '',
      args: [],
    );
  }

  /// `Converting…`
  String get converterConverting {
    return Intl.message(
      'Converting…',
      name: 'converterConverting',
      desc: '',
      args: [],
    );
  }

  /// `Conversion runs entirely on this device. Your sources are never uploaded anywhere — the only network requests fetch your own subscription addresses.`
  String get converterLocalNote {
    return Intl.message(
      'Conversion runs entirely on this device. Your sources are never uploaded anywhere — the only network requests fetch your own subscription addresses.',
      name: 'converterLocalNote',
      desc: '',
      args: [],
    );
  }

  /// `Traffic & expiry`
  String get converterGuideUsageTitle {
    return Intl.message(
      'Traffic & expiry',
      name: 'converterGuideUsageTitle',
      desc: '',
      args: [],
    );
  }

  /// `When a source subscription reports its own usage, the converter adds the reports of all sources together (the earliest expiry wins) and shows them on the imported subscription. The three optional fields are only fallbacks for sources that report nothing: total traffic (a plain number means GB; units like 1.5TB or 500GB work too), used traffic, and an expiry date (YYYY-MM-DD, taken as the end of that day, Beijing time). Leave them empty unless a source shows no usage and you want it displayed.`
  String get converterGuideUsageBody {
    return Intl.message(
      'When a source subscription reports its own usage, the converter adds the reports of all sources together (the earliest expiry wins) and shows them on the imported subscription. The three optional fields are only fallbacks for sources that report nothing: total traffic (a plain number means GB; units like 1.5TB or 500GB work too), used traffic, and an expiry date (YYYY-MM-DD, taken as the end of that day, Beijing time). Leave them empty unless a source shows no usage and you want it displayed.',
      name: 'converterGuideUsageBody',
      desc: '',
      args: [],
    );
  }

  /// `About chains`
  String get converterGuideChainTitle {
    return Intl.message(
      'About chains',
      name: 'converterGuideChainTitle',
      desc: '',
      args: [],
    );
  }

  /// `Earlier converter setups built chained configs (entry subscription → exit subscription) on a server. In this app, chaining is a native feature instead: import the subscriptions normally, then set up the chain in the app's chain settings — the landing group, entry and exit are chosen there and applied by the core directly. Converted subscriptions work with chains exactly like any other subscription.`
  String get converterGuideChainBody {
    return Intl.message(
      'Earlier converter setups built chained configs (entry subscription → exit subscription) on a server. In this app, chaining is a native feature instead: import the subscriptions normally, then set up the chain in the app\'s chain settings — the landing group, entry and exit are chosen there and applied by the core directly. Converted subscriptions work with chains exactly like any other subscription.',
      name: 'converterGuideChainBody',
      desc: '',
      args: [],
    );
  }

  /// `Converted and imported as a subscription.`
  String get converterImportDone {
    return Intl.message(
      'Converted and imported as a subscription.',
      name: 'converterImportDone',
      desc: '',
      args: [],
    );
  }

  /// `Conversion result`
  String get converterPreviewTitle {
    return Intl.message(
      'Conversion result',
      name: 'converterPreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Nodes`
  String get converterPreviewNodesLabel {
    return Intl.message(
      'Nodes',
      name: 'converterPreviewNodesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Dropped invalid nodes`
  String get converterPreviewDroppedLabel {
    return Intl.message(
      'Dropped invalid nodes',
      name: 'converterPreviewDroppedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Chained nodes blocked (entry missing)`
  String get converterPreviewFailClosedDialerLabel {
    return Intl.message(
      'Chained nodes blocked (entry missing)',
      name: 'converterPreviewFailClosedDialerLabel',
      desc: '',
      args: [],
    );
  }

  /// `Proxy groups`
  String get converterPreviewGroupsLabel {
    return Intl.message(
      'Proxy groups',
      name: 'converterPreviewGroupsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Readiness check: passed — nodes, groups and rule references are complete.`
  String get converterReadinessOk {
    return Intl.message(
      'Readiness check: passed — nodes, groups and rule references are complete.',
      name: 'converterReadinessOk',
      desc: '',
      args: [],
    );
  }

  /// `Readiness check found issues:`
  String get converterReadinessIssues {
    return Intl.message(
      'Readiness check found issues:',
      name: 'converterReadinessIssues',
      desc: '',
      args: [],
    );
  }

  /// `no usable nodes`
  String get converterReadinessNoProxies {
    return Intl.message(
      'no usable nodes',
      name: 'converterReadinessNoProxies',
      desc: '',
      args: [],
    );
  }

  /// `duplicate node names`
  String get converterReadinessDuplicate {
    return Intl.message(
      'duplicate node names',
      name: 'converterReadinessDuplicate',
      desc: '',
      args: [],
    );
  }

  /// `an empty group`
  String get converterReadinessEmptyGroup {
    return Intl.message(
      'an empty group',
      name: 'converterReadinessEmptyGroup',
      desc: '',
      args: [],
    );
  }

  /// `a group references a missing member`
  String get converterReadinessDanglingMember {
    return Intl.message(
      'a group references a missing member',
      name: 'converterReadinessDanglingMember',
      desc: '',
      args: [],
    );
  }

  /// `a rule targets a missing group`
  String get converterReadinessDanglingTarget {
    return Intl.message(
      'a rule targets a missing group',
      name: 'converterReadinessDanglingTarget',
      desc: '',
      args: [],
    );
  }

  /// `a rule references a missing rule set`
  String get converterReadinessDanglingProvider {
    return Intl.message(
      'a rule references a missing rule set',
      name: 'converterReadinessDanglingProvider',
      desc: '',
      args: [],
    );
  }

  /// `missing MATCH fallback rule`
  String get converterReadinessMissingMatch {
    return Intl.message(
      'missing MATCH fallback rule',
      name: 'converterReadinessMissingMatch',
      desc: '',
      args: [],
    );
  }

  /// `View original message`
  String get toastViewDetail {
    return Intl.message(
      'View original message',
      name: 'toastViewDetail',
      desc: '',
      args: [],
    );
  }

  /// `Hide original message`
  String get toastHideDetail {
    return Intl.message(
      'Hide original message',
      name: 'toastHideDetail',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the tunnel is switching and DNS resolution did not finish. Try again once the switch completes; if it keeps happening, check the node and your network.`
  String get coreNodeDnsTunTransition {
    return Intl.message(
      'Connection failed: the tunnel is switching and DNS resolution did not finish. Try again once the switch completes; if it keeps happening, check the node and your network.',
      name: 'coreNodeDnsTunTransition',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: DNS resolution failed. Check your network and DNS settings, or try another node.`
  String get coreNodeDnsFailed {
    return Intl.message(
      'Connection failed: DNS resolution failed. Check your network and DNS settings, or try another node.',
      name: 'coreNodeDnsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: connecting to the server timed out. The node may be unavailable; try another node or retry later.`
  String get coreNodeConnectTimeout {
    return Intl.message(
      'Connection failed: connecting to the server timed out. The node may be unavailable; try another node or retry later.',
      name: 'coreNodeConnectTimeout',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the server refused the connection. The node may no longer work; try another node.`
  String get coreNodeConnectRefused {
    return Intl.message(
      'Connection failed: the server refused the connection. The node may no longer work; try another node.',
      name: 'coreNodeConnectRefused',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the secure connection (TLS) to the server could not be established. The node configuration may be wrong; check it or try another node.`
  String get coreNodeTlsFailed {
    return Intl.message(
      'Connection failed: the secure connection (TLS) to the server could not be established. The node configuration may be wrong; check it or try another node.',
      name: 'coreNodeTlsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: could not reach the server. Check your network, or try another node.`
  String get coreNodeConnectFailed {
    return Intl.message(
      'Connection failed: could not reach the server. Check your network, or try another node.',
      name: 'coreNodeConnectFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the MASQUE (WARP) tunnel connection was closed and data could not be sent. Try again in a moment; if it keeps happening, try another entry or exit node.`
  String get coreMasqueTunnelClosed {
    return Intl.message(
      'Connection failed: the MASQUE (WARP) tunnel connection was closed and data could not be sent. Try again in a moment; if it keeps happening, try another entry or exit node.',
      name: 'coreMasqueTunnelClosed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the WireGuard exit handshake did not complete. Try again later, or switch the entry/exit node.`
  String get coreWireGuardHandshakeFailed {
    return Intl.message(
      'Connection failed: the WireGuard exit handshake did not complete. Try again later, or switch the entry/exit node.',
      name: 'coreWireGuardHandshakeFailed',
      desc: '',
      args: [],
    );
  }

  /// `This combination cannot work: the exit is WireGuard, which needs the entry to relay UDP, but the selected entry is TCP-only (such as Reality, AnyTLS, or a ws/xhttp transport). Pick a UDP-capable entry (Hysteria2, TUIC, or a node with UDP enabled).`
  String get chainWarnWgNoUdp {
    return Intl.message(
      'This combination cannot work: the exit is WireGuard, which needs the entry to relay UDP, but the selected entry is TCP-only (such as Reality, AnyTLS, or a ws/xhttp transport). Pick a UDP-capable entry (Hysteria2, TUIC, or a node with UDP enabled).',
      name: 'chainWarnWgNoUdp',
      desc: '',
      args: [],
    );
  }

  /// `Note: the exit is WireGuard, which needs the entry to relay UDP. Whether the selected entry relays UDP cannot be told from its config; if the exit times out, switch to a Hysteria2/TUIC entry or one with UDP enabled.`
  String get chainWarnWgUdpUnknown {
    return Intl.message(
      'Note: the exit is WireGuard, which needs the entry to relay UDP. Whether the selected entry relays UDP cannot be told from its config; if the exit times out, switch to a Hysteria2/TUIC entry or one with UDP enabled.',
      name: 'chainWarnWgUdpUnknown',
      desc: '',
      args: [],
    );
  }

  /// `This combination cannot work yet: the exit is an IPv6-only tunnel, but the global IPv6 switch is off, so its server address cannot even resolve. Turn IPv6 on in settings first. Once on, IPv6 traffic uses the exit and IPv4 traffic is translated by NAT64 on the exit side, staying on the chain exit; if the exit network offers no NAT64, IPv4 destinations will be unreachable.`
  String get chainWarnIpv6OnlyOff {
    return Intl.message(
      'This combination cannot work yet: the exit is an IPv6-only tunnel, but the global IPv6 switch is off, so its server address cannot even resolve. Turn IPv6 on in settings first. Once on, IPv6 traffic uses the exit and IPv4 traffic is translated by NAT64 on the exit side, staying on the chain exit; if the exit network offers no NAT64, IPv4 destinations will be unreachable.',
      name: 'chainWarnIpv6OnlyOff',
      desc: '',
      args: [],
    );
  }

  /// `TCP entry with a UDP exit: WARP relay enabled automatically. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP); use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit.`
  String get chainWarnEntryTcpOnly {
    return Intl.message(
      'TCP entry with a UDP exit: WARP relay enabled automatically. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP); use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit.',
      name: 'chainWarnEntryTcpOnly',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported: self-built Cloudflare front + WireGuard/IPv6 exit. Cloudflare entries do not forward UDP, so the handshake cannot pass; the chain fell back to direct and may not connect. Use an airport / native-UDP entry as the front, or pair the Cloudflare front with a TCP exit.`
  String get chainWarnCfEntryWgUnsupported {
    return Intl.message(
      'Unsupported: self-built Cloudflare front + WireGuard/IPv6 exit. Cloudflare entries do not forward UDP, so the handshake cannot pass; the chain fell back to direct and may not connect. Use an airport / native-UDP entry as the front, or pair the Cloudflare front with a TCP exit.',
      name: 'chainWarnCfEntryWgUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `WARP relay registration failed; the chain fell back to direct and may not connect. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP). Use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit; tap to retry manually — there is no automatic periodic retry.`
  String get chainWarnWarpRelayFailed {
    return Intl.message(
      'WARP relay registration failed; the chain fell back to direct and may not connect. If the entry is a self-built Cloudflare front, pairing it with a WireGuard/IPv6 exit is unsupported (Cloudflare entries do not forward UDP). Use an airport / native-UDP entry, or pair the Cloudflare front with a TCP exit; tap to retry manually — there is no automatic periodic retry.',
      name: 'chainWarnWarpRelayFailed',
      desc: '',
      args: [],
    );
  }

  /// `Chain form`
  String get chainForm {
    return Intl.message('Chain form', name: 'chainForm', desc: '', args: []);
  }

  /// `Direct (entry → exit)`
  String get chainFormDirect {
    return Intl.message(
      'Direct (entry → exit)',
      name: 'chainFormDirect',
      desc: '',
      args: [],
    );
  }

  /// `Translation relay (entry → WARP relay → exit)`
  String get chainFormWarpRelay {
    return Intl.message(
      'Translation relay (entry → WARP relay → exit)',
      name: 'chainFormWarpRelay',
      desc: '',
      args: [],
    );
  }

  /// `Unsupported (self-built Cloudflare front → WireGuard/IPv6 exit)`
  String get chainFormUnsupported {
    return Intl.message(
      'Unsupported (self-built Cloudflare front → WireGuard/IPv6 exit)',
      name: 'chainFormUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `WARP relay registration failed; fell back to direct, may not connect. If the entry is a self-built Cloudflare front, this combination is unsupported`
  String get chainWarpRelayRegisterFailed {
    return Intl.message(
      'WARP relay registration failed; fell back to direct, may not connect. If the entry is a self-built Cloudflare front, this combination is unsupported',
      name: 'chainWarpRelayRegisterFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the WireGuard exit server address could not be resolved. Check the exit configuration or try again later.`
  String get coreWireGuardServerDnsFailed {
    return Intl.message(
      'Connection failed: the WireGuard exit server address could not be resolved. Check the exit configuration or try again later.',
      name: 'coreWireGuardServerDnsFailed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the entry node's transport was rejected by its server (the xhttp request was not accepted). Try another entry node, or check this node's transport settings.`
  String get coreXhttpTransportRejected {
    return Intl.message(
      'Connection failed: the entry node\'s transport was rejected by its server (the xhttp request was not accepted). Try another entry node, or check this node\'s transport settings.',
      name: 'coreXhttpTransportRejected',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: the connection to the node was closed before the data got through. Try again; if it keeps happening, try another entry or exit node.`
  String get coreNodeConnectionClosed {
    return Intl.message(
      'Connection failed: the connection to the node was closed before the data got through. Try again; if it keeps happening, try another entry or exit node.',
      name: 'coreNodeConnectionClosed',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed: this connection attempt was cancelled. Try again; if it keeps happening, try another entry or exit node.`
  String get coreNodeConnectCanceled {
    return Intl.message(
      'Connection failed: this connection attempt was cancelled. Try again; if it keeps happening, try another entry or exit node.',
      name: 'coreNodeConnectCanceled',
      desc: '',
      args: [],
    );
  }

  /// `The core reported an error whose cause could not be identified. Expand the original message below to view or copy it.`
  String get coreErrorUnknown {
    return Intl.message(
      'The core reported an error whose cause could not be identified. Expand the original message below to view or copy it.',
      name: 'coreErrorUnknown',
      desc: '',
      args: [],
    );
  }

  /// `The local connection to the core ran into a problem. Expand the original message below to view or copy it; if it keeps happening, restart the app.`
  String get coreSocketError {
    return Intl.message(
      'The local connection to the core ran into a problem. Expand the original message below to view or copy it; if it keeps happening, restart the app.',
      name: 'coreSocketError',
      desc: '',
      args: [],
    );
  }

  /// `VPN failed to start. Try again in a moment; if it keeps happening, restart the app.`
  String get vpnStartFailed {
    return Intl.message(
      'VPN failed to start. Try again in a moment; if it keeps happening, restart the app.',
      name: 'vpnStartFailed',
      desc: '',
      args: [],
    );
  }

  /// `Core authorization could not be completed. Expand the original message below for the manual command.`
  String get coreAuthorizeFailed {
    return Intl.message(
      'Core authorization could not be completed. Expand the original message below for the manual command.',
      name: 'coreAuthorizeFailed',
      desc: '',
      args: [],
    );
  }

  /// `The network fix setting could not be applied. Expand the original message below to view or copy it.`
  String get networkFixFailed {
    return Intl.message(
      'The network fix setting could not be applied. Expand the original message below to view or copy it.',
      name: 'networkFixFailed',
      desc: '',
      args: [],
    );
  }

  /// `Setting the process priority failed. Expand the original message below to view or copy it.`
  String get processPriorityFailed {
    return Intl.message(
      'Setting the process priority failed. Expand the original message below to view or copy it.',
      name: 'processPriorityFailed',
      desc: '',
      args: [],
    );
  }

  /// `Reading the clipboard failed. Expand the original message below to view or copy it.`
  String get clipboardReadFailed {
    return Intl.message(
      'Reading the clipboard failed. Expand the original message below to view or copy it.',
      name: 'clipboardReadFailed',
      desc: '',
      args: [],
    );
  }

  /// `The operation failed and the cause could not be identified. Expand the original message below to view or copy it.`
  String get operationFailedDetail {
    return Intl.message(
      'The operation failed and the cause could not be identified. Expand the original message below to view or copy it.',
      name: 'operationFailedDetail',
      desc: '',
      args: [],
    );
  }

  /// `TUN failed to start: the virtual adapter could not be created, so traffic is not protected by the TUN proxy. Check administrator permission and TUN settings, then retry; expand the original message below to view or copy it.`
  String get tunStartFailed {
    return Intl.message(
      'TUN failed to start: the virtual adapter could not be created, so traffic is not protected by the TUN proxy. Check administrator permission and TUN settings, then retry; expand the original message below to view or copy it.',
      name: 'tunStartFailed',
      desc: '',
      args: [],
    );
  }

  /// `The proxy core stopped unexpectedly and is restarting automatically. Traffic is not protected by the proxy until the restart completes.`
  String get coreLostRestarting {
    return Intl.message(
      'The proxy core stopped unexpectedly and is restarting automatically. Traffic is not protected by the proxy until the restart completes.',
      name: 'coreLostRestarting',
      desc: '',
      args: [],
    );
  }

  /// `The proxy core has stopped and automatic restart could not run, so traffic is not protected by the proxy. Restart the core or the app manually.`
  String get coreLostStopped {
    return Intl.message(
      'The proxy core has stopped and automatic restart could not run, so traffic is not protected by the proxy. Restart the core or the app manually.',
      name: 'coreLostStopped',
      desc: '',
      args: [],
    );
  }

  /// `Appearance preview`
  String get appearancePreview {
    return Intl.message(
      'Appearance preview',
      name: 'appearancePreview',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load. Please try again.`
  String get loadingFailed {
    return Intl.message(
      'Couldn\'t load. Please try again.',
      name: 'loadingFailed',
      desc: '',
      args: [],
    );
  }

  /// `Loading timed out. Check the connection and try again.`
  String get loadingTimedOut {
    return Intl.message(
      'Loading timed out. Check the connection and try again.',
      name: 'loadingTimedOut',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't open the link. Copy it and open it in a browser.`
  String get linkOpenFailed {
    return Intl.message(
      'Couldn\'t open the link. Copy it and open it in a browser.',
      name: 'linkOpenFailed',
      desc: '',
      args: [],
    );
  }

  /// `No importable config files were found. Supported: non-empty .yaml, .yml, .json or .txt files.`
  String get noImportableFiles {
    return Intl.message(
      'No importable config files were found. Supported: non-empty .yaml, .yml, .json or .txt files.',
      name: 'noImportableFiles',
      desc: '',
      args: [],
    );
  }

  /// `Official channel`
  String get officialChannel {
    return Intl.message(
      'Official channel',
      name: 'officialChannel',
      desc: '',
      args: [],
    );
  }

  /// `Discussion group`
  String get discussionGroup {
    return Intl.message(
      'Discussion group',
      name: 'discussionGroup',
      desc: '',
      args: [],
    );
  }

  /// `Official website`
  String get officialWebsite {
    return Intl.message(
      'Official website',
      name: 'officialWebsite',
      desc: '',
      args: [],
    );
  }

  /// `No settings available`
  String get noSettingsAvailable {
    return Intl.message(
      'No settings available',
      name: 'noSettingsAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Bundled`
  String get resourceBundled {
    return Intl.message('Bundled', name: 'resourceBundled', desc: '', args: []);
  }

  /// `Channel`
  String get resourceChannel {
    return Intl.message('Channel', name: 'resourceChannel', desc: '', args: []);
  }

  /// `Bundle verified`
  String get bundleVerified {
    return Intl.message(
      'Bundle verified',
      name: 'bundleVerified',
      desc: '',
      args: [],
    );
  }

  /// `Rules {count} checked`
  String rulesCheckedCount(Object count) {
    return Intl.message(
      'Rules $count checked',
      name: 'rulesCheckedCount',
      desc: '',
      args: [count],
    );
  }

  /// `{count} removed`
  String rulesRemovedCount(Object count) {
    return Intl.message(
      '$count removed',
      name: 'rulesRemovedCount',
      desc: '',
      args: [count],
    );
  }

  /// `Invalid URL. Enter a complete http:// or https:// address.`
  String get invalidUrl {
    return Intl.message(
      'Invalid URL. Enter a complete http:// or https:// address.',
      name: 'invalidUrl',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get timeoutLabel {
    return Intl.message('Timeout', name: 'timeoutLabel', desc: '', args: []);
  }

  /// `Have fun with Angela Mihomo`
  String get homeSloganHint {
    return Intl.message(
      'Have fun with Angela Mihomo',
      name: 'homeSloganHint',
      desc: '',
      args: [],
    );
  }

  /// `Custom source · unsigned (no project signature)`
  String get geoUnsignedCustomSource {
    return Intl.message(
      'Custom source · unsigned (no project signature)',
      name: 'geoUnsignedCustomSource',
      desc: '',
      args: [],
    );
  }

  /// `The selected script file is empty; nothing was imported.`
  String get scriptFileEmpty {
    return Intl.message(
      'The selected script file is empty; nothing was imported.',
      name: 'scriptFileEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Checked: {age}`
  String checkedAgo(Object age) {
    return Intl.message(
      'Checked: $age',
      name: 'checkedAgo',
      desc: '',
      args: [age],
    );
  }

  /// `Node switch failed; the previous node was restored. Update the subscription, then switch again.`
  String get nodeSwitchFailedRestored {
    return Intl.message(
      'Node switch failed; the previous node was restored. Update the subscription, then switch again.',
      name: 'nodeSwitchFailedRestored',
      desc: '',
      args: [],
    );
  }

  /// `Change routing mode?`
  String get changeRoutingModeTitle {
    return Intl.message(
      'Change routing mode?',
      name: 'changeRoutingModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `Global or direct mode pauses the system explicit direct exceptions (China direct, LAN direct). Interception options (privacy, WebRTC block, ad block) keep working in the new mode. Choices are kept and the exceptions resume in rule mode.`
  String get changeRoutingModeDesc {
    return Intl.message(
      'Global or direct mode pauses the system explicit direct exceptions (China direct, LAN direct). Interception options (privacy, WebRTC block, ad block) keep working in the new mode. Choices are kept and the exceptions resume in rule mode.',
      name: 'changeRoutingModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rule mode / system explicit application state is uncertain: {error}`
  String modeExplicitApplyUncertain(Object error) {
    return Intl.message(
      'Rule mode / system explicit application state is uncertain: $error',
      name: 'modeExplicitApplyUncertain',
      desc: '',
      args: [error],
    );
  }

  /// `Rule mode / system explicit rules not applied: no active profile or TUN setup unavailable`
  String get modeExplicitNotApplied {
    return Intl.message(
      'Rule mode / system explicit rules not applied: no active profile or TUN setup unavailable',
      name: 'modeExplicitNotApplied',
      desc: '',
      args: [],
    );
  }

  /// `Paused`
  String get updatePaused {
    return Intl.message('Paused', name: 'updatePaused', desc: '', args: []);
  }

  /// `Use at least 12 characters for the backup password, or leave it blank for no encryption.`
  String get backupPasswordTooShort {
    return Intl.message(
      'Use at least 12 characters for the backup password, or leave it blank for no encryption.',
      name: 'backupPasswordTooShort',
      desc: '',
      args: [],
    );
  }

  /// `Chain Path`
  String get chainPath {
    return Intl.message('Chain Path', name: 'chainPath', desc: '', args: []);
  }

  /// `Live paths`
  String get chainLivePaths {
    return Intl.message(
      'Live paths',
      name: 'chainLivePaths',
      desc: '',
      args: [],
    );
  }

  /// `Recent records`
  String get chainRecentRecords {
    return Intl.message(
      'Recent records',
      name: 'chainRecentRecords',
      desc: '',
      args: [],
    );
  }

  /// `No active connections`
  String get chainNoActive {
    return Intl.message(
      'No active connections',
      name: 'chainNoActive',
      desc: '',
      args: [],
    );
  }

  /// `No records yet`
  String get chainNoRecent {
    return Intl.message(
      'No records yet',
      name: 'chainNoRecent',
      desc: '',
      args: [],
    );
  }

  /// `This device`
  String get chainLocalDevice {
    return Intl.message(
      'This device',
      name: 'chainLocalDevice',
      desc: '',
      args: [],
    );
  }

  /// `Target`
  String get chainTarget {
    return Intl.message('Target', name: 'chainTarget', desc: '', args: []);
  }

  /// `User traffic`
  String get chainUserTraffic {
    return Intl.message(
      'User traffic',
      name: 'chainUserTraffic',
      desc: '',
      args: [],
    );
  }

  /// `Core internal`
  String get chainCoreInternal {
    return Intl.message(
      'Core internal',
      name: 'chainCoreInternal',
      desc: '',
      args: [],
    );
  }

  /// `Updated {time}`
  String chainUpdatedAt(Object time) {
    return Intl.message(
      'Updated $time',
      name: 'chainUpdatedAt',
      desc: '',
      args: [time],
    );
  }

  /// `Tailscale`
  String get tailscale {
    return Intl.message('Tailscale', name: 'tailscale', desc: '', args: []);
  }

  /// `Join your tailnet`
  String get tailscaleDesc {
    return Intl.message(
      'Join your tailnet',
      name: 'tailscaleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Connect to Tailscale`
  String get tailscaleEnable {
    return Intl.message(
      'Connect to Tailscale',
      name: 'tailscaleEnable',
      desc: '',
      args: [],
    );
  }

  /// `Join your device network. Off by default.`
  String get tailscaleEnableDesc {
    return Intl.message(
      'Join your device network. Off by default.',
      name: 'tailscaleEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Auth Key`
  String get tailscaleAuthKey {
    return Intl.message(
      'Auth Key',
      name: 'tailscaleAuthKey',
      desc: '',
      args: [],
    );
  }

  /// `Alternative sign-in, rarely needed.`
  String get tailscaleAuthKeyDesc {
    return Intl.message(
      'Alternative sign-in, rarely needed.',
      name: 'tailscaleAuthKeyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Paste the auth key (tskey-auth-...)`
  String get tailscaleAuthKeyHint {
    return Intl.message(
      'Paste the auth key (tskey-auth-...)',
      name: 'tailscaleAuthKeyHint',
      desc: '',
      args: [],
    );
  }

  /// `Paste an auth key first, then turn the switch on. The guide (i) shows where to create one.`
  String get tailscaleAuthKeyEmpty {
    return Intl.message(
      'Paste an auth key first, then turn the switch on. The guide (i) shows where to create one.',
      name: 'tailscaleAuthKeyEmpty',
      desc: '',
      args: [],
    );
  }

  /// `This does not look like a Tailscale auth key (tskey-auth-...). It was saved as-is; if connecting fails, check the key.`
  String get tailscaleAuthKeyFormatWarn {
    return Intl.message(
      'This does not look like a Tailscale auth key (tskey-auth-...). It was saved as-is; if connecting fails, check the key.',
      name: 'tailscaleAuthKeyFormatWarn',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get tailscaleStatus {
    return Intl.message('Status', name: 'tailscaleStatus', desc: '', args: []);
  }

  /// `Off`
  String get tailscaleStatusOff {
    return Intl.message('Off', name: 'tailscaleStatusOff', desc: '', args: []);
  }

  /// `Connecting...`
  String get tailscaleStatusConnecting {
    return Intl.message(
      'Connecting...',
      name: 'tailscaleStatusConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Connected`
  String get tailscaleStatusConnected {
    return Intl.message(
      'Connected',
      name: 'tailscaleStatusConnected',
      desc: '',
      args: [],
    );
  }

  /// `Needs login: open the login link below and sign in; this page connects automatically afterwards.`
  String get tailscaleStatusNeedsLogin {
    return Intl.message(
      'Needs login: open the login link below and sign in; this page connects automatically afterwards.',
      name: 'tailscaleStatusNeedsLogin',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for approval: an admin must approve this device in the Tailscale admin console.`
  String get tailscaleStatusNeedsApproval {
    return Intl.message(
      'Waiting for approval: an admin must approve this device in the Tailscale admin console.',
      name: 'tailscaleStatusNeedsApproval',
      desc: '',
      args: [],
    );
  }

  /// `Could not confirm the connection (timed out). Check the network and the auth key, then check again.`
  String get tailscaleStatusUnreachable {
    return Intl.message(
      'Could not confirm the connection (timed out). Check the network and the auth key, then check again.',
      name: 'tailscaleStatusUnreachable',
      desc: '',
      args: [],
    );
  }

  /// `Not running yet: start the proxy, then check again.`
  String get tailscaleStatusNotRunning {
    return Intl.message(
      'Not running yet: start the proxy, then check again.',
      name: 'tailscaleStatusNotRunning',
      desc: '',
      args: [],
    );
  }

  /// `Check now`
  String get tailscaleStatusCheck {
    return Intl.message(
      'Check now',
      name: 'tailscaleStatusCheck',
      desc: '',
      args: [],
    );
  }

  /// `This device: {ip}`
  String tailscaleSelfIp(Object ip) {
    return Intl.message(
      'This device: $ip',
      name: 'tailscaleSelfIp',
      desc: '',
      args: [ip],
    );
  }

  /// `MagicDNS names end with .{suffix}`
  String tailscaleMagicDnsSuffix(Object suffix) {
    return Intl.message(
      'MagicDNS names end with .$suffix',
      name: 'tailscaleMagicDnsSuffix',
      desc: '',
      args: [suffix],
    );
  }

  /// `Exit Node`
  String get tailscaleExitNode {
    return Intl.message(
      'Exit Node',
      name: 'tailscaleExitNode',
      desc: '',
      args: [],
    );
  }

  /// `Optional. Send internet traffic out through one of your tailnet devices instead of the proxy`
  String get tailscaleExitNodeDesc {
    return Intl.message(
      'Optional. Send internet traffic out through one of your tailnet devices instead of the proxy',
      name: 'tailscaleExitNodeDesc',
      desc: '',
      args: [],
    );
  }

  /// `None (tailnet access only)`
  String get tailscaleExitNodeNone {
    return Intl.message(
      'None (tailnet access only)',
      name: 'tailscaleExitNodeNone',
      desc: '',
      args: [],
    );
  }

  /// `Advanced`
  String get tailscaleAdvanced {
    return Intl.message(
      'Advanced',
      name: 'tailscaleAdvanced',
      desc: '',
      args: [],
    );
  }

  /// `Device Name`
  String get tailscaleHostname {
    return Intl.message(
      'Device Name',
      name: 'tailscaleHostname',
      desc: '',
      args: [],
    );
  }

  /// `Empty = automatic ({name}). Leave it.`
  String tailscaleHostnameDesc(Object name) {
    return Intl.message(
      'Empty = automatic ($name). Leave it.',
      name: 'tailscaleHostnameDesc',
      desc: '',
      args: [name],
    );
  }

  /// `Control Server URL`
  String get tailscaleControlUrl {
    return Intl.message(
      'Control Server URL',
      name: 'tailscaleControlUrl',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in server. Official by default.`
  String get tailscaleControlUrlDesc {
    return Intl.message(
      'Sign-in server. Official by default.',
      name: 'tailscaleControlUrlDesc',
      desc: '',
      args: [],
    );
  }

  /// `Accept Subnet Routes`
  String get tailscaleAcceptRoutes {
    return Intl.message(
      'Accept Subnet Routes',
      name: 'tailscaleAcceptRoutes',
      desc: '',
      args: [],
    );
  }

  /// `Reach networks behind devices. Off by default.`
  String get tailscaleAcceptRoutesDesc {
    return Intl.message(
      'Reach networks behind devices. Off by default.',
      name: 'tailscaleAcceptRoutesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Device names use letters, digits and hyphens, and cannot start or end with a hyphen.`
  String get tailscaleInvalidHostname {
    return Intl.message(
      'Device names use letters, digits and hyphens, and cannot start or end with a hyphen.',
      name: 'tailscaleInvalidHostname',
      desc: '',
      args: [],
    );
  }

  /// `Enter a full http(s) URL, or leave it empty for Tailscale.`
  String get tailscaleInvalidControlUrl {
    return Intl.message(
      'Enter a full http(s) URL, or leave it empty for Tailscale.',
      name: 'tailscaleInvalidControlUrl',
      desc: '',
      args: [],
    );
  }

  /// `Could not apply the Tailscale settings: {error}`
  String tailscaleApplyFailed(Object error) {
    return Intl.message(
      'Could not apply the Tailscale settings: $error',
      name: 'tailscaleApplyFailed',
      desc: '',
      args: [error],
    );
  }

  /// `Tailscale Guide`
  String get tailscaleGuideTitle {
    return Intl.message(
      'Tailscale Guide',
      name: 'tailscaleGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reach your own devices, no extra app`
  String get tailscaleGuideOverviewTitle {
    return Intl.message(
      'Reach your own devices, no extra app',
      name: 'tailscaleGuideOverviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Three steps to connect · everything else keeps your proxy · defaults just work`
  String get tailscaleGuideOverviewSubtitle {
    return Intl.message(
      'Three steps to connect · everything else keeps your proxy · defaults just work',
      name: 'tailscaleGuideOverviewSubtitle',
      desc: '',
      args: [],
    );
  }

  /// `What this does`
  String get tailscaleGuideWhatTitle {
    return Intl.message(
      'What this does',
      name: 'tailscaleGuideWhatTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: without installing the Tailscale app, this device joins your own device network so you can reach your home computer and other devices.\nDefault: off. While off, nothing is sent.\nHow to use it: 1. Turn on the Connect to Tailscale switch. 2. Tap the status row, open the browser login link, and sign in. 3. Come back and wait until the status says Connected.\nWhat changes: turning it off disconnects this device; your settings and sign-in are kept, so next time it reconnects without signing in again. Changing settings while connected asks first, because Tailscale reconnects.\nCommon issues: if this device already runs the Tailscale app, use one or the other, not both. Credentials stay encrypted on this device only, never in backups, and are masked in logs.`
  String get tailscaleGuideWhatBody {
    return Intl.message(
      'What it is: without installing the Tailscale app, this device joins your own device network so you can reach your home computer and other devices.\nDefault: off. While off, nothing is sent.\nHow to use it: 1. Turn on the Connect to Tailscale switch. 2. Tap the status row, open the browser login link, and sign in. 3. Come back and wait until the status says Connected.\nWhat changes: turning it off disconnects this device; your settings and sign-in are kept, so next time it reconnects without signing in again. Changing settings while connected asks first, because Tailscale reconnects.\nCommon issues: if this device already runs the Tailscale app, use one or the other, not both. Credentials stay encrypted on this device only, never in backups, and are masked in logs.',
      name: 'tailscaleGuideWhatBody',
      desc: '',
      args: [],
    );
  }

  /// `Alternative: sign in with a key (rarely needed)`
  String get tailscaleGuideCreateKeyTitle {
    return Intl.message(
      'Alternative: sign in with a key (rarely needed)',
      name: 'tailscaleGuideCreateKeyTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: an alternative sign-in using a key instead of the browser. Most people never need it.\nDefault: empty — browser login is the normal way.\nHow to use it: 1. Sign in at login.tailscale.com. 2. Open Settings, then Keys, then Generate auth key. 3. Turn Reusable on and Ephemeral off, generate, and copy the key (shown once). 4. Come back here, tap Auth Key, paste it, and confirm.\nWhat changes: saving a key reconnects Tailscale and signs in with that key. After it signs in once, the key is retired and never sent again; paste it again only if you want to use it again.\nCommon issues: a key that is expired, revoked, or already spent leaves the status at Needs Login — sign in with the browser instead, or generate a fresh key. The key is stored encrypted on this device only.`
  String get tailscaleGuideCreateKeyBody {
    return Intl.message(
      'What it is: an alternative sign-in using a key instead of the browser. Most people never need it.\nDefault: empty — browser login is the normal way.\nHow to use it: 1. Sign in at login.tailscale.com. 2. Open Settings, then Keys, then Generate auth key. 3. Turn Reusable on and Ephemeral off, generate, and copy the key (shown once). 4. Come back here, tap Auth Key, paste it, and confirm.\nWhat changes: saving a key reconnects Tailscale and signs in with that key. After it signs in once, the key is retired and never sent again; paste it again only if you want to use it again.\nCommon issues: a key that is expired, revoked, or already spent leaves the status at Needs Login — sign in with the browser instead, or generate a fresh key. The key is stored encrypted on this device only.',
      name: 'tailscaleGuideCreateKeyBody',
      desc: '',
      args: [],
    );
  }

  /// `Connect in three steps (recommended)`
  String get tailscaleGuidePasteTitle {
    return Intl.message(
      'Connect in three steps (recommended)',
      name: 'tailscaleGuidePasteTitle',
      desc: '',
      args: [],
    );
  }

  /// `1. Turn on the Tailscale switch. 2. Tap "Open in browser and sign in", sign in with your Tailscale account and confirm. 3. Come back and wait for "Connected". Device name and routing are automatic; no rules to write. Your own devices go via Tailscale, everything else keeps using your proxy.`
  String get tailscaleGuidePasteBody {
    return Intl.message(
      '1. Turn on the Tailscale switch. 2. Tap "Open in browser and sign in", sign in with your Tailscale account and confirm. 3. Come back and wait for "Connected". Device name and routing are automatic; no rules to write. Your own devices go via Tailscale, everything else keeps using your proxy.',
      name: 'tailscaleGuidePasteBody',
      desc: '',
      args: [],
    );
  }

  /// `Optional: exit node`
  String get tailscaleGuideExitNodeTitle {
    return Intl.message(
      'Optional: exit node',
      name: 'tailscaleGuideExitNodeTitle',
      desc: '',
      args: [],
    );
  }

  /// `To send internet traffic out through one of your own devices: 1. Enable "Run as exit node" on that device. 2. Approve Use as exit node for it under Machines in the admin console. 3. Pick it under Exit Node here; pick None to return to proxy routing.\nIf it says not authorized (only when you customized access policy): in Access controls add exactly this, authorizing only this device: {"src": ["this-device-name"], "dst": ["autogroup:internet"], "ip": ["*"]} — replace the name with the device name shown on this page and save. Nothing else changes.\nData flow: once an exit node is selected, the app periodically makes payload-free TCP connects through the exit to public anycast resolver addresses (such as 1.1.1.1 and 8.8.8.8) to confirm the exit really carries traffic; the other side only sees the exit device's address, never your traffic content or domain names. No exit selected, no probes.`
  String get tailscaleGuideExitNodeBody {
    return Intl.message(
      'To send internet traffic out through one of your own devices: 1. Enable "Run as exit node" on that device. 2. Approve Use as exit node for it under Machines in the admin console. 3. Pick it under Exit Node here; pick None to return to proxy routing.\nIf it says not authorized (only when you customized access policy): in Access controls add exactly this, authorizing only this device: {"src": ["this-device-name"], "dst": ["autogroup:internet"], "ip": ["*"]} — replace the name with the device name shown on this page and save. Nothing else changes.\nData flow: once an exit node is selected, the app periodically makes payload-free TCP connects through the exit to public anycast resolver addresses (such as 1.1.1.1 and 8.8.8.8) to confirm the exit really carries traffic; the other side only sees the exit device\'s address, never your traffic content or domain names. No exit selected, no probes.',
      name: 'tailscaleGuideExitNodeBody',
      desc: '',
      args: [],
    );
  }

  /// `Reach devices by name`
  String get tailscaleGuideMagicDnsTitle {
    return Intl.message(
      'Reach devices by name',
      name: 'tailscaleGuideMagicDnsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Once connected, use device names (like my-pc.xxx.ts.net) instead of addresses. If a name does not resolve, check MagicDNS is on in the admin console and the device is online.`
  String get tailscaleGuideMagicDnsBody {
    return Intl.message(
      'Once connected, use device names (like my-pc.xxx.ts.net) instead of addresses. If a name does not resolve, check MagicDNS is on in the admin console and the device is online.',
      name: 'tailscaleGuideMagicDnsBody',
      desc: '',
      args: [],
    );
  }

  /// `If it does not connect`
  String get tailscaleGuideTroubleTitle {
    return Intl.message(
      'If it does not connect',
      name: 'tailscaleGuideTroubleTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in does nothing: get a fresh login link and open it again.\nWaiting for approval: approve this device under Machines.\nTimeout: get your proxy connected first, then tap Check now.\nA device does not respond: make sure it is online.\nTurning the switch off disconnects; next time no sign-in is needed.`
  String get tailscaleGuideTroubleBody {
    return Intl.message(
      'Sign-in does nothing: get a fresh login link and open it again.\nWaiting for approval: approve this device under Machines.\nTimeout: get your proxy connected first, then tap Check now.\nA device does not respond: make sure it is online.\nTurning the switch off disconnects; next time no sign-in is needed.',
      name: 'tailscaleGuideTroubleBody',
      desc: '',
      args: [],
    );
  }

  /// `Direct`
  String get tailscalePeerPathDirect {
    return Intl.message(
      'Direct',
      name: 'tailscalePeerPathDirect',
      desc: '',
      args: [],
    );
  }

  /// `Via peer relay`
  String get tailscalePeerPathPeerRelay {
    return Intl.message(
      'Via peer relay',
      name: 'tailscalePeerPathPeerRelay',
      desc: '',
      args: [],
    );
  }

  /// `Via DERP relay`
  String get tailscalePeerPathRelay {
    return Intl.message(
      'Via DERP relay',
      name: 'tailscalePeerPathRelay',
      desc: '',
      args: [],
    );
  }

  /// `No path yet`
  String get tailscalePeerPathUnknown {
    return Intl.message(
      'No path yet',
      name: 'tailscalePeerPathUnknown',
      desc: '',
      args: [],
    );
  }

  /// `This device key expires in {days} days and the device will drop off. Disable key expiry for this device in the admin console, or sign in again before then.`
  String tailscaleKeyExpirySoon(String days) {
    return Intl.message(
      'This device key expires in $days days and the device will drop off. Disable key expiry for this device in the admin console, or sign in again before then.',
      name: 'tailscaleKeyExpirySoon',
      desc: '',
      args: [days],
    );
  }

  /// `This device key has expired. Sign in again, or disable key expiry in the admin console.`
  String get tailscaleKeyExpiryExpired {
    return Intl.message(
      'This device key has expired. Sign in again, or disable key expiry in the admin console.',
      name: 'tailscaleKeyExpiryExpired',
      desc: '',
      args: [],
    );
  }

  /// `Self-hosted DERP / Headscale`
  String get tailscaleGuideSelfHostTitle {
    return Intl.message(
      'Self-hosted DERP / Headscale',
      name: 'tailscaleGuideSelfHostTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: if connections always relay with high latency, you can run your own DERP relay; if you do not want an official account, you can run your own Headscale control server.\nDefault: neither is needed — the official relays and server work out of the box.\nHow to use it: deploy DERP from the official derper docs on a server with a domain and certificate, then add it to the DERP map in the admin console. Deploy Headscale from its docs, then pick Custom under Control Server here, enter its https address, and sign in with the browser or an auth key.\nWhat changes: a self-hosted DERP only changes the relay path, not the device identity. Switching control servers means a different device network: sign in again there, and devices from the old network are not visible.\nCommon issues: only use a server you run or trust; it coordinates your whole device network. Backups never contain this device key or sign-in state, and logging out clears them; after switching devices or reinstalling, sign in again — with the same device name the address usually stays the same.`
  String get tailscaleGuideSelfHostBody {
    return Intl.message(
      'What it is: if connections always relay with high latency, you can run your own DERP relay; if you do not want an official account, you can run your own Headscale control server.\nDefault: neither is needed — the official relays and server work out of the box.\nHow to use it: deploy DERP from the official derper docs on a server with a domain and certificate, then add it to the DERP map in the admin console. Deploy Headscale from its docs, then pick Custom under Control Server here, enter its https address, and sign in with the browser or an auth key.\nWhat changes: a self-hosted DERP only changes the relay path, not the device identity. Switching control servers means a different device network: sign in again there, and devices from the old network are not visible.\nCommon issues: only use a server you run or trust; it coordinates your whole device network. Backups never contain this device key or sign-in state, and logging out clears them; after switching devices or reinstalling, sign in again — with the same device name the address usually stays the same.',
      name: 'tailscaleGuideSelfHostBody',
      desc: '',
      args: [],
    );
  }

  /// `Everyday uses: local AI, files, remote desktop, home LAN`
  String get tailscaleGuideUsesTitle {
    return Intl.message(
      'Everyday uses: local AI, files, remote desktop, home LAN',
      name: 'tailscaleGuideUsesTitle',
      desc: '',
      args: [],
    );
  }

  /// `First, two different things: reaching your own computer needs no exit node — once connected, just use its device name or address. Choosing an exit node sends all your internet traffic out through that device. Tap a device on the status detail page to see its name and address; if the name fails, try the address.\n1. Use a local AI model on your computer: start Ollama, LM Studio, or similar on the computer and allow access from other devices in its settings (listening only on 127.0.0.1 means the phone cannot reach it); allow it in the firewall prompt. On the phone, enter http://computer-name:11434 (Ollama), or http://computer-name:11434/v1 for an OpenAI-compatible API. LM Studio commonly uses port 1234 — follow what its window shows. The model runs on the computer; the phone only sends questions and receives answers, nothing goes to a cloud service.\n2. Files: share a folder on the computer (Windows: right-click folder → Properties → Sharing; Mac: System Settings → General → Sharing → File Sharing), then in the phone's file manager choose SMB/network storage and enter smb://computer-name/share-name with the computer account and password. A NAS works the same way with its device name.\n3. Remote desktop: enable Remote Desktop in Windows Pro settings, install a remote desktop app on the phone, enter the computer name, and sign in with the computer account. On a Mac, turn on Screen Sharing and connect with a VNC app. Keep the computer awake.\n4. Home LAN devices: for a router, printer, camera, or NAS behind the computer, have the computer share its subnet route, then turn on "Accept subnet routes" here (see that chapter) and use their usual LAN addresses.\n5. Prefer a nearby exit node: pick a device that is close, reliably online, and ideally wired, such as the computer beside you. Even if the final exit IP is the same as a far-away server's, the short first leg makes it faster and smoother. Keep far servers as backup. For the fastest everyday browsing, choose "None" to restore proxy routing.\n6. More: preview a website you are developing at http://computer-name:port; SSH into the computer, join a home game server, or back up photos to a NAS — just replace the address with the device name.\nSafety: connect only your own devices; use strong passwords for sharing and remote desktop and turn off shares you no longer use; never port-forward these services to the public internet — Tailscale access is enough.\nIf it won't open, check in order: both devices online → service running and allowing other devices → firewall allows it → correct port → try the address instead of the name.`
  String get tailscaleGuideUsesBody {
    return Intl.message(
      'First, two different things: reaching your own computer needs no exit node — once connected, just use its device name or address. Choosing an exit node sends all your internet traffic out through that device. Tap a device on the status detail page to see its name and address; if the name fails, try the address.\n1. Use a local AI model on your computer: start Ollama, LM Studio, or similar on the computer and allow access from other devices in its settings (listening only on 127.0.0.1 means the phone cannot reach it); allow it in the firewall prompt. On the phone, enter http://computer-name:11434 (Ollama), or http://computer-name:11434/v1 for an OpenAI-compatible API. LM Studio commonly uses port 1234 — follow what its window shows. The model runs on the computer; the phone only sends questions and receives answers, nothing goes to a cloud service.\n2. Files: share a folder on the computer (Windows: right-click folder → Properties → Sharing; Mac: System Settings → General → Sharing → File Sharing), then in the phone\'s file manager choose SMB/network storage and enter smb://computer-name/share-name with the computer account and password. A NAS works the same way with its device name.\n3. Remote desktop: enable Remote Desktop in Windows Pro settings, install a remote desktop app on the phone, enter the computer name, and sign in with the computer account. On a Mac, turn on Screen Sharing and connect with a VNC app. Keep the computer awake.\n4. Home LAN devices: for a router, printer, camera, or NAS behind the computer, have the computer share its subnet route, then turn on "Accept subnet routes" here (see that chapter) and use their usual LAN addresses.\n5. Prefer a nearby exit node: pick a device that is close, reliably online, and ideally wired, such as the computer beside you. Even if the final exit IP is the same as a far-away server\'s, the short first leg makes it faster and smoother. Keep far servers as backup. For the fastest everyday browsing, choose "None" to restore proxy routing.\n6. More: preview a website you are developing at http://computer-name:port; SSH into the computer, join a home game server, or back up photos to a NAS — just replace the address with the device name.\nSafety: connect only your own devices; use strong passwords for sharing and remote desktop and turn off shares you no longer use; never port-forward these services to the public internet — Tailscale access is enough.\nIf it won\'t open, check in order: both devices online → service running and allowing other devices → firewall allows it → correct port → try the address instead of the name.',
      name: 'tailscaleGuideUsesBody',
      desc: '',
      args: [],
    );
  }

  /// `What it is: signs this device out of your device network. The row only appears while connected.\nDefault: nothing to set; you stay signed in across restarts.\nHow to use it: tap Log Out and confirm. To come back, turn the switch on and sign in with the browser again.\nWhat changes: this device disconnects and other devices can no longer reach it. Your settings here are kept. A saved auth key is retired on logout, so it cannot silently sign the device back in.\nCommon issues: logging out is not needed to disconnect temporarily — the main switch does that and keeps the sign-in. Use Log Out when switching accounts or handing the device to someone else.`
  String get tailscaleGuideLogoutBody {
    return Intl.message(
      'What it is: signs this device out of your device network. The row only appears while connected.\nDefault: nothing to set; you stay signed in across restarts.\nHow to use it: tap Log Out and confirm. To come back, turn the switch on and sign in with the browser again.\nWhat changes: this device disconnects and other devices can no longer reach it. Your settings here are kept. A saved auth key is retired on logout, so it cannot silently sign the device back in.\nCommon issues: logging out is not needed to disconnect temporarily — the main switch does that and keeps the sign-in. Use Log Out when switching accounts or handing the device to someone else.',
      name: 'tailscaleGuideLogoutBody',
      desc: '',
      args: [],
    );
  }

  /// `Log Out`
  String get tailscaleGuideLogoutTitle {
    return Intl.message(
      'Log Out',
      name: 'tailscaleGuideLogoutTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: which server coordinates your device network — Tailscale's official one, or your own self-hosted server (for example Headscale).\nDefault: Official (Tailscale). Almost everyone leaves this alone.\nHow to use it: tap the row and pick Official, or Custom and enter your server's https address exactly as your server provides it.\nWhat changes: switching servers reconnects and needs a fresh sign-in on that server; devices from the other server will not be visible.\nCommon issues: a wrong address leaves the status stuck before sign-in — switch back to Official. Only use a custom server you run or trust; it coordinates your whole device network.`
  String get tailscaleGuideControlServerBody {
    return Intl.message(
      'What it is: which server coordinates your device network — Tailscale\'s official one, or your own self-hosted server (for example Headscale).\nDefault: Official (Tailscale). Almost everyone leaves this alone.\nHow to use it: tap the row and pick Official, or Custom and enter your server\'s https address exactly as your server provides it.\nWhat changes: switching servers reconnects and needs a fresh sign-in on that server; devices from the other server will not be visible.\nCommon issues: a wrong address leaves the status stuck before sign-in — switch back to Official. Only use a custom server you run or trust; it coordinates your whole device network.',
      name: 'tailscaleGuideControlServerBody',
      desc: '',
      args: [],
    );
  }

  /// `Control Server`
  String get tailscaleGuideControlServerTitle {
    return Intl.message(
      'Control Server',
      name: 'tailscaleGuideControlServerTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: while an exit node carries your internet traffic, whether this device can still reach your local network directly (router page, printer, NAS).\nDefault: on. Leave it on.\nHow to use it: it only matters when an exit node is selected on the status detail page. Turn it off only if you want even local addresses to go through the exit node.\nWhat changes: with it off, local devices may become unreachable while the exit node is active. Changing it while connected reconnects Tailscale.\nCommon issues: if the router page stops opening after picking an exit node, turn this back on. It has no effect when no exit node is selected.`
  String get tailscaleGuideExitNodeAllowLanBody {
    return Intl.message(
      'What it is: while an exit node carries your internet traffic, whether this device can still reach your local network directly (router page, printer, NAS).\nDefault: on. Leave it on.\nHow to use it: it only matters when an exit node is selected on the status detail page. Turn it off only if you want even local addresses to go through the exit node.\nWhat changes: with it off, local devices may become unreachable while the exit node is active. Changing it while connected reconnects Tailscale.\nCommon issues: if the router page stops opening after picking an exit node, turn this back on. It has no effect when no exit node is selected.',
      name: 'tailscaleGuideExitNodeAllowLanBody',
      desc: '',
      args: [],
    );
  }

  /// `Exit Node: Allow LAN Access`
  String get tailscaleGuideExitNodeAllowLanTitle {
    return Intl.message(
      'Exit Node: Allow LAN Access',
      name: 'tailscaleGuideExitNodeAllowLanTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: whether this device can reach whole local networks that another device shares, for example your home LAN through a computer at home.\nDefault: off. Turn it on only if you set up subnet sharing on another device.\nHow to use it: 1. On the sharing device, advertise the subnet route. 2. Approve the route under Machines in the admin console. 3. Turn this switch on here.\nWhat changes: addresses in the shared subnet become reachable from this device. Changing it while connected reconnects Tailscale.\nCommon issues: if the shared network still does not respond, check the route is approved and the sharing device is online. If Bypass Private Routes is also on, private subnet routes may be bypassed and stay unreachable — the page warns about this combination.`
  String get tailscaleGuideAcceptRoutesBody {
    return Intl.message(
      'What it is: whether this device can reach whole local networks that another device shares, for example your home LAN through a computer at home.\nDefault: off. Turn it on only if you set up subnet sharing on another device.\nHow to use it: 1. On the sharing device, advertise the subnet route. 2. Approve the route under Machines in the admin console. 3. Turn this switch on here.\nWhat changes: addresses in the shared subnet become reachable from this device. Changing it while connected reconnects Tailscale.\nCommon issues: if the shared network still does not respond, check the route is approved and the sharing device is online. If Bypass Private Routes is also on, private subnet routes may be bypassed and stay unreachable — the page warns about this combination.',
      name: 'tailscaleGuideAcceptRoutesBody',
      desc: '',
      args: [],
    );
  }

  /// `Accept Subnet Routes`
  String get tailscaleGuideAcceptRoutesTitle {
    return Intl.message(
      'Accept Subnet Routes',
      name: 'tailscaleGuideAcceptRoutesTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: whether this device is temporary in your device list.\nDefault: off — the device is kept, which is what you want for your own phone or computer. Leave it off.\nHow to use it: only turn it on for a throwaway device you do not want to clean up later; tap the switch and confirm the reconnect.\nWhat changes: with it on, the device disappears from the list when it goes offline, and every reconnect is a brand-new device that may need approval again. Turning it on or off reconnects and needs a fresh sign-in.\nCommon issues: if this device keeps reappearing as new and asking for approval, this switch is probably on — turn it off and sign in once more.`
  String get tailscaleGuideEphemeralBody {
    return Intl.message(
      'What it is: whether this device is temporary in your device list.\nDefault: off — the device is kept, which is what you want for your own phone or computer. Leave it off.\nHow to use it: only turn it on for a throwaway device you do not want to clean up later; tap the switch and confirm the reconnect.\nWhat changes: with it on, the device disappears from the list when it goes offline, and every reconnect is a brand-new device that may need approval again. Turning it on or off reconnects and needs a fresh sign-in.\nCommon issues: if this device keeps reappearing as new and asking for approval, this switch is probably on — turn it off and sign in once more.',
      name: 'tailscaleGuideEphemeralBody',
      desc: '',
      args: [],
    );
  }

  /// `Ephemeral Device`
  String get tailscaleGuideEphemeralTitle {
    return Intl.message(
      'Ephemeral Device',
      name: 'tailscaleGuideEphemeralTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: the name this device shows in your device list and the name other devices use to reach it.\nDefault: automatic, based on the platform (for example angelamihomo-android). Leave it unless you want a recognisable name.\nHow to use it: tap the row, type a name using letters, digits, and hyphens (not starting or ending with a hyphen), and confirm. Clear it to go back to automatic.\nWhat changes: renaming reconnects Tailscale and needs a fresh sign-in, and the device may appear as a new entry in the admin console; the old entry can be deleted there.\nCommon issues: a name already used by another device gets a suffix added by the server. If other devices cannot reach this one by name afterwards, check the new name on the status detail page.`
  String get tailscaleGuideHostnameBody {
    return Intl.message(
      'What it is: the name this device shows in your device list and the name other devices use to reach it.\nDefault: automatic, based on the platform (for example angelamihomo-android). Leave it unless you want a recognisable name.\nHow to use it: tap the row, type a name using letters, digits, and hyphens (not starting or ending with a hyphen), and confirm. Clear it to go back to automatic.\nWhat changes: renaming reconnects Tailscale and needs a fresh sign-in, and the device may appear as a new entry in the admin console; the old entry can be deleted there.\nCommon issues: a name already used by another device gets a suffix added by the server. If other devices cannot reach this one by name afterwards, check the new name on the status detail page.',
      name: 'tailscaleGuideHostnameBody',
      desc: '',
      args: [],
    );
  }

  /// `Device Name`
  String get tailscaleGuideHostnameTitle {
    return Intl.message(
      'Device Name',
      name: 'tailscaleGuideHostnameTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: the road Tailscale's own connection to its server (sign-in and relay) takes. It does not change where your normal traffic goes.\nDefault: Direct first, proxy fallback. It tries to connect directly; if direct does not land within about a second, your default proxy group takes over automatically. Whichever lands first is used, so sign-in works either way.\nHow to use it: leave the default. Only change it if you know why: Automatic (proxy only) always rides the default proxy group; Direct never uses a proxy; picking a group or node always rides that one. Tap the row and choose; changing it while connected reconnects Tailscale.\nWhat changes: the status detail page shows the road actually in use (direct, or the proxy name), not just the setting. Direct-first can sign in faster and keeps Tailscale's own connection off your proxy when direct works.\nCommon issues: stuck on Needs Login or Connecting after changing this means the chosen road cannot reach the server — go back to Direct first. Direct only fails where the server is unreachable directly; that is exactly what the fallback is for.`
  String get tailscaleGuideFrontProxyBody {
    return Intl.message(
      'What it is: the road Tailscale\'s own connection to its server (sign-in and relay) takes. It does not change where your normal traffic goes.\nDefault: Direct first, proxy fallback. It tries to connect directly; if direct does not land within about a second, your default proxy group takes over automatically. Whichever lands first is used, so sign-in works either way.\nHow to use it: leave the default. Only change it if you know why: Automatic (proxy only) always rides the default proxy group; Direct never uses a proxy; picking a group or node always rides that one. Tap the row and choose; changing it while connected reconnects Tailscale.\nWhat changes: the status detail page shows the road actually in use (direct, or the proxy name), not just the setting. Direct-first can sign in faster and keeps Tailscale\'s own connection off your proxy when direct works.\nCommon issues: stuck on Needs Login or Connecting after changing this means the chosen road cannot reach the server — go back to Direct first. Direct only fails where the server is unreachable directly; that is exactly what the fallback is for.',
      name: 'tailscaleGuideFrontProxyBody',
      desc: '',
      args: [],
    );
  }

  /// `Front Proxy: how Tailscale itself connects`
  String get tailscaleGuideFrontProxyTitle {
    return Intl.message(
      'Front Proxy: how Tailscale itself connects',
      name: 'tailscaleGuideFrontProxyTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: whether this device is really on your device network right now.\nDefault: nothing to set — it updates by itself every few seconds.\nHow to use it: tap the status row to open the detail page: account, traffic, this device, exit node, and every peer. After signing in in the browser, come back and watch this row; it flips to Connected by itself.\nWhat changes: Connected means the control plane was really reached and your devices synced. Connecting means it is still coming up. Needs Login means sign-in is missing or was rejected. Waiting for Approval means an admin must approve this device under Machines in the admin console.\nCommon issues: if it stays on Connecting, first make sure your proxy itself is connected, then reopen this page. If it says connected here but the device shows offline in the admin console, trust the console and sign in again from the detail page.`
  String get tailscaleGuideStatusBody {
    return Intl.message(
      'What it is: whether this device is really on your device network right now.\nDefault: nothing to set — it updates by itself every few seconds.\nHow to use it: tap the status row to open the detail page: account, traffic, this device, exit node, and every peer. After signing in in the browser, come back and watch this row; it flips to Connected by itself.\nWhat changes: Connected means the control plane was really reached and your devices synced. Connecting means it is still coming up. Needs Login means sign-in is missing or was rejected. Waiting for Approval means an admin must approve this device under Machines in the admin console.\nCommon issues: if it stays on Connecting, first make sure your proxy itself is connected, then reopen this page. If it says connected here but the device shows offline in the admin console, trust the console and sign in again from the detail page.',
      name: 'tailscaleGuideStatusBody',
      desc: '',
      args: [],
    );
  }

  /// `Status: what it means`
  String get tailscaleGuideStatusTitle {
    return Intl.message(
      'Status: what it means',
      name: 'tailscaleGuideStatusTitle',
      desc: '',
      args: [],
    );
  }

  /// `Browser Login Link`
  String get tailscaleLoginLink {
    return Intl.message(
      'Browser Login Link',
      name: 'tailscaleLoginLink',
      desc: '',
      args: [],
    );
  }

  /// `Tap refresh to get a login link, then open it and sign in`
  String get tailscaleLoginLinkDesc {
    return Intl.message(
      'Tap refresh to get a login link, then open it and sign in',
      name: 'tailscaleLoginLinkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Get / re-get login link`
  String get tailscaleLoginLinkGet {
    return Intl.message(
      'Get / re-get login link',
      name: 'tailscaleLoginLinkGet',
      desc: '',
      args: [],
    );
  }

  /// `Copy login link`
  String get tailscaleLoginLinkCopy {
    return Intl.message(
      'Copy login link',
      name: 'tailscaleLoginLinkCopy',
      desc: '',
      args: [],
    );
  }

  /// `Open in browser and sign in`
  String get tailscaleLoginLinkOpen {
    return Intl.message(
      'Open in browser and sign in',
      name: 'tailscaleLoginLinkOpen',
      desc: '',
      args: [],
    );
  }

  /// `Login link copied`
  String get tailscaleLoginLinkCopied {
    return Intl.message(
      'Login link copied',
      name: 'tailscaleLoginLinkCopied',
      desc: '',
      args: [],
    );
  }

  /// `Front Proxy`
  String get tailscaleFrontProxy {
    return Intl.message(
      'Front Proxy',
      name: 'tailscaleFrontProxy',
      desc: '',
      args: [],
    );
  }

  /// `How it reaches its server. Leave the default.`
  String get tailscaleFrontProxyDesc {
    return Intl.message(
      'How it reaches its server. Leave the default.',
      name: 'tailscaleFrontProxyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Direct (no front proxy)`
  String get tailscaleFrontProxyDirect {
    return Intl.message(
      'Direct (no front proxy)',
      name: 'tailscaleFrontProxyDirect',
      desc: '',
      args: [],
    );
  }

  /// `Direct first, proxy fallback (default)`
  String get tailscaleFrontProxyDirectFirst {
    return Intl.message(
      'Direct first, proxy fallback (default)',
      name: 'tailscaleFrontProxyDirectFirst',
      desc: '',
      args: [],
    );
  }

  /// `Ephemeral Device`
  String get tailscaleEphemeral {
    return Intl.message(
      'Ephemeral Device',
      name: 'tailscaleEphemeral',
      desc: '',
      args: [],
    );
  }

  /// `Off by default, device kept. Leave it.`
  String get tailscaleEphemeralDesc {
    return Intl.message(
      'Off by default, device kept. Leave it.',
      name: 'tailscaleEphemeralDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exit Node: Allow LAN Access`
  String get tailscaleExitNodeAllowLan {
    return Intl.message(
      'Exit Node: Allow LAN Access',
      name: 'tailscaleExitNodeAllowLan',
      desc: '',
      args: [],
    );
  }

  /// `Local network stays reachable. On by default.`
  String get tailscaleExitNodeAllowLanDesc {
    return Intl.message(
      'Local network stays reachable. On by default.',
      name: 'tailscaleExitNodeAllowLanDesc',
      desc: '',
      args: [],
    );
  }

  /// `Control Server`
  String get tailscaleControlServer {
    return Intl.message(
      'Control Server',
      name: 'tailscaleControlServer',
      desc: '',
      args: [],
    );
  }

  /// `Official (Tailscale)`
  String get tailscaleControlOfficial {
    return Intl.message(
      'Official (Tailscale)',
      name: 'tailscaleControlOfficial',
      desc: '',
      args: [],
    );
  }

  /// `Custom (set URL below)`
  String get tailscaleControlCustom {
    return Intl.message(
      'Custom (set URL below)',
      name: 'tailscaleControlCustom',
      desc: '',
      args: [],
    );
  }

  /// `Could not log out: {error}`
  String tailscaleLogoutFailed(String error) {
    return Intl.message(
      'Could not log out: $error',
      name: 'tailscaleLogoutFailed',
      desc: '',
      args: [error],
    );
  }

  /// `{count} subnet routes`
  String tailscaleSubnetRoutesCount(int count) {
    return Intl.message(
      '$count subnet routes',
      name: 'tailscaleSubnetRoutesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Online {count}`
  String tailscaleOnlineCount(int count) {
    return Intl.message(
      'Online $count',
      name: 'tailscaleOnlineCount',
      desc: '',
      args: [count],
    );
  }

  /// `Offline {count}`
  String tailscaleOfflineCount(int count) {
    return Intl.message(
      'Offline $count',
      name: 'tailscaleOfflineCount',
      desc: '',
      args: [count],
    );
  }

  /// `Direct - {ms} ms`
  String tailscalePingDirect(String ms) {
    return Intl.message(
      'Direct - $ms ms',
      name: 'tailscalePingDirect',
      desc: '',
      args: [ms],
    );
  }

  /// `Via DERP {region} - {ms} ms`
  String tailscalePingDerp(String region, String ms) {
    return Intl.message(
      'Via DERP $region - $ms ms',
      name: 'tailscalePingDerp',
      desc: '',
      args: [region, ms],
    );
  }

  /// `Via peer relay - {ms} ms`
  String tailscalePingPeerRelay(String ms) {
    return Intl.message(
      'Via peer relay - $ms ms',
      name: 'tailscalePingPeerRelay',
      desc: '',
      args: [ms],
    );
  }

  /// `Exit active: internet traffic goes through {name}; proxy routing is paused, LAN stays direct. Pick None to restore proxy routing`
  String tailscaleExitActiveDesc(String name) {
    return Intl.message(
      'Exit active: internet traffic goes through $name; proxy routing is paused, LAN stays direct. Pick None to restore proxy routing',
      name: 'tailscaleExitActiveDesc',
      desc: '',
      args: [name],
    );
  }

  /// `Relay unreachable, exit not in effect: check the front proxy and network (try another front node or network); traffic will go through the exit automatically once the relay recovers.`
  String get tailscaleExitRelayUnreachableDesc {
    return Intl.message(
      'Relay unreachable, exit not in effect: check the front proxy and network (try another front node or network); traffic will go through the exit automatically once the relay recovers.',
      name: 'tailscaleExitRelayUnreachableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exit {name} selected, unverified: open any web page; this line shows "Exit active" once traffic is proven to ride the exit.`
  String tailscaleExitUnverifiedDesc(String name) {
    return Intl.message(
      'Exit $name selected, unverified: open any web page; this line shows "Exit active" once traffic is proven to ride the exit.',
      name: 'tailscaleExitUnverifiedDesc',
      desc: '',
      args: [name],
    );
  }

  /// `Exit not in effect: connections through the exit keep failing. Check the front proxy and network, or pick None to restore proxy routing.`
  String get tailscaleExitDialFailingDesc {
    return Intl.message(
      'Exit not in effect: connections through the exit keep failing. Check the front proxy and network, or pick None to restore proxy routing.',
      name: 'tailscaleExitDialFailingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exit not in effect: the tailnet policy has not granted this device internet through an exit node (no autogroup:internet), so no exit route reaches it. In the Tailscale admin console, confirm the exit device has Use as exit node on, and add a grant with destination autogroup:internet in Access controls. It will take effect automatically once granted; proxy routing meanwhile.`
  String get tailscaleExitNotGrantedDesc {
    return Intl.message(
      'Exit not in effect: the tailnet policy has not granted this device internet through an exit node (no autogroup:internet), so no exit route reaches it. In the Tailscale admin console, confirm the exit device has Use as exit node on, and add a grant with destination autogroup:internet in Access controls. It will take effect automatically once granted; proxy routing meanwhile.',
      name: 'tailscaleExitNotGrantedDesc',
      desc: '',
      args: [],
    );
  }

  /// `This Device`
  String get tailscaleGroupSelf {
    return Intl.message(
      'This Device',
      name: 'tailscaleGroupSelf',
      desc: '',
      args: [],
    );
  }

  /// `Routing`
  String get tailscaleGroupRouting {
    return Intl.message(
      'Routing',
      name: 'tailscaleGroupRouting',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get tailscaleGroupLogin {
    return Intl.message(
      'Login',
      name: 'tailscaleGroupLogin',
      desc: '',
      args: [],
    );
  }

  /// `Not started`
  String get tailscalePhaseIdle {
    return Intl.message(
      'Not started',
      name: 'tailscalePhaseIdle',
      desc: '',
      args: [],
    );
  }

  /// `Needs login`
  String get tailscalePhaseNeedsLogin {
    return Intl.message(
      'Needs login',
      name: 'tailscalePhaseNeedsLogin',
      desc: '',
      args: [],
    );
  }

  /// `Waiting for approval`
  String get tailscalePhaseNeedsApproval {
    return Intl.message(
      'Waiting for approval',
      name: 'tailscalePhaseNeedsApproval',
      desc: '',
      args: [],
    );
  }

  /// `Connection failed`
  String get tailscalePhaseFailed {
    return Intl.message(
      'Connection failed',
      name: 'tailscalePhaseFailed',
      desc: '',
      args: [],
    );
  }

  /// `Use browser login`
  String get tailscaleUseBrowserLogin {
    return Intl.message(
      'Use browser login',
      name: 'tailscaleUseBrowserLogin',
      desc: '',
      args: [],
    );
  }

  /// `Automatic`
  String get tailscaleHostnameAuto {
    return Intl.message(
      'Automatic',
      name: 'tailscaleHostnameAuto',
      desc: '',
      args: [],
    );
  }

  /// `Log Out`
  String get tailscaleLogout {
    return Intl.message('Log Out', name: 'tailscaleLogout', desc: '', args: []);
  }

  /// `This device will leave the tailnet and you will need to sign in again to reconnect.`
  String get tailscaleLogoutConfirm {
    return Intl.message(
      'This device will leave the tailnet and you will need to sign in again to reconnect.',
      name: 'tailscaleLogoutConfirm',
      desc: '',
      args: [],
    );
  }

  /// `You signed in with an auth key on a non-ephemeral device: logging out will make that key stop working.`
  String get tailscaleLogoutKeyWarn {
    return Intl.message(
      'You signed in with an auth key on a non-ephemeral device: logging out will make that key stop working.',
      name: 'tailscaleLogoutKeyWarn',
      desc: '',
      args: [],
    );
  }

  /// `Log In`
  String get tailscaleLogin {
    return Intl.message('Log In', name: 'tailscaleLogin', desc: '', args: []);
  }

  /// `Get a new link`
  String get tailscaleLoginNewLink {
    return Intl.message(
      'Get a new link',
      name: 'tailscaleLoginNewLink',
      desc: '',
      args: [],
    );
  }

  /// `Finish signing in in the browser and this page connects automatically. No auth key needed.`
  String get tailscaleLoginHint {
    return Intl.message(
      'Finish signing in in the browser and this page connects automatically. No auth key needed.',
      name: 'tailscaleLoginHint',
      desc: '',
      args: [],
    );
  }

  /// `If the link has expired, tap Get a new link to fetch another one.`
  String get tailscaleLoginLinkExpiredHint {
    return Intl.message(
      'If the link has expired, tap Get a new link to fetch another one.',
      name: 'tailscaleLoginLinkExpiredHint',
      desc: '',
      args: [],
    );
  }

  /// `Tailscale is on but the proxy is not running yet. Start the proxy and this page will connect.`
  String get tailscaleIdleHint {
    return Intl.message(
      'Tailscale is on but the proxy is not running yet. Start the proxy and this page will connect.',
      name: 'tailscaleIdleHint',
      desc: '',
      args: [],
    );
  }

  /// `Tailscale is off. Turn it on in settings to join your tailnet.`
  String get tailscaleOffHint {
    return Intl.message(
      'Tailscale is off. Turn it on in settings to join your tailnet.',
      name: 'tailscaleOffHint',
      desc: '',
      args: [],
    );
  }

  /// `Connecting to your tailnet...`
  String get tailscaleConnectingHint {
    return Intl.message(
      'Connecting to your tailnet...',
      name: 'tailscaleConnectingHint',
      desc: '',
      args: [],
    );
  }

  /// `Received`
  String get tailscaleReceived {
    return Intl.message(
      'Received',
      name: 'tailscaleReceived',
      desc: '',
      args: [],
    );
  }

  /// `Sent`
  String get tailscaleSent {
    return Intl.message('Sent', name: 'tailscaleSent', desc: '', args: []);
  }

  /// `No available device`
  String get tailscaleExitNodeNoDevice {
    return Intl.message(
      'No available device',
      name: 'tailscaleExitNodeNoDevice',
      desc: '',
      args: [],
    );
  }

  /// `No online device is approved as an exit node yet. Approve one in the Tailscale admin console (Machines, then Edit route settings, then Use as exit node), then check again.`
  String get tailscaleExitNodeNoneReason {
    return Intl.message(
      'No online device is approved as an exit node yet. Approve one in the Tailscale admin console (Machines, then Edit route settings, then Use as exit node), then check again.',
      name: 'tailscaleExitNodeNoneReason',
      desc: '',
      args: [],
    );
  }

  /// `Connect first to see exit node devices`
  String get tailscaleExitNodeNotConnected {
    return Intl.message(
      'Connect first to see exit node devices',
      name: 'tailscaleExitNodeNotConnected',
      desc: '',
      args: [],
    );
  }

  /// `Switching...`
  String get tailscaleExitNodeSwitching {
    return Intl.message(
      'Switching...',
      name: 'tailscaleExitNodeSwitching',
      desc: '',
      args: [],
    );
  }

  /// `The saved exit node is not the one currently in use.`
  String get tailscaleExitNodeMismatch {
    return Intl.message(
      'The saved exit node is not the one currently in use.',
      name: 'tailscaleExitNodeMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Clear saved exit node`
  String get tailscaleExitNodeClear {
    return Intl.message(
      'Clear saved exit node',
      name: 'tailscaleExitNodeClear',
      desc: '',
      args: [],
    );
  }

  /// `Enter manually`
  String get tailscaleExitNodeManual {
    return Intl.message(
      'Enter manually',
      name: 'tailscaleExitNodeManual',
      desc: '',
      args: [],
    );
  }

  /// `Device name or tailnet IP`
  String get tailscaleExitNodeManualHint {
    return Intl.message(
      'Device name or tailnet IP',
      name: 'tailscaleExitNodeManualHint',
      desc: '',
      args: [],
    );
  }

  /// `Current exit node`
  String get tailscaleCurrentExitNode {
    return Intl.message(
      'Current exit node',
      name: 'tailscaleCurrentExitNode',
      desc: '',
      args: [],
    );
  }

  /// `Can be exit node`
  String get tailscaleCanExitNode {
    return Intl.message(
      'Can be exit node',
      name: 'tailscaleCanExitNode',
      desc: '',
      args: [],
    );
  }

  /// `Online`
  String get tailscalePeerOnline {
    return Intl.message(
      'Online',
      name: 'tailscalePeerOnline',
      desc: '',
      args: [],
    );
  }

  /// `Offline`
  String get tailscalePeerOffline {
    return Intl.message(
      'Offline',
      name: 'tailscalePeerOffline',
      desc: '',
      args: [],
    );
  }

  /// `Addresses`
  String get tailscalePeerAddresses {
    return Intl.message(
      'Addresses',
      name: 'tailscalePeerAddresses',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get tailscalePeerDnsName {
    return Intl.message(
      'Domain',
      name: 'tailscalePeerDnsName',
      desc: '',
      args: [],
    );
  }

  /// `System`
  String get tailscalePeerOs {
    return Intl.message('System', name: 'tailscalePeerOs', desc: '', args: []);
  }

  /// `Subnet Routes`
  String get tailscalePeerSubnetRoutes {
    return Intl.message(
      'Subnet Routes',
      name: 'tailscalePeerSubnetRoutes',
      desc: '',
      args: [],
    );
  }

  /// `Last Seen`
  String get tailscalePeerLastSeen {
    return Intl.message(
      'Last Seen',
      name: 'tailscalePeerLastSeen',
      desc: '',
      args: [],
    );
  }

  /// `Key Expiry`
  String get tailscalePeerKeyExpiry {
    return Intl.message(
      'Key Expiry',
      name: 'tailscalePeerKeyExpiry',
      desc: '',
      args: [],
    );
  }

  /// `Not an exit node`
  String get tailscalePeerNotExit {
    return Intl.message(
      'Not an exit node',
      name: 'tailscalePeerNotExit',
      desc: '',
      args: [],
    );
  }

  /// `Ping failed`
  String get tailscalePingFailed {
    return Intl.message(
      'Ping failed',
      name: 'tailscalePingFailed',
      desc: '',
      args: [],
    );
  }

  /// `Pinging...`
  String get tailscalePinging {
    return Intl.message(
      'Pinging...',
      name: 'tailscalePinging',
      desc: '',
      args: [],
    );
  }

  /// `Reconnect?`
  String get tailscaleChangeReconnectTitle {
    return Intl.message(
      'Reconnect?',
      name: 'tailscaleChangeReconnectTitle',
      desc: '',
      args: [],
    );
  }

  /// `Changing this setting will reconnect Tailscale.`
  String get tailscaleChangeReconnect {
    return Intl.message(
      'Changing this setting will reconnect Tailscale.',
      name: 'tailscaleChangeReconnect',
      desc: '',
      args: [],
    );
  }

  /// `Changing this setting will reconnect Tailscale and you will need to sign in again.`
  String get tailscaleChangeRelogin {
    return Intl.message(
      'Changing this setting will reconnect Tailscale and you will need to sign in again.',
      name: 'tailscaleChangeRelogin',
      desc: '',
      args: [],
    );
  }

  /// `Turn off Tailscale?`
  String get tailscaleDisableConfirmTitle {
    return Intl.message(
      'Turn off Tailscale?',
      name: 'tailscaleDisableConfirmTitle',
      desc: '',
      args: [],
    );
  }

  /// `This device will disconnect from the tailnet. Your settings and sign-in are kept for next time.`
  String get tailscaleDisableConfirm {
    return Intl.message(
      'This device will disconnect from the tailnet. Your settings and sign-in are kept for next time.',
      name: 'tailscaleDisableConfirm',
      desc: '',
      args: [],
    );
  }

  /// `TUN is off: tailnet addresses may not be reachable from other apps until TUN is turned on.`
  String get tailscaleTunOffNote {
    return Intl.message(
      'TUN is off: tailnet addresses may not be reachable from other apps until TUN is turned on.',
      name: 'tailscaleTunOffNote',
      desc: '',
      args: [],
    );
  }

  /// `Accept Subnet Routes is on while Bypass Private Routes is also on: private subnet routes may be bypassed and stay unreachable.`
  String get tailscaleAcceptRoutesConflictNote {
    return Intl.message(
      'Accept Subnet Routes is on while Bypass Private Routes is also on: private subnet routes may be bypassed and stay unreachable.',
      name: 'tailscaleAcceptRoutesConflictNote',
      desc: '',
      args: [],
    );
  }

  /// `Could not get a login link. Check the network and try again, or copy the link into a browser.`
  String get tailscaleLoginFailed {
    return Intl.message(
      'Could not get a login link. Check the network and try again, or copy the link into a browser.',
      name: 'tailscaleLoginFailed',
      desc: '',
      args: [],
    );
  }

  /// `Exit node selected but Tailscale is not connected: internet traffic uses proxy routing for now and will go through the exit node once connected.`
  String get tailscaleExitPausedDesc {
    return Intl.message(
      'Exit node selected but Tailscale is not connected: internet traffic uses proxy routing for now and will go through the exit node once connected.',
      name: 'tailscaleExitPausedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Automatic (proxy only, default proxy group)`
  String get tailscaleFrontProxyAuto {
    return Intl.message(
      'Automatic (proxy only, default proxy group)',
      name: 'tailscaleFrontProxyAuto',
      desc: '',
      args: [],
    );
  }

  /// `A saved Auth Key is being used to sign in. If this stays on Needs Login, the key may be expired or revoked — sign in with the browser, or paste a new key.`
  String get tailscaleLoginKeyHint {
    return Intl.message(
      'A saved Auth Key is being used to sign in. If this stays on Needs Login, the key may be expired or revoked — sign in with the browser, or paste a new key.',
      name: 'tailscaleLoginKeyHint',
      desc: '',
      args: [],
    );
  }

  /// `Tailscale's own connection currently goes via: {front}`
  String tailscaleLoginFrontPath(Object front) {
    return Intl.message(
      'Tailscale\'s own connection currently goes via: $front',
      name: 'tailscaleLoginFrontPath',
      desc: '',
      args: [front],
    );
  }

  /// `No login link yet. Tap Log In first, wait for the link, then copy it.`
  String get tailscaleLoginLinkNotReady {
    return Intl.message(
      'No login link yet. Tap Log In first, wait for the link, then copy it.',
      name: 'tailscaleLoginLinkNotReady',
      desc: '',
      args: [],
    );
  }

  /// `Login link ready — copy it or tap Log In to open it.`
  String get tailscaleLoginLinkReady {
    return Intl.message(
      'Login link ready — copy it or tap Log In to open it.',
      name: 'tailscaleLoginLinkReady',
      desc: '',
      args: [],
    );
  }

  /// `The control plane has not been reached yet, so this device is not really connected and the exit node is not in effect. Internet traffic keeps using proxy routing meanwhile. If this does not clear, sign in again.`
  String get tailscaleControlOfflineHint {
    return Intl.message(
      'The control plane has not been reached yet, so this device is not really connected and the exit node is not in effect. Internet traffic keeps using proxy routing meanwhile. If this does not clear, sign in again.',
      name: 'tailscaleControlOfflineHint',
      desc: '',
      args: [],
    );
  }

  /// `Sign In Again`
  String get tailscaleRelogin {
    return Intl.message(
      'Sign In Again',
      name: 'tailscaleRelogin',
      desc: '',
      args: [],
    );
  }

  /// `This signs this device out and starts a fresh browser sign-in. Use it when the saved sign-in no longer works (for example a revoked key).`
  String get tailscaleReloginConfirm {
    return Intl.message(
      'This signs this device out and starts a fresh browser sign-in. Use it when the saved sign-in no longer works (for example a revoked key).',
      name: 'tailscaleReloginConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Health warning`
  String get tailscaleHealthWarning {
    return Intl.message(
      'Health warning',
      name: 'tailscaleHealthWarning',
      desc: '',
      args: [],
    );
  }

  /// `Last connection attempt failed: {detail}`
  String tailscaleLastDialFailure(Object detail) {
    return Intl.message(
      'Last connection attempt failed: $detail',
      name: 'tailscaleLastDialFailure',
      desc: '',
      args: [detail],
    );
  }

  /// `The saved Auth Key is retired (spent after sign-in, failure, or logout) and will not be sent again. Sign in with the browser, or save a key again to use one.`
  String get tailscaleAuthKeyRetired {
    return Intl.message(
      'The saved Auth Key is retired (spent after sign-in, failure, or logout) and will not be sent again. Sign in with the browser, or save a key again to use one.',
      name: 'tailscaleAuthKeyRetired',
      desc: '',
      args: [],
    );
  }

  /// `Test Interval`
  String get testInterval {
    return Intl.message(
      'Test Interval',
      name: 'testInterval',
      desc: '',
      args: [],
    );
  }

  /// `How often auto groups re-test their nodes`
  String get testIntervalDesc {
    return Intl.message(
      'How often auto groups re-test their nodes',
      name: 'testIntervalDesc',
      desc: '',
      args: [],
    );
  }

  /// `Delay Tolerance`
  String get testTolerance {
    return Intl.message(
      'Delay Tolerance',
      name: 'testTolerance',
      desc: '',
      args: [],
    );
  }

  /// `Switch only when another node is this much faster`
  String get testToleranceDesc {
    return Intl.message(
      'Switch only when another node is this much faster',
      name: 'testToleranceDesc',
      desc: '',
      args: [],
    );
  }

  /// `Weak-Network Adaptation`
  String get weakNetwork {
    return Intl.message(
      'Weak-Network Adaptation',
      name: 'weakNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Adjusts on weak signal and handovers to avoid breaks and recover in seconds`
  String get weakNetworkDesc {
    return Intl.message(
      'Adjusts on weak signal and handovers to avoid breaks and recover in seconds',
      name: 'weakNetworkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Current: normal network`
  String get weakNetworkTierNormal {
    return Intl.message(
      'Current: normal network',
      name: 'weakNetworkTierNormal',
      desc: '',
      args: [],
    );
  }

  /// `Now: weak signal / handing over — adjusted to keep streams alive`
  String get weakNetworkTierWeak {
    return Intl.message(
      'Now: weak signal / handing over — adjusted to keep streams alive',
      name: 'weakNetworkTierWeak',
      desc: '',
      args: [],
    );
  }

  /// `UDP looks restricted on this network: UDP nodes are deprioritised in auto groups; TCP-type nodes work better`
  String get weakNetworkUdpRestricted {
    return Intl.message(
      'UDP looks restricted on this network: UDP nodes are deprioritised in auto groups; TCP-type nodes work better',
      name: 'weakNetworkUdpRestricted',
      desc: '',
      args: [],
    );
  }

  /// `Weak-Network Adaptation`
  String get guideWeakNetworkTitle {
    return Intl.message(
      'Weak-Network Adaptation',
      name: 'guideWeakNetworkTitle',
      desc: '',
      args: [],
    );
  }

  /// `Purpose: stay smooth on a physically weak link — signal fading in the metro, tunnels, basements and high-speed rail; handovers between Wi-Fi and cellular, between cells, 5G/4G fallback and recovery, IP changes, intermittent dropouts, high delay, jitter and loss. Streams should not break, stalls stay short, and recovery after a tunnel or a switch takes seconds, with no manual reconnect. On by default; on a good network nothing changes.\n\nHow handovers are handled: a brief dropout that returns on the same network (in and out of a tunnel, signal briefly gone) keeps connections and the DNS cache — connections resume by retransmission, and the current node is pre-warmed. A real switch (Wi-Fi to cellular, or an outage that lasted too long) closes stale connections at once, flushes DNS and pre-warms the new path, recovering within seconds. If handovers flap too often at a signal edge, connections are no longer torn down on every flip; it rides it out until the link settles.\n\nWhile the link is weak it also: sends keep-alives more often so the carrier does not reap idle connections; widens delay-test judgement so jitter does not kill good nodes or bounce between them; gives DNS enough time to succeed through packet loss and keeps its cache through dropouts; and if every UDP node fails while TCP nodes work, treats the network as UDP-restricted and prefers TCP-carried nodes in auto groups. Judgement comes from handover/dropout events and many nodes degrading at once; one dead node never triggers it.\n\nYour manual interval, tolerance, timeout and manual node choices are never overridden. Turn it off if you do not want automatic adjustment; switching handling then returns to the legacy behaviour.`
  String get guideWeakNetworkBody {
    return Intl.message(
      'Purpose: stay smooth on a physically weak link — signal fading in the metro, tunnels, basements and high-speed rail; handovers between Wi-Fi and cellular, between cells, 5G/4G fallback and recovery, IP changes, intermittent dropouts, high delay, jitter and loss. Streams should not break, stalls stay short, and recovery after a tunnel or a switch takes seconds, with no manual reconnect. On by default; on a good network nothing changes.\n\nHow handovers are handled: a brief dropout that returns on the same network (in and out of a tunnel, signal briefly gone) keeps connections and the DNS cache — connections resume by retransmission, and the current node is pre-warmed. A real switch (Wi-Fi to cellular, or an outage that lasted too long) closes stale connections at once, flushes DNS and pre-warms the new path, recovering within seconds. If handovers flap too often at a signal edge, connections are no longer torn down on every flip; it rides it out until the link settles.\n\nWhile the link is weak it also: sends keep-alives more often so the carrier does not reap idle connections; widens delay-test judgement so jitter does not kill good nodes or bounce between them; gives DNS enough time to succeed through packet loss and keeps its cache through dropouts; and if every UDP node fails while TCP nodes work, treats the network as UDP-restricted and prefers TCP-carried nodes in auto groups. Judgement comes from handover/dropout events and many nodes degrading at once; one dead node never triggers it.\n\nYour manual interval, tolerance, timeout and manual node choices are never overridden. Turn it off if you do not want automatic adjustment; switching handling then returns to the legacy behaviour.',
      name: 'guideWeakNetworkBody',
      desc: '',
      args: [],
    );
  }

  /// `Academic & Research Group`
  String get guideAcademicTitle {
    return Intl.message(
      'Academic & Research Group',
      name: 'guideAcademicTitle',
      desc: '',
      args: [],
    );
  }

  /// `What it is: societies and conferences, research databases, journals and research tools (such as Hugging Face, Docker and Stack Overflow) get their own group, so journal sign-ins and research downloads can use a stable exit.\nDefault: the default proxy — works right after importing a subscription, nothing to set up.\nHow to use it: on the Proxies page tap the Academic group and pick a long-term stable node or region group; leave it alone and it follows the default proxy.\nWhat changes: only academic and research domains are affected; domestic academic sites still go direct and other routing is unchanged.\nCommon issues: if a journal complains about your region, switch this group to an exit in your institution region and refresh; if downloads are slow, switch to auto-select.`
  String get guideAcademicBody {
    return Intl.message(
      'What it is: societies and conferences, research databases, journals and research tools (such as Hugging Face, Docker and Stack Overflow) get their own group, so journal sign-ins and research downloads can use a stable exit.\nDefault: the default proxy — works right after importing a subscription, nothing to set up.\nHow to use it: on the Proxies page tap the Academic group and pick a long-term stable node or region group; leave it alone and it follows the default proxy.\nWhat changes: only academic and research domains are affected; domestic academic sites still go direct and other routing is unchanged.\nCommon issues: if a journal complains about your region, switch this group to an exit in your institution region and refresh; if downloads are slow, switch to auto-select.',
      name: 'guideAcademicBody',
      desc: '',
      args: [],
    );
  }

  /// `History Health`
  String get historyHealth {
    return Intl.message(
      'History Health',
      name: 'historyHealth',
      desc: '',
      args: [],
    );
  }

  /// `Record Delay History`
  String get recordDelayHistory {
    return Intl.message(
      'Record Delay History',
      name: 'recordDelayHistory',
      desc: '',
      args: [],
    );
  }

  /// `Keep the last 7 days of test results on this device only`
  String get recordDelayHistoryDesc {
    return Intl.message(
      'Keep the last 7 days of test results on this device only',
      name: 'recordDelayHistoryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Smart takeover`
  String get smartTakeover {
    return Intl.message(
      'Smart takeover',
      name: 'smartTakeover',
      desc: '',
      args: [],
    );
  }

  /// `Auto groups pick by 7-day health, not just the fastest test`
  String get smartTakeoverDesc {
    return Intl.message(
      'Auto groups pick by 7-day health, not just the fastest test',
      name: 'smartTakeoverDesc',
      desc: '',
      args: [],
    );
  }

  /// `Separate history per network`
  String get smartNetwork {
    return Intl.message(
      'Separate history per network',
      name: 'smartNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Home Wi-Fi and mobile data keep their own health records`
  String get smartNetworkDesc {
    return Intl.message(
      'Home Wi-Fi and mobile data keep their own health records',
      name: 'smartNetworkDesc',
      desc: '',
      args: [],
    );
  }

  /// `Switch sensitivity`
  String get smartSensitivity {
    return Intl.message(
      'Switch sensitivity',
      name: 'smartSensitivity',
      desc: '',
      args: [],
    );
  }

  /// `Lazy`
  String get smartSensitivityLazy {
    return Intl.message(
      'Lazy',
      name: 'smartSensitivityLazy',
      desc: '',
      args: [],
    );
  }

  /// `Switch rarely; only when clearly better`
  String get smartSensitivityLazyDesc {
    return Intl.message(
      'Switch rarely; only when clearly better',
      name: 'smartSensitivityLazyDesc',
      desc: '',
      args: [],
    );
  }

  /// `Balanced`
  String get smartSensitivityBalanced {
    return Intl.message(
      'Balanced',
      name: 'smartSensitivityBalanced',
      desc: '',
      args: [],
    );
  }

  /// `Recommended for most networks`
  String get smartSensitivityBalancedDesc {
    return Intl.message(
      'Recommended for most networks',
      name: 'smartSensitivityBalancedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Active`
  String get smartSensitivityActive {
    return Intl.message(
      'Active',
      name: 'smartSensitivityActive',
      desc: '',
      args: [],
    );
  }

  /// `Switch sooner when a better node appears`
  String get smartSensitivityActiveDesc {
    return Intl.message(
      'Switch sooner when a better node appears',
      name: 'smartSensitivityActiveDesc',
      desc: '',
      args: [],
    );
  }

  /// `Recording is off`
  String get delayHistoryOff {
    return Intl.message(
      'Recording is off',
      name: 'delayHistoryOff',
      desc: '',
      args: [],
    );
  }

  /// `Turn it on and every delay test from now on is kept locally for 7 days, so you can see which nodes stay fast and stable. Nothing leaves this device.`
  String get delayHistoryOffDesc {
    return Intl.message(
      'Turn it on and every delay test from now on is kept locally for 7 days, so you can see which nodes stay fast and stable. Nothing leaves this device.',
      name: 'delayHistoryOffDesc',
      desc: '',
      args: [],
    );
  }

  /// `No records yet. Run a delay test and the results will appear here.`
  String get delayHistoryEmpty {
    return Intl.message(
      'No records yet. Run a delay test and the results will appear here.',
      name: 'delayHistoryEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Clear History`
  String get clearDelayHistory {
    return Intl.message(
      'Clear History',
      name: 'clearDelayHistory',
      desc: '',
      args: [],
    );
  }

  /// `Delete all recorded delay history on this device? This cannot be undone.`
  String get clearDelayHistoryTip {
    return Intl.message(
      'Delete all recorded delay history on this device? This cannot be undone.',
      name: 'clearDelayHistoryTip',
      desc: '',
      args: [],
    );
  }

  /// `{size} · {count} records · {nodes} nodes`
  String delayHistoryUsage(Object size, Object count, Object nodes) {
    return Intl.message(
      '$size · $count records · $nodes nodes',
      name: 'delayHistoryUsage',
      desc: '',
      args: [size, count, nodes],
    );
  }

  /// `Health score`
  String get healthScore {
    return Intl.message(
      'Health score',
      name: 'healthScore',
      desc: '',
      args: [],
    );
  }

  /// `Availability`
  String get healthAvailability {
    return Intl.message(
      'Availability',
      name: 'healthAvailability',
      desc: '',
      args: [],
    );
  }

  /// `Median delay`
  String get healthMedian {
    return Intl.message(
      'Median delay',
      name: 'healthMedian',
      desc: '',
      args: [],
    );
  }

  /// `{count} tests`
  String healthSamples(Object count) {
    return Intl.message(
      '$count tests',
      name: 'healthSamples',
      desc: '',
      args: [count],
    );
  }

  /// `Not enough data yet`
  String get healthInsufficient {
    return Intl.message(
      'Not enough data yet',
      name: 'healthInsufficient',
      desc: '',
      args: [],
    );
  }

  /// `Turn on recording`
  String get enableRecording {
    return Intl.message(
      'Turn on recording',
      name: 'enableRecording',
      desc: '',
      args: [],
    );
  }

  /// `Proxies Guide`
  String get proxiesGuideTitle {
    return Intl.message(
      'Proxies Guide',
      name: 'proxiesGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `Node Exclusion`
  String get guideNodeExclusionTitle {
    return Intl.message(
      'Node Exclusion',
      name: 'guideNodeExclusionTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: nodes whose names match this pattern are removed from every group. Default: empty, nothing excluded. Touch it only if your subscription carries nodes you never want used (for example a region you avoid). Changing it reapplies the profile; a group left empty refuses traffic instead of going direct.`
  String get guideNodeExclusionBody {
    return Intl.message(
      'What: nodes whose names match this pattern are removed from every group. Default: empty, nothing excluded. Touch it only if your subscription carries nodes you never want used (for example a region you avoid). Changing it reapplies the profile; a group left empty refuses traffic instead of going direct.',
      name: 'guideNodeExclusionBody',
      desc: '',
      args: [],
    );
  }

  /// `Concurrency Limit`
  String get guideConcurrencyTitle {
    return Intl.message(
      'Concurrency Limit',
      name: 'guideConcurrencyTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: how many nodes a delay test measures at the same time. Default: maximum. Lower it if tests disturb your connection or your router struggles; higher is faster but bursts more traffic. It only affects testing, never normal use.`
  String get guideConcurrencyBody {
    return Intl.message(
      'What: how many nodes a delay test measures at the same time. Default: maximum. Lower it if tests disturb your connection or your router struggles; higher is faster but bursts more traffic. It only affects testing, never normal use.',
      name: 'guideConcurrencyBody',
      desc: '',
      args: [],
    );
  }

  /// `Timeout`
  String get guideTimeoutTitle {
    return Intl.message(
      'Timeout',
      name: 'guideTimeoutTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: a node that does not answer within this time counts as failed. Default: 5 seconds. Shorten it for quicker tests on good networks; lengthen it if slow-but-usable nodes keep showing as timed out.`
  String get guideTimeoutBody {
    return Intl.message(
      'What: a node that does not answer within this time counts as failed. Default: 5 seconds. Shorten it for quicker tests on good networks; lengthen it if slow-but-usable nodes keep showing as timed out.',
      name: 'guideTimeoutBody',
      desc: '',
      args: [],
    );
  }

  /// `Test Interval`
  String get guideIntervalTitle {
    return Intl.message(
      'Test Interval',
      name: 'guideIntervalTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: how often auto-select groups re-measure their nodes in the background. Default: each group's own setting (generated groups use 3 minutes). Shorter reacts faster to a dead node but costs more traffic and battery; longer is quieter. Chain entry/exit auto groups keep their protective minimum either way.`
  String get guideIntervalBody {
    return Intl.message(
      'What: how often auto-select groups re-measure their nodes in the background. Default: each group\'s own setting (generated groups use 3 minutes). Shorter reacts faster to a dead node but costs more traffic and battery; longer is quieter. Chain entry/exit auto groups keep their protective minimum either way.',
      name: 'guideIntervalBody',
      desc: '',
      args: [],
    );
  }

  /// `Delay Tolerance`
  String get guideToleranceTitle {
    return Intl.message(
      'Delay Tolerance',
      name: 'guideToleranceTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: an auto group switches only when another node beats the current one by more than this. Default: each group's own setting (generated groups use 200 ms, which stops needless flapping). Smaller chases the fastest node and switches more often; larger stays put. Chain entry/exit auto groups keep their protective 200 ms floor.`
  String get guideToleranceBody {
    return Intl.message(
      'What: an auto group switches only when another node beats the current one by more than this. Default: each group\'s own setting (generated groups use 200 ms, which stops needless flapping). Smaller chases the fastest node and switches more often; larger stays put. Chain entry/exit auto groups keep their protective 200 ms floor.',
      name: 'guideToleranceBody',
      desc: '',
      args: [],
    );
  }

  /// `Delay Animation`
  String get guideDelayAnimationTitle {
    return Intl.message(
      'Delay Animation',
      name: 'guideDelayAnimationTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: how the delay number animates while a test runs. Default: pulse, synced. Purely visual — it changes nothing about testing or switching.`
  String get guideDelayAnimationBody {
    return Intl.message(
      'What: how the delay number animates while a test runs. Default: pulse, synced. Purely visual — it changes nothing about testing or switching.',
      name: 'guideDelayAnimationBody',
      desc: '',
      args: [],
    );
  }

  /// `Icon Configuration`
  String get guideIconTitle {
    return Intl.message(
      'Icon Configuration',
      name: 'guideIconTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: assign icons to groups by name pattern. Default: built-in rules. Purely visual; clearing the icon cache only forces icons to download again.`
  String get guideIconBody {
    return Intl.message(
      'What: assign icons to groups by name pattern. Default: built-in rules. Purely visual; clearing the icon cache only forces icons to download again.',
      name: 'guideIconBody',
      desc: '',
      args: [],
    );
  }

  /// `History Health`
  String get guideHistoryHealthTitle {
    return Intl.message(
      'History Health',
      name: 'guideHistoryHealthTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: a 7-day record of your own delay-test results, summarised per node as a health score, availability and median delay. Tap a node to see its trend. The score needs at least 3 tests; availability counts most, then typical speed, then stability. Records stay on this device and are never uploaded. The detail also shows the A–F grade, where points were lost, p90 and stability, plus the current exit's reachability; throughput is only measured by the manual speed test. Smart takeover (off by default) lets auto groups pick by this health score with a lazy/balanced/active sensitivity; per-network separation keeps home Wi-Fi and mobile records apart.`
  String get guideHistoryHealthBody {
    return Intl.message(
      'What: a 7-day record of your own delay-test results, summarised per node as a health score, availability and median delay. Tap a node to see its trend. The score needs at least 3 tests; availability counts most, then typical speed, then stability. Records stay on this device and are never uploaded. The detail also shows the A–F grade, where points were lost, p90 and stability, plus the current exit\'s reachability; throughput is only measured by the manual speed test. Smart takeover (off by default) lets auto groups pick by this health score with a lazy/balanced/active sensitivity; per-network separation keeps home Wi-Fi and mobile records apart.',
      name: 'guideHistoryHealthBody',
      desc: '',
      args: [],
    );
  }

  /// `Record Delay History`
  String get guideRecordHealthTitle {
    return Intl.message(
      'Record Delay History',
      name: 'guideRecordHealthTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: the switch that starts keeping test results. Default: off, nothing is recorded. Turning it on records manual, group, global and switch-triggered tests from that moment; older tests are not backfilled. Turning it off stops recording but keeps existing records until you clear them or they age out after 7 days.`
  String get guideRecordHealthBody {
    return Intl.message(
      'What: the switch that starts keeping test results. Default: off, nothing is recorded. Turning it on records manual, group, global and switch-triggered tests from that moment; older tests are not backfilled. Turning it off stops recording but keeps existing records until you clear them or they age out after 7 days.',
      name: 'guideRecordHealthBody',
      desc: '',
      args: [],
    );
  }

  /// `Clear History`
  String get guideClearHealthTitle {
    return Intl.message(
      'Clear History',
      name: 'guideClearHealthTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: deletes every recorded sample and the local history file. Use it when you change subscription or simply want a clean slate. It does not affect nodes, settings or the current connection.`
  String get guideClearHealthBody {
    return Intl.message(
      'What: deletes every recorded sample and the local history file. Use it when you change subscription or simply want a clean slate. It does not affect nodes, settings or the current connection.',
      name: 'guideClearHealthBody',
      desc: '',
      args: [],
    );
  }

  /// `Rust Rule Engine`
  String get rustEngineSwitch {
    return Intl.message(
      'Rust Rule Engine',
      name: 'rustEngineSwitch',
      desc: '',
      args: [],
    );
  }

  /// `Rust engine decides rule matching`
  String get rustEngineSwitchDesc {
    return Intl.message(
      'Rust engine decides rule matching',
      name: 'rustEngineSwitchDesc',
      desc: '',
      args: [],
    );
  }

  /// `On: after the core reloads, a probe check runs first; Rust decides only with zero mismatches, otherwise Go takes over automatically.`
  String get rustEngineSwitchOnToast {
    return Intl.message(
      'On: after the core reloads, a probe check runs first; Rust decides only with zero mismatches, otherwise Go takes over automatically.',
      name: 'rustEngineSwitchOnToast',
      desc: '',
      args: [],
    );
  }

  /// `Off: after the core reloads, pure Go decides everything.`
  String get rustEngineSwitchOffToast {
    return Intl.message(
      'Off: after the core reloads, pure Go decides everything.',
      name: 'rustEngineSwitchOffToast',
      desc: '',
      args: [],
    );
  }

  /// `The Rust engine switch could not be saved; nothing changed.`
  String get rustEngineSwitchFailed {
    return Intl.message(
      'The Rust engine switch could not be saved; nothing changed.',
      name: 'rustEngineSwitchFailed',
      desc: '',
      args: [],
    );
  }

  /// `Rust Rule Engine Guide`
  String get rustEngineGuideTitle {
    return Intl.message(
      'Rust Rule Engine Guide',
      name: 'rustEngineGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: rule matching — deciding which node each connection uses — is done by the faster Rust engine by default, with the Go engine always checking beside it.\nDefault: on; leave it alone. After each config load a probe check runs first: Rust decides only when its decisions match Go exactly (zero mismatches); any mismatch or an unavailable engine falls the whole set back to Go, with the reason in the log.\nHow: 1. Find the Rust Rule Engine switch on the Enhanced Tools page. 2. Turn it off for pure Go; turn it back on to restore the default replacement. 3. The core reloads automatically and the change applies within seconds; no app restart needed.\nEffect: turning it off does not change routing results, matching just returns to Go speed; turning it on re-runs the probe check before Rust decides. Existing connections are untouched; new ones follow the new state.\nTrouble: if the log shows a Rust fallback warning, read the reason in the warning first; to stop using Rust entirely, turn this switch off. The switch state is stored on this device; restoring a backup will not turn it on for you.`
  String get rustEngineGuideBody {
    return Intl.message(
      'What: rule matching — deciding which node each connection uses — is done by the faster Rust engine by default, with the Go engine always checking beside it.\nDefault: on; leave it alone. After each config load a probe check runs first: Rust decides only when its decisions match Go exactly (zero mismatches); any mismatch or an unavailable engine falls the whole set back to Go, with the reason in the log.\nHow: 1. Find the Rust Rule Engine switch on the Enhanced Tools page. 2. Turn it off for pure Go; turn it back on to restore the default replacement. 3. The core reloads automatically and the change applies within seconds; no app restart needed.\nEffect: turning it off does not change routing results, matching just returns to Go speed; turning it on re-runs the probe check before Rust decides. Existing connections are untouched; new ones follow the new state.\nTrouble: if the log shows a Rust fallback warning, read the reason in the warning first; to stop using Rust entirely, turn this switch off. The switch state is stored on this device; restoring a backup will not turn it on for you.',
      name: 'rustEngineGuideBody',
      desc: '',
      args: [],
    );
  }

  /// `Copy the grant (device name filled in)`
  String get tailscaleExitGrantGuideAction {
    return Intl.message(
      'Copy the grant (device name filled in)',
      name: 'tailscaleExitGrantGuideAction',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get proxy {
    return Intl.message('Proxy', name: 'proxy', desc: '', args: []);
  }

  /// `Path unknown`
  String get chainPathUnknown {
    return Intl.message(
      'Path unknown',
      name: 'chainPathUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Mode`
  String get privacyMode {
    return Intl.message(
      'Privacy Mode',
      name: 'privacyMode',
      desc: '',
      args: [],
    );
  }

  /// `Mask sensitive info for screenshots`
  String get privacyModeDesc {
    return Intl.message(
      'Mask sensitive info for screenshots',
      name: 'privacyModeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Privacy mode on — names and addresses are masked. Tap to turn off.`
  String get privacyModeOnBanner {
    return Intl.message(
      'Privacy mode on — names and addresses are masked. Tap to turn off.',
      name: 'privacyModeOnBanner',
      desc: '',
      args: [],
    );
  }

  /// `Privacy mode on — copied the masked value, not the original.`
  String get privacyCopyMasked {
    return Intl.message(
      'Privacy mode on — copied the masked value, not the original.',
      name: 'privacyCopyMasked',
      desc: '',
      args: [],
    );
  }

  /// `Privacy mode is already on — tap the banner at the top to turn it off.`
  String get privacyModeAlreadyOn {
    return Intl.message(
      'Privacy mode is already on — tap the banner at the top to turn it off.',
      name: 'privacyModeAlreadyOn',
      desc: '',
      args: [],
    );
  }

  /// `Long-press or right-click to enter privacy mode`
  String get privacyModeTitleHint {
    return Intl.message(
      'Long-press or right-click to enter privacy mode',
      name: 'privacyModeTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Long-press to restart the core`
  String get gestureHintRestartCore {
    return Intl.message(
      'Long-press to restart the core',
      name: 'gestureHintRestartCore',
      desc: '',
      args: [],
    );
  }

  /// `Long-press for exit details`
  String get gestureHintExitDetail {
    return Intl.message(
      'Long-press for exit details',
      name: 'gestureHintExitDetail',
      desc: '',
      args: [],
    );
  }

  /// `Long-press for mode settings`
  String get gestureHintModeSheet {
    return Intl.message(
      'Long-press for mode settings',
      name: 'gestureHintModeSheet',
      desc: '',
      args: [],
    );
  }

  /// `Long-press to preview, right-click for menu`
  String get gestureHintNodeActions {
    return Intl.message(
      'Long-press to preview, right-click for menu',
      name: 'gestureHintNodeActions',
      desc: '',
      args: [],
    );
  }

  /// `Long-press to preview config, right-click for menu`
  String get gestureHintProfileActions {
    return Intl.message(
      'Long-press to preview config, right-click for menu',
      name: 'gestureHintProfileActions',
      desc: '',
      args: [],
    );
  }

  /// `Long-press or right-click to copy`
  String get gestureHintCopy {
    return Intl.message(
      'Long-press or right-click to copy',
      name: 'gestureHintCopy',
      desc: '',
      args: [],
    );
  }

  /// `Long-press to edit`
  String get gestureHintEdit {
    return Intl.message(
      'Long-press to edit',
      name: 'gestureHintEdit',
      desc: '',
      args: [],
    );
  }

  /// `Long-press to delete`
  String get gestureHintDelete {
    return Intl.message(
      'Long-press to delete',
      name: 'gestureHintDelete',
      desc: '',
      args: [],
    );
  }

  /// `Drag to reorder`
  String get gestureHintDragSort {
    return Intl.message(
      'Drag to reorder',
      name: 'gestureHintDragSort',
      desc: '',
      args: [],
    );
  }

  /// `Long-press and drag to move`
  String get gestureHintDragMove {
    return Intl.message(
      'Long-press and drag to move',
      name: 'gestureHintDragMove',
      desc: '',
      args: [],
    );
  }

  /// `Double-click title to collapse all groups`
  String get gestureHintCollapseGroups {
    return Intl.message(
      'Double-click title to collapse all groups',
      name: 'gestureHintCollapseGroups',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Mode`
  String get guidePrivacyModeTitle {
    return Intl.message(
      'Privacy Mode',
      name: 'guidePrivacyModeTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: one switch masks subscription, node and group names, domains, IP addresses, exit city and account identifiers everywhere they are shown, so screenshots and screen-shares do not leak them. Default: off. It is display-only: the connection, stored settings and local diagnostics keep the real values, and turning it off restores the exact text. A banner stays visible while it is on so masked text is never mistaken for lost data. It resets when the app restarts. Shortcut: long-press the home title (right-click on desktop) to enter privacy mode; to leave, tap the banner at the top. Long-pressing again while it is on does not turn it off.`
  String get guidePrivacyModeBody {
    return Intl.message(
      'What: one switch masks subscription, node and group names, domains, IP addresses, exit city and account identifiers everywhere they are shown, so screenshots and screen-shares do not leak them. Default: off. It is display-only: the connection, stored settings and local diagnostics keep the real values, and turning it off restores the exact text. A banner stays visible while it is on so masked text is never mistaken for lost data. It resets when the app restarts. Shortcut: long-press the home title (right-click on desktop) to enter privacy mode; to leave, tap the banner at the top. Long-pressing again while it is on does not turn it off.',
      name: 'guidePrivacyModeBody',
      desc: '',
      args: [],
    );
  }

  /// `Grade {grade}`
  String healthGrade(Object grade) {
    return Intl.message(
      'Grade $grade',
      name: 'healthGrade',
      desc: '',
      args: [grade],
    );
  }

  /// `Stability`
  String get healthStability {
    return Intl.message(
      'Stability',
      name: 'healthStability',
      desc: '',
      args: [],
    );
  }

  /// `Where points were lost`
  String get healthDeductions {
    return Intl.message(
      'Where points were lost',
      name: 'healthDeductions',
      desc: '',
      args: [],
    );
  }

  /// `{dimension} −{points}`
  String healthDeductionLine(Object dimension, Object points) {
    return Intl.message(
      '$dimension −$points',
      name: 'healthDeductionLine',
      desc: '',
      args: [dimension, points],
    );
  }

  /// `Typical latency`
  String get healthLatencyDim {
    return Intl.message(
      'Typical latency',
      name: 'healthLatencyDim',
      desc: '',
      args: [],
    );
  }

  /// `Current exit reachability`
  String get healthReachability {
    return Intl.message(
      'Current exit reachability',
      name: 'healthReachability',
      desc: '',
      args: [],
    );
  }

  /// `{unlocked} unlocked · {limited} limited · {blocked} blocked · {failed} failed`
  String healthReachabilityLine(
    Object unlocked,
    Object limited,
    Object blocked,
    Object failed,
  ) {
    return Intl.message(
      '$unlocked unlocked · $limited limited · $blocked blocked · $failed failed',
      name: 'healthReachabilityLine',
      desc: '',
      args: [unlocked, limited, blocked, failed],
    );
  }

  /// `No unlock check has produced a verdict for the current exit yet. This describes the exit at check time, not a single node.`
  String get healthReachabilityNone {
    return Intl.message(
      'No unlock check has produced a verdict for the current exit yet. This describes the exit at check time, not a single node.',
      name: 'healthReachabilityNone',
      desc: '',
      args: [],
    );
  }

  /// `Throughput is only measured by the manual speed test — it never runs on its own. Auto-switching stays inside existing auto groups and never overrides your manual choice.`
  String get healthThroughputNote {
    return Intl.message(
      'Throughput is only measured by the manual speed test — it never runs on its own. Auto-switching stays inside existing auto groups and never overrides your manual choice.',
      name: 'healthThroughputNote',
      desc: '',
      args: [],
    );
  }

  /// `Health settings`
  String get healthSettings {
    return Intl.message(
      'Health settings',
      name: 'healthSettings',
      desc: '',
      args: [],
    );
  }

  /// `Scored {scored} / {total}`
  String healthScored(Object scored, Object total) {
    return Intl.message(
      'Scored $scored / $total',
      name: 'healthScored',
      desc: '',
      args: [scored, total],
    );
  }

  /// `Excellent`
  String get healthExcellent {
    return Intl.message(
      'Excellent',
      name: 'healthExcellent',
      desc: '',
      args: [],
    );
  }

  /// `Fair`
  String get healthFair {
    return Intl.message('Fair', name: 'healthFair', desc: '', args: []);
  }

  /// `Poor`
  String get healthPoor {
    return Intl.message('Poor', name: 'healthPoor', desc: '', args: []);
  }

  /// `Chain diagnosis`
  String get chainDiagnosis {
    return Intl.message(
      'Chain diagnosis',
      name: 'chainDiagnosis',
      desc: '',
      args: [],
    );
  }

  /// `Process / app`
  String get stageProcess {
    return Intl.message(
      'Process / app',
      name: 'stageProcess',
      desc: '',
      args: [],
    );
  }

  /// `DNS`
  String get stageDns {
    return Intl.message('DNS', name: 'stageDns', desc: '', args: []);
  }

  /// `Rule`
  String get stageRule {
    return Intl.message('Rule', name: 'stageRule', desc: '', args: []);
  }

  /// `Policy group`
  String get stageGroup {
    return Intl.message('Policy group', name: 'stageGroup', desc: '', args: []);
  }

  /// `Node / true chain`
  String get stageNode {
    return Intl.message(
      'Node / true chain',
      name: 'stageNode',
      desc: '',
      args: [],
    );
  }

  /// `Exit / target`
  String get stageExit {
    return Intl.message('Exit / target', name: 'stageExit', desc: '', args: []);
  }

  /// `OK`
  String get stageOk {
    return Intl.message('OK', name: 'stageOk', desc: '', args: []);
  }

  /// `Check`
  String get stageAttention {
    return Intl.message('Check', name: 'stageAttention', desc: '', args: []);
  }

  /// `Failed here`
  String get stageFailed {
    return Intl.message('Failed here', name: 'stageFailed', desc: '', args: []);
  }

  /// `No evidence`
  String get stageUnknown {
    return Intl.message(
      'No evidence',
      name: 'stageUnknown',
      desc: '',
      args: [],
    );
  }

  /// `The record shows the break at the marked stage. The evidence line is the record's own words; fix that stage first, or add a rule below with preview.`
  String get diagnosisAdviceFailed {
    return Intl.message(
      'The record shows the break at the marked stage. The evidence line is the record\'s own words; fix that stage first, or add a rule below with preview.',
      name: 'diagnosisAdviceFailed',
      desc: '',
      args: [],
    );
  }

  /// `No stage has failure evidence in this record, so nothing is guessed. If the app still fails, run it again and check the newest connection.`
  String get diagnosisAdviceUnknown {
    return Intl.message(
      'No stage has failure evidence in this record, so nothing is guessed. If the app still fails, run it again and check the newest connection.',
      name: 'diagnosisAdviceUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Add a rule for this target`
  String get addRuleFromConnection {
    return Intl.message(
      'Add a rule for this target',
      name: 'addRuleFromConnection',
      desc: '',
      args: [],
    );
  }

  /// `Preview rule`
  String get rulePreviewTitle {
    return Intl.message(
      'Preview rule',
      name: 'rulePreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `{rule}\n\nIt will be added at the top of this profile's added rules (override on) and applied immediately. Nothing else changes.`
  String rulePreviewBody(Object rule) {
    return Intl.message(
      '$rule\n\nIt will be added at the top of this profile\'s added rules (override on) and applied immediately. Nothing else changes.',
      name: 'rulePreviewBody',
      desc: '',
      args: [rule],
    );
  }

  /// `Send to`
  String get ruleSendTo {
    return Intl.message('Send to', name: 'ruleSendTo', desc: '', args: []);
  }

  /// `Direct`
  String get ruleTargetDirect {
    return Intl.message('Direct', name: 'ruleTargetDirect', desc: '', args: []);
  }

  /// `Reject`
  String get ruleTargetReject {
    return Intl.message('Reject', name: 'ruleTargetReject', desc: '', args: []);
  }

  /// `Direct: connects without the proxy. This target is judged domestic, private or tailnet, so direct fits the routing rules.`
  String get ruleDirectConsequence {
    return Intl.message(
      'Direct: connects without the proxy. This target is judged domestic, private or tailnet, so direct fits the routing rules.',
      name: 'ruleDirectConsequence',
      desc: '',
      args: [],
    );
  }

  /// `Warning: this target is not judged domestic. Going direct bypasses the proxy — your real network address is exposed to the target, and this rule overrides the rule that non-China traffic must use the proxy. Go direct anyway?`
  String get ruleDirectForeignWarning {
    return Intl.message(
      'Warning: this target is not judged domestic. Going direct bypasses the proxy — your real network address is exposed to the target, and this rule overrides the rule that non-China traffic must use the proxy. Go direct anyway?',
      name: 'ruleDirectForeignWarning',
      desc: '',
      args: [],
    );
  }

  /// `Bypass the proxy?`
  String get ruleDirectWarningTitle {
    return Intl.message(
      'Bypass the proxy?',
      name: 'ruleDirectWarningTitle',
      desc: '',
      args: [],
    );
  }

  /// `Go direct anyway`
  String get ruleDirectConfirmAction {
    return Intl.message(
      'Go direct anyway',
      name: 'ruleDirectConfirmAction',
      desc: '',
      args: [],
    );
  }

  /// `Reject: blocks this target. Connections to it are cut immediately and apps cannot reach it.`
  String get ruleRejectConsequence {
    return Intl.message(
      'Reject: blocks this target. Connections to it are cut immediately and apps cannot reach it.',
      name: 'ruleRejectConsequence',
      desc: '',
      args: [],
    );
  }

  /// `Policy group: traffic for this target goes to the selected group and follows its current choice.`
  String get ruleGroupConsequence {
    return Intl.message(
      'Policy group: traffic for this target goes to the selected group and follows its current choice.',
      name: 'ruleGroupConsequence',
      desc: '',
      args: [],
    );
  }

  /// `Adding a rule from a connection: Direct connects without the proxy (domestic, private and tailnet targets default to it; for a target not judged domestic you must confirm a warning first, because direct exposes your real network address). Reject blocks the target outright. A policy group hands the traffic to that group. The default is never GLOBAL: domestic targets default to Direct, others to the group the connection currently hits, or the default proxy group.`
  String get guideRuleTargetsBody {
    return Intl.message(
      'Adding a rule from a connection: Direct connects without the proxy (domestic, private and tailnet targets default to it; for a target not judged domestic you must confirm a warning first, because direct exposes your real network address). Reject blocks the target outright. A policy group hands the traffic to that group. The default is never GLOBAL: domestic targets default to Direct, others to the group the connection currently hits, or the default proxy group.',
      name: 'guideRuleTargetsBody',
      desc: '',
      args: [],
    );
  }

  /// `Rule added and applied`
  String get ruleAdded {
    return Intl.message(
      'Rule added and applied',
      name: 'ruleAdded',
      desc: '',
      args: [],
    );
  }

  /// `This rule already exists`
  String get ruleAlreadyExists {
    return Intl.message(
      'This rule already exists',
      name: 'ruleAlreadyExists',
      desc: '',
      args: [],
    );
  }

  /// `Matches this exact domain only.`
  String get ruleDescDomain {
    return Intl.message(
      'Matches this exact domain only.',
      name: 'ruleDescDomain',
      desc: '',
      args: [],
    );
  }

  /// `Matches this domain and all its subdomains.`
  String get ruleDescDomainSuffix {
    return Intl.message(
      'Matches this domain and all its subdomains.',
      name: 'ruleDescDomainSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Matches domains containing this text.`
  String get ruleDescDomainKeyword {
    return Intl.message(
      'Matches domains containing this text.',
      name: 'ruleDescDomainKeyword',
      desc: '',
      args: [],
    );
  }

  /// `Matches domains by regular expression.`
  String get ruleDescDomainRegex {
    return Intl.message(
      'Matches domains by regular expression.',
      name: 'ruleDescDomainRegex',
      desc: '',
      args: [],
    );
  }

  /// `Matches a GeoSite category, e.g. cn or google.`
  String get ruleDescGeosite {
    return Intl.message(
      'Matches a GeoSite category, e.g. cn or google.',
      name: 'ruleDescGeosite',
      desc: '',
      args: [],
    );
  }

  /// `Matches an IPv4 range, e.g. 203.0.113.0/24.`
  String get ruleDescIpCidr {
    return Intl.message(
      'Matches an IPv4 range, e.g. 203.0.113.0/24.',
      name: 'ruleDescIpCidr',
      desc: '',
      args: [],
    );
  }

  /// `Matches an IPv6 range, e.g. 2001:db8::/32.`
  String get ruleDescIpCidr6 {
    return Intl.message(
      'Matches an IPv6 range, e.g. 2001:db8::/32.',
      name: 'ruleDescIpCidr6',
      desc: '',
      args: [],
    );
  }

  /// `Matches IPs ending with this suffix.`
  String get ruleDescIpSuffix {
    return Intl.message(
      'Matches IPs ending with this suffix.',
      name: 'ruleDescIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Matches the destination IP's ASN number.`
  String get ruleDescIpAsn {
    return Intl.message(
      'Matches the destination IP\'s ASN number.',
      name: 'ruleDescIpAsn',
      desc: '',
      args: [],
    );
  }

  /// `Matches the destination IP's country/region code.`
  String get ruleDescGeoip {
    return Intl.message(
      'Matches the destination IP\'s country/region code.',
      name: 'ruleDescGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Matches the source IP's country/region code.`
  String get ruleDescSrcGeoip {
    return Intl.message(
      'Matches the source IP\'s country/region code.',
      name: 'ruleDescSrcGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Matches the source IP's ASN number.`
  String get ruleDescSrcIpAsn {
    return Intl.message(
      'Matches the source IP\'s ASN number.',
      name: 'ruleDescSrcIpAsn',
      desc: '',
      args: [],
    );
  }

  /// `Matches a source IP range.`
  String get ruleDescSrcIpCidr {
    return Intl.message(
      'Matches a source IP range.',
      name: 'ruleDescSrcIpCidr',
      desc: '',
      args: [],
    );
  }

  /// `Matches source IPs ending with this suffix.`
  String get ruleDescSrcIpSuffix {
    return Intl.message(
      'Matches source IPs ending with this suffix.',
      name: 'ruleDescSrcIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Matches the destination port.`
  String get ruleDescDstPort {
    return Intl.message(
      'Matches the destination port.',
      name: 'ruleDescDstPort',
      desc: '',
      args: [],
    );
  }

  /// `Matches the source port.`
  String get ruleDescSrcPort {
    return Intl.message(
      'Matches the source port.',
      name: 'ruleDescSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `Matches the inbound (listening) port.`
  String get ruleDescInPort {
    return Intl.message(
      'Matches the inbound (listening) port.',
      name: 'ruleDescInPort',
      desc: '',
      args: [],
    );
  }

  /// `Matches the inbound type, e.g. SOCKS or TUN.`
  String get ruleDescInType {
    return Intl.message(
      'Matches the inbound type, e.g. SOCKS or TUN.',
      name: 'ruleDescInType',
      desc: '',
      args: [],
    );
  }

  /// `Matches the inbound user name.`
  String get ruleDescInUser {
    return Intl.message(
      'Matches the inbound user name.',
      name: 'ruleDescInUser',
      desc: '',
      args: [],
    );
  }

  /// `Matches the inbound name.`
  String get ruleDescInName {
    return Intl.message(
      'Matches the inbound name.',
      name: 'ruleDescInName',
      desc: '',
      args: [],
    );
  }

  /// `Matches the full process path.`
  String get ruleDescProcessPath {
    return Intl.message(
      'Matches the full process path.',
      name: 'ruleDescProcessPath',
      desc: '',
      args: [],
    );
  }

  /// `Matches the process path by regular expression.`
  String get ruleDescProcessPathRegex {
    return Intl.message(
      'Matches the process path by regular expression.',
      name: 'ruleDescProcessPathRegex',
      desc: '',
      args: [],
    );
  }

  /// `Matches the process (app) name.`
  String get ruleDescProcessName {
    return Intl.message(
      'Matches the process (app) name.',
      name: 'ruleDescProcessName',
      desc: '',
      args: [],
    );
  }

  /// `Matches the process name by regular expression.`
  String get ruleDescProcessNameRegex {
    return Intl.message(
      'Matches the process name by regular expression.',
      name: 'ruleDescProcessNameRegex',
      desc: '',
      args: [],
    );
  }

  /// `Matches the app user ID (UID).`
  String get ruleDescUid {
    return Intl.message(
      'Matches the app user ID (UID).',
      name: 'ruleDescUid',
      desc: '',
      args: [],
    );
  }

  /// `Matches the network type: tcp or udp.`
  String get ruleDescNetwork {
    return Intl.message(
      'Matches the network type: tcp or udp.',
      name: 'ruleDescNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Matches the DSCP value.`
  String get ruleDescDscp {
    return Intl.message(
      'Matches the DSCP value.',
      name: 'ruleDescDscp',
      desc: '',
      args: [],
    );
  }

  /// `Matches a rule provider (rule set).`
  String get ruleDescRuleSet {
    return Intl.message(
      'Matches a rule provider (rule set).',
      name: 'ruleDescRuleSet',
      desc: '',
      args: [],
    );
  }

  /// `All sub-conditions must match: ((A),(B)).`
  String get ruleDescAnd {
    return Intl.message(
      'All sub-conditions must match: ((A),(B)).',
      name: 'ruleDescAnd',
      desc: '',
      args: [],
    );
  }

  /// `Any sub-condition matches: ((A),(B)).`
  String get ruleDescOr {
    return Intl.message(
      'Any sub-condition matches: ((A),(B)).',
      name: 'ruleDescOr',
      desc: '',
      args: [],
    );
  }

  /// `The sub-condition must not match: ((A)).`
  String get ruleDescNot {
    return Intl.message(
      'The sub-condition must not match: ((A)).',
      name: 'ruleDescNot',
      desc: '',
      args: [],
    );
  }

  /// `Hands matching traffic to a sub-rule set.`
  String get ruleDescSubRule {
    return Intl.message(
      'Hands matching traffic to a sub-rule set.',
      name: 'ruleDescSubRule',
      desc: '',
      args: [],
    );
  }

  /// `Matches everything else (final fallback).`
  String get ruleDescMatch {
    return Intl.message(
      'Matches everything else (final fallback).',
      name: 'ruleDescMatch',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get ruleTypeDomain {
    return Intl.message('Domain', name: 'ruleTypeDomain', desc: '', args: []);
  }

  /// `Suffix`
  String get ruleTypeDomainSuffix {
    return Intl.message(
      'Suffix',
      name: 'ruleTypeDomainSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Keyword`
  String get ruleTypeDomainKeyword {
    return Intl.message(
      'Keyword',
      name: 'ruleTypeDomainKeyword',
      desc: '',
      args: [],
    );
  }

  /// `Regex`
  String get ruleTypeDomainRegex {
    return Intl.message(
      'Regex',
      name: 'ruleTypeDomainRegex',
      desc: '',
      args: [],
    );
  }

  /// `GeoSite`
  String get ruleTypeGeosite {
    return Intl.message('GeoSite', name: 'ruleTypeGeosite', desc: '', args: []);
  }

  /// `IP Range`
  String get ruleTypeIpCidr {
    return Intl.message('IP Range', name: 'ruleTypeIpCidr', desc: '', args: []);
  }

  /// `IPv6 Range`
  String get ruleTypeIpCidr6 {
    return Intl.message(
      'IPv6 Range',
      name: 'ruleTypeIpCidr6',
      desc: '',
      args: [],
    );
  }

  /// `IP Suffix`
  String get ruleTypeIpSuffix {
    return Intl.message(
      'IP Suffix',
      name: 'ruleTypeIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `IP ASN`
  String get ruleTypeIpAsn {
    return Intl.message('IP ASN', name: 'ruleTypeIpAsn', desc: '', args: []);
  }

  /// `GeoIP`
  String get ruleTypeGeoip {
    return Intl.message('GeoIP', name: 'ruleTypeGeoip', desc: '', args: []);
  }

  /// `Src GeoIP`
  String get ruleTypeSrcGeoip {
    return Intl.message(
      'Src GeoIP',
      name: 'ruleTypeSrcGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Src IP ASN`
  String get ruleTypeSrcIpAsn {
    return Intl.message(
      'Src IP ASN',
      name: 'ruleTypeSrcIpAsn',
      desc: '',
      args: [],
    );
  }

  /// `Src IP Range`
  String get ruleTypeSrcIpCidr {
    return Intl.message(
      'Src IP Range',
      name: 'ruleTypeSrcIpCidr',
      desc: '',
      args: [],
    );
  }

  /// `Src IP Suffix`
  String get ruleTypeSrcIpSuffix {
    return Intl.message(
      'Src IP Suffix',
      name: 'ruleTypeSrcIpSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Dst Port`
  String get ruleTypeDstPort {
    return Intl.message(
      'Dst Port',
      name: 'ruleTypeDstPort',
      desc: '',
      args: [],
    );
  }

  /// `Src Port`
  String get ruleTypeSrcPort {
    return Intl.message(
      'Src Port',
      name: 'ruleTypeSrcPort',
      desc: '',
      args: [],
    );
  }

  /// `In Port`
  String get ruleTypeInPort {
    return Intl.message('In Port', name: 'ruleTypeInPort', desc: '', args: []);
  }

  /// `In Type`
  String get ruleTypeInType {
    return Intl.message('In Type', name: 'ruleTypeInType', desc: '', args: []);
  }

  /// `In User`
  String get ruleTypeInUser {
    return Intl.message('In User', name: 'ruleTypeInUser', desc: '', args: []);
  }

  /// `In Name`
  String get ruleTypeInName {
    return Intl.message('In Name', name: 'ruleTypeInName', desc: '', args: []);
  }

  /// `Process Path`
  String get ruleTypeProcessPath {
    return Intl.message(
      'Process Path',
      name: 'ruleTypeProcessPath',
      desc: '',
      args: [],
    );
  }

  /// `Path Regex`
  String get ruleTypeProcessPathRegex {
    return Intl.message(
      'Path Regex',
      name: 'ruleTypeProcessPathRegex',
      desc: '',
      args: [],
    );
  }

  /// `Process Name`
  String get ruleTypeProcessName {
    return Intl.message(
      'Process Name',
      name: 'ruleTypeProcessName',
      desc: '',
      args: [],
    );
  }

  /// `Name Regex`
  String get ruleTypeProcessNameRegex {
    return Intl.message(
      'Name Regex',
      name: 'ruleTypeProcessNameRegex',
      desc: '',
      args: [],
    );
  }

  /// `UID`
  String get ruleTypeUid {
    return Intl.message('UID', name: 'ruleTypeUid', desc: '', args: []);
  }

  /// `Network`
  String get ruleTypeNetwork {
    return Intl.message('Network', name: 'ruleTypeNetwork', desc: '', args: []);
  }

  /// `DSCP`
  String get ruleTypeDscp {
    return Intl.message('DSCP', name: 'ruleTypeDscp', desc: '', args: []);
  }

  /// `Rule Set`
  String get ruleTypeRuleSet {
    return Intl.message(
      'Rule Set',
      name: 'ruleTypeRuleSet',
      desc: '',
      args: [],
    );
  }

  /// `AND`
  String get ruleTypeAnd {
    return Intl.message('AND', name: 'ruleTypeAnd', desc: '', args: []);
  }

  /// `OR`
  String get ruleTypeOr {
    return Intl.message('OR', name: 'ruleTypeOr', desc: '', args: []);
  }

  /// `NOT`
  String get ruleTypeNot {
    return Intl.message('NOT', name: 'ruleTypeNot', desc: '', args: []);
  }

  /// `Sub Rule`
  String get ruleTypeSubRule {
    return Intl.message(
      'Sub Rule',
      name: 'ruleTypeSubRule',
      desc: '',
      args: [],
    );
  }

  /// `Match`
  String get ruleTypeMatch {
    return Intl.message('Match', name: 'ruleTypeMatch', desc: '', args: []);
  }

  /// `Coexistence check`
  String get coexistenceTitle {
    return Intl.message(
      'Coexistence check',
      name: 'coexistenceTitle',
      desc: '',
      args: [],
    );
  }

  /// `Tailnet route`
  String get coexistTailnetRoute {
    return Intl.message(
      'Tailnet route',
      name: 'coexistTailnetRoute',
      desc: '',
      args: [],
    );
  }

  /// `Tailnet addresses go to the built-in entry, not the proxy node.`
  String get coexistTailnetRouteDesc {
    return Intl.message(
      'Tailnet addresses go to the built-in entry, not the proxy node.',
      name: 'coexistTailnetRouteDesc',
      desc: '',
      args: [],
    );
  }

  /// `Device names resolve through the tailnet resolver.`
  String get coexistMagicDnsDesc {
    return Intl.message(
      'Device names resolve through the tailnet resolver.',
      name: 'coexistMagicDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `System-proxy bypass`
  String get coexistPacBypass {
    return Intl.message(
      'System-proxy bypass',
      name: 'coexistPacBypass',
      desc: '',
      args: [],
    );
  }

  /// `While the group network is on, its name (*.ts.net) and ranges (100.64.0.0/10, fd7a:115c:a1e0::/48) are added to the system-proxy bypass automatically; your own list is kept and restored when it is off.`
  String get coexistPacBypassDesc {
    return Intl.message(
      'While the group network is on, its name (*.ts.net) and ranges (100.64.0.0/10, fd7a:115c:a1e0::/48) are added to the system-proxy bypass automatically; your own list is kept and restored when it is off.',
      name: 'coexistPacBypassDesc',
      desc: '',
      args: [],
    );
  }

  /// `TUN capture`
  String get coexistTunExclude {
    return Intl.message(
      'TUN capture',
      name: 'coexistTunExclude',
      desc: '',
      args: [],
    );
  }

  /// `With TUN on, tailnet space is pulled in and routed to the entry; with TUN off, other apps may not reach tailnet addresses.`
  String get coexistTunExcludeDesc {
    return Intl.message(
      'With TUN on, tailnet space is pulled in and routed to the entry; with TUN off, other apps may not reach tailnet addresses.',
      name: 'coexistTunExcludeDesc',
      desc: '',
      args: [],
    );
  }

  /// `Exit DNS`
  String get coexistExitDns {
    return Intl.message('Exit DNS', name: 'coexistExitDns', desc: '', args: []);
  }

  /// `With an exit node chosen, name resolution follows the exit so answers match where traffic leaves.`
  String get coexistExitDnsDesc {
    return Intl.message(
      'With an exit node chosen, name resolution follows the exit so answers match where traffic leaves.',
      name: 'coexistExitDnsDesc',
      desc: '',
      args: [],
    );
  }

  /// `In effect`
  String get coexistOk {
    return Intl.message('In effect', name: 'coexistOk', desc: '', args: []);
  }

  /// `Needs attention`
  String get coexistAttention {
    return Intl.message(
      'Needs attention',
      name: 'coexistAttention',
      desc: '',
      args: [],
    );
  }

  /// `Off / not applicable`
  String get coexistOff {
    return Intl.message(
      'Off / not applicable',
      name: 'coexistOff',
      desc: '',
      args: [],
    );
  }

  /// `Coexistence Check`
  String get guideCoexistenceTitle {
    return Intl.message(
      'Coexistence Check',
      name: 'guideCoexistenceTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: the built-in group network and the proxy share one TUN, one DNS path and one system-proxy setting. This list shows, per surface, which side currently wins: tailnet route, MagicDNS names, system-proxy bypass, TUN capture and exit DNS. Default: the entry is off every start; with it off, tailnet traffic stays direct and untouched. Turning the entry on routes tailnet addresses to it, resolves device names through it, and adds the tailnet name and ranges to the system-proxy bypass so browsers never hand them to the proxy port first; your own bypass list is kept untouched and restored exactly when the entry is off. If a row needs attention, its line says what to change; nothing here switches anything by itself.`
  String get guideCoexistenceBody {
    return Intl.message(
      'What: the built-in group network and the proxy share one TUN, one DNS path and one system-proxy setting. This list shows, per surface, which side currently wins: tailnet route, MagicDNS names, system-proxy bypass, TUN capture and exit DNS. Default: the entry is off every start; with it off, tailnet traffic stays direct and untouched. Turning the entry on routes tailnet addresses to it, resolves device names through it, and adds the tailnet name and ranges to the system-proxy bypass so browsers never hand them to the proxy port first; your own bypass list is kept untouched and restored exactly when the entry is off. If a row needs attention, its line says what to change; nothing here switches anything by itself.',
      name: 'guideCoexistenceBody',
      desc: '',
      args: [],
    );
  }

  /// `A leftover system proxy from an abnormal exit was cleared`
  String get systemProxyRecovered {
    return Intl.message(
      'A leftover system proxy from an abnormal exit was cleared',
      name: 'systemProxyRecovered',
      desc: '',
      args: [],
    );
  }

  /// `The new configuration could not take effect, so the previous working configuration was kept`
  String get configRollbackNotice {
    return Intl.message(
      'The new configuration could not take effect, so the previous working configuration was kept',
      name: 'configRollbackNotice',
      desc: '',
      args: [],
    );
  }

  /// `Storage usage`
  String get storageUsage {
    return Intl.message(
      'Storage usage',
      name: 'storageUsage',
      desc: '',
      args: [],
    );
  }

  /// `Sizes by category; caches clearable`
  String get storageUsageDesc {
    return Intl.message(
      'Sizes by category; caches clearable',
      name: 'storageUsageDesc',
      desc: '',
      args: [],
    );
  }

  /// `Logs`
  String get storageCatLogs {
    return Intl.message('Logs', name: 'storageCatLogs', desc: '', args: []);
  }

  /// `Profiles`
  String get storageCatProfiles {
    return Intl.message(
      'Profiles',
      name: 'storageCatProfiles',
      desc: '',
      args: [],
    );
  }

  /// `Provider files`
  String get storageCatProviders {
    return Intl.message(
      'Provider files',
      name: 'storageCatProviders',
      desc: '',
      args: [],
    );
  }

  /// `Scripts`
  String get storageCatScripts {
    return Intl.message(
      'Scripts',
      name: 'storageCatScripts',
      desc: '',
      args: [],
    );
  }

  /// `Icon cache`
  String get storageCatIconCache {
    return Intl.message(
      'Icon cache',
      name: 'storageCatIconCache',
      desc: '',
      args: [],
    );
  }

  /// `Temp files`
  String get storageCatTemp {
    return Intl.message(
      'Temp files',
      name: 'storageCatTemp',
      desc: '',
      args: [],
    );
  }

  /// `Geo data`
  String get storageCatGeo {
    return Intl.message('Geo data', name: 'storageCatGeo', desc: '', args: []);
  }

  /// `Recovery snapshots`
  String get storageCatSnapshots {
    return Intl.message(
      'Recovery snapshots',
      name: 'storageCatSnapshots',
      desc: '',
      args: [],
    );
  }

  /// `Other data`
  String get storageCatOther {
    return Intl.message(
      'Other data',
      name: 'storageCatOther',
      desc: '',
      args: [],
    );
  }

  /// `Clear cache`
  String get clearCache {
    return Intl.message('Clear cache', name: 'clearCache', desc: '', args: []);
  }

  /// `Freed {size}`
  String storageCleared(Object size) {
    return Intl.message(
      'Freed $size',
      name: 'storageCleared',
      desc: '',
      args: [size],
    );
  }

  /// `Clearing…`
  String get storageClearing {
    return Intl.message(
      'Clearing…',
      name: 'storageClearing',
      desc: '',
      args: [],
    );
  }

  /// `Block connection`
  String get blockConnection {
    return Intl.message(
      'Block connection',
      name: 'blockConnection',
      desc: '',
      args: [],
    );
  }

  /// `Toggle sidebar`
  String get sidebarToggle {
    return Intl.message(
      'Toggle sidebar',
      name: 'sidebarToggle',
      desc: '',
      args: [],
    );
  }

  /// `Pin window on top`
  String get windowPin {
    return Intl.message(
      'Pin window on top',
      name: 'windowPin',
      desc: '',
      args: [],
    );
  }

  /// `Minimize window`
  String get windowMinimize {
    return Intl.message(
      'Minimize window',
      name: 'windowMinimize',
      desc: '',
      args: [],
    );
  }

  /// `Maximize window`
  String get windowMaximize {
    return Intl.message(
      'Maximize window',
      name: 'windowMaximize',
      desc: '',
      args: [],
    );
  }

  /// `Restore window`
  String get windowRestore {
    return Intl.message(
      'Restore window',
      name: 'windowRestore',
      desc: '',
      args: [],
    );
  }

  /// `Manual select`
  String get scriptOptManualSelect {
    return Intl.message(
      'Manual select',
      name: 'scriptOptManualSelect',
      desc: '',
      args: [],
    );
  }

  /// `Auto select`
  String get scriptOptAutoSelect {
    return Intl.message(
      'Auto select',
      name: 'scriptOptAutoSelect',
      desc: '',
      args: [],
    );
  }

  /// `Load balance`
  String get scriptOptLoadBalance {
    return Intl.message(
      'Load balance',
      name: 'scriptOptLoadBalance',
      desc: '',
      args: [],
    );
  }

  /// `Failover`
  String get scriptOptFailover {
    return Intl.message(
      'Failover',
      name: 'scriptOptFailover',
      desc: '',
      args: [],
    );
  }

  /// `Remote-control tools`
  String get scriptOptRemoteTools {
    return Intl.message(
      'Remote-control tools',
      name: 'scriptOptRemoteTools',
      desc: '',
      args: [],
    );
  }

  /// `Academic and research`
  String get scriptOptAcademic {
    return Intl.message(
      'Academic and research',
      name: 'scriptOptAcademic',
      desc: '',
      args: [],
    );
  }

  /// `Minimal mode`
  String get scriptOptMinimalMode {
    return Intl.message(
      'Minimal mode',
      name: 'scriptOptMinimalMode',
      desc: '',
      args: [],
    );
  }

  /// `Generate region auto-select groups`
  String get scriptOptRegionAutoGroups {
    return Intl.message(
      'Generate region auto-select groups',
      name: 'scriptOptRegionAutoGroups',
      desc: '',
      args: [],
    );
  }

  /// `Hide region manual-select groups`
  String get scriptOptHideRegionManualGroups {
    return Intl.message(
      'Hide region manual-select groups',
      name: 'scriptOptHideRegionManualGroups',
      desc: '',
      args: [],
    );
  }

  /// `Generate multiplier groups`
  String get scriptOptMultiplierGroups {
    return Intl.message(
      'Generate multiplier groups',
      name: 'scriptOptMultiplierGroups',
      desc: '',
      args: [],
    );
  }

  /// `Generate residential-node groups`
  String get scriptOptResidentialGroups {
    return Intl.message(
      'Generate residential-node groups',
      name: 'scriptOptResidentialGroups',
      desc: '',
      args: [],
    );
  }

  /// `Add all nodes to routing groups`
  String get scriptOptAddAllNodes {
    return Intl.message(
      'Add all nodes to routing groups',
      name: 'scriptOptAddAllNodes',
      desc: '',
      args: [],
    );
  }

  /// `Filter low-multiplier nodes`
  String get scriptOptFilterLowMultiplier {
    return Intl.message(
      'Filter low-multiplier nodes',
      name: 'scriptOptFilterLowMultiplier',
      desc: '',
      args: [],
    );
  }

  /// `Filter high-multiplier nodes`
  String get scriptOptFilterHighMultiplier {
    return Intl.message(
      'Filter high-multiplier nodes',
      name: 'scriptOptFilterHighMultiplier',
      desc: '',
      args: [],
    );
  }

  /// `Filter non-region nodes`
  String get scriptOptFilterNonRegion {
    return Intl.message(
      'Filter non-region nodes',
      name: 'scriptOptFilterNonRegion',
      desc: '',
      args: [],
    );
  }

  /// `Block foreign QUIC`
  String get scriptOptBlockForeignQuic {
    return Intl.message(
      'Block foreign QUIC',
      name: 'scriptOptBlockForeignQuic',
      desc: '',
      args: [],
    );
  }

  /// `Allow direct QUIC`
  String get scriptOptAllowDirectQuic {
    return Intl.message(
      'Allow direct QUIC',
      name: 'scriptOptAllowDirectQuic',
      desc: '',
      args: [],
    );
  }

  /// `Block WebRTC`
  String get scriptOptBlockWebRtc {
    return Intl.message(
      'Block WebRTC',
      name: 'scriptOptBlockWebRtc',
      desc: '',
      args: [],
    );
  }

  /// `Force TUN`
  String get scriptOptForceTun {
    return Intl.message(
      'Force TUN',
      name: 'scriptOptForceTun',
      desc: '',
      args: [],
    );
  }

  /// `Proxy prefers IPv4`
  String get scriptOptProxyIpv4First {
    return Intl.message(
      'Proxy prefers IPv4',
      name: 'scriptOptProxyIpv4First',
      desc: '',
      args: [],
    );
  }

  /// `Proxy prefers IPv6`
  String get scriptOptProxyIpv6First {
    return Intl.message(
      'Proxy prefers IPv6',
      name: 'scriptOptProxyIpv6First',
      desc: '',
      args: [],
    );
  }

  /// `Minimal domestic/global routing`
  String get scriptOptMinimalCnGlobal {
    return Intl.message(
      'Minimal domestic/global routing',
      name: 'scriptOptMinimalCnGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Generate high/low multiplier groups`
  String get scriptOptHighLowMultiplierGroups {
    return Intl.message(
      'Generate high/low multiplier groups',
      name: 'scriptOptHighLowMultiplierGroups',
      desc: '',
      args: [],
    );
  }

  /// `Prefer domestic DNS acceleration`
  String get scriptOptPreferCnDns {
    return Intl.message(
      'Prefer domestic DNS acceleration',
      name: 'scriptOptPreferCnDns',
      desc: '',
      args: [],
    );
  }

  /// `Prefer IPv6 nodes`
  String get scriptOptPreferIpv6Nodes {
    return Intl.message(
      'Prefer IPv6 nodes',
      name: 'scriptOptPreferIpv6Nodes',
      desc: '',
      args: [],
    );
  }

  /// `Resize tile`
  String get resizeTile {
    return Intl.message('Resize tile', name: 'resizeTile', desc: '', args: []);
  }

  /// `Connection & traffic`
  String get enhanceCatConnection {
    return Intl.message(
      'Connection & traffic',
      name: 'enhanceCatConnection',
      desc: '',
      args: [],
    );
  }

  /// `Background & keep-alive`
  String get enhanceCatBackground {
    return Intl.message(
      'Background & keep-alive',
      name: 'enhanceCatBackground',
      desc: '',
      args: [],
    );
  }

  /// `Engine & performance`
  String get enhanceCatEngine {
    return Intl.message(
      'Engine & performance',
      name: 'enhanceCatEngine',
      desc: '',
      args: [],
    );
  }

  /// `System & notifications`
  String get enhanceCatSystem {
    return Intl.message(
      'System & notifications',
      name: 'enhanceCatSystem',
      desc: '',
      args: [],
    );
  }

  /// `Exit health check`
  String get exitHealthTitle {
    return Intl.message(
      'Exit health check',
      name: 'exitHealthTitle',
      desc: '',
      args: [],
    );
  }

  /// `Only contacts the Cloudflare and ip.sb trace echo endpoints to see the exit; ASN and country are judged from local databases on this device. Your exit is never sent to a third-party checkup site. Runs only when tapped.`
  String get exitHealthDesc {
    return Intl.message(
      'Only contacts the Cloudflare and ip.sb trace echo endpoints to see the exit; ASN and country are judged from local databases on this device. Your exit is never sent to a third-party checkup site. Runs only when tapped.',
      name: 'exitHealthDesc',
      desc: '',
      args: [],
    );
  }

  /// `Run check`
  String get exitHealthRun {
    return Intl.message('Run check', name: 'exitHealthRun', desc: '', args: []);
  }

  /// `IPv6 leak`
  String get exitHealthIpv6Leak {
    return Intl.message(
      'IPv6 leak',
      name: 'exitHealthIpv6Leak',
      desc: '',
      args: [],
    );
  }

  /// `Exit consistency`
  String get exitHealthConsistency {
    return Intl.message(
      'Exit consistency',
      name: 'exitHealthConsistency',
      desc: '',
      args: [],
    );
  }

  /// `No leak (same ASN as the IPv4 exit)`
  String get exitHealthNoLeak {
    return Intl.message(
      'No leak (same ASN as the IPv4 exit)',
      name: 'exitHealthNoLeak',
      desc: '',
      args: [],
    );
  }

  /// `Leaking (IPv6 exit in another ASN and country)`
  String get exitHealthLeakConfirmed {
    return Intl.message(
      'Leaking (IPv6 exit in another ASN and country)',
      name: 'exitHealthLeakConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Suspicious (different ASN, same country)`
  String get exitHealthSuspicious {
    return Intl.message(
      'Suspicious (different ASN, same country)',
      name: 'exitHealthSuspicious',
      desc: '',
      args: [],
    );
  }

  /// `No IPv6 exit`
  String get exitHealthNoIpv6 {
    return Intl.message(
      'No IPv6 exit',
      name: 'exitHealthNoIpv6',
      desc: '',
      args: [],
    );
  }

  /// `No IPv4 exit to compare against`
  String get exitHealthNoIpv4 {
    return Intl.message(
      'No IPv4 exit to compare against',
      name: 'exitHealthNoIpv4',
      desc: '',
      args: [],
    );
  }

  /// `Cannot judge (ASN or country missing)`
  String get exitHealthUnknown {
    return Intl.message(
      'Cannot judge (ASN or country missing)',
      name: 'exitHealthUnknown',
      desc: '',
      args: [],
    );
  }

  /// `Consistent`
  String get exitHealthConsistent {
    return Intl.message(
      'Consistent',
      name: 'exitHealthConsistent',
      desc: '',
      args: [],
    );
  }

  /// `Inconsistent (sources see different countries)`
  String get exitHealthInconsistent {
    return Intl.message(
      'Inconsistent (sources see different countries)',
      name: 'exitHealthInconsistent',
      desc: '',
      args: [],
    );
  }

  /// `IPv4 exit`
  String get exitHealthIpv4Exit {
    return Intl.message(
      'IPv4 exit',
      name: 'exitHealthIpv4Exit',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 exit`
  String get exitHealthIpv6Exit {
    return Intl.message(
      'IPv6 exit',
      name: 'exitHealthIpv6Exit',
      desc: '',
      args: [],
    );
  }

  /// `Seen by Cloudflare`
  String get exitHealthSourceCloudflare {
    return Intl.message(
      'Seen by Cloudflare',
      name: 'exitHealthSourceCloudflare',
      desc: '',
      args: [],
    );
  }

  /// `Seen by ip.sb`
  String get exitHealthSourceIpSb {
    return Intl.message(
      'Seen by ip.sb',
      name: 'exitHealthSourceIpSb',
      desc: '',
      args: [],
    );
  }

  /// `No answer`
  String get exitHealthNoAnswer {
    return Intl.message(
      'No answer',
      name: 'exitHealthNoAnswer',
      desc: '',
      args: [],
    );
  }

  /// `Check failed: no probe answered. Make sure you are connected, then retry.`
  String get exitHealthFailed {
    return Intl.message(
      'Check failed: no probe answered. Make sure you are connected, then retry.',
      name: 'exitHealthFailed',
      desc: '',
      args: [],
    );
  }

  /// `Measuring storage…`
  String get storageAuditing {
    return Intl.message(
      'Measuring storage…',
      name: 'storageAuditing',
      desc: '',
      args: [],
    );
  }

  /// `Measurement failed. Please retry.`
  String get storageAuditFailed {
    return Intl.message(
      'Measurement failed. Please retry.',
      name: 'storageAuditFailed',
      desc: '',
      args: [],
    );
  }

  /// `No measurable storage use yet`
  String get storageEmpty {
    return Intl.message(
      'No measurable storage use yet',
      name: 'storageEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Total`
  String get storageTotal {
    return Intl.message('Total', name: 'storageTotal', desc: '', args: []);
  }

  /// `Autonomous routing`
  String get autonomousRouting {
    return Intl.message(
      'Autonomous routing',
      name: 'autonomousRouting',
      desc: '',
      args: [],
    );
  }

  /// `Your subscription, your call. Original mode changes nothing; managed and custom are your deliberate choices.`
  String get autonomousRoutingDesc {
    return Intl.message(
      'Your subscription, your call. Original mode changes nothing; managed and custom are your deliberate choices.',
      name: 'autonomousRoutingDesc',
      desc: '',
      args: [],
    );
  }

  /// `Global default`
  String get autonomousGlobal {
    return Intl.message(
      'Global default',
      name: 'autonomousGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Applies to every profile without its own choice`
  String get autonomousGlobalDesc {
    return Intl.message(
      'Applies to every profile without its own choice',
      name: 'autonomousGlobalDesc',
      desc: '',
      args: [],
    );
  }

  /// `This profile`
  String get autonomousPerProfile {
    return Intl.message(
      'This profile',
      name: 'autonomousPerProfile',
      desc: '',
      args: [],
    );
  }

  /// `Follow global`
  String get autonomousFollowGlobal {
    return Intl.message(
      'Follow global',
      name: 'autonomousFollowGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Use as authored`
  String get autonomousOriginal {
    return Intl.message(
      'Use as authored',
      name: 'autonomousOriginal',
      desc: '',
      args: [],
    );
  }

  /// `Run the subscription exactly as written; no routing is rewritten`
  String get autonomousOriginalDesc {
    return Intl.message(
      'Run the subscription exactly as written; no routing is rewritten',
      name: 'autonomousOriginalDesc',
      desc: '',
      args: [],
    );
  }

  /// `China direct, everything else proxy; preview before enabling`
  String get autonomousManagedDesc {
    return Intl.message(
      'China direct, everything else proxy; preview before enabling',
      name: 'autonomousManagedDesc',
      desc: '',
      args: [],
    );
  }

  /// `Custom routing`
  String get autonomousCustom {
    return Intl.message(
      'Custom routing',
      name: 'autonomousCustom',
      desc: '',
      args: [],
    );
  }

  /// `Your rules first, the rest follows the base mode`
  String get autonomousCustomDesc {
    return Intl.message(
      'Your rules first, the rest follows the base mode',
      name: 'autonomousCustomDesc',
      desc: '',
      args: [],
    );
  }

  /// `Base mode`
  String get autonomousBaseMode {
    return Intl.message(
      'Base mode',
      name: 'autonomousBaseMode',
      desc: '',
      args: [],
    );
  }

  /// `Priority: your rules > chosen mode > fallback`
  String get autonomousPriority {
    return Intl.message(
      'Priority: your rules > chosen mode > fallback',
      name: 'autonomousPriority',
      desc: '',
      args: [],
    );
  }

  /// `Currently effective`
  String get autonomousCurrentEffective {
    return Intl.message(
      'Currently effective',
      name: 'autonomousCurrentEffective',
      desc: '',
      args: [],
    );
  }

  /// `From the global default`
  String get autonomousFromGlobal {
    return Intl.message(
      'From the global default',
      name: 'autonomousFromGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Add rule`
  String get autonomousAddRule {
    return Intl.message(
      'Add rule',
      name: 'autonomousAddRule',
      desc: '',
      args: [],
    );
  }

  /// `Edit rule`
  String get autonomousEditRule {
    return Intl.message(
      'Edit rule',
      name: 'autonomousEditRule',
      desc: '',
      args: [],
    );
  }

  /// `Type`
  String get autonomousRuleType {
    return Intl.message('Type', name: 'autonomousRuleType', desc: '', args: []);
  }

  /// `Match value`
  String get autonomousRuleValue {
    return Intl.message(
      'Match value',
      name: 'autonomousRuleValue',
      desc: '',
      args: [],
    );
  }

  /// `Goes to`
  String get autonomousRuleTarget {
    return Intl.message(
      'Goes to',
      name: 'autonomousRuleTarget',
      desc: '',
      args: [],
    );
  }

  /// `Options (e.g. no-resolve)`
  String get autonomousRuleOptions {
    return Intl.message(
      'Options (e.g. no-resolve)',
      name: 'autonomousRuleOptions',
      desc: '',
      args: [],
    );
  }

  /// `Note`
  String get autonomousRuleNote {
    return Intl.message('Note', name: 'autonomousRuleNote', desc: '', args: []);
  }

  /// `Import rules`
  String get autonomousImport {
    return Intl.message(
      'Import rules',
      name: 'autonomousImport',
      desc: '',
      args: [],
    );
  }

  /// `Paste rule lines, a YAML list, or exported JSON`
  String get autonomousImportHint {
    return Intl.message(
      'Paste rule lines, a YAML list, or exported JSON',
      name: 'autonomousImportHint',
      desc: '',
      args: [],
    );
  }

  /// `Export rules`
  String get autonomousExport {
    return Intl.message(
      'Export rules',
      name: 'autonomousExport',
      desc: '',
      args: [],
    );
  }

  /// `Copied to clipboard`
  String get autonomousExported {
    return Intl.message(
      'Copied to clipboard',
      name: 'autonomousExported',
      desc: '',
      args: [],
    );
  }

  /// `{count} of your routing rules could not be applied (unknown target or rule set)`
  String autonomousRulesNotApplied(int count) {
    return Intl.message(
      '$count of your routing rules could not be applied (unknown target or rule set)',
      name: 'autonomousRulesNotApplied',
      desc: '',
      args: [count],
    );
  }

  /// `Imported {count} rules, {rejected} not recognised`
  String autonomousImported(int count, int rejected) {
    return Intl.message(
      'Imported $count rules, $rejected not recognised',
      name: 'autonomousImported',
      desc: '',
      args: [count, rejected],
    );
  }

  /// `Test a match`
  String get autonomousProbe {
    return Intl.message(
      'Test a match',
      name: 'autonomousProbe',
      desc: '',
      args: [],
    );
  }

  /// `Enter a domain, IP, process or port`
  String get autonomousProbeHint {
    return Intl.message(
      'Enter a domain, IP, process or port',
      name: 'autonomousProbeHint',
      desc: '',
      args: [],
    );
  }

  /// `Matches your rule: {rule} -> {target}`
  String autonomousProbeMatched(String rule, String target) {
    return Intl.message(
      'Matches your rule: $rule -> $target',
      name: 'autonomousProbeMatched',
      desc: '',
      args: [rule, target],
    );
  }

  /// `No user rule matches; the chosen mode and subscription decide`
  String get autonomousProbeNoMatch {
    return Intl.message(
      'No user rule matches; the chosen mode and subscription decide',
      name: 'autonomousProbeNoMatch',
      desc: '',
      args: [],
    );
  }

  /// `{count} more rules need kernel data (GEOIP/rule sets); not guessed here`
  String autonomousProbeUndecidable(int count) {
    return Intl.message(
      '$count more rules need kernel data (GEOIP/rule sets); not guessed here',
      name: 'autonomousProbeUndecidable',
      desc: '',
      args: [count],
    );
  }

  /// `Direct-traffic reminder`
  String get autonomousLeakReminder {
    return Intl.message(
      'Direct-traffic reminder',
      name: 'autonomousLeakReminder',
      desc: '',
      args: [],
    );
  }

  /// `Only remind when foreign traffic may go direct; never auto-fix`
  String get autonomousLeakReminderDesc {
    return Intl.message(
      'Only remind when foreign traffic may go direct; never auto-fix',
      name: 'autonomousLeakReminderDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reminder: {count} rules may send foreign traffic direct. What to do is your call.`
  String autonomousLeakFound(int count) {
    return Intl.message(
      'Reminder: $count rules may send foreign traffic direct. What to do is your call.',
      name: 'autonomousLeakFound',
      desc: '',
      args: [count],
    );
  }

  /// `Change history`
  String get autonomousHistory {
    return Intl.message(
      'Change history',
      name: 'autonomousHistory',
      desc: '',
      args: [],
    );
  }

  /// `Undo to before this`
  String get autonomousUndo {
    return Intl.message(
      'Undo to before this',
      name: 'autonomousUndo',
      desc: '',
      args: [],
    );
  }

  /// `Outbound routing`
  String get autonomousOutboundSection {
    return Intl.message(
      'Outbound routing',
      name: 'autonomousOutboundSection',
      desc: '',
      args: [],
    );
  }

  /// `Decides where traffic goes after it enters: mode, your rules, subscription rules and scenes.`
  String get autonomousOutboundDesc {
    return Intl.message(
      'Decides where traffic goes after it enters: mode, your rules, subscription rules and scenes.',
      name: 'autonomousOutboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Inbound routing`
  String get autonomousInboundSection {
    return Intl.message(
      'Inbound routing',
      name: 'autonomousInboundSection',
      desc: '',
      args: [],
    );
  }

  /// `Decides which apps may enter the proxy at all, before outbound routing applies.`
  String get autonomousInboundDesc {
    return Intl.message(
      'Decides which apps may enter the proxy at all, before outbound routing applies.',
      name: 'autonomousInboundDesc',
      desc: '',
      args: [],
    );
  }

  /// `Choose per app whether it uses the proxy or connects directly (Android).`
  String get autonomousInboundPerAppDesc {
    return Intl.message(
      'Choose per app whether it uses the proxy or connects directly (Android).',
      name: 'autonomousInboundPerAppDesc',
      desc: '',
      args: [],
    );
  }

  /// `Per-app inbound control is available on Android only on this platform.`
  String get autonomousInboundAndroidOnly {
    return Intl.message(
      'Per-app inbound control is available on Android only on this platform.',
      name: 'autonomousInboundAndroidOnly',
      desc: '',
      args: [],
    );
  }

  /// `Subscription rules`
  String get autonomousSubscriptionRules {
    return Intl.message(
      'Subscription rules',
      name: 'autonomousSubscriptionRules',
      desc: '',
      args: [],
    );
  }

  /// `The subscription's own rules, read-only here. You can switch them off as a whole or one by one.`
  String get autonomousSubscriptionRulesDesc {
    return Intl.message(
      'The subscription\'s own rules, read-only here. You can switch them off as a whole or one by one.',
      name: 'autonomousSubscriptionRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Use subscription rules in this profile`
  String get autonomousSubscriptionRulesEnable {
    return Intl.message(
      'Use subscription rules in this profile',
      name: 'autonomousSubscriptionRulesEnable',
      desc: '',
      args: [],
    );
  }

  /// `Off means this profile skips the subscription's rules; your own rules still apply.`
  String get autonomousSubscriptionRulesEnableDesc {
    return Intl.message(
      'Off means this profile skips the subscription\'s rules; your own rules still apply.',
      name: 'autonomousSubscriptionRulesEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Disable subscription rules globally`
  String get autonomousSubscriptionRulesGlobalDisable {
    return Intl.message(
      'Disable subscription rules globally',
      name: 'autonomousSubscriptionRulesGlobalDisable',
      desc: '',
      args: [],
    );
  }

  /// `On means every profile skips subscription rules, whatever each profile says.`
  String get autonomousSubscriptionRulesGlobalDisableDesc {
    return Intl.message(
      'On means every profile skips subscription rules, whatever each profile says.',
      name: 'autonomousSubscriptionRulesGlobalDisableDesc',
      desc: '',
      args: [],
    );
  }

  /// `No subscription rules were read for this profile yet.`
  String get autonomousSubscriptionRulesEmpty {
    return Intl.message(
      'No subscription rules were read for this profile yet.',
      name: 'autonomousSubscriptionRulesEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The subscription text is never edited. Disabling is only a local layer you can undo.`
  String get autonomousSubscriptionRulesReadOnly {
    return Intl.message(
      'The subscription text is never edited. Disabling is only a local layer you can undo.',
      name: 'autonomousSubscriptionRulesReadOnly',
      desc: '',
      args: [],
    );
  }

  /// `Only disable a single rule when it clearly sends traffic the wrong way. If unsure, leave it on.`
  String get autonomousSubscriptionRulesErrorHint {
    return Intl.message(
      'Only disable a single rule when it clearly sends traffic the wrong way. If unsure, leave it on.',
      name: 'autonomousSubscriptionRulesErrorHint',
      desc: '',
      args: [],
    );
  }

  /// `{count} subscription rules`
  String autonomousSubscriptionRulesCount(Object count) {
    return Intl.message(
      '$count subscription rules',
      name: 'autonomousSubscriptionRulesCount',
      desc: '',
      args: [count],
    );
  }

  /// `Disabled by you`
  String get autonomousSubscriptionRuleDisabled {
    return Intl.message(
      'Disabled by you',
      name: 'autonomousSubscriptionRuleDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi scenes (SSID)`
  String get autonomousSceneTitle {
    return Intl.message(
      'Wi-Fi scenes (SSID)',
      name: 'autonomousSceneTitle',
      desc: '',
      args: [],
    );
  }

  /// `Switch routing by the Wi-Fi name you are on, or on cellular.`
  String get autonomousSceneDesc {
    return Intl.message(
      'Switch routing by the Wi-Fi name you are on, or on cellular.',
      name: 'autonomousSceneDesc',
      desc: '',
      args: [],
    );
  }

  /// `Enable Wi-Fi scenes`
  String get autonomousSceneEnable {
    return Intl.message(
      'Enable Wi-Fi scenes',
      name: 'autonomousSceneEnable',
      desc: '',
      args: [],
    );
  }

  /// `Off by default. Nothing switches until you turn this on and add a scene.`
  String get autonomousSceneEnableDesc {
    return Intl.message(
      'Off by default. Nothing switches until you turn this on and add a scene.',
      name: 'autonomousSceneEnableDesc',
      desc: '',
      args: [],
    );
  }

  /// `Reading the current Wi-Fi name needs location / Wi-Fi permission on many systems. If permission is denied, scenes simply do not switch.`
  String get autonomousScenePermission {
    return Intl.message(
      'Reading the current Wi-Fi name needs location / Wi-Fi permission on many systems. If permission is denied, scenes simply do not switch.',
      name: 'autonomousScenePermission',
      desc: '',
      args: [],
    );
  }

  /// `Platform differences: Android and iOS gate the Wi-Fi name behind location permission; desktop systems may not expose it at all. When the name cannot be read, routing stays as it is.`
  String get autonomousScenePlatformNote {
    return Intl.message(
      'Platform differences: Android and iOS gate the Wi-Fi name behind location permission; desktop systems may not expose it at all. When the name cannot be read, routing stays as it is.',
      name: 'autonomousScenePlatformNote',
      desc: '',
      args: [],
    );
  }

  /// `Scene name`
  String get autonomousSceneName {
    return Intl.message(
      'Scene name',
      name: 'autonomousSceneName',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi names (SSID)`
  String get autonomousSceneSsids {
    return Intl.message(
      'Wi-Fi names (SSID)',
      name: 'autonomousSceneSsids',
      desc: '',
      args: [],
    );
  }

  /// `Excluded Wi-Fi names`
  String get autonomousSceneExcludeSsids {
    return Intl.message(
      'Excluded Wi-Fi names',
      name: 'autonomousSceneExcludeSsids',
      desc: '',
      args: [],
    );
  }

  /// `One name per line`
  String get autonomousSceneSsidHint {
    return Intl.message(
      'One name per line',
      name: 'autonomousSceneSsidHint',
      desc: '',
      args: [],
    );
  }

  /// `On a matching Wi-Fi`
  String get autonomousSceneWifiAction {
    return Intl.message(
      'On a matching Wi-Fi',
      name: 'autonomousSceneWifiAction',
      desc: '',
      args: [],
    );
  }

  /// `On cellular`
  String get autonomousSceneCellularAction {
    return Intl.message(
      'On cellular',
      name: 'autonomousSceneCellularAction',
      desc: '',
      args: [],
    );
  }

  /// `Add scene`
  String get autonomousSceneAdd {
    return Intl.message(
      'Add scene',
      name: 'autonomousSceneAdd',
      desc: '',
      args: [],
    );
  }

  /// `Edit scene`
  String get autonomousSceneEdit {
    return Intl.message(
      'Edit scene',
      name: 'autonomousSceneEdit',
      desc: '',
      args: [],
    );
  }

  /// `No scenes yet. Add one to switch routing by Wi-Fi name.`
  String get autonomousSceneEmpty {
    return Intl.message(
      'No scenes yet. Add one to switch routing by Wi-Fi name.',
      name: 'autonomousSceneEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Direct`
  String get autonomousSceneActionDirect {
    return Intl.message(
      'Direct',
      name: 'autonomousSceneActionDirect',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get autonomousSceneActionProxy {
    return Intl.message(
      'Proxy',
      name: 'autonomousSceneActionProxy',
      desc: '',
      args: [],
    );
  }

  /// `Block`
  String get autonomousSceneActionReject {
    return Intl.message(
      'Block',
      name: 'autonomousSceneActionReject',
      desc: '',
      args: [],
    );
  }

  /// `Keep current routing`
  String get autonomousSceneActionKeep {
    return Intl.message(
      'Keep current routing',
      name: 'autonomousSceneActionKeep',
      desc: '',
      args: [],
    );
  }

  /// `Give the scene a name and at least one Wi-Fi name.`
  String get autonomousSceneInvalid {
    return Intl.message(
      'Give the scene a name and at least one Wi-Fi name.',
      name: 'autonomousSceneInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Create routing rule`
  String get autonomousGenerateRule {
    return Intl.message(
      'Create routing rule',
      name: 'autonomousGenerateRule',
      desc: '',
      args: [],
    );
  }

  /// `Prefilled from this connection. Check it, choose where it goes, then save.`
  String get autonomousGenerateRuleDesc {
    return Intl.message(
      'Prefilled from this connection. Check it, choose where it goes, then save.',
      name: 'autonomousGenerateRuleDesc',
      desc: '',
      args: [],
    );
  }

  /// `Rule added to this profile's custom routing`
  String get autonomousGenerateRuleSaved {
    return Intl.message(
      'Rule added to this profile\'s custom routing',
      name: 'autonomousGenerateRuleSaved',
      desc: '',
      args: [],
    );
  }

  /// `Select a profile first, then create a rule from a connection.`
  String get autonomousGenerateRuleNoProfile {
    return Intl.message(
      'Select a profile first, then create a rule from a connection.',
      name: 'autonomousGenerateRuleNoProfile',
      desc: '',
      args: [],
    );
  }

  /// `Override and managed options`
  String get autonomousLegacyOverrideTitle {
    return Intl.message(
      'Override and managed options',
      name: 'autonomousLegacyOverrideTitle',
      desc: '',
      args: [],
    );
  }

  /// `The older override rules and managed options now live here, inside autonomous routing, instead of as separate systems.`
  String get autonomousLegacyOverrideDesc {
    return Intl.message(
      'The older override rules and managed options now live here, inside autonomous routing, instead of as separate systems.',
      name: 'autonomousLegacyOverrideDesc',
      desc: '',
      args: [],
    );
  }

  /// `Edit this profile's override rules (the former override page).`
  String get autonomousLegacyOverrideRulesDesc {
    return Intl.message(
      'Edit this profile\'s override rules (the former override page).',
      name: 'autonomousLegacyOverrideRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `Presets and targets used by managed routing.`
  String get autonomousLegacyManagedOptionsDesc {
    return Intl.message(
      'Presets and targets used by managed routing.',
      name: 'autonomousLegacyManagedOptionsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Open a profile's autonomous routing to edit its override rules.`
  String get autonomousLegacyNoProfile {
    return Intl.message(
      'Open a profile\'s autonomous routing to edit its override rules.',
      name: 'autonomousLegacyNoProfile',
      desc: '',
      args: [],
    );
  }

  /// `How should this profile route?`
  String get autonomousQuestionProfile {
    return Intl.message(
      'How should this profile route?',
      name: 'autonomousQuestionProfile',
      desc: '',
      args: [],
    );
  }

  /// `How should the global default route?`
  String get autonomousQuestionGlobal {
    return Intl.message(
      'How should the global default route?',
      name: 'autonomousQuestionGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Takes effect as soon as you pick it. No saving needed.`
  String get autonomousSelectedEffectiveHint {
    return Intl.message(
      'Takes effect as soon as you pick it. No saving needed.',
      name: 'autonomousSelectedEffectiveHint',
      desc: '',
      args: [],
    );
  }

  /// `More routing settings`
  String get autonomousMoreSettings {
    return Intl.message(
      'More routing settings',
      name: 'autonomousMoreSettings',
      desc: '',
      args: [],
    );
  }

  /// `Groups, packages, subscription rules, scenes and inbound apps.`
  String get autonomousMoreSettingsDesc {
    return Intl.message(
      'Groups, packages, subscription rules, scenes and inbound apps.',
      name: 'autonomousMoreSettingsDesc',
      desc: '',
      args: [],
    );
  }

  /// `My rules`
  String get autonomousMyRules {
    return Intl.message(
      'My rules',
      name: 'autonomousMyRules',
      desc: '',
      args: [],
    );
  }

  /// `Routing groups`
  String get autonomousDiversionGroups {
    return Intl.message(
      'Routing groups',
      name: 'autonomousDiversionGroups',
      desc: '',
      args: [],
    );
  }

  /// `A named set of conditions with one destination. Order is priority.`
  String get autonomousDiversionGroupsDesc {
    return Intl.message(
      'A named set of conditions with one destination. Order is priority.',
      name: 'autonomousDiversionGroupsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Add routing group`
  String get autonomousDiversionGroupAdd {
    return Intl.message(
      'Add routing group',
      name: 'autonomousDiversionGroupAdd',
      desc: '',
      args: [],
    );
  }

  /// `Edit routing group`
  String get autonomousDiversionGroupEdit {
    return Intl.message(
      'Edit routing group',
      name: 'autonomousDiversionGroupEdit',
      desc: '',
      args: [],
    );
  }

  /// `No routing groups yet. Add one to send a set of traffic one way.`
  String get autonomousDiversionGroupEmpty {
    return Intl.message(
      'No routing groups yet. Add one to send a set of traffic one way.',
      name: 'autonomousDiversionGroupEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Group name`
  String get autonomousDiversionGroupName {
    return Intl.message(
      'Group name',
      name: 'autonomousDiversionGroupName',
      desc: '',
      args: [],
    );
  }

  /// `Hidden from the proxy page`
  String get autonomousDiversionHidden {
    return Intl.message(
      'Hidden from the proxy page',
      name: 'autonomousDiversionHidden',
      desc: '',
      args: [],
    );
  }

  /// `Conditions must`
  String get autonomousDiversionLogic {
    return Intl.message(
      'Conditions must',
      name: 'autonomousDiversionLogic',
      desc: '',
      args: [],
    );
  }

  /// `All match (AND)`
  String get autonomousDiversionLogicAnd {
    return Intl.message(
      'All match (AND)',
      name: 'autonomousDiversionLogicAnd',
      desc: '',
      args: [],
    );
  }

  /// `Any matches (OR)`
  String get autonomousDiversionLogicOr {
    return Intl.message(
      'Any matches (OR)',
      name: 'autonomousDiversionLogicOr',
      desc: '',
      args: [],
    );
  }

  /// `Conditions`
  String get autonomousDiversionConditions {
    return Intl.message(
      'Conditions',
      name: 'autonomousDiversionConditions',
      desc: '',
      args: [],
    );
  }

  /// `Add condition`
  String get autonomousDiversionAddCondition {
    return Intl.message(
      'Add condition',
      name: 'autonomousDiversionAddCondition',
      desc: '',
      args: [],
    );
  }

  /// `Send to`
  String get autonomousDiversionAction {
    return Intl.message(
      'Send to',
      name: 'autonomousDiversionAction',
      desc: '',
      args: [],
    );
  }

  /// `Proxy`
  String get autonomousDiversionActionProxy {
    return Intl.message(
      'Proxy',
      name: 'autonomousDiversionActionProxy',
      desc: '',
      args: [],
    );
  }

  /// `A chosen group`
  String get autonomousDiversionActionGroup {
    return Intl.message(
      'A chosen group',
      name: 'autonomousDiversionActionGroup',
      desc: '',
      args: [],
    );
  }

  /// `Chosen group`
  String get autonomousDiversionTargetGroup {
    return Intl.message(
      'Chosen group',
      name: 'autonomousDiversionTargetGroup',
      desc: '',
      args: [],
    );
  }

  /// `Give the group a name, at least one condition, and a destination.`
  String get autonomousDiversionInvalid {
    return Intl.message(
      'Give the group a name, at least one condition, and a destination.',
      name: 'autonomousDiversionInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Preset groups`
  String get autonomousPresetGroups {
    return Intl.message(
      'Preset groups',
      name: 'autonomousPresetGroups',
      desc: '',
      args: [],
    );
  }

  /// `Switch each preset on or off on its own.`
  String get autonomousPresetGroupsDesc {
    return Intl.message(
      'Switch each preset on or off on its own.',
      name: 'autonomousPresetGroupsDesc',
      desc: '',
      args: [],
    );
  }

  /// `Domain`
  String get autonomousConditionDomain {
    return Intl.message(
      'Domain',
      name: 'autonomousConditionDomain',
      desc: '',
      args: [],
    );
  }

  /// `Domain suffix`
  String get autonomousConditionDomainSuffix {
    return Intl.message(
      'Domain suffix',
      name: 'autonomousConditionDomainSuffix',
      desc: '',
      args: [],
    );
  }

  /// `Domain keyword`
  String get autonomousConditionDomainKeyword {
    return Intl.message(
      'Domain keyword',
      name: 'autonomousConditionDomainKeyword',
      desc: '',
      args: [],
    );
  }

  /// `IP range (CIDR)`
  String get autonomousConditionIpCidr {
    return Intl.message(
      'IP range (CIDR)',
      name: 'autonomousConditionIpCidr',
      desc: '',
      args: [],
    );
  }

  /// `Country / region (GEOIP)`
  String get autonomousConditionGeoip {
    return Intl.message(
      'Country / region (GEOIP)',
      name: 'autonomousConditionGeoip',
      desc: '',
      args: [],
    );
  }

  /// `Site category (GEOSITE)`
  String get autonomousConditionGeosite {
    return Intl.message(
      'Site category (GEOSITE)',
      name: 'autonomousConditionGeosite',
      desc: '',
      args: [],
    );
  }

  /// `App / process`
  String get autonomousConditionProcess {
    return Intl.message(
      'App / process',
      name: 'autonomousConditionProcess',
      desc: '',
      args: [],
    );
  }

  /// `Port`
  String get autonomousConditionPort {
    return Intl.message(
      'Port',
      name: 'autonomousConditionPort',
      desc: '',
      args: [],
    );
  }

  /// `Network (tcp/udp)`
  String get autonomousConditionNetwork {
    return Intl.message(
      'Network (tcp/udp)',
      name: 'autonomousConditionNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Rule set`
  String get autonomousConditionRuleSet {
    return Intl.message(
      'Rule set',
      name: 'autonomousConditionRuleSet',
      desc: '',
      args: [],
    );
  }

  /// `Override packages`
  String get autonomousOverridePackages {
    return Intl.message(
      'Override packages',
      name: 'autonomousOverridePackages',
      desc: '',
      args: [],
    );
  }

  /// `A package is a set of routing groups with a few settings to fill in.`
  String get autonomousOverridePackagesDesc {
    return Intl.message(
      'A package is a set of routing groups with a few settings to fill in.',
      name: 'autonomousOverridePackagesDesc',
      desc: '',
      args: [],
    );
  }

  /// `No packages yet. Import one to get started.`
  String get autonomousPackageEmpty {
    return Intl.message(
      'No packages yet. Import one to get started.',
      name: 'autonomousPackageEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Import package`
  String get autonomousPackageImport {
    return Intl.message(
      'Import package',
      name: 'autonomousPackageImport',
      desc: '',
      args: [],
    );
  }

  /// `Paste the package YAML here`
  String get autonomousPackageImportHint {
    return Intl.message(
      'Paste the package YAML here',
      name: 'autonomousPackageImportHint',
      desc: '',
      args: [],
    );
  }

  /// `Export as YAML`
  String get autonomousPackageExport {
    return Intl.message(
      'Export as YAML',
      name: 'autonomousPackageExport',
      desc: '',
      args: [],
    );
  }

  /// `Version {version}`
  String autonomousPackageVersion(Object version) {
    return Intl.message(
      'Version $version',
      name: 'autonomousPackageVersion',
      desc: '',
      args: [version],
    );
  }

  /// `Use in all profiles`
  String get autonomousPackageGlobal {
    return Intl.message(
      'Use in all profiles',
      name: 'autonomousPackageGlobal',
      desc: '',
      args: [],
    );
  }

  /// `Use in this profile`
  String get autonomousPackageProfile {
    return Intl.message(
      'Use in this profile',
      name: 'autonomousPackageProfile',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get autonomousPackageParams {
    return Intl.message(
      'Settings',
      name: 'autonomousPackageParams',
      desc: '',
      args: [],
    );
  }

  /// `Required`
  String get autonomousPackageRequired {
    return Intl.message(
      'Required',
      name: 'autonomousPackageRequired',
      desc: '',
      args: [],
    );
  }

  /// `Fill in the required settings first.`
  String get autonomousPackageParamMissing {
    return Intl.message(
      'Fill in the required settings first.',
      name: 'autonomousPackageParamMissing',
      desc: '',
      args: [],
    );
  }

  /// `Import preview`
  String get autonomousPackagePreview {
    return Intl.message(
      'Import preview',
      name: 'autonomousPackagePreview',
      desc: '',
      args: [],
    );
  }

  /// `Check what will change before anything is installed.`
  String get autonomousPackagePreviewDesc {
    return Intl.message(
      'Check what will change before anything is installed.',
      name: 'autonomousPackagePreviewDesc',
      desc: '',
      args: [],
    );
  }

  /// `What changes`
  String get autonomousPackageChanges {
    return Intl.message(
      'What changes',
      name: 'autonomousPackageChanges',
      desc: '',
      args: [],
    );
  }

  /// `Permissions it asks for`
  String get autonomousPackagePermissions {
    return Intl.message(
      'Permissions it asks for',
      name: 'autonomousPackagePermissions',
      desc: '',
      args: [],
    );
  }

  /// `None`
  String get autonomousPackageNoPermissions {
    return Intl.message(
      'None',
      name: 'autonomousPackageNoPermissions',
      desc: '',
      args: [],
    );
  }

  /// `Install and enable`
  String get autonomousPackageInstall {
    return Intl.message(
      'Install and enable',
      name: 'autonomousPackageInstall',
      desc: '',
      args: [],
    );
  }

  /// `Install without enabling`
  String get autonomousPackageInstallOnly {
    return Intl.message(
      'Install without enabling',
      name: 'autonomousPackageInstallOnly',
      desc: '',
      args: [],
    );
  }

  /// `Applies before your rules`
  String get autonomousPackageMergePrepend {
    return Intl.message(
      'Applies before your rules',
      name: 'autonomousPackageMergePrepend',
      desc: '',
      args: [],
    );
  }

  /// `Applies after your rules`
  String get autonomousPackageMergeAppend {
    return Intl.message(
      'Applies after your rules',
      name: 'autonomousPackageMergeAppend',
      desc: '',
      args: [],
    );
  }

  /// `Where it applies`
  String get autonomousPackageMergePosition {
    return Intl.message(
      'Where it applies',
      name: 'autonomousPackageMergePosition',
      desc: '',
      args: [],
    );
  }

  /// `{count} routing groups`
  String autonomousPackageGroupsCount(Object count) {
    return Intl.message(
      '$count routing groups',
      name: 'autonomousPackageGroupsCount',
      desc: '',
      args: [count],
    );
  }

  /// `That YAML could not be read as a package. Check the name and groups.`
  String get autonomousPackageInvalid {
    return Intl.message(
      'That YAML could not be read as a package. Check the name and groups.',
      name: 'autonomousPackageInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Package installed`
  String get autonomousPackageInstalled {
    return Intl.message(
      'Package installed',
      name: 'autonomousPackageInstalled',
      desc: '',
      args: [],
    );
  }

  /// `Drag to reorder`
  String get autonomousDragToReorder {
    return Intl.message(
      'Drag to reorder',
      name: 'autonomousDragToReorder',
      desc: '',
      args: [],
    );
  }

  /// `Tools`
  String get autonomousToolsCategory {
    return Intl.message(
      'Tools',
      name: 'autonomousToolsCategory',
      desc: '',
      args: [],
    );
  }

  /// `Try a target, see change history, import or export rules.`
  String get autonomousToolsCategoryDesc {
    return Intl.message(
      'Try a target, see change history, import or export rules.',
      name: 'autonomousToolsCategoryDesc',
      desc: '',
      args: [],
    );
  }

  /// `Restore original`
  String get autonomousRestoreOriginal {
    return Intl.message(
      'Restore original',
      name: 'autonomousRestoreOriginal',
      desc: '',
      args: [],
    );
  }

  /// `Preview before managed routing`
  String get autonomousPreviewTitle {
    return Intl.message(
      'Preview before managed routing',
      name: 'autonomousPreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Will adjust (direct-only rules -> proxy)`
  String get autonomousPreviewAdjust {
    return Intl.message(
      'Will adjust (direct-only rules -> proxy)',
      name: 'autonomousPreviewAdjust',
      desc: '',
      args: [],
    );
  }

  /// `Cannot verify here (may still be adjusted)`
  String get autonomousPreviewUncertain {
    return Intl.message(
      'Cannot verify here (may still be adjusted)',
      name: 'autonomousPreviewUncertain',
      desc: '',
      args: [],
    );
  }

  /// `Untouched (China/private/intranet direct, reject/pass)`
  String get autonomousPreviewUntouched {
    return Intl.message(
      'Untouched (China/private/intranet direct, reject/pass)',
      name: 'autonomousPreviewUntouched',
      desc: '',
      args: [],
    );
  }

  /// `Enable managed routing`
  String get autonomousPreviewConfirm {
    return Intl.message(
      'Enable managed routing',
      name: 'autonomousPreviewConfirm',
      desc: '',
      args: [],
    );
  }

  /// `A bundle's managed routing is baked in; you can still layer custom rules on top`
  String get autonomousBundleLocked {
    return Intl.message(
      'A bundle\'s managed routing is baked in; you can still layer custom rules on top',
      name: 'autonomousBundleLocked',
      desc: '',
      args: [],
    );
  }

  /// `No rules of yours yet`
  String get autonomousNoRules {
    return Intl.message(
      'No rules of yours yet',
      name: 'autonomousNoRules',
      desc: '',
      args: [],
    );
  }

  /// `The rule is incomplete or malformed`
  String get autonomousRuleInvalid {
    return Intl.message(
      'The rule is incomplete or malformed',
      name: 'autonomousRuleInvalid',
      desc: '',
      args: [],
    );
  }

  /// `An identical rule already exists`
  String get autonomousDuplicateRule {
    return Intl.message(
      'An identical rule already exists',
      name: 'autonomousDuplicateRule',
      desc: '',
      args: [],
    );
  }

  /// `Move up`
  String get autonomousMoveUp {
    return Intl.message(
      'Move up',
      name: 'autonomousMoveUp',
      desc: '',
      args: [],
    );
  }

  /// `Move down`
  String get autonomousMoveDown {
    return Intl.message(
      'Move down',
      name: 'autonomousMoveDown',
      desc: '',
      args: [],
    );
  }

  /// `Use the global default (currently: {mode})`
  String autonomousFollowGlobalDesc(String mode) {
    return Intl.message(
      'Use the global default (currently: $mode)',
      name: 'autonomousFollowGlobalDesc',
      desc: '',
      args: [mode],
    );
  }

  /// `Managed routing, custom rules or the original subscription — your call`
  String get autonomousSearchDesc {
    return Intl.message(
      'Managed routing, custom rules or the original subscription — your call',
      name: 'autonomousSearchDesc',
      desc: '',
      args: [],
    );
  }

  /// `Routing mode`
  String get autonomousModeSection {
    return Intl.message(
      'Routing mode',
      name: 'autonomousModeSection',
      desc: '',
      args: [],
    );
  }

  /// `These rules are dormant: they only run in Custom mode. Nothing is deleted.`
  String get autonomousRulesDormant {
    return Intl.message(
      'These rules are dormant: they only run in Custom mode. Nothing is deleted.',
      name: 'autonomousRulesDormant',
      desc: '',
      args: [],
    );
  }

  /// `Switch to Custom`
  String get autonomousActivateCustom {
    return Intl.message(
      'Switch to Custom',
      name: 'autonomousActivateCustom',
      desc: '',
      args: [],
    );
  }

  /// `Inherited from global (read-only)`
  String get autonomousInheritedRules {
    return Intl.message(
      'Inherited from global (read-only)',
      name: 'autonomousInheritedRules',
      desc: '',
      args: [],
    );
  }

  /// `In Custom mode, global rules run after this profile's own rules. Edit them on the global page.`
  String get autonomousInheritedRulesDesc {
    return Intl.message(
      'In Custom mode, global rules run after this profile\'s own rules. Edit them on the global page.',
      name: 'autonomousInheritedRulesDesc',
      desc: '',
      args: [],
    );
  }

  /// `The mode returns to as-authored and your {count} rules here are cleared. You can undo this from change history.`
  String autonomousRestoreOriginalDesc(int count) {
    return Intl.message(
      'The mode returns to as-authored and your $count rules here are cleared. You can undo this from change history.',
      name: 'autonomousRestoreOriginalDesc',
      desc: '',
      args: [count],
    );
  }

  /// `Preview import`
  String get autonomousImportPreviewTitle {
    return Intl.message(
      'Preview import',
      name: 'autonomousImportPreviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Will add ({count})`
  String autonomousImportWillAdd(int count) {
    return Intl.message(
      'Will add ($count)',
      name: 'autonomousImportWillAdd',
      desc: '',
      args: [count],
    );
  }

  /// `Duplicates, skipped ({count})`
  String autonomousImportDuplicates(int count) {
    return Intl.message(
      'Duplicates, skipped ($count)',
      name: 'autonomousImportDuplicates',
      desc: '',
      args: [count],
    );
  }

  /// `Not recognised, skipped ({count})`
  String autonomousImportRejected(int count) {
    return Intl.message(
      'Not recognised, skipped ($count)',
      name: 'autonomousImportRejected',
      desc: '',
      args: [count],
    );
  }

  /// `Import these rules`
  String get autonomousImportConfirm {
    return Intl.message(
      'Import these rules',
      name: 'autonomousImportConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Not decided at this layer (needs kernel data):`
  String get autonomousProbeUndecidedLayer {
    return Intl.message(
      'Not decided at this layer (needs kernel data):',
      name: 'autonomousProbeUndecidedLayer',
      desc: '',
      args: [],
    );
  }

  /// `Only your-rule layer is judged here; the managed and subscription layers are not decided.`
  String get autonomousProbeLayerNote {
    return Intl.message(
      'Only your-rule layer is judged here; the managed and subscription layers are not decided.',
      name: 'autonomousProbeLayerNote',
      desc: '',
      args: [],
    );
  }

  /// `No proxy groups found in this profile yet; DIRECT and REJECT still work.`
  String get autonomousNoGroupsHint {
    return Intl.message(
      'No proxy groups found in this profile yet; DIRECT and REJECT still work.',
      name: 'autonomousNoGroupsHint',
      desc: '',
      args: [],
    );
  }

  /// `Autonomous routing guide`
  String get autonomousGuideTitle {
    return Intl.message(
      'Autonomous routing guide',
      name: 'autonomousGuideTitle',
      desc: '',
      args: [],
    );
  }

  /// `Modes: original, managed, custom`
  String get autonomousGuideModesTitle {
    return Intl.message(
      'Modes: original, managed, custom',
      name: 'autonomousGuideModesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Priority and inheritance`
  String get autonomousGuidePriorityTitle {
    return Intl.message(
      'Priority and inheritance',
      name: 'autonomousGuidePriorityTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your rules and targets`
  String get autonomousGuideRulesTitle {
    return Intl.message(
      'Your rules and targets',
      name: 'autonomousGuideRulesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Managed preview`
  String get autonomousGuideManagedTitle {
    return Intl.message(
      'Managed preview',
      name: 'autonomousGuideManagedTitle',
      desc: '',
      args: [],
    );
  }

  /// `Import, test, history, restore`
  String get autonomousGuideToolsTitle {
    return Intl.message(
      'Import, test, history, restore',
      name: 'autonomousGuideToolsTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: Original runs the subscription exactly as written. Managed sends China direct and everything else via proxy, and only after you preview and confirm. Custom puts your rules first, with original or managed underneath.\nDefault: original — nothing is rewritten until you choose.\nHow: pick a mode on this page; a profile can follow the global default or keep its own choice.\nEffect: the choice is a layer you own; the subscription file itself is never edited.\nTrouble: if traffic looks wrong, check the currently effective mode at the top of the page first.`
  String get autonomousGuideModesBody {
    return Intl.message(
      'What: Original runs the subscription exactly as written. Managed sends China direct and everything else via proxy, and only after you preview and confirm. Custom puts your rules first, with original or managed underneath.\nDefault: original — nothing is rewritten until you choose.\nHow: pick a mode on this page; a profile can follow the global default or keep its own choice.\nEffect: the choice is a layer you own; the subscription file itself is never edited.\nTrouble: if traffic looks wrong, check the currently effective mode at the top of the page first.',
      name: 'autonomousGuideModesBody',
      desc: '',
      args: [],
    );
  }

  /// `What: your rules win first (this profile's, then the global ones), then the chosen mode, then the subscription fallback.\nDefault: a profile follows the global default until you set its own mode.\nHow: global rules are edited on the global page; on a profile page they show read-only.\nEffect: rules only run in Custom mode — in other modes they stay dormant, never deleted.\nTrouble: a rule that seems ignored is usually dormant; check the effective mode.`
  String get autonomousGuidePriorityBody {
    return Intl.message(
      'What: your rules win first (this profile\'s, then the global ones), then the chosen mode, then the subscription fallback.\nDefault: a profile follows the global default until you set its own mode.\nHow: global rules are edited on the global page; on a profile page they show read-only.\nEffect: rules only run in Custom mode — in other modes they stay dormant, never deleted.\nTrouble: a rule that seems ignored is usually dormant; check the effective mode.',
      name: 'autonomousGuidePriorityBody',
      desc: '',
      args: [],
    );
  }

  /// `What: each rule matches something (domain, IP, process, port) and sends it to a target: DIRECT, REJECT, or a proxy group that really exists in this profile.\nDefault: a new rule targets the profile's main proxy group when one is found, otherwise DIRECT.\nHow: add, edit, reorder or switch rules off; order is priority.\nEffect: enabled rules are placed before the subscription rules.\nTrouble: a target group that does not exist cannot carry traffic — pick from the suggested groups.`
  String get autonomousGuideRulesBody {
    return Intl.message(
      'What: each rule matches something (domain, IP, process, port) and sends it to a target: DIRECT, REJECT, or a proxy group that really exists in this profile.\nDefault: a new rule targets the profile\'s main proxy group when one is found, otherwise DIRECT.\nHow: add, edit, reorder or switch rules off; order is priority.\nEffect: enabled rules are placed before the subscription rules.\nTrouble: a target group that does not exist cannot carry traffic — pick from the suggested groups.',
      name: 'autonomousGuideRulesBody',
      desc: '',
      args: [],
    );
  }

  /// `What: before managed routing turns on, the preview lists what will adjust, what cannot be verified, and what stays untouched.\nDefault: unverifiable rules are left alone.\nHow: read the three buckets, then confirm or cancel — cancelling changes nothing.\nEffect: foreign direct traffic moves to proxy; China direct, manual choices and nodes stay.\nTrouble: a bundle profile's managed routing is baked in; layer custom rules on top instead.`
  String get autonomousGuideManagedBody {
    return Intl.message(
      'What: before managed routing turns on, the preview lists what will adjust, what cannot be verified, and what stays untouched.\nDefault: unverifiable rules are left alone.\nHow: read the three buckets, then confirm or cancel — cancelling changes nothing.\nEffect: foreign direct traffic moves to proxy; China direct, manual choices and nodes stay.\nTrouble: a bundle profile\'s managed routing is baked in; layer custom rules on top instead.',
      name: 'autonomousGuideManagedBody',
      desc: '',
      args: [],
    );
  }

  /// `What: import shows a preview first — what will be added, duplicates and unrecognised lines — and only writes after you confirm. Test-a-match judges only your-rule layer and names what it cannot decide.\nDefault: nothing is written without confirmation.\nHow: export copies rules as JSON; every change lands in history.\nEffect: restore-original clears your rules here and returns to as-authored.\nTrouble: restore is undoable from change history.`
  String get autonomousGuideToolsBody {
    return Intl.message(
      'What: import shows a preview first — what will be added, duplicates and unrecognised lines — and only writes after you confirm. Test-a-match judges only your-rule layer and names what it cannot decide.\nDefault: nothing is written without confirmation.\nHow: export copies rules as JSON; every change lands in history.\nEffect: restore-original clears your rules here and returns to as-authored.\nTrouble: restore is undoable from change history.',
      name: 'autonomousGuideToolsBody',
      desc: '',
      args: [],
    );
  }

  /// `Domain regex`
  String get autonomousConditionDomainRegex {
    return Intl.message(
      'Domain regex',
      name: 'autonomousConditionDomainRegex',
      desc: '',
      args: [],
    );
  }

  /// `IPv6 range (CIDR)`
  String get autonomousConditionIpCidr6 {
    return Intl.message(
      'IPv6 range (CIDR)',
      name: 'autonomousConditionIpCidr6',
      desc: '',
      args: [],
    );
  }

  /// `App package name`
  String get autonomousConditionPackage {
    return Intl.message(
      'App package name',
      name: 'autonomousConditionPackage',
      desc: '',
      args: [],
    );
  }

  /// `Current selection`
  String get autonomousDiversionActionCurrent {
    return Intl.message(
      'Current selection',
      name: 'autonomousDiversionActionCurrent',
      desc: '',
      args: [],
    );
  }

  /// `Replaces subscription rules`
  String get autonomousPackageMergeReplace {
    return Intl.message(
      'Replaces subscription rules',
      name: 'autonomousPackageMergeReplace',
      desc: '',
      args: [],
    );
  }

  /// `This package replaces all subscription rules. Enable it?`
  String get autonomousPackageReplaceConfirm {
    return Intl.message(
      'This package replaces all subscription rules. Enable it?',
      name: 'autonomousPackageReplaceConfirm',
      desc: '',
      args: [],
    );
  }

  /// `This package declares script or MITM capability. It will not run scripts or MITM here, but enable it anyway?`
  String get autonomousPackageHighRiskConfirm {
    return Intl.message(
      'This package declares script or MITM capability. It will not run scripts or MITM here, but enable it anyway?',
      name: 'autonomousPackageHighRiskConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Switch a group`
  String get autonomousSceneActionSwitchGroup {
    return Intl.message(
      'Switch a group',
      name: 'autonomousSceneActionSwitchGroup',
      desc: '',
      args: [],
    );
  }

  /// `Connect`
  String get autonomousSceneActionConnect {
    return Intl.message(
      'Connect',
      name: 'autonomousSceneActionConnect',
      desc: '',
      args: [],
    );
  }

  /// `Disconnect`
  String get autonomousSceneActionDisconnect {
    return Intl.message(
      'Disconnect',
      name: 'autonomousSceneActionDisconnect',
      desc: '',
      args: [],
    );
  }

  /// `Also match on cellular`
  String get autonomousSceneOnCellular {
    return Intl.message(
      'Also match on cellular',
      name: 'autonomousSceneOnCellular',
      desc: '',
      args: [],
    );
  }

  /// `Group to switch`
  String get autonomousSceneTargetGroup {
    return Intl.message(
      'Group to switch',
      name: 'autonomousSceneTargetGroup',
      desc: '',
      args: [],
    );
  }

  /// `Member to select (optional)`
  String get autonomousSceneTargetMember {
    return Intl.message(
      'Member to select (optional)',
      name: 'autonomousSceneTargetMember',
      desc: '',
      args: [],
    );
  }

  /// `Current network`
  String get autonomousSceneCurrentNetwork {
    return Intl.message(
      'Current network',
      name: 'autonomousSceneCurrentNetwork',
      desc: '',
      args: [],
    );
  }

  /// `Allow reading Wi-Fi name`
  String get autonomousSceneRequestPermission {
    return Intl.message(
      'Allow reading Wi-Fi name',
      name: 'autonomousSceneRequestPermission',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi name cannot be read (permission denied or unavailable). Wi-Fi scenes will not switch; cellular scenes still work.`
  String get autonomousScenePermissionDenied {
    return Intl.message(
      'Wi-Fi name cannot be read (permission denied or unavailable). Wi-Fi scenes will not switch; cellular scenes still work.',
      name: 'autonomousScenePermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Wi-Fi network`
  String get autonomousSceneWifi {
    return Intl.message(
      'Wi-Fi network',
      name: 'autonomousSceneWifi',
      desc: '',
      args: [],
    );
  }

  /// `Cellular`
  String get autonomousSceneCellular {
    return Intl.message(
      'Cellular',
      name: 'autonomousSceneCellular',
      desc: '',
      args: [],
    );
  }

  /// `Offline / unknown`
  String get autonomousSceneOffline {
    return Intl.message(
      'Offline / unknown',
      name: 'autonomousSceneOffline',
      desc: '',
      args: [],
    );
  }

  /// `Which apps enter`
  String get autonomousInboundMode {
    return Intl.message(
      'Which apps enter',
      name: 'autonomousInboundMode',
      desc: '',
      args: [],
    );
  }

  /// `Follow per-app setting`
  String get autonomousInboundModeFollow {
    return Intl.message(
      'Follow per-app setting',
      name: 'autonomousInboundModeFollow',
      desc: '',
      args: [],
    );
  }

  /// `Only listed enter`
  String get autonomousInboundModeAccept {
    return Intl.message(
      'Only listed enter',
      name: 'autonomousInboundModeAccept',
      desc: '',
      args: [],
    );
  }

  /// `Listed stay out`
  String get autonomousInboundModeReject {
    return Intl.message(
      'Listed stay out',
      name: 'autonomousInboundModeReject',
      desc: '',
      args: [],
    );
  }

  /// `One per line`
  String get autonomousInboundListHint {
    return Intl.message(
      'One per line',
      name: 'autonomousInboundListHint',
      desc: '',
      args: [],
    );
  }

  /// `On desktop the identity is the process name. Listed processes are routed as a whole; this is the desktop equivalent of per-app control.`
  String get autonomousInboundProcessDesc {
    return Intl.message(
      'On desktop the identity is the process name. Listed processes are routed as a whole; this is the desktop equivalent of per-app control.',
      name: 'autonomousInboundProcessDesc',
      desc: '',
      args: [],
    );
  }

  /// `Android package names, one per line.`
  String get autonomousInboundPackageDesc {
    return Intl.message(
      'Android package names, one per line.',
      name: 'autonomousInboundPackageDesc',
      desc: '',
      args: [],
    );
  }

  /// `Managed routing preset`
  String get autonomousPackageManagedPreset {
    return Intl.message(
      'Managed routing preset',
      name: 'autonomousPackageManagedPreset',
      desc: '',
      args: [],
    );
  }

  /// `Import and export`
  String get autonomousCategoryTools {
    return Intl.message(
      'Import and export',
      name: 'autonomousCategoryTools',
      desc: '',
      args: [],
    );
  }

  /// `Scope`
  String get autonomousCategoryScope {
    return Intl.message(
      'Scope',
      name: 'autonomousCategoryScope',
      desc: '',
      args: [],
    );
  }

  /// `Diversion groups and presets`
  String get autonomousGuideGroupsTitle {
    return Intl.message(
      'Diversion groups and presets',
      name: 'autonomousGuideGroupsTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: one group matches several conditions at once and sends them one way. Default: presets are off. How: enable a preset or add your own group; order is priority. Effect: groups compile above your plain rules in custom mode. Trouble: a group pointing at a missing proxy group cannot carry traffic.`
  String get autonomousGuideGroupsBody {
    return Intl.message(
      'What: one group matches several conditions at once and sends them one way. Default: presets are off. How: enable a preset or add your own group; order is priority. Effect: groups compile above your plain rules in custom mode. Trouble: a group pointing at a missing proxy group cannot carry traffic.',
      name: 'autonomousGuideGroupsBody',
      desc: '',
      args: [],
    );
  }

  /// `Override packages`
  String get autonomousGuidePackagesTitle {
    return Intl.message(
      'Override packages',
      name: 'autonomousGuidePackagesTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: a shareable bundle of groups and rules with fill-in parameters. Default: nothing installed is enabled for you. How: import YAML, read the preview, fill parameters, then enable. Effect: prepend, append or replace decides where it merges; replace and high-risk packages ask again. Trouble: exports never carry your parameter values.`
  String get autonomousGuidePackagesBody {
    return Intl.message(
      'What: a shareable bundle of groups and rules with fill-in parameters. Default: nothing installed is enabled for you. How: import YAML, read the preview, fill parameters, then enable. Effect: prepend, append or replace decides where it merges; replace and high-risk packages ask again. Trouble: exports never carry your parameter values.',
      name: 'autonomousGuidePackagesBody',
      desc: '',
      args: [],
    );
  }

  /// `Subscription rules switches`
  String get autonomousGuideSubscriptionTitle {
    return Intl.message(
      'Subscription rules switches',
      name: 'autonomousGuideSubscriptionTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: switch the subscription rules off globally, per profile, or one by one. Default: all on. How: use the switches; the subscription text itself is never edited. Effect: a disabled rule simply does not run. Trouble: turning rules off can send traffic the wrong way; only do it when you are sure.`
  String get autonomousGuideSubscriptionBody {
    return Intl.message(
      'What: switch the subscription rules off globally, per profile, or one by one. Default: all on. How: use the switches; the subscription text itself is never edited. Effect: a disabled rule simply does not run. Trouble: turning rules off can send traffic the wrong way; only do it when you are sure.',
      name: 'autonomousGuideSubscriptionBody',
      desc: '',
      args: [],
    );
  }

  /// `SSID scenes`
  String get autonomousGuideSceneTitle {
    return Intl.message(
      'SSID scenes',
      name: 'autonomousGuideSceneTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: when the Wi-Fi name or cellular state matches, switch a group, connect, or disconnect. Default: off, and nothing is read until you enable a scene. How: add a scene, grant the Wi-Fi permission if asked. Effect: the first matching scene wins; SSIDs stay on this device and logs are redacted. Trouble: without permission the SSID is shown as unreadable, never guessed.`
  String get autonomousGuideSceneBody {
    return Intl.message(
      'What: when the Wi-Fi name or cellular state matches, switch a group, connect, or disconnect. Default: off, and nothing is read until you enable a scene. How: add a scene, grant the Wi-Fi permission if asked. Effect: the first matching scene wins; SSIDs stay on this device and logs are redacted. Trouble: without permission the SSID is shown as unreadable, never guessed.',
      name: 'autonomousGuideSceneBody',
      desc: '',
      args: [],
    );
  }

  /// `Inbound routing`
  String get autonomousGuideInboundTitle {
    return Intl.message(
      'Inbound routing',
      name: 'autonomousGuideInboundTitle',
      desc: '',
      args: [],
    );
  }

  /// `What: decide which apps enter the proxy at all. Default: follow the per-app setting. How: list package names on Android or process names on desktop, as accept-only or reject list. Effect: rejected apps go direct before any outbound rule. Trouble: a wrong name simply never matches.`
  String get autonomousGuideInboundBody {
    return Intl.message(
      'What: decide which apps enter the proxy at all. Default: follow the per-app setting. How: list package names on Android or process names on desktop, as accept-only or reject list. Effect: rejected apps go direct before any outbound rule. Trouble: a wrong name simply never matches.',
      name: 'autonomousGuideInboundBody',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'fa'),
      Locale.fromSubtags(languageCode: 'ja'),
      Locale.fromSubtags(languageCode: 'ko'),
      Locale.fromSubtags(languageCode: 'ru'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      Locale.fromSubtags(languageCode: 'zh', countryCode: 'TC'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<AppLocalizations> load(Locale locale) => AppLocalizations.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
