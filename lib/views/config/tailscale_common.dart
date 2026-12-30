import 'dart:async';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/setting.dart';
import 'package:angelamihomo/common/foreground_gate.dart';
import 'package:angelamihomo/enum/enum.dart';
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

/// The Tailscale nine-dot mark, drawn as a vector in the
/// official form (3x3 dots fading along the diagonal) rather
/// than shipping their asset file (user ruling 2026-12-17:
/// Tailscale 直接用它自己的标). [color] carries the phase:
/// muted when off, amber when login is needed, the theme
/// primary / green when connected.
class TailscaleMarkIcon extends StatelessWidget {
  final double size;
  final Color color;

  const TailscaleMarkIcon({super.key, this.size = 20, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TailscaleMarkPainter(color)),
    );
  }
}

class _TailscaleMarkPainter extends CustomPainter {
  final Color color;

  const _TailscaleMarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    // Dot centres on a 3x3 grid; alpha fades from the
    // top-left corner to the bottom-right, the mark's
    // signature diagonal.
    const alphas = [
      [1.0, 0.72, 0.45],
      [0.72, 0.45, 0.28],
      [0.45, 0.28, 0.16],
    ];
    final step = size.width / 3;
    final radius = step * 0.34;
    final paint = Paint()..style = PaintingStyle.fill;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        paint.color = color.withValues(alpha: alphas[row][col]);
        canvas.drawCircle(
          Offset(step * (col + 0.5), step * (row + 0.5)),
          radius,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TailscaleMarkPainter oldDelegate) =>
      oldDelegate.color != color;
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
    tailscaleRegisterPrivacyLiterals(status);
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

/// Feed every tailnet identifier a status read carries into
/// the privacy registry, so status copy that embeds a device
/// name or MagicDNS domain in a sentence masks too — the
/// whole-value rows mask on their own, but sentences cannot.
/// Called on every status read, before the page rebuilds.
void tailscaleRegisterPrivacyLiterals(TailscaleStatus status) {
  PrivacyMask.registerExtra([
    status.account,
    status.selfName,
    status.selfDnsName,
    status.magicDnsSuffix,
    status.currentExitNode,
    status.frontProxy,
    ...status.exitNodes,
    ...status.selfIps,
    for (final peer in status.peers) ...[
      peer.name,
      peer.dnsName,
      peer.displayName,
      ...peer.ips,
      ...peer.primaryRoutes,
    ],
  ]);
}

/// Copy a tailnet value. Privacy mode copies the mask glyph
/// and says so — never the plain device name, address or
/// login link (combined14 batch H ruling).
Future<void> tailscaleCopyValue(String value) async {
  if (value.isEmpty) return;
  await Clipboard.setData(ClipboardData(text: PrivacyMask.copyValue(value)));
  globalState.showNotifier(
    PrivacyMask.enabled.value
        ? appLocalizations.privacyCopyMasked
        : appLocalizations.copiedToClipboard,
  );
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
      // Visibility gate (c24 optimize): this subtitle lives
      // on the tools page, which stays mounted off-screen;
      // polling from every other page was invisible work.
      if (!foregroundWorkAllowed(
        lifecycleState: WidgetsBinding.instance.lifecycleState,
        backgroundMode: globalState.backgroundMode.value,
      )) {
        return;
      }
      if (!mounted || _checking) return;
      if (ref.read(currentPageLabelProvider) != PageLabel.tools) return;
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
    // Only the phase word paints from this read; an
    // unchanged kind rebuilds nothing.
    if (mounted && status.kind != _status?.kind) {
      setState(() => _status = status);
    } else {
      _status = status;
    }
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
/// enough for the title row — hub icon + phase dot + phase
/// word + switch. The switch alone toggles (turning off
/// asks, like the settings page); tapping the icon or the
/// phase word opens the Tailscale page via [onOpen] (user
/// ruling 2026-12-16: 这个点击字符可以跳转 — long-press
/// there opens it too). The dot carries the phase colour:
/// connected
/// green, connecting / needs-login amber, failed red, off
/// muted. While enabled the status is re-read every three
/// seconds — the settings page's own cadence, connected
/// included — so a dropped connection shows here too, not
/// just a stale green.
class TailscaleHomeSwitch extends ConsumerStatefulWidget {
  final VoidCallback onOpen;

  /// combined52: the launch-card row form. When [unit]
  /// is set the switch renders as a full-width row —
  /// the Tailscale mark (带标, user ruling), name and
  /// phase word at the left, the switch at the right —
  /// sized in the home panel's design units times
  /// [unit], so it stands in the same type scale as
  /// the VPN / system-proxy rows beside it. Null keeps
  /// the retired header form for any other seat.
  final double? unit;
  final double labelDesign;

  const TailscaleHomeSwitch({
    super.key,
    required this.onOpen,
    this.unit,
    this.labelDesign = 17,
  });

  @override
  ConsumerState<TailscaleHomeSwitch> createState() =>
      _TailscaleHomeSwitchState();
}

class _TailscaleHomeSwitchState extends ConsumerState<TailscaleHomeSwitch> {
  TailscaleStatus? _status;
  String? _statusProfileId;
  var _checking = false;
  var _busy = false;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 3), (_) {
      // Visibility gate (c24 optimize): the home header
      // stays mounted under every other page; its 3 s status
      // poll only runs while the dashboard is in front.
      if (!foregroundWorkAllowed(
        lifecycleState: WidgetsBinding.instance.lifecycleState,
        backgroundMode: globalState.backgroundMode.value,
      )) {
        return;
      }
      if (!mounted || _checking) return;
      if (ref.read(currentPageLabelProvider) != PageLabel.dashboard) {
        return;
      }
      if (!tailscaleCurrentProps(ref).enabled) return;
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
    final profileId = ref.read(currentProfileIdProvider);
    final status = await tailscaleFetchStatus(enabled: true);
    _checking = false;
    // A profile switch mid-read makes the result the
    // old profile's; drop it and let the next poll
    // read the new profile's own status.
    if (mounted && ref.read(currentProfileIdProvider) == profileId) {
      // The header paints only the phase; traffic counters
      // moving under a steady kind rebuild nothing.
      if (status.kind == _status?.kind && _statusProfileId == profileId) {
        _status = status;
      } else {
        setState(() {
          _status = status;
          _statusProfileId = profileId;
        });
      }
    }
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
    setState(() => _busy = true);
    final props = tailscaleCurrentProps(ref);
    final error = await tailscaleCommitProps(ref, props.copyWith(enabled: on));
    if (mounted) setState(() => _busy = false);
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
    final profileId = ref.watch(currentProfileIdProvider);
    final props = tailscalePropsForProfile(
      ref.watch(appSettingProvider),
      profileId,
    );
    // The status on hand belongs to another profile:
    // never show it under this profile's switch.
    final status = _statusProfileId == profileId ? _status : null;
    if (props.enabled && status == null && !_checking) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_check());
      });
    }
    final phase = tailscalePhase(
      enabled: props.enabled,
      coreRunning: ref.watch(runTimeProvider) != null,
      kind: status?.kind,
    );
    final scheme = Theme.of(context).colorScheme;
    final unit = widget.unit;
    if (unit != null) {
      final label = widget.labelDesign;
      final phaseColor = switch (phase) {
        TailscalePhase.connected => const Color(0xFF3E9B4F),
        TailscalePhase.connecting ||
        TailscalePhase.needsLogin ||
        TailscalePhase.needsApproval ||
        TailscalePhase.idle => const Color(0xFFE0A100),
        TailscalePhase.failed => scheme.error,
        TailscalePhase.off => scheme.onSurface.withValues(alpha: 0.55),
      };
      // The launch-card seat has no Material ancestor
      // (the header form rode the app bar's); the
      // switch needs one for its ink.
      return Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: appLocalizations.tailscale,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onOpen,
                  onLongPress: widget.onOpen,
                  child: Row(
                    children: [
                      TailscaleMarkIcon(
                        size: label * 1.15 * unit,
                        color: phaseColor,
                      ),
                      SizedBox(width: label * 0.5 * unit),
                      Flexible(
                        child: Text(
                          appLocalizations.tailscale,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontSize: label * unit,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ),
                      SizedBox(width: label * 0.6 * unit),
                      Flexible(
                        child: Text(
                          tailscalePhaseText(phase),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: TextStyle(
                            fontSize: label * 0.82 * unit,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: phaseColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Fixed layout seat: the switch's intrinsic
            // width is theme-driven and must never size
            // the row (it overflowed the launch card by
            // five figures under a bare test theme).
            SizedBox(
              width: (label > 25 ? 118 : 54) * unit,
              height: (label > 25 ? 62 : 36) * unit,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Transform.scale(
                  scale: unit * (label > 25 ? 2.3 : 0.95),
                  alignment: Alignment.centerRight,
                  child: CommonSwitch(
                    value: props.enabled,
                    onChanged: _busy ? null : (on) => unawaited(_toggle(on)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final dotColor = switch (phase) {
      TailscalePhase.connected => const Color(0xFF3E9B4F),
      TailscalePhase.connecting ||
      TailscalePhase.needsLogin ||
      TailscalePhase.needsApproval ||
      TailscalePhase.idle => const Color(0xFFE0A100),
      TailscalePhase.failed => scheme.error,
      // Off reads white (user ruling 2026-12-17):
      // the outline grey was nearly invisible on the
      // dark homepage. Other phases keep their colours.
      TailscalePhase.off => const Color(0xFFFFFFFF),
    };
    // Narrow eyebrow (2026-12-24 device report): on a
    // 360dp phone the title, PRE badge and this switch
    // crowded each other. The compact form trims the
    // doorway padding, the icon gap and the switch
    // scale only — name, phase word, tap doorway and
    // toggle all stay exactly as they are.
    final compact = MediaQuery.sizeOf(context).width < 400;
    // The two stacked 12.5 lines outgrow the 52dp
    // eyebrow bar under an enlarged font (scaler 1.3:
    // 37.4 of text + 20 of padding); trim the doorway
    // padding then so the column never overflows it.
    final doorwayVerticalPadding =
        compact || MediaQuery.textScalerOf(context).scale(1) > 1.15
        ? 4.0
        : 10.0;
    return Tooltip(
      message: '${appLocalizations.tailscale}: ${tailscalePhaseText(phase)}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon + phase word are the doorway to the
          // Tailscale page; the switch beside them
          // only ever toggles.
          Semantics(
            button: true,
            label: appLocalizations.tailscale,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onOpen,
              onLongPress: widget.onOpen,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 2 : 4,
                  vertical: doorwayVerticalPadding,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        TailscaleMarkIcon(size: 20, color: dotColor),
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
                                color: Theme.of(
                                  context,
                                ).scaffoldBackgroundColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(width: compact ? 4 : 6),
                    // Name over phase word (2026-12-20):
                    // the bare phase word beside an
                    // unlabelled switch was mistaken for
                    // the core start switch once the home
                    // page had scrolled the start card
                    // out of sight. Stacking the name
                    // keeps the header nearly as narrow
                    // as before on small screens.
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appLocalizations.tailscale,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: dotColor,
                          ),
                        ),
                        Text(
                          tailscalePhaseText(phase),
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.15,
                            fontWeight: FontWeight.w600,
                            color: dotColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Transform.scale(
            scale: compact ? 0.72 : 0.8,
            child: CommonSwitch(
              value: props.enabled,
              onChanged: _busy ? null : (on) => unawaited(_toggle(on)),
            ),
          ),
        ],
      ),
    );
  }
}
