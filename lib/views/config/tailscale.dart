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
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  TailscaleProps get _props =>
      ref.read(appSettingProvider.select((state) => state.tailscale));

  @override
  void initState() {
    super.initState();
    if (_props.enabled && _props.authKey.trim().isNotEmpty) {
      unawaited(_checkStatus());
    }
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
    ref
        .read(appSettingProvider.notifier)
        .updateState((state) => state.copyWith(tailscale: next));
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
    if (next.enabled && next.authKey.trim().isNotEmpty) {
      await _checkStatus(reapplyIfNotRunning: true);
    } else if (mounted) {
      setState(() => _status = null);
    }
  }

  Future<void> _setEnabled(bool on) async {
    final props = _props;
    if (on && props.authKey.trim().isEmpty) {
      globalState.showNotifier(appLocalizations.tailscaleAuthKeyEmpty);
      _openGuide(TailscaleGuideSection.createKey);
      return;
    }
    await _commit(props.copyWith(enabled: on));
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
          _props.enabled &&
          _props.authKey.trim().isNotEmpty) {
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
    final props = ref.watch(
      appSettingProvider.select((state) => state.tailscale),
    );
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
