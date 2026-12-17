import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/common.dart' show redactSensitiveText;
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared pieces of the two-layer Tailscale surface: the
/// settings page (tailscale.dart) and the status detail page
/// (tailscale_status.dart) both read phase, persist settings
/// and re-apply the profile the same way.

String tailscalePhaseText(TailscalePhase phase) {
  final l10n = appLocalizations;
  return switch (phase) {
    TailscalePhase.off => l10n.tailscaleStatusOff,
    TailscalePhase.idle => l10n.tailscalePhaseIdle,
    TailscalePhase.connecting => l10n.tailscaleStatusConnecting,
    TailscalePhase.needsLogin => l10n.tailscalePhaseNeedsLogin,
    TailscalePhase.needsApproval => l10n.tailscalePhaseNeedsApproval,
    TailscalePhase.connected => l10n.tailscaleStatusConnected,
    TailscalePhase.failed => l10n.tailscalePhaseFailed,
  };
}

/// needsLogin / needsApproval read yellow, failed red; the
/// rest keep the default text colour.
Color? tailscalePhaseColor(BuildContext context, TailscalePhase phase) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (phase) {
    TailscalePhase.needsLogin || TailscalePhase.needsApproval =>
      dark ? const Color(0xFFFFD9A8) : const Color(0xFF9A6200),
    TailscalePhase.failed => Theme.of(context).colorScheme.error,
    _ => null,
  };
}

TailscaleProps tailscaleCurrentProps(WidgetRef ref) => tailscalePropsForProfile(
  ref.read(appSettingProvider),
  ref.read(currentProfileIdProvider),
);

bool tailscaleCoreRunning(WidgetRef ref) => ref.read(runTimeProvider) != null;

/// Persist + re-apply the profile so the core rebuilds with
/// (or without) the tailscale outbound. Returns the apply
/// error text, or null on success. A failed apply keeps the
/// saved choice and says so, like the system-explicit
/// switches.
Future<String?> tailscaleCommitProps(WidgetRef ref, TailscaleProps next) async {
  final profileId = ref.read(currentProfileIdProvider);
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
    return appLocalizations.tailscaleApplyFailed(redactSensitiveText('$error'));
  }
  return null;
}

/// Read the live status. Enabled but no outbound running can
/// mean the toggle's apply landed before the proxy (re)started
/// or a core restart dropped the setup; with
/// [reapplyIfNotRunning] the profile is re-applied once and
/// asked again — refresh must be able to heal, not just
/// re-read. A failed call reads as unreachable, never throws.
Future<TailscaleStatus> tailscaleFetchStatus({
  bool reapplyIfNotRunning = false,
  bool enabled = false,
}) async {
  try {
    var status = TailscaleStatus.fromCoreJson(
      await clashCore.getTailscaleStatus(),
    );
    if (reapplyIfNotRunning &&
        status.kind == TailscaleStatusKind.notRunning &&
        enabled) {
      await globalState.appController.applyProfileChecked();
      status = TailscaleStatus.fromCoreJson(
        await clashCore.getTailscaleStatus(),
      );
    }
    return status;
  } on Object {
    return const TailscaleStatus(kind: TailscaleStatusKind.unreachable);
  }
}

/// Whether changing a parameter needs the reconnect confirm:
/// the entry is up (or on its way up), so the change is not
/// silent. Off / idle changes apply on next start, no dialog.
bool tailscalePhaseNeedsChangeConfirm(TailscalePhase phase) =>
    phase == TailscalePhase.connecting ||
    phase == TailscalePhase.needsLogin ||
    phase == TailscalePhase.needsApproval ||
    phase == TailscalePhase.connected ||
    phase == TailscalePhase.failed;

/// Confirm a parameter change while running. Identity fields
/// (hostname, control server, auth key, ephemeral) also force
/// a fresh sign-in, and the dialog says so.
Future<bool> tailscaleConfirmChange({required bool identity}) async {
  final l10n = appLocalizations;
  final res = await globalState.showMessage(
    title: l10n.tailscaleChangeReconnectTitle,
    message: TextSpan(
      text: identity
          ? l10n.tailscaleChangeRelogin
          : l10n.tailscaleChangeReconnect,
    ),
  );
  return res == true;
}

Future<void> tailscaleCopyValue(String value) async {
  if (value.isEmpty) return;
  await Clipboard.setData(ClipboardData(text: value));
  globalState.showNotifier(appLocalizations.copiedToClipboard);
}

