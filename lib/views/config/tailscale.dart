import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/tailscale_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// The built-in Tailscale entry's settings page.
///
/// Foolproof surface first: one switch, one paste field, one
/// plain status line. Device name, rules, TUN inclusion and
/// MagicDNS are automatic. The exit-node picker appears from
/// the live status list; everything else (device name,
/// control server, subnet routes, manual exit node) is folded
/// under Advanced. Every item's info icon jumps to the
/// matching guide section.
class TailscaleListView extends ConsumerStatefulWidget {
  const TailscaleListView({super.key});

  @override
  ConsumerState<TailscaleListView> createState() => _TailscaleListViewState();
}

class _TailscaleListViewState extends ConsumerState<TailscaleListView> {
  TailscaleStatus? _status;
  var _checking = false;
  var _advancedOpen = false;
  var _applyError = '';

  String? get _profileId => ref.read(currentProfileIdProvider);

  TailscaleProps get _props =>
      tailscalePropsForProfile(ref.read(appSettingProvider), _profileId);

  Timer? _poll;

  @override
  void initState() {
    super.initState();
    if (_props.enabled) {
      unawaited(_checkStatus());
    }
    // Browser login completes outside the app: while enabled
    // and not connected, keep re-reading status so the page
    // flips to Connected by itself after login.
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_props.enabled || _checking) return;
      final kind = _status?.kind;
      if (kind == TailscaleStatusKind.connected) return;
      unawaited(_checkStatus());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _openGuide(TailscaleGuideSection section) {
    BaseNavigator.push(context, TailscaleGuidePage(initialSection: section));
  }

  Widget _infoButton(TailscaleGuideSection section) {
    return IconButton(
      icon: const Icon(Icons.info_outline, size: 20),
      tooltip: appLocalizations.tailscaleGuideTitle,
      onPressed: () => _openGuide(section),
    );
  }

