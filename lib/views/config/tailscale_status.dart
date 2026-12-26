import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/views/proxies/proxies_guide.dart';
import 'package:angelamihomo/views/tailscale_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// The Tailscale status detail page (second layer under the
/// settings page). Not connected: a whole-page state prompt
/// (off / idle / connecting / needs login / waiting approval /
/// failed). Connected: account + traffic hero, exit node,
/// this device, and the online/offline peer lists.
class TailscaleStatusView extends ConsumerStatefulWidget {
  const TailscaleStatusView({super.key});

  @override
  ConsumerState<TailscaleStatusView> createState() =>
      _TailscaleStatusViewState();
}

class _TailscaleStatusViewState extends ConsumerState<TailscaleStatusView> {
  TailscaleStatus? _status;
  var _checking = false;
  var _applyError = '';
  var _exitPending = false;
  var _loginBusy = false;
  var _loginError = '';
  var _loginNotice = '';
  Timer? _poll;

  TailscaleProps get _props => tailscaleCurrentProps(ref);

  @override
  void initState() {
    super.initState();
    if (_props.enabled) {
      unawaited(_check());
    }
    // Browser login completes outside the app, and traffic /
    // peer state move while connected: re-read every 3s so
    // the page flips and stays current by itself.
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (globalState.backgroundMode.value) return;
      if (!mounted || _checking || _loginBusy) return;
      if (!_props.enabled) return;
      unawaited(_check());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check({bool reapplyIfNotRunning = false}) async {
    if (_checking) return;
    _checking = true;
    if (mounted) setState(() {});
    final status = await tailscaleFetchStatus(
      reapplyIfNotRunning: reapplyIfNotRunning,
      enabled: _props.enabled,
    );
    _checking = false;
    if (!mounted) return;
    setState(() {});
    // A transient timeout while connected must not tear the
    // whole page down to the failed prompt; keep the last
    // good read and let the next poll settle it.
    if (status.kind == TailscaleStatusKind.unreachable &&
        _status?.kind == TailscaleStatusKind.connected) {
      return;
    }
    setState(() => _status = status);
  }

  /// Log In: ask the core for the login link (waiting for it
  /// to be ready, up to 30s — the core throttles link
  /// requests so polling cannot cancel the registration, and
  /// a saved auth key gets its window first), then open it
  /// in the browser
  /// immediately. A link that never arrives — or a browser
  /// that refuses to open — is said out loud with a retry
  /// path; a silent spinner is a bug (measured on a real
  /// device, 2026-12-17: 20s+ of spinning, no browser, no
  /// error).
  Future<void> _login() async {
    if (_loginBusy) return;
    setState(() {
      _loginBusy = true;
      _loginError = '';
    });
    try {
      var url = _status?.authUrl ?? '';
      final deadline = DateTime.now().add(const Duration(seconds: 30));
      while (url.isEmpty && DateTime.now().isBefore(deadline)) {
        final status = await tailscaleFetchStatus(
          reapplyIfNotRunning: true,
          enabled: _props.enabled,
        );
        if (!mounted) return;
        setState(() => _status = status);
        if (status.kind == TailscaleStatusKind.connected) return;
        url = status.authUrl;
        if (url.isEmpty) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      var opened = false;
      if (url.isNotEmpty) {
        opened = await launchUrl(
          Uri.parse(url),
          mode: LaunchMode.externalApplication,
        );
      }
      if (!opened && mounted) {
        setState(() => _loginError = appLocalizations.tailscaleLoginFailed);
      }
    } on Object {
      if (mounted) {
        setState(() => _loginError = appLocalizations.tailscaleLoginFailed);
      }
    } finally {
      if (mounted) setState(() => _loginBusy = false);
    }
  }

  Future<void> _newLoginLink() async {
    if (_loginBusy) return;
    setState(() {
      _loginBusy = true;
      _loginError = '';
      _loginNotice = '';
    });
    try {
      final status = await tailscaleFetchStatus(
        reapplyIfNotRunning: true,
        enabled: _props.enabled,
      );
      if (!mounted) return;
      setState(() {
        _status = status;
        // Every tap answers visibly: a fresh link, or the
        // plain fact that none has arrived yet.
        if (status.authUrl.isEmpty &&
            status.kind == TailscaleStatusKind.needsLogin) {
          _loginError = appLocalizations.tailscaleLoginLinkNotReady;
        } else if (status.authUrl.isNotEmpty) {
          _loginNotice = appLocalizations.tailscaleLoginLinkReady;
        }
      });
    } finally {
      if (mounted) setState(() => _loginBusy = false);
    }
  }

  /// Copy the login link, or say plainly that there is none
  /// yet. A disabled-looking button that swallows the tap
  /// reads as broken (measured on a real device,
  /// 2026-12-17: "点复制也没反应").
  Future<void> _copyLoginLink(String authUrl) async {
    if (authUrl.isEmpty) {
      setState(() {
        _loginError = appLocalizations.tailscaleLoginLinkNotReady;
        _loginNotice = '';
      });
      globalState.showNotifier(appLocalizations.tailscaleLoginLinkNotReady);
      return;
    }
    await tailscaleCopyValue(authUrl);
    if (!mounted) return;
    setState(() {
      _loginError = '';
      _loginNotice = appLocalizations.tailscaleLoginLinkCopied;
    });
  }

  /// Sign in again from the fake-connected state (Running on
  /// a cached netmap, control plane never reached — e.g. the
  /// saved sign-in was revoked). The backend will not fall
  /// back to NeedsLogin on its own, so without this the only
  /// exit was toggling settings. Logout first, then the
  /// normal browser-login flow; every outcome is visible.
  Future<void> _relogin() async {
    if (_loginBusy) return;
    final l10n = appLocalizations;
    final warnKey = _props.authKey.trim().isNotEmpty && !_props.ephemeral;
    final res = await globalState.showMessage(
      title: l10n.tailscaleRelogin,
      message: TextSpan(
        text: warnKey
            ? '${l10n.tailscaleReloginConfirm}\n\n${l10n.tailscaleLogoutKeyWarn}'
            : l10n.tailscaleReloginConfirm,
      ),
      confirmText: l10n.tailscaleRelogin,
    );
    if (res != true || !mounted) return;
    setState(() {
      _loginBusy = true;
      _loginError = '';
      _loginNotice = '';
    });
    TailscaleActionResult result;
    try {
      result = TailscaleActionResult.fromCoreJson(
        await clashCore.logoutTailscale(),
      );
    } on Object catch (error) {
      result = TailscaleActionResult(ok: false, error: '$error');
    }
    if (!mounted) return;
    setState(() => _loginBusy = false);
    if (!result.ok) {
      setState(() => _loginError = l10n.tailscaleLogoutFailed(result.error));
      await _check();
      return;
    }
    await _check();
    if (mounted) await _login();
  }

  /// The exit row's ⓘ and the not-granted action both land
  /// on the guide's exit-node chapter, where the copyable
  /// grant already carries this device's name; copying it
  /// there confirms with a toast. The grant stays narrow:
  /// only this device, only autogroup:internet.
  void _openExitGuide(String deviceName) {
    BaseNavigator.push(
      context,
      TailscaleGuidePage(
        initialSection: TailscaleGuideSection.exitNode,
        deviceName: deviceName,
      ),
    );
  }

  Future<void> _commitExitNode(String value) async {
    if (_exitPending) return;
    setState(() {
      _exitPending = true;
      _applyError = '';
    });
    final error = await tailscaleCommitProps(
      ref,
      _props.copyWith(exitNode: value),
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _exitPending = false;
        _applyError = error;
      });
      return;
    }
    if (value.trim().isNotEmpty) {
      unawaited(preferences.recordTailscaleExitUsed(value));
    }
    await _check();
    if (mounted) setState(() => _exitPending = false);
  }

