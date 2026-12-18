import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/views/config/tailscale_status.dart';
import 'package:angelamihomo/views/tailscale_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The built-in Tailscale entry's settings page (first layer):
/// switch and parameters, grouped flat — enable + status,
/// front proxy, this device, routing, login, log out. The
/// status row opens the detail page (tailscale_status.dart),
/// which owns account, traffic, exit node and peers. Browser
/// login is the default shape; the auth key is one row in the
/// login group. Every item's info icon jumps to the matching
/// guide section.
class TailscaleListView extends ConsumerStatefulWidget {
  const TailscaleListView({super.key});

  @override
  ConsumerState<TailscaleListView> createState() => _TailscaleListViewState();
}

class _TailscaleListViewState extends ConsumerState<TailscaleListView> {
  TailscaleStatus? _status;
  var _checking = false;
  var _applyError = '';
  var _loggingOut = false;
  Timer? _poll;

  TailscaleProps get _props => tailscaleCurrentProps(ref);

  TailscalePhase get _phase => tailscalePhase(
    enabled: _props.enabled,
    coreRunning: tailscaleCoreRunning(ref),
    kind: _status?.kind,
  );

  @override
  void initState() {
    super.initState();
    if (_props.enabled) {
      unawaited(_checkStatus());
    }
    // Browser login completes outside the app: while enabled
    // and not connected, keep re-reading status so the phase
    // (and the log-out row) flips by itself after login.
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_props.enabled || _checking) return;
      if (_status?.kind == TailscaleStatusKind.connected) return;
      unawaited(_checkStatus());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _openGuide(TailscaleGuideSection section) {
    BaseNavigator.push(
      context,
      TailscaleGuidePage(
        initialSection: section,
        deviceName: tailscaleEffectiveHostname(_props),
      ),
    );
  }

  Widget _infoButton(TailscaleGuideSection section) {
    return IconButton(
      icon: const Icon(Icons.info_outline, size: 20),
      tooltip: appLocalizations.tailscaleGuideTitle,
      onPressed: () => _openGuide(section),
    );
  }

  Future<void> _checkStatus({bool reapplyIfNotRunning = false}) async {
    if (_checking) return;
    _checking = true;
    final status = await tailscaleFetchStatus(
      reapplyIfNotRunning: reapplyIfNotRunning,
      enabled: _props.enabled,
    );
    _checking = false;
    if (mounted) setState(() => _status = status);
  }

  /// Commit a settings change. While the entry is up (or on
  /// its way up) a parameter change first asks: it reconnects,
  /// and identity fields also force a fresh sign-in.
  Future<void> _commit(
    TailscaleProps next, {
    bool identity = false,
    bool confirmChange = true,
  }) async {
    if (confirmChange &&
        _props.enabled &&
        tailscalePhaseNeedsChangeConfirm(_phase)) {
      if (!await tailscaleConfirmChange(identity: identity)) return;
      if (!mounted) return;
    }
    final error = await tailscaleCommitProps(ref, next);
    if (!mounted) return;
    setState(() => _applyError = error ?? '');
    if (error != null) return;
    if (next.enabled) {
      await _checkStatus(reapplyIfNotRunning: true);
    } else {
      setState(() => _status = null);
    }
  }

  Future<void> _setEnabled(bool on) async {
    if (!on) {
      final l10n = appLocalizations;
      final res = await globalState.showMessage(
        title: l10n.tailscaleDisableConfirmTitle,
        message: TextSpan(text: l10n.tailscaleDisableConfirm),
      );
      if (res != true || !mounted) return;
    }
    // No key needed: browser login is the primary flow. The
    // status check after enabling fetches the login state.
    await _commit(_props.copyWith(enabled: on), confirmChange: false);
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
    // Re-saving the same key is meaningful when the core
    // retired it: the fresh save stamp un-retires it.
    if (key == props.authKey.trim() && _status?.authKeyRetired != true) {
      return;
    }
    if (key.isNotEmpty && !tailscaleAuthKeyLooksStandard(key)) {
      globalState.showNotifier(appLocalizations.tailscaleAuthKeyFormatWarn);
    }
    await _commit(
      props.copyWith(
        authKey: key,
        authKeySavedAt: DateTime.now().millisecondsSinceEpoch,
      ),
      identity: true,
    );
  }