/// Config-page entry subtitle: the current phase, so the
/// state is visible without opening the page. Off keeps the
/// plain description. Polls while enabled and not connected,
/// like the settings page, so browser login flips it live.
class TailscaleEntrySubtitle extends ConsumerStatefulWidget {
  const TailscaleEntrySubtitle({super.key});

  @override
  ConsumerState<TailscaleEntrySubtitle> createState() =>
      _TailscaleEntrySubtitleState();
}

class _TailscaleEntrySubtitleState
    extends ConsumerState<TailscaleEntrySubtitle> {
  TailscaleStatus? _status;
  var _checking = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _checking) return;
      if (!tailscaleCurrentProps(ref).enabled) return;
      if (_status?.kind == TailscaleStatusKind.connected) return;
      unawaited(_check());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    final status = await tailscaleFetchStatus(enabled: true);
    _checking = false;
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      ref.watch(currentProfileIdProvider),
    );
    if (!props.enabled) {
      return Text(appLocalizations.tailscaleDesc);
    }
    if (_status == null && !_checking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_check());
      });
    }
    final phase = tailscalePhase(
      enabled: true,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: _status?.kind,
    );
    return Text(
      tailscalePhaseText(phase),
      style: TextStyle(color: tailscalePhaseColor(context, phase)),
    );
  }
}

/// Homepage header switch (user ruling 2026-12-16): the same
/// per-profile enabled state the settings page owns, compact
/// enough for the title row — hub icon + phase dot + switch.
/// Tap toggles (turning off asks, like the settings page);
/// long-press opens the Tailscale page via [onOpen]. The dot
/// carries the phase colour: connected green, connecting /
/// needs-login amber, failed red, off muted.
class TailscaleHomeSwitch extends ConsumerStatefulWidget {
  final VoidCallback onOpen;

  const TailscaleHomeSwitch({super.key, required this.onOpen});

  @override
  ConsumerState<TailscaleHomeSwitch> createState() =>
      _TailscaleHomeSwitchState();
}

class _TailscaleHomeSwitchState extends ConsumerState<TailscaleHomeSwitch> {
  TailscaleStatus? _status;
  var _checking = false;
  var _busy = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || _checking) return;
      if (!tailscaleCurrentProps(ref).enabled) return;
      if (_status?.kind == TailscaleStatusKind.connected) return;
      unawaited(_check());
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    final status = await tailscaleFetchStatus(enabled: true);
    _checking = false;
    if (mounted) setState(() => _status = status);
  }

  Future<void> _toggle(bool on) async {
    if (_busy) return;
    if (!on) {
      final l10n = appLocalizations;
      final res = await globalState.showMessage(
        title: l10n.tailscaleDisableConfirmTitle,
        message: TextSpan(text: l10n.tailscaleDisableConfirm),
      );
      if (res != true || !mounted) return;
    }
    _busy = true;
    final props = tailscaleCurrentProps(ref);
    final error = await tailscaleCommitProps(
      ref,
      props.copyWith(enabled: on),
    );
    _busy = false;
    if (!mounted) return;
    if (error != null) {
      globalState.showNotifier(error);
      return;
    }
    if (on) {
      unawaited(_check());
    } else {
      setState(() => _status = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!tailscaleEntrySupported) return const SizedBox.shrink();
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      ref.watch(currentProfileIdProvider),
    );
    if (props.enabled && _status == null && !_checking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_check());
      });
    }
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: _status?.kind,
    );
    final scheme = Theme.of(context).colorScheme;
    final dotColor = switch (phase) {
      TailscalePhase.connected => const Color(0xFF3E9B4F),
      TailscalePhase.connecting ||
      TailscalePhase.needsLogin ||
      TailscalePhase.needsApproval ||
      TailscalePhase.idle => const Color(0xFFE0A100),
      TailscalePhase.failed => scheme.error,
      TailscalePhase.off => scheme.outline,
    };
    return Tooltip(
      message:
          '${appLocalizations.tailscale}: ${tailscalePhaseText(phase)}',
      child: GestureDetector(
        onLongPress: widget.onOpen,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.hub_outlined,
                  size: 20,
                  color: props.enabled ? scheme.primary : scheme.outline,
                ),
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Transform.scale(
              scale: 0.8,
              child: Switch(
                value: props.enabled,
                onChanged: _busy ? null : (on) => unawaited(_toggle(on)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