  /// Persist + re-apply the profile so the core rebuilds with
  /// (or without) the tailscale outbound, then refresh the
  /// status line. A failed apply keeps the saved choice and
  /// says so, like the system-explicit switches.
  Future<void> _commit(TailscaleProps next) async {
    final profileId = _profileId;
    ref.read(appSettingProvider.notifier).updateState((state) {
      if (profileId == null) return state.copyWith(tailscale: next);
      return state.copyWith(
        tailscaleByProfile: {...state.tailscaleByProfile, profileId: next},
      );
    });
    // Persist before applying: an Android VPN rebuild / tile /
    // boot start runs in the service isolate, which re-reads the
    // config from disk. If the debounced save had not landed,
    // that start would rebuild the core from the previous
    // switch/key state and overwrite this apply.
    await globalState.appController.savePreferences();
    try {
      final applied = await globalState.appController.applyProfileChecked();
      if (!applied) {
        throw StateError('no active profile was applied');
      }
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _applyError = appLocalizations.tailscaleApplyFailed(
            redactSensitiveText('$error'),
          ),
        );
      }
      return;
    }
    if (mounted) setState(() => _applyError = '');
    if (next.enabled) {
      await _checkStatus(reapplyIfNotRunning: true);
    } else if (mounted) {
      setState(() => _status = null);
    }
  }

  Future<void> _setEnabled(bool on) async {
    // No key needed: browser login is the primary flow. The
    // status check after enabling fetches the login link.
    await _commit(_props.copyWith(enabled: on));
  }

  Future<void> _openLoginLink() async {
    final url = _status?.authUrl ?? '';
    if (url.isEmpty) {
      await _checkStatus(reapplyIfNotRunning: true);
      return;
    }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _copyLoginLink() async {
    final url = _status?.authUrl ?? '';
    if (url.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: url));
    globalState.showNotifier(appLocalizations.tailscaleLoginLinkCopied);
  }

  Future<void> _editAuthKey() async {
    final props = _props;
    final value = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.tailscaleAuthKey,
        value: props.authKey,
        hintText: appLocalizations.tailscaleAuthKeyHint,
        obscureText: true,
        autofocus: true,
      ),
    );
    if (value == null || !mounted) return;
    final key = value.trim();
    if (key.isNotEmpty && !tailscaleAuthKeyLooksStandard(key)) {
      globalState.showNotifier(appLocalizations.tailscaleAuthKeyFormatWarn);
    }
    await _commit(props.copyWith(authKey: key));
  }

  Future<void> _checkStatus({bool reapplyIfNotRunning = false}) async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      var json = await clashCore.getTailscaleStatus();
      if (!mounted) return;
      var status = TailscaleStatus.fromCoreJson(json);
      // Enabled + key but the running core has no tailscale
      // outbound: the toggle's apply can land before the proxy
      // (re)starts, or a core restart can drop the setup, and a
      // plain status refresh then repeats "not running"
      // forever. Re-apply the profile once and ask again —
      // refresh must be able to heal, not just re-read.
      if (reapplyIfNotRunning &&
          status.kind == TailscaleStatusKind.notRunning &&
          _props.enabled) {
        await globalState.appController.applyProfileChecked();
        json = await clashCore.getTailscaleStatus();
        if (!mounted) return;
        status = TailscaleStatus.fromCoreJson(json);
      }
      setState(() => _status = status);
    } on Object {
      if (!mounted) return;
      setState(
        () => _status = const TailscaleStatus(
          kind: TailscaleStatusKind.unreachable,
        ),
      );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  String _statusText(TailscaleProps props) {
    final l10n = appLocalizations;
    if (!props.enabled) return l10n.tailscaleStatusOff;
    if (_checking && _status == null) return l10n.tailscaleStatusConnecting;
    final status = _status;
    if (status == null) return l10n.tailscaleStatusConnecting;
    return switch (status.kind) {
      TailscaleStatusKind.off => l10n.tailscaleStatusOff,
      TailscaleStatusKind.connected => l10n.tailscaleStatusConnected,
      TailscaleStatusKind.connecting => l10n.tailscaleStatusConnecting,
      TailscaleStatusKind.needsLogin => l10n.tailscaleStatusNeedsLogin,
      TailscaleStatusKind.needsApproval => l10n.tailscaleStatusNeedsApproval,
      TailscaleStatusKind.unreachable => l10n.tailscaleStatusUnreachable,
      TailscaleStatusKind.notRunning => l10n.tailscaleStatusNotRunning,
    };
  }

  @override
  Widget build(BuildContext context) {
    final profileId = ref.watch(currentProfileIdProvider);
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      profileId,
    );
    final groups = ref.watch(groupsProvider);
    final frontOptions = <String>{
      '',
      if (props.frontProxy.trim().isNotEmpty) props.frontProxy.trim(),
      for (final group in groups)
        if (group.name != tailscaleProxyName) group.name,
      for (final group in groups)
        for (final proxy in group.all)
          if (proxy.name != tailscaleProxyName &&
              proxy.name != 'DIRECT' &&
              proxy.name != 'REJECT')
            proxy.name,
    }.toList();
    final l10n = appLocalizations;
    final status = _status;
    final exitOptions = <String>{
      '',
      if (props.exitNode.trim().isNotEmpty) props.exitNode.trim(),
      ...?status?.exitNodes,
    }.toList();

    final items = <Widget>[
      ListItem.switchItem(
        title: Text(l10n.tailscaleEnable),
        subtitle: Text(l10n.tailscaleEnableDesc),
        trailing: _infoButton(TailscaleGuideSection.what),
        delegate: SwitchDelegate(
          value: props.enabled,
          onChanged: (value) => unawaited(_setEnabled(value)),
        ),
      ),
      ListItem(
        title: Text(l10n.tailscaleAuthKey),
        subtitle: Text(
          props.authKey.trim().isEmpty
              ? l10n.tailscaleAuthKeyDesc
              : 'tskey-*** · ${l10n.tailscaleAuthKeyDesc}',
        ),
        trailing: _infoButton(TailscaleGuideSection.createKey),
        onTap: () => unawaited(_editAuthKey()),
      ),
      ListItem(
        title: Text(l10n.tailscaleStatus),
        subtitle: Text(
          [
            _statusText(props),
            if (status != null && status.selfIps.isNotEmpty)
              l10n.tailscaleSelfIp(status.selfIps.first),
            if (status != null && status.magicDnsSuffix.isNotEmpty)
              l10n.tailscaleMagicDnsSuffix(status.magicDnsSuffix),
            if (_applyError.isNotEmpty) _applyError,
          ].join('\n'),
        ),
        trailing: props.enabled
            ? IconButton(
                icon: _checking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh, size: 20),
                tooltip: l10n.tailscaleStatusCheck,
                onPressed: _checking
                    ? null
                    : () => unawaited(_checkStatus(reapplyIfNotRunning: true)),
              )
            : null,
      ),
      if (props.enabled &&
          status != null &&
          status.kind != TailscaleStatusKind.connected)
        ListItem(
          title: Text(l10n.tailscaleLoginLink),
          subtitle: Text(
            status.authUrl.isEmpty
                ? l10n.tailscaleLoginLinkDesc
                : status.authUrl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: l10n.tailscaleLoginLinkGet,
                onPressed: _checking
                    ? null
                    : () => unawaited(_checkStatus(reapplyIfNotRunning: true)),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 20),
                tooltip: l10n.tailscaleLoginLinkCopy,
                onPressed: status.authUrl.isEmpty
                    ? null
                    : () => unawaited(_copyLoginLink()),
              ),
              IconButton(
                icon: const Icon(Icons.open_in_browser, size: 20),
                tooltip: l10n.tailscaleLoginLinkOpen,
                onPressed: () => unawaited(_openLoginLink()),
              ),
            ],
          ),
          onTap: () => unawaited(_openLoginLink()),
        ),
      ListItem.options(
        title: Text(l10n.tailscaleFrontProxy),
        subtitle: Text(l10n.tailscaleFrontProxyDesc),
        delegate: OptionsDelegate<String>(
          title: l10n.tailscaleFrontProxy,
          options: frontOptions,
          value: props.frontProxy.trim(),
          textBuilder: (value) =>
              value.isEmpty ? l10n.tailscaleFrontProxyDirect : value,
          onChanged: (value) {
            if (value == null) return;
            unawaited(_commit(_props.copyWith(frontProxy: value)));
          },
        ),
      ),
      ListItem.options(
        title: Text(l10n.tailscaleExitNode),
        subtitle: Text(l10n.tailscaleExitNodeDesc),
        trailing: _infoButton(TailscaleGuideSection.exitNode),
        delegate: OptionsDelegate<String>(
          title: l10n.tailscaleExitNode,
          options: exitOptions,
          value: props.exitNode.trim(),
          textBuilder: (value) =>
              value.isEmpty ? l10n.tailscaleExitNodeNone : value,
          onChanged: (value) {
            if (value == null) return;
            unawaited(_commit(_props.copyWith(exitNode: value)));
          },
        ),
      ),
    ];

    final advancedItems = <Widget>[
      ListItem.input(
        title: Text(l10n.tailscaleHostname),
        subtitle: Text(l10n.tailscaleHostnameDesc(tailscaleAutoHostname())),
        delegate: InputDelegate(
          title: l10n.tailscaleHostname,
          value: props.hostname,
          hintText: tailscaleAutoHostname(),
          validator: (value) => tailscaleHostnameValid(value ?? '')
              ? null
              : l10n.tailscaleInvalidHostname,
          onChanged: (value) {
            if (value == null) return;
            unawaited(_commit(_props.copyWith(hostname: value.trim())));
          },
        ),
      ),
      ListItem.input(
        title: Text(l10n.tailscaleControlUrl),
        subtitle: Text(l10n.tailscaleControlUrlDesc),
        delegate: InputDelegate(
          title: l10n.tailscaleControlUrl,
          value: props.controlUrl,
          hintText: 'https://controlplane.tailscale.com',
          validator: (value) => tailscaleControlUrlValid(value ?? '')
              ? null
              : l10n.tailscaleInvalidControlUrl,
          onChanged: (value) {
            if (value == null) return;
            unawaited(_commit(_props.copyWith(controlUrl: value.trim())));
          },
        ),
      ),
      ListItem.switchItem(
        title: Text(l10n.tailscaleAcceptRoutes),
        subtitle: Text(l10n.tailscaleAcceptRoutesDesc),
        delegate: SwitchDelegate(
          value: props.acceptRoutes,
          onChanged: (value) =>
              unawaited(_commit(_props.copyWith(acceptRoutes: value))),
        ),
      ),
      ListItem.switchItem(
        title: Text(l10n.tailscaleEphemeral),
        subtitle: Text(l10n.tailscaleEphemeralDesc),
        delegate: SwitchDelegate(
          value: props.ephemeral,
          onChanged: (value) =>
              unawaited(_commit(_props.copyWith(ephemeral: value))),
        ),
      ),
      ListItem.switchItem(
        title: Text(l10n.tailscaleExitNodeAllowLan),
        subtitle: Text(l10n.tailscaleExitNodeAllowLanDesc),
        delegate: SwitchDelegate(
          value: props.exitNodeAllowLan,
          onChanged: (value) =>
              unawaited(_commit(_props.copyWith(exitNodeAllowLan: value))),
        ),
      ),
      ListItem.options(
        title: Text(l10n.tailscaleControlServer),
        subtitle: Text(l10n.tailscaleControlUrlDesc),
        delegate: OptionsDelegate<String>(
          title: l10n.tailscaleControlServer,
          options: const ['', 'custom'],
          value: props.controlUrl.trim().isEmpty ? '' : 'custom',
          textBuilder: (value) => value.isEmpty
              ? l10n.tailscaleControlOfficial
              : l10n.tailscaleControlCustom,
          onChanged: (value) {
            if (value == null) return;
            if (value.isEmpty) {
              unawaited(_commit(_props.copyWith(controlUrl: '')));
            }
          },
        ),
      ),
      // Manual exit node for when the live list is empty (not
      // connected yet, or the peer is not approved as an exit
      // node): type the device name or tailnet IP directly.
      ListItem.input(
        title: Text(l10n.tailscaleExitNode),
        subtitle: Text(
          props.exitNode.trim().isEmpty
              ? l10n.tailscaleExitNodeNone
              : props.exitNode.trim(),
        ),
        delegate: InputDelegate(
          title: l10n.tailscaleExitNode,
          value: props.exitNode,
          onChanged: (value) {
            if (value == null) return;
            unawaited(_commit(_props.copyWith(exitNode: value.trim())));
          },
        ),
      ),
    ];

    return generateListView([
      ...generateSection(items: items),
      ListItem(
        title: Text(l10n.tailscaleAdvanced),
        trailing: Icon(_advancedOpen ? Icons.expand_less : Icons.expand_more),
        onTap: () => setState(() => _advancedOpen = !_advancedOpen),
      ),
      if (_advancedOpen) ...generateSection(items: advancedItems),
    ]);
  }
}