  Future<void> _editControlServer() async {
    final l10n = appLocalizations;
    final props = _props;
    final picked = await globalState.showAdaptiveSheet<String>(
      child: OptionsDialog<String>(
        title: l10n.tailscaleControlServer,
        options: const ['', 'custom'],
        value: props.controlUrl.trim().isEmpty ? '' : 'custom',
        textBuilder: (value) => value.isEmpty
            ? l10n.tailscaleControlOfficial
            : l10n.tailscaleControlCustom,
      ),
    );
    if (picked == null || !mounted) return;
    if (picked.isEmpty) {
      if (props.controlUrl.trim().isEmpty) return;
      await _commit(props.copyWith(controlUrl: ''), identity: true);
      return;
    }
    final entered = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: l10n.tailscaleControlUrl,
        value: props.controlUrl,
        hintText: 'https://controlplane.tailscale.com',
        validator: (value) => tailscaleControlUrlValid(value ?? '')
            ? null
            : l10n.tailscaleInvalidControlUrl,
        autofocus: true,
      ),
    );
    if (entered == null || !mounted) return;
    final url = entered.trim();
    if (url == props.controlUrl.trim()) return;
    await _commit(props.copyWith(controlUrl: url), identity: true);
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    final l10n = appLocalizations;
    final props = _props;
    final warnKey = props.authKey.trim().isNotEmpty && !props.ephemeral;
    final res = await globalState.showMessage(
      title: l10n.tailscaleLogout,
      message: TextSpan(
        text: warnKey
            ? '${l10n.tailscaleLogoutConfirm}\n\n${l10n.tailscaleLogoutKeyWarn}'
            : l10n.tailscaleLogoutConfirm,
      ),
      confirmText: l10n.tailscaleLogout,
    );
    if (res != true || !mounted) return;
    setState(() => _loggingOut = true);
    TailscaleActionResult result;
    try {
      result = TailscaleActionResult.fromCoreJson(
        await clashCore.logoutTailscale(),
      );
    } on Object catch (error) {
      result = TailscaleActionResult(
        ok: false,
        error: redactSensitiveText('$error'),
      );
    }
    if (!mounted) return;
    setState(() => _loggingOut = false);
    if (!result.ok) {
      globalState.showNotifier(
        l10n.tailscaleLogoutFailed(redactSensitiveText(result.error)),
      );
    }
    await _checkStatus();
  }

  Future<void> _openStatusDetail() async {
    await BaseNavigator.push(
      context,
      const CommonScaffold(title: 'Tailscale', body: TailscaleStatusView()),
    );
    if (mounted && _props.enabled) {
      await _checkStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileId = ref.watch(currentProfileIdProvider);
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      profileId,
    );
    final groups = ref.watch(groupsProvider);
    final tunEnable = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    final bypassPrivateRoute = ref.watch(
      networkSettingProvider.select((state) => state.bypassPrivateRoute),
    );
    // Front-path modes first ('' = direct-first default,
    // AUTO = proxy only, DIRECT = direct only), then every
    // group and node as a named proxy-only choice. Groups
    // or nodes literally named like a sentinel are shadowed
    // by it, the same way DIRECT already was.
    const frontSentinels = {
      tailscaleFrontProxyDirectFirst,
      tailscaleFrontProxyAuto,
      tailscaleFrontProxyDirect,
      'REJECT',
    };
    final frontValue = tailscaleFrontProxyCanonical(props.frontProxy);
    final frontOptions = <String>{
      '',
      tailscaleFrontProxyAuto,
      tailscaleFrontProxyDirect,
      if (frontValue.isNotEmpty) frontValue,
      for (final group in groups)
        if (group.name != tailscaleProxyName &&
            !frontSentinels.contains(group.name))
          group.name,
      for (final group in groups)
        for (final proxy in group.all)
          if (proxy.name != tailscaleProxyName &&
              !frontSentinels.contains(proxy.name))
            proxy.name,
    }.toList();
    final l10n = appLocalizations;
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: _status?.kind,
    );

    Widget valueTrailing(String value) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text(value)),
        const SizedBox(width: 4),
        const Icon(Icons.chevron_right_rounded, size: 20),
      ],
    );

    Widget footnote(String text) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );

    return generateListView([
      ...generateSection(
        items: [
          ListItem.switchItem(
            title: Text(l10n.tailscaleEnable),
            subtitle: Text(l10n.tailscaleEnableDesc),
            trailing: _infoButton(TailscaleGuideSection.what),
            delegate: SwitchDelegate(
              value: props.enabled,
              onChanged: (value) => unawaited(_setEnabled(value)),
            ),
          ),
          if (props.enabled)
            ListItem(
              title: Text(l10n.tailscaleStatus),
              subtitle: _applyError.isEmpty
                  ? null
                  : Text(
                      _applyError,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tailscalePhaseText(phase),
                    style: TextStyle(
                      color: tailscalePhaseColor(context, phase),
                    ),
                  ),
                  _infoButton(TailscaleGuideSection.status),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
              onTap: () => unawaited(_openStatusDetail()),
            ),
        ],
      ),
      ...generateSection(
        items: [
          ListItem.options(
            title: Text(l10n.tailscaleFrontProxy),
            subtitle: Text(l10n.tailscaleFrontProxyDesc),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoButton(TailscaleGuideSection.frontProxy),
                valueTrailing(switch (tailscaleFrontModeOf(props.frontProxy)) {
                  TailscaleFrontMode.directFirst =>
                    l10n.tailscaleFrontProxyDirectFirst,
                  TailscaleFrontMode.auto => l10n.tailscaleFrontProxyAuto,
                  TailscaleFrontMode.direct => l10n.tailscaleFrontProxyDirect,
                  TailscaleFrontMode.named => props.frontProxy.trim(),
                }),
              ],
            ),
            delegate: OptionsDelegate<String>(
              title: l10n.tailscaleFrontProxy,
              options: frontOptions,
              value: frontValue,
              textBuilder: (value) => switch (tailscaleFrontModeOf(value)) {
                TailscaleFrontMode.directFirst =>
                  l10n.tailscaleFrontProxyDirectFirst,
                TailscaleFrontMode.auto => l10n.tailscaleFrontProxyAuto,
                TailscaleFrontMode.direct => l10n.tailscaleFrontProxyDirect,
                TailscaleFrontMode.named => value,
              },
              onChanged: (value) {
                if (value == null || value == frontValue) {
                  return;
                }
                unawaited(_commit(_props.copyWith(frontProxy: value)));
              },
            ),
          ),
        ],
      ),
      ...generateSection(
        title: l10n.tailscaleGroupSelf,
        items: [
          ListItem.input(
            title: Text(l10n.tailscaleHostname),
            subtitle: Text(l10n.tailscaleHostnameDesc(tailscaleAutoHostname())),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoButton(TailscaleGuideSection.hostname),
                valueTrailing(
                  props.hostname.trim().isEmpty
                      ? l10n.tailscaleHostnameAuto
                      : props.hostname.trim(),
                ),
              ],
            ),
            delegate: InputDelegate(
              title: l10n.tailscaleHostname,
              value: props.hostname,
              hintText: tailscaleAutoHostname(),
              validator: (value) => tailscaleHostnameValid(value ?? '')
                  ? null
                  : l10n.tailscaleInvalidHostname,
              onChanged: (value) {
                if (value == null || value.trim() == props.hostname.trim()) {
                  return;
                }
                unawaited(
                  _commit(
                    _props.copyWith(hostname: value.trim()),
                    identity: true,
                  ),
                );
              },
            ),
          ),
          ListItem.switchItem(
            title: Text(l10n.tailscaleEphemeral),
            subtitle: Text(l10n.tailscaleEphemeralDesc),
            trailing: _infoButton(TailscaleGuideSection.ephemeral),
            delegate: SwitchDelegate(
              value: props.ephemeral,
              onChanged: (value) => unawaited(
                _commit(_props.copyWith(ephemeral: value), identity: true),
              ),
            ),
          ),
        ],
      ),
      ...generateSection(
        title: l10n.tailscaleGroupRouting,
        items: [
          ListItem.switchItem(
            title: Text(l10n.tailscaleAcceptRoutes),
            subtitle: Text(l10n.tailscaleAcceptRoutesDesc),
            trailing: _infoButton(TailscaleGuideSection.acceptRoutes),
            delegate: SwitchDelegate(
              value: props.acceptRoutes,
              onChanged: (value) =>
                  unawaited(_commit(_props.copyWith(acceptRoutes: value))),
            ),
          ),
          ListItem.switchItem(
            title: Text(l10n.tailscaleExitNodeAllowLan),
            subtitle: Text(l10n.tailscaleExitNodeAllowLanDesc),
            trailing: _infoButton(TailscaleGuideSection.exitNodeAllowLan),
            delegate: SwitchDelegate(
              value: props.exitNodeAllowLan,
              onChanged: (value) =>
                  unawaited(_commit(_props.copyWith(exitNodeAllowLan: value))),
            ),
          ),
        ],
      ),
      if (props.acceptRoutes && bypassPrivateRoute)
        ...generateSection(
          plain: true,
          separated: false,
          items: [footnote(l10n.tailscaleAcceptRoutesConflictNote)],
        ),
      ...generateSection(
        title: l10n.tailscaleGroupLogin,
        items: [
          ListItem(
            title: Text(l10n.tailscaleControlServer),
            subtitle: Text(l10n.tailscaleControlUrlDesc),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _infoButton(TailscaleGuideSection.controlServer),
                valueTrailing(
                  props.controlUrl.trim().isEmpty
                      ? l10n.tailscaleControlOfficial
                      : l10n.tailscaleControlCustom,
                ),
              ],
            ),
            onTap: () => unawaited(_editControlServer()),
          ),
          ListItem(
            title: Text(l10n.tailscaleAuthKey),
            subtitle: Text(l10n.tailscaleAuthKeyDesc),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  props.authKey.trim().isEmpty
                      ? l10n.tailscaleUseBrowserLogin
                      : '••••••',
                ),
                _infoButton(TailscaleGuideSection.createKey),
              ],
            ),
            onTap: () => unawaited(_editAuthKey()),
          ),
        ],
      ),
      if (_status?.authKeyRetired == true)
        ...generateSection(
          plain: true,
          separated: false,
          items: [footnote(l10n.tailscaleAuthKeyRetired)],
        ),
      if (props.enabled && !tunEnable)
        ...generateSection(
          plain: true,
          separated: false,
          items: [footnote(l10n.tailscaleTunOffNote)],
        ),
      if (phase == TailscalePhase.connected)
        ...generateSection(
          items: [
            ListItem(
              title: Text(
                l10n.tailscaleLogout,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _infoButton(TailscaleGuideSection.logout),
                  if (_loggingOut)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              onTap: _loggingOut ? null : () => unawaited(_logout()),
            ),
          ],
        ),
    ]);
  }
}