  Future<void> _pickExitNode(TailscaleStatus status) async {
    final l10n = appLocalizations;
    final props = _props;
    final saved = props.exitNode.trim();
    // Candidates come from the peer list: online and approved
    // as exit node (exit-node-option). The legacy exit-nodes
    // name list is only a fallback for a core that does not
    // report peers yet.
    final lastUsedAt = await preferences.getTailscaleExitLastUsed();
    if (!mounted) return;
    final candidates = tailscaleExitCandidates(status, lastUsedAt: lastUsedAt);
    final fallbackNames = status.peers.isEmpty ? status.exitNodes : <String>[];
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: tailscaleCoreRunning(ref),
      kind: status.kind,
    );
    final picked = await showExtend<(String, bool)>(
      context,
      builder: (sheetContext, type) => AdaptiveSheetScaffold(
        type: type,
        title: l10n.tailscaleExitNode,
        body: generateListView([
          ...generateSection(
            items: [
              ListItem(
                title: Text(l10n.tailscaleExitNodeNone),
                trailing: saved.isEmpty
                    ? const Icon(Icons.check_rounded, size: 20)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(('', false)),
              ),
              for (final peer in candidates)
                ListItem(
                  title: MaskedText(peer.displayName, whole: true),
                  subtitle: MaskedText(
                    '${peer.firstIp} · ${_peerPathLabel(peer)}',
                    whole: true,
                  ),
                  trailing:
                      saved == peer.name ||
                          saved == peer.dnsName ||
                          peer.ips.contains(saved)
                      ? const Icon(Icons.check_rounded, size: 20)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop((
                    peer.dnsName.isNotEmpty ? peer.dnsName : peer.name,
                    false,
                  )),
                ),
              for (final name in fallbackNames)
                ListItem(
                  title: MaskedText(name, whole: true),
                  trailing: saved == name
                      ? const Icon(Icons.check_rounded, size: 20)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop((name, false)),
                ),
              // Never an empty list: say why there is nothing
              // to pick.
              if (candidates.isEmpty && fallbackNames.isEmpty)
                ListItem(
                  title: Text(l10n.tailscaleExitNodeNoDevice),
                  subtitle: Text(
                    phase == TailscalePhase.connected
                        ? l10n.tailscaleExitNodeNoneReason
                        : l10n.tailscaleExitNodeNotConnected,
                  ),
                ),
              ListItem(
                title: Text(l10n.tailscaleExitNodeManual),
                subtitle: saved.isEmpty ? null : MaskedText(saved, whole: true),
                trailing: const Icon(Icons.edit_outlined, size: 20),
                onTap: () => Navigator.of(sheetContext).pop(('', true)),
              ),
            ],
          ),
        ]),
      ),
    );
    if (picked == null || !mounted) return;
    var (value, manual) = picked;
    if (manual) {
      final entered = await globalState.showCommonDialog<String>(
        child: InputDialog(
          title: l10n.tailscaleExitNode,
          value: saved,
          hintText: l10n.tailscaleExitNodeManualHint,
          autofocus: true,
        ),
      );
      if (entered == null || !mounted) return;
      value = entered.trim();
    }
    if (value == saved) return;
    await _commitExitNode(value);
  }

  String _peerPathLabel(TailscalePeer peer) {
    final l10n = appLocalizations;
    return switch (peer.path) {
      'direct' => l10n.tailscalePeerPathDirect,
      'peer-relay' => l10n.tailscalePeerPathPeerRelay,
      'relay' =>
        peer.relayRegion.isEmpty
            ? l10n.tailscalePeerPathRelay
            : '${l10n.tailscalePeerPathRelay} (${peer.relayRegion})',
      _ => l10n.tailscalePeerPathUnknown,
    };
  }

  void _showPeer(TailscalePeer peer) {
    showExtend(
      context,
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: PrivacyMask.maskWhole(peer.displayName),
        body: _TailscalePeerDetail(peer: peer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      ref.watch(currentProfileIdProvider),
    );
    final status = _status;
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: status?.kind,
    );
    if (phase != TailscalePhase.connected || status == null) {
      return _buildPrompt(context, phase, status, props);
    }
    return _buildConnected(context, props, status);
  }

  Widget _buildPrompt(
    BuildContext context,
    TailscalePhase phase,
    TailscaleStatus? status,
    TailscaleProps props,
  ) {
    final l10n = appLocalizations;
    final controlOffline = status?.controlOffline ?? false;
    final hint = switch (phase) {
      TailscalePhase.off => l10n.tailscaleOffHint,
      TailscalePhase.idle => l10n.tailscaleIdleHint,
      TailscalePhase.connecting =>
        controlOffline
            ? l10n.tailscaleControlOfflineHint
            : l10n.tailscaleConnectingHint,
      TailscalePhase.needsLogin => l10n.tailscaleLoginHint,
      TailscalePhase.needsApproval => l10n.tailscaleStatusNeedsApproval,
      TailscalePhase.failed => l10n.tailscaleStatusUnreachable,
      TailscalePhase.connected => '',
    };
    final authUrl = status?.authUrl ?? '';
    // The road actually in use, from the core's landed-leg
    // evidence; before any dial lands, direct-first shows
    // as its mode, never as a claimed path.
    final frontPathLabel = status == null
        ? ''
        : switch (tailscaleFrontPathDisplay(status)) {
            TailscaleFrontPathDisplay.direct => l10n.tailscaleFrontProxyDirect,
            TailscaleFrontPathDisplay.proxy => status.frontProxy,
            TailscaleFrontPathDisplay.directFirst =>
              l10n.tailscaleFrontProxyDirectFirst,
            TailscaleFrontPathDisplay.unknown => status.frontProxy,
          };
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (phase == TailscalePhase.connecting ||
                  phase == TailscalePhase.needsLogin)
                const SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(strokeWidth: 6),
                )
              else if (phase == TailscalePhase.failed)
                Icon(
                  Icons.error_outline_rounded,
                  size: 72,
                  color: tailscalePhaseColor(context, phase),
                )
              else
                TailscaleMarkIcon(
                  size: 72,
                  color:
                      tailscalePhaseColor(context, phase) ??
                      Theme.of(context).colorScheme.primary,
                ),
              const SizedBox(height: 24),
              Text(
                tailscalePhaseText(phase),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(hint, textAlign: TextAlign.center),
              // An exit node is chosen but the backend is not
              // connected: say plainly that internet traffic is
              // on proxy routing meanwhile (the core fallback
              // group does this automatically) instead of
              // leaving the user to discover a black hole.
              if (props.exitNode.trim().isNotEmpty &&
                  phase != TailscalePhase.off) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.tailscaleExitPausedDesc,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tailscalePhaseColor(context, phase)),
                ),
              ],
              if (status?.authKeyRetired == true) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.tailscaleAuthKeyRetired,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (phase == TailscalePhase.needsLogin &&
                  status?.authKeyPresent == true) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.tailscaleLoginKeyHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (phase == TailscalePhase.needsLogin &&
                  (status?.frontProxy.isNotEmpty ?? false)) ...[
                const SizedBox(height: 8),
                MaskedText(
                  l10n.tailscaleLoginFrontPath(frontPathLabel),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (status != null && status.health.isNotEmpty) ...[
                const SizedBox(height: 12),
                MaskedText(
                  '${l10n.tailscaleHealthWarning}: ${status.health.join('; ')}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: tailscalePhaseColor(
                      context,
                      TailscalePhase.needsLogin,
                    ),
                  ),
                ),
              ],
              if (controlOffline &&
                  (status?.lastDialFailClass.isNotEmpty ?? false)) ...[
                const SizedBox(height: 8),
                MaskedText(
                  l10n.tailscaleLastDialFailure(
                    '${status!.lastDialFailClass}/${status.lastDialFailError}',
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (controlOffline &&
                  (status?.frontProxy.isNotEmpty ?? false)) ...[
                const SizedBox(height: 8),
                MaskedText(
                  l10n.tailscaleLoginFrontPath(frontPathLabel),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (_loginError.isNotEmpty) ...[
                const SizedBox(height: 12),
                MaskedText(
                  _loginError,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (_loginNotice.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  _loginNotice,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: tailscalePhaseColor(
                      context,
                      TailscalePhase.connected,
                    ),
                  ),
                ),
              ],
              if (_applyError.isNotEmpty) ...[
                const SizedBox(height: 12),
                MaskedText(
                  _applyError,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (phase == TailscalePhase.needsLogin) ...[
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loginBusy ? null : () => unawaited(_login()),
                  child: _loginBusy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.tailscaleLogin),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => unawaited(_copyLoginLink(authUrl)),
                  child: Text(l10n.tailscaleLoginLinkCopy),
                ),
                if (authUrl.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: _loginBusy
                        ? null
                        : () => unawaited(_newLoginLink()),
                    child: Text(l10n.tailscaleLoginNewLink),
                  ),
                  Text(
                    l10n.tailscaleLoginLinkExpiredHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
              if (controlOffline) ...[
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loginBusy ? null : () => unawaited(_relogin()),
                  child: _loginBusy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.tailscaleRelogin),
                ),
                if (authUrl.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => unawaited(_copyLoginLink(authUrl)),
                    child: Text(l10n.tailscaleLoginLinkCopy),
                  ),
                ],
              ],
              if (phase == TailscalePhase.failed ||
                  phase == TailscalePhase.idle) ...[
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _checking
                      ? null
                      : () => unawaited(_check(reapplyIfNotRunning: true)),
                  child: _checking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          phase == TailscalePhase.failed
                              ? l10n.retry
                              : l10n.tailscaleStatusCheck,
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConnected(
    BuildContext context,
    TailscaleProps props,
    TailscaleStatus status,
  ) {
    final l10n = appLocalizations;
    final savedExit = props.exitNode.trim();
    final candidates = tailscaleExitCandidates(status);
    final mismatch = tailscaleExitMismatch(saved: savedExit, status: status);
    final currentPeer = status.peers.where((peer) => peer.exitNode).firstOrNull;
    final exitValue = _exitPending
        ? l10n.tailscaleExitNodeSwitching
        : savedExit.isEmpty
        ? (candidates.isEmpty && status.exitNodes.isEmpty
              ? l10n.tailscaleExitNodeNoDevice
              : l10n.tailscaleExitNodeNone)
        : (currentPeer?.displayName ?? savedExit);
    final ipv4 = status.selfIps.where((ip) => !ip.contains(':')).firstOrNull;
    final ipv6 = status.selfIps.where((ip) => ip.contains(':')).firstOrNull;
    final selfName = status.selfName.isNotEmpty
        ? status.selfName
        : tailscaleEffectiveHostname(props);
    final online = status.peers.where((peer) => peer.online).toList();
    final offline = status.peers.where((peer) => !peer.online).toList();

    Widget copyRow(String title, String value) => ListItem(
      title: Text(title),
      // No Flexible in the trailing row: a flex child
      // makes the row claim half the tile even at
      // mainAxisSize.min, squeezing the title into a
      // narrow vertical column. Cap the value instead
      // and let it wrap whole; the full value is
      // what the tap copies.
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: MaskedText(
              value,
              whole: true,
              maxLines: 3,
              textAlign: TextAlign.end,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.copy_outlined, size: 16),
        ],
      ),
      onTap: () => unawaited(tailscaleCopyValue(value)),
    );

    // "Exit active" is an evidence claim: relay
    // unreachable, unverified and dial-failing each say
    // plainly that the exit is not in effect (or not proven
    // yet) and what to do, instead of the old
    // selection-based claim.
    final exitState = tailscaleExitState(savedExit: savedExit, status: status);
    final exitAlarming =
        exitState == TailscaleExitState.relayUnreachable ||
        exitState == TailscaleExitState.notGranted ||
        exitState == TailscaleExitState.dialFailing;
    final exitDescription = switch (exitState) {
      TailscaleExitState.none => l10n.tailscaleExitNodeDesc,
      TailscaleExitState.active => l10n.tailscaleExitActiveDesc(exitValue),
      TailscaleExitState.relayUnreachable =>
        l10n.tailscaleExitRelayUnreachableDesc,
      TailscaleExitState.unverified => l10n.tailscaleExitUnverifiedDesc(
        exitValue,
      ),
      TailscaleExitState.notGranted => l10n.tailscaleExitNotGrantedDesc,
      TailscaleExitState.dialFailing => l10n.tailscaleExitDialFailingDesc,
      TailscaleExitState.paused => l10n.tailscaleExitPausedDesc,
    };

    return generateListView([
      ...generateSection(
        items: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              children: [
                Text(
                  l10n.tailscaleStatusConnected,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                if (status.account.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  MaskedText(
                    status.account,
                    whole: true,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _TrafficBox(
                        label: l10n.tailscaleReceived,
                        value: tailscaleFormatBytes(status.rxBytes),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TrafficBox(
                        label: l10n.tailscaleSent,
                        value: tailscaleFormatBytes(status.txBytes),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ...generateSection(
        items: [
          TailscaleExitNodeRow(
            exitValue: exitValue,
            exitValueSensitive: savedExit.isNotEmpty && !_exitPending,
            description: exitDescription,
            alarming: exitAlarming,
            pending: _exitPending,
            showGrantAction: exitState == TailscaleExitState.notGranted,
            onTap: () => unawaited(_pickExitNode(status)),
            onInfo: () => _openExitGuide(selfName),
            onGrantAction: () => _openExitGuide(selfName),
          ),
          if (mismatch)
            ListItem(
              title: Text(
                l10n.tailscaleExitNodeMismatch,
                style: TextStyle(
                  color: tailscalePhaseColor(
                    context,
                    TailscalePhase.needsLogin,
                  ),
                ),
              ),
              trailing: TextButton(
                onPressed: _exitPending
                    ? null
                    : () => unawaited(_commitExitNode('')),
                child: Text(l10n.tailscaleExitNodeClear),
              ),
            ),
          if (_applyError.isNotEmpty)
            ListItem(
              title: Text(
                _applyError,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
      if (status.health.isNotEmpty)
        ...generateSection(
          title: l10n.tailscaleHealthWarning,
          items: [
            for (final warning in status.health)
              ListItem(
                title: Text(
                  warning,
                  style: TextStyle(
                    color: tailscalePhaseColor(
                      context,
                      TailscalePhase.needsLogin,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ...generateSection(
        title: l10n.tailscaleGroupSelf,
        items: [
          copyRow(l10n.tailscaleHostname, selfName),
          if (ipv4 != null) copyRow('IPv4', ipv4),
          if (ipv6 != null) copyRow('IPv6', ipv6),
          if (status.magicDnsSuffix.isNotEmpty)
            copyRow('MagicDNS', status.magicDnsSuffix),
          if (tailscaleKeyExpiryReminder(status.selfKeyExpiry).tier !=
              TailscaleKeyExpiryTier.none)
            ListItem(
              title: Text(
                tailscaleKeyExpiryReminder(status.selfKeyExpiry).tier ==
                        TailscaleKeyExpiryTier.expired
                    ? l10n.tailscaleKeyExpiryExpired
                    : l10n.tailscaleKeyExpirySoon(
                        '${tailscaleKeyExpiryReminder(status.selfKeyExpiry).daysLeft}',
                      ),
                style: TextStyle(
                  color: tailscalePhaseColor(
                    context,
                    TailscalePhase.needsLogin,
                  ),
                ),
              ),
            ),
        ],
      ),
      if (online.isNotEmpty)
        ...generateSection(
          title: l10n.tailscaleOnlineCount(online.length),
          items: [for (final peer in online) _peerRow(context, peer)],
        ),
      if (offline.isNotEmpty)
        ...generateSection(
          title: l10n.tailscaleOfflineCount(offline.length),
          items: [for (final peer in offline) _peerRow(context, peer)],
        ),
      ..._coexistenceSection(context, props, status),
    ]);
  }

  /// Coexistence arbitration (T670): each shared surface with
  /// its current winner, evaluated from live settings. The
  /// rows explain; they never change a setting by themselves.
  List<Widget> _coexistenceSection(
    BuildContext context,
    TailscaleProps props,
    TailscaleStatus? status,
  ) {
    final l10n = appLocalizations;
    final network = ref.watch(networkSettingProvider);
    final patch = ref.watch(patchClashConfigProvider);
    final items = evaluateCoexistence(
      CoexistenceInputs(
        tailscaleEnabled: props.enabled,
        tailscaleConnected: status?.kind == TailscaleStatusKind.connected,
        magicDnsSuffix: status?.magicDnsSuffix ?? '',
        tunEnabled: patch.tun.enable,
        systemProxyEnabled: network.systemProxy,
        // Arbitrate over the effective list actually handed
        // to the OS, not the stored manual list.
        bypassDomains: effectiveBypassDomains(
          network.bypassDomain,
          tailscaleEnabled: props.enabled,
        ),
        exitNodeChosen: props.exitNode.trim().isNotEmpty,
        dnsMode: patch.dns.enhancedMode.name,
      ),
    );
    (String, String) textOf(CoexistenceKind kind) => switch (kind) {
      CoexistenceKind.tailnetRoute => (
        l10n.coexistTailnetRoute,
        l10n.coexistTailnetRouteDesc,
      ),
      CoexistenceKind.magicDns => ('MagicDNS', l10n.coexistMagicDnsDesc),
      CoexistenceKind.pacBypass => (
        l10n.coexistPacBypass,
        l10n.coexistPacBypassDesc,
      ),
      CoexistenceKind.tunExclude => (
        l10n.coexistTunExclude,
        l10n.coexistTunExcludeDesc,
      ),
      CoexistenceKind.exitDns => (l10n.coexistExitDns, l10n.coexistExitDnsDesc),
    };
    return generateSection(
      title: l10n.coexistenceTitle,
      items: [
        for (final item in items)
          ListItem(
            leading: Icon(
              switch (item.status) {
                CoexistenceStatus.ok => Icons.check_circle_outline,
                CoexistenceStatus.attention => Icons.warning_amber_outlined,
                CoexistenceStatus.off => Icons.remove_circle_outline,
              },
              color: switch (item.status) {
                CoexistenceStatus.ok => Colors.green,
                CoexistenceStatus.attention => const Color(0xFFC57F0A),
                CoexistenceStatus.off => Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant,
              },
            ),
            title: Text(textOf(item.kind).$1),
            subtitle: Text(
              item.detail.isEmpty
                  ? textOf(item.kind).$2
                  : '${textOf(item.kind).$2} (${item.detail})',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(switch (item.status) {
                  CoexistenceStatus.ok => l10n.coexistOk,
                  CoexistenceStatus.attention => l10n.coexistAttention,
                  CoexistenceStatus.off => l10n.coexistOff,
                }, style: Theme.of(context).textTheme.labelSmall),
                const ProxiesGuideInfoButton(ProxiesGuideSection.coexistence),
              ],
            ),
          ),
      ],
    );
  }

  Widget _peerRow(BuildContext context, TailscalePeer peer) {
    final l10n = appLocalizations;
    Widget badge(String text, {bool ok = false}) => Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: ok
            ? Theme.of(context).colorScheme.secondaryContainer
            : Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
    return ListItem(
      title: Row(
        children: [
          Flexible(child: MaskedText(peer.displayName, whole: true)),
          if (peer.exitNode) badge(l10n.tailscaleCurrentExitNode, ok: true),
          if (!peer.exitNode && peer.exitNodeOption)
            badge(l10n.tailscaleCanExitNode),
          if (peer.primaryRoutes.isNotEmpty)
            badge(l10n.tailscaleSubnetRoutesCount(peer.primaryRoutes.length)),
        ],
      ),
      subtitle: peer.firstIp.isEmpty
          ? null
          : MaskedText(peer.firstIp, whole: true),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: () => _showPeer(peer),
    );
  }
}

class _TrafficBox extends StatelessWidget {
  final String label;
  final String value;

  const _TrafficBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

/// Peer detail sheet: identity, addresses, routes, key
/// expiry, and a Ping for online peers.
class _TailscalePeerDetail extends StatefulWidget {
  final TailscalePeer peer;

  const _TailscalePeerDetail({required this.peer});

  @override
  State<_TailscalePeerDetail> createState() => _TailscalePeerDetailState();
}

class _TailscalePeerDetailState extends State<_TailscalePeerDetail> {
  var _pinging = false;
  String _pingText = '';

  String _stamp(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null || parsed.year < 2000) return '';
    final local = parsed.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  Future<void> _ping() async {
    final peer = widget.peer;
    final ip =
        peer.ips.where((ip) => !ip.contains(':')).firstOrNull ?? peer.firstIp;
    if (ip.isEmpty || _pinging) return;
    setState(() {
      _pinging = true;
      _pingText = appLocalizations.tailscalePinging;
    });
    TailscalePingResult result;
    try {
      result = TailscalePingResult.fromCoreJson(
        await clashCore.pingTailscalePeer(ip),
      );
    } on Object {
      result = const TailscalePingResult(ok: false);
    }
    if (!mounted) return;
    final l10n = appLocalizations;
    final ms = result.latencyMs;
    final msText = ms == null ? '-' : ms.toStringAsFixed(ms < 10 ? 1 : 0);
    setState(() {
      _pinging = false;
      _pingText = !result.ok
          ? l10n.tailscalePingFailed
          : switch (result.path) {
              TailscalePingPath.direct => l10n.tailscalePingDirect(msText),
              TailscalePingPath.derp => l10n.tailscalePingDerp(
                result.derpRegion,
                msText,
              ),
              TailscalePingPath.peerRelay => l10n.tailscalePingPeerRelay(
                msText,
              ),
            };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final peer = widget.peer;
    final lastSeen = _stamp(peer.lastSeen);
    final keyExpiry = _stamp(peer.keyExpiry);

    Widget valueRow(
      String title,
      String value, {
      bool copy = false,
      bool whole = false,
    }) => ListItem(
      title: Text(title),
      // Capped, not Flexible: a flex child in the
      // trailing row claims half the tile and
      // squeezes the title (see copyRow above).
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: MaskedText(
              value,
              whole: whole,
              maxLines: 3,
              textAlign: TextAlign.end,
            ),
          ),
          if (copy) ...[
            const SizedBox(width: 6),
            const Icon(Icons.copy_outlined, size: 16),
          ],
        ],
      ),
      onTap: copy ? () => unawaited(tailscaleCopyValue(value)) : null,
    );

    return generateListView([
      ...generateSection(
        items: [
          valueRow(
            l10n.tailscaleHostname,
            peer.displayName,
            copy: true,
            whole: true,
          ),
          valueRow(
            l10n.tailscaleStatus,
            peer.online ? l10n.tailscalePeerOnline : l10n.tailscalePeerOffline,
          ),
          valueRow(
            l10n.tailscaleExitNode,
            peer.exitNode
                ? l10n.tailscaleCurrentExitNode
                : peer.exitNodeOption
                ? l10n.tailscaleCanExitNode
                : l10n.tailscalePeerNotExit,
          ),
          if (peer.dnsName.isNotEmpty)
            valueRow(
              l10n.tailscalePeerDnsName,
              peer.dnsName,
              copy: true,
              whole: true,
            ),
          if (peer.os.isNotEmpty) valueRow(l10n.tailscalePeerOs, peer.os),
          if (lastSeen.isNotEmpty)
            valueRow(l10n.tailscalePeerLastSeen, lastSeen),
          if (keyExpiry.isNotEmpty)
            valueRow(l10n.tailscalePeerKeyExpiry, keyExpiry),
        ],
      ),
      if (peer.ips.isNotEmpty)
        ...generateSection(
          title: l10n.tailscalePeerAddresses,
          items: [
            for (final ip in peer.ips)
              ListItem(
                title: MaskedText(ip, whole: true),
                trailing: const Icon(Icons.copy_outlined, size: 16),
                onTap: () => unawaited(tailscaleCopyValue(ip)),
              ),
          ],
        ),
      if (peer.primaryRoutes.isNotEmpty)
        ...generateSection(
          title: l10n.tailscalePeerSubnetRoutes,
          items: [
            for (final route in peer.primaryRoutes)
              ListItem(
                title: MaskedText(route, whole: true),
                trailing: const Icon(Icons.copy_outlined, size: 16),
                onTap: () => unawaited(tailscaleCopyValue(route)),
              ),
          ],
        ),
      if (peer.online && peer.ips.isNotEmpty)
        ...generateSection(
          items: [
            ListItem(
              title: const Text('Ping'),
              subtitle: _pingText.isEmpty ? null : MaskedText(_pingText),
              trailing: _pinging
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.network_ping_outlined, size: 20),
              onTap: _pinging ? null : () => unawaited(_ping()),
            ),
          ],
        ),
    ]);
  }
}

/// The exit node row. Not a ListItem: its description is a
/// full sentence, and as a ListTile subtitle it shared the
/// row with the trailing value — the trailing Row's
/// Flexible claimed half the tile and squeezed the sentence
/// into a narrow vertical column. Title + ⓘ + value share
/// the first line; the description takes the whole row
/// width below and wraps normally. When the exit is not
/// granted, a button under the description jumps straight
/// to the guide's grant-copy block.
class TailscaleExitNodeRow extends StatelessWidget {
  final String exitValue;

  /// True when [exitValue] is a device name / MagicDNS
  /// domain rather than a generic label (none / no device /
  /// switching): privacy mode then masks it whole. The
  /// description sentence masks via the literal registry.
  final bool exitValueSensitive;
  final String description;
  final bool alarming;
  final bool pending;
  final bool showGrantAction;
  final VoidCallback onTap;
  final VoidCallback onInfo;
  final VoidCallback onGrantAction;

  const TailscaleExitNodeRow({
    super.key,
    required this.exitValue,
    this.exitValueSensitive = false,
    required this.description,
    required this.alarming,
    required this.pending,
    required this.showGrantAction,
    required this.onTap,
    required this.onInfo,
    required this.onGrantAction,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return Semantics(
      button: true,
      enabled: !pending,
      label: PrivacyMask.mask('${l10n.tailscaleExitNode}, $exitValue'),
      onTap: pending ? null : onTap,
      child: InkWell(
        onTap: pending ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StarRailSpace.md,
            vertical: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.tailscaleExitNode,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  GuideInfoButton(
                    tooltip: l10n.tailscaleGuideTitle,
                    onTap: onInfo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: pending
                        ? const Align(
                            alignment: Alignment.centerRight,
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : MaskedText(
                            exitValue,
                            whole: exitValueSensitive,
                            // Full-display audit: device
                            // names wrap, never ellipsise.
                            textAlign: TextAlign.end,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              MaskedText(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: alarming
                      ? tailscalePhaseColor(context, TailscalePhase.needsLogin)
                      : zodiacSubtitleColor(
                          Theme.of(context).colorScheme,
                          context.zodiac?.variant,
                        ),
                  height: 1.35,
                ),
              ),
              if (showGrantAction) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      AppHaptics.press();
                      onGrantAction();
                    },
                    icon: const Icon(Icons.copy_outlined, size: 16),
                    label: Text(l10n.tailscaleExitGrantGuideAction),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
