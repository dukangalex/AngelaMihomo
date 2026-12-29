import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart' show CommonCardType;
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
      if (globalState.backgroundMode.value) return;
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

  /// The info mark hugs the row title (sample 2026-12-19):
  /// it no longer owns a trailing column, so long values
  /// cannot crush the title/subtitle column. Tapping it
  /// lands directly on the matching guide chapter.
  Widget _infoButton(TailscaleGuideSection section) {
    return Tooltip(
      message: appLocalizations.tailscaleGuideTitle,
      child: Semantics(
        button: true,
        label: appLocalizations.tailscaleGuideTitle,
        onTap: () {
          AppHaptics.press();
          _openGuide(section);
        },
        child: ExcludeSemantics(
          child: ExpandedHitArea(
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                AppHaptics.press();
                _openGuide(section);
              },
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
        ),
      ),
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

  Future<void> _pickFrontProxy(
    List<String> options,
    String value,
    String Function(String) textBuilder,
  ) async {
    final picked = await globalState.showAdaptiveSheet<String>(
      child: OptionsDialog<String>(
        title: appLocalizations.tailscaleFrontProxy,
        options: options,
        textBuilder: textBuilder,
        value: value,
      ),
    );
    if (picked == null || picked == value || !mounted) return;
    await _commit(_props.copyWith(frontProxy: picked));
  }

  Future<void> _editHostname() async {
    final props = _props;
    final value = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.tailscaleHostname,
        value: props.hostname,
        hintText: tailscaleAutoHostname(),
        validator: (value) => tailscaleHostnameValid(value ?? '')
            ? null
            : appLocalizations.tailscaleInvalidHostname,
      ),
    );
    if (value == null || !mounted) return;
    if (value.trim() == props.hostname.trim()) return;
    await _commit(_props.copyWith(hostname: value.trim()), identity: true);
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
    // Saved identity values must mask in sentences too
    // (hostname subtitle, hero exit line), not only as
    // whole-value pills.
    PrivacyMask.registerExtra([
      props.hostname,
      props.exitNode,
      tailscaleAutoHostname(),
      tailscaleEffectiveHostname(props),
      frontValue,
    ]);
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: _status?.kind,
    );
    final frontMode = tailscaleFrontModeOf(props.frontProxy);
    String frontText(String value) => switch (tailscaleFrontModeOf(value)) {
      TailscaleFrontMode.directFirst => l10n.tailscaleFrontProxyDirectFirst,
      TailscaleFrontMode.auto => l10n.tailscaleFrontProxyAuto,
      TailscaleFrontMode.direct => l10n.tailscaleFrontProxyDirect,
      TailscaleFrontMode.named => value,
    };
    // The pill carries its own default badge, so the value
    // drops the trailing "(default)" the option list keeps.
    final frontPill = frontMode == TailscaleFrontMode.directFirst
        ? frontText(frontValue).replaceAll(RegExp(r'\s*[（(][^）)]*[）)]\s*$'), '')
        : frontText(frontValue);

    Widget footnote(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
      child: MaskedText(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.4,
        ),
      ),
    );

    final connectionGroup = _TsGroup(
      title: l10n.connections,
      children: [
        _TsRow(
          icon: Icons.alt_route_rounded,
          title: l10n.tailscaleFrontProxy,
          subtitle: l10n.tailscaleFrontProxyDesc,
          info: _infoButton(TailscaleGuideSection.frontProxy),
          value: frontPill,
          valueSensitive: frontMode == TailscaleFrontMode.named,
          isDefault: frontMode == TailscaleFrontMode.directFirst,
          onTap: () =>
              unawaited(_pickFrontProxy(frontOptions, frontValue, frontText)),
        ),
      ],
    );
    final selfGroup = _TsGroup(
      title: l10n.tailscaleGroupSelf,
      children: [
        _TsRow(
          icon: Icons.devices_rounded,
          title: l10n.tailscaleHostname,
          subtitle: l10n.tailscaleHostnameDesc(tailscaleAutoHostname()),
          info: _infoButton(TailscaleGuideSection.hostname),
          value: props.hostname.trim().isEmpty
              ? '${l10n.tailscaleHostnameAuto} · ${tailscaleAutoHostname()}'
              : props.hostname.trim(),
          // Auto form keeps its label; the registered auto
          // hostname masks inside it. A custom name is the
          // whole value.
          valueSensitive: props.hostname.trim().isNotEmpty,
          isDefault: props.hostname.trim().isEmpty,
          onTap: () => unawaited(_editHostname()),
        ),
        _TsRow(
          icon: Icons.schedule_rounded,
          title: l10n.tailscaleEphemeral,
          subtitle: l10n.tailscaleEphemeralDesc,
          info: _infoButton(TailscaleGuideSection.ephemeral),
          defaultBadge: _defaultSwitchBadge(false),
          switchValue: props.ephemeral,
          onSwitch: (value) => unawaited(
            _commit(_props.copyWith(ephemeral: value), identity: true),
          ),
        ),
      ],
    );
    final routingGroup = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TsGroup(
          title: l10n.tailscaleGroupRouting,
          children: [
            _TsRow(
              icon: Icons.lan_rounded,
              title: l10n.tailscaleAcceptRoutes,
              subtitle: l10n.tailscaleAcceptRoutesDesc,
              info: _infoButton(TailscaleGuideSection.acceptRoutes),
              defaultBadge: _defaultSwitchBadge(false),
              switchValue: props.acceptRoutes,
              onSwitch: (value) =>
                  unawaited(_commit(_props.copyWith(acceptRoutes: value))),
            ),
            _TsRow(
              icon: Icons.exit_to_app_rounded,
              title: l10n.tailscaleExitNodeAllowLan,
              subtitle: l10n.tailscaleExitNodeAllowLanDesc,
              info: _infoButton(TailscaleGuideSection.exitNodeAllowLan),
              defaultBadge: _defaultSwitchBadge(true),
              switchValue: props.exitNodeAllowLan,
              onSwitch: (value) =>
                  unawaited(_commit(_props.copyWith(exitNodeAllowLan: value))),
            ),
          ],
        ),
        if (props.acceptRoutes && bypassPrivateRoute)
          footnote(l10n.tailscaleAcceptRoutesConflictNote),
      ],
    );
    final loginGroup = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TsGroup(
          title: l10n.tailscaleGroupLogin,
          children: [
            _TsRow(
              icon: Icons.dns_rounded,
              title: l10n.tailscaleControlServer,
              subtitle: l10n.tailscaleControlUrlDesc,
              info: _infoButton(TailscaleGuideSection.controlServer),
              value: props.controlUrl.trim().isEmpty
                  ? l10n.tailscaleControlOfficial
                  : l10n.tailscaleControlCustom,
              isDefault: props.controlUrl.trim().isEmpty,
              onTap: () => unawaited(_editControlServer()),
            ),
            _TsRow(
              icon: Icons.vpn_key_rounded,
              title: l10n.tailscaleAuthKey,
              subtitle: l10n.tailscaleAuthKeyDesc,
              info: _infoButton(TailscaleGuideSection.createKey),
              value: props.authKey.trim().isEmpty
                  ? l10n.tailscaleUseBrowserLogin
                  : '••••••',
              onTap: () => unawaited(_editAuthKey()),
            ),
          ],
        ),
        if (_status?.authKeyRetired == true)
          footnote(l10n.tailscaleAuthKeyRetired),
        if (props.enabled && !tunEnable) footnote(l10n.tailscaleTunOffNote),
      ],
    );
    final logoutCard = phase == TailscalePhase.connected
        ? Padding(
            padding: const EdgeInsets.only(top: 14),
            child: CommonCard(
              type: CommonCardType.filled,
              child: InkWell(
                onTap: _loggingOut
                    ? null
                    : () {
                        AppHaptics.press();
                        unawaited(_logout());
                      },
                child: Padding(
                  // Title starts on the rows' text column
                  // (tile 40 + gap 12 + card padding 16).
                  padding: const EdgeInsets.fromLTRB(68, 16, 16, 16),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.tailscaleLogout,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                      _infoButton(TailscaleGuideSection.logout),
                      const Spacer(),
                      if (_loggingOut)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          )
        : const SizedBox.shrink();

    return generateListView([
      ...generateSection(
        plain: true,
        separated: false,
        items: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StarRailSpace.groupInset,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Desktop uses its width (sample note): wide
                // windows lay the groups out in two columns
                // under a full-width hero; narrower widths
                // keep one centred column, never stretched.
                final twoColumns = constraints.maxWidth >= 980;
                final content = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: _guidePill(),
                    ),
                    const SizedBox(height: 8),
                    _heroCard(props, phase),
                    const SizedBox(height: 18),
                    if (twoColumns)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                connectionGroup,
                                const SizedBox(height: 18),
                                selfGroup,
                              ],
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                routingGroup,
                                const SizedBox(height: 18),
                                loginGroup,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      connectionGroup,
                      const SizedBox(height: 18),
                      selfGroup,
                      const SizedBox(height: 18),
                      routingGroup,
                      const SizedBox(height: 18),
                      loginGroup,
                    ],
                    logoutCard,
                  ],
                );
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: twoColumns ? 1180 : 760,
                    ),
                    child: content,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ]);
  }

  String _defaultSwitchBadge(bool defaultOn) {
    final l10n = appLocalizations;
    return '${l10n.defaultText}: ${defaultOn ? l10n.homeSwitchOn : l10n.homeSwitchOff}';
  }

  Widget _guidePill() {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: appLocalizations.tailscaleGuideTitle,
      onTap: () {
        AppHaptics.press();
        _openGuide(TailscaleGuideSection.what);
      },
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: Material(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
            shape: StadiumBorder(
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                AppHaptics.press();
                _openGuide(TailscaleGuideSection.what);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 17,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      appLocalizations.tailscaleGuideTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Status hero (sample 2026-12-19): the nine-dot mark,
  /// the phase as the headline, one plain line under it,
  /// and the connect switch on the right — switch and
  /// status in one card instead of two stacked rows.
  /// Tapping the card (not the switch) opens the status
  /// detail while enabled, as the old status row did.
  Widget _heroCard(TailscaleProps props, TailscalePhase phase) {
    final l10n = appLocalizations;
    final scheme = Theme.of(context).colorScheme;
    final connected = phase == TailscalePhase.connected;
    final markColor = switch (phase) {
      TailscalePhase.connected => const Color(0xFF3E9B4F),
      TailscalePhase.needsLogin ||
      TailscalePhase.needsApproval ||
      TailscalePhase.connecting ||
      TailscalePhase.idle => const Color(0xFFE0A100),
      TailscalePhase.failed => scheme.error,
      TailscalePhase.off => scheme.onSurface,
    };
    final online = _status?.peers.where((peer) => peer.online).length ?? 0;
    final badge = switch (phase) {
      TailscalePhase.off => _defaultSwitchBadge(false),
      TailscalePhase.connected when online > 0 => l10n.tailscaleOnlineCount(
        online,
      ),
      _ => null,
    };
    final lines = <String>[
      if (_applyError.isNotEmpty)
        _applyError
      else if (!props.enabled) ...[
        l10n.tailscaleEnableDesc,
        l10n.tailscaleDesc,
      ] else if (connected) ...[
        '${l10n.tailscaleExitNode}: '
            '${_status?.currentExitNode.trim().isNotEmpty == true ? _status!.currentExitNode.trim() : l10n.tailscaleExitNodeNone}',
      ] else
        switch (phase) {
          TailscalePhase.idle => l10n.tailscaleIdleHint,
          TailscalePhase.connecting => l10n.tailscaleConnectingHint,
          TailscalePhase.needsLogin => l10n.tailscaleLoginHint,
          _ => l10n.tailscaleEnableDesc,
        },
    ];
    return CommonCard(
      type: CommonCardType.filled,
      isSelected: connected,
      child: InkWell(
        onTap: props.enabled
            ? () {
                AppHaptics.press();
                unawaited(_openStatusDetail());
              }
            : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TailscaleMarkIcon(size: 46, color: markColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            tailscalePhaseText(phase),
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w600,
                              color: connected
                                  ? const Color(0xFF3E9B4F)
                                  : tailscalePhaseColor(context, phase),
                            ),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 10),
                          _TsBadge(
                            text: badge,
                            tone: connected
                                ? const Color(0xFF3E9B4F)
                                : scheme.onSurfaceVariant,
                          ),
                        ],
                        _infoButton(TailscaleGuideSection.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final line in lines)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: MaskedText(
                          line,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            color: _applyError.isNotEmpty
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  CommonSwitch(
                    value: props.enabled,
                    onChanged: (value) {
                      AppHaptics.toggle();
                      unawaited(_setEnabled(value));
                    },
                  ),
                  Text(
                    l10n.connections,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (props.enabled)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One settings group: label row over a single floating
/// card whose rows are split by dividers inset to the
/// text column (sample 2026-12-19).
class _TsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _TsGroup({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        CommonCard(
          type: CommonCardType.filled,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  Divider(
                    height: 1,
                    thickness: 0.6,
                    // Card padding 16 + tile 40 + gap 12.
                    indent: 68,
                    endIndent: 16,
                    color: scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Professional row grammar (sample 2026-12-19):
/// icon tile | title + info mark / full-width subtitle,
/// then either a default badge (switch rows) or the
/// current value as a full-width pill (option rows).
/// Long values shrink to fit whole — never ellipsised,
/// never crushing the text column into a strip.
class _TsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget info;
  final String? value;

  /// The pill value is a device/group/node name: privacy
  /// mode masks it whole instead of pattern-masking.
  final bool valueSensitive;
  final bool isDefault;
  final String? defaultBadge;
  final bool? switchValue;
  final ValueChanged<bool>? onSwitch;
  final VoidCallback? onTap;

  const _TsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.info,
    this.value,
    this.valueSensitive = false,
    this.isDefault = false,
    this.defaultBadge,
    this.switchValue,
    this.onSwitch,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSwitch = switchValue != null;
    return Semantics(
      button: true,
      label: title,
      onTap: isSwitch
          ? () {
              AppHaptics.toggle();
              onSwitch!(!switchValue!);
            }
          : onTap,
      selected: switchValue,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            onTap: isSwitch
                ? () {
                    AppHaptics.toggle();
                    onSwitch!(!switchValue!);
                  }
                : onTap == null
                ? null
                : () {
                    AppHaptics.press();
                    onTap!();
                  },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Icon(icon, size: 20, color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 1,
                                softWrap: false,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 2),
                            info,
                          ],
                        ),
                        const SizedBox(height: 2),
                        MaskedText(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (value != null) ...[
                          const SizedBox(height: 10),
                          _valuePill(context),
                        ] else if (defaultBadge != null) ...[
                          const SizedBox(height: 8),
                          _TsBadge(
                            text: defaultBadge!,
                            tone: const Color(0xFF3E9B4F),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isSwitch) ...[
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: CommonSwitch(
                        value: switchValue!,
                        onChanged: (value) {
                          AppHaptics.toggle();
                          onSwitch!(value);
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _valuePill(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ShrinkWrapText(
              value!,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
              builder: (style, wrapped) =>
                  MaskedText(value!, whole: valueSensitive, style: style),
            ),
          ),
          if (isDefault) ...[
            const SizedBox(width: 10),
            _TsBadge(
              text: appLocalizations.defaultText,
              tone: const Color(0xFF3E9B4F),
            ),
          ],
          const SizedBox(width: 6),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _TsBadge extends StatelessWidget {
  final String text;
  final Color tone;

  const _TsBadge({required this.text, required this.tone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tone.withValues(alpha: 0.45)),
      ),
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: tone,
        ),
      ),
    );
  }
}
