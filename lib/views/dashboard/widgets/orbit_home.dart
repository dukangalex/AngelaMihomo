import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'node_status_light.dart';
import 'profile_info.dart';
import 'quick_options.dart';

/// T334 batch 2: the star-rail home hero that heads the dashboard:
/// a multi-ring orbit whose core is the connection switch, ring
/// dots carrying the real exit / chain state, and the status
/// pills (run state; mode + live delay — the delay's single
/// presentation in the app).
///
/// Nothing here owns business logic: the core's tap and long-press
/// run the start button's exact calls (appController.updateStatus /
/// restartCore over the same selector providers) — the hero is a
/// relocation of the dashboard's existing capabilities, never a
/// second implementation of them.
///
/// T345 (hero integration): the orbit's three rings each carry
/// data — the outer ring is the subscription's used-quota arc
/// (same ProfileUsage source and #299 warning thresholds as the
/// subscription bar), the middle ring carries the live up/down
/// rates as opposed arcs off the same traffics stream the speed
/// tile read, and the inner ring carries the exit / chain dots
/// (the current node's state). Below the orbit, a console strip
/// presents the current node (tap: the existing group sheet),
/// the subscription remaining (days + bytes, same presentation
/// helper as the retired tile), the live speed readout (tap: the
/// speed-test page) and the VPN/TUN + system-proxy switches on
/// their original provider paths. The orbit shrinks so the whole
/// hero keeps its previous height. Every one of these data items
/// lives exactly here on this page (T351): the grid tiles that
/// used to present them are retired, their functions reproduced
/// above, nothing of theirs left behind.
///
/// T353 (readability): a true linear proportion was not enough
/// for the rings to read as instruments on a real device — the
/// outer ring is now a gauge (dark track, bright arc, head dot,
/// still the true ratio), the middle ring's rate scale is
/// logarithmic so KB/s traffic sweeps a visible arc, and the
/// inner exit dot is filled in its delay-tier colour while the
/// chain hop is a hollow ring, so the two hops differ in shape
/// as well as colour.
/// T357: the hero's clean field. The shared ZodiacBackdrop
/// paints its asterism field across the top of every page, and
/// the hero sits right in it — on a real phone the Sagittarius
/// lines crossed the three rings and the constellation's stars
/// dotted the whole hero area. The user ordered the
/// constellation graphics out of the hero: stars, asterism
/// lines and any guardian-figure element.
///
/// The hero therefore paints the backdrop's own base layers
/// over itself — the variant's background and glow spots, the
/// first two layers of the backdrop field and nothing else —
/// so the asterism, the guardian figure and the plate never
/// show through the hero, while the page outside it keeps them
/// untouched (the bottom-right watermark and name plate are
/// not in this widget's reach at all). The shared backdrop's
/// art and parameters are not modified.
///
/// Alignment: the field is laid out at full page size,
/// translated by the hero's measured page offset and clipped
/// to the hero's bounds, so the background gradient and the
/// glows land exactly where the page itself paints them — no
/// seam at the hero's edge. The offset is re-measured every
/// frame while the hero is mounted (it moves with the
/// dashboard's scroll); the field is opaque at any offset, so
/// even a one-frame-old alignment can never let the
/// constellation leak through — at worst the near-flat
/// gradient is a frame behind during a fast scroll.
class HeroCleanField extends StatefulWidget {
  const HeroCleanField({super.key});

  @override
  State<HeroCleanField> createState() => _HeroCleanFieldState();
}

class _HeroCleanFieldState extends State<HeroCleanField> {
  final _anchorKey = GlobalKey();
  Offset _pageOffset = Offset.zero;
  bool _tracking = false;

  @override
  void initState() {
    super.initState();
    _track();
  }

  void _track() {
    if (_tracking) return;
    _tracking = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tracking = false;
      if (!mounted) return;
      final box = _anchorKey.currentContext?.findRenderObject() as RenderBox?;
      if (box != null && box.hasSize) {
        final offset = box.localToGlobal(Offset.zero);
        if (offset != _pageOffset) {
          setState(() => _pageOffset = offset);
        }
      }
      _track();
    });
  }

  @override
  Widget build(BuildContext context) {
    final zodiac = context.zodiac;
    if (zodiac == null) return const SizedBox.expand();
    final variant = zodiac.variant;
    final background = variant.background;
    final pageSize = MediaQuery.sizeOf(context);
    final isLight = Theme.of(context).brightness == Brightness.light;
    return SizedBox.expand(
      key: _anchorKey,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: pageSize.width,
          maxWidth: pageSize.width,
          minHeight: pageSize.height,
          maxHeight: pageSize.height,
          child: Transform.translate(
            offset: -_pageOffset,
            child: SizedBox(
              width: pageSize.width,
              height: pageSize.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: background.isGradient
                          ? null
                          : variant.backgroundBase,
                      gradient: background.isGradient
                          ? background.gradient
                          : null,
                    ),
                  ),
                  // The backdrop's glow spots, same rule as the
                  // backdrop itself (T339): light fields skip
                  // the top-right spot.
                  for (final spot in variant.glows)
                    if (!(isLight && spot.pos == ZodiacGlowPos.topRight))
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: spot.pos == ZodiacGlowPos.topRight
                                  ? const Alignment(0.85, -0.85)
                                  : const Alignment(-0.9, 0.1),
                              radius: 0.9,
                              colors: [
                                spot.color,
                                spot.color.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OrbitHomeHero extends StatelessWidget {
  const OrbitHomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    // T357: the clean field masks the shared backdrop's
    // constellation graphics out of the hero's bounds; the
    // hero's own content is unchanged.
    return const Stack(
      children: [
        Positioned.fill(child: HeroCleanField()),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_StatusPills(), SizedBox(height: 8), _OrbitCore()],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Status pills: run state on the left, mode + live delay on the right.
// ---------------------------------------------------------------------------

class _StatusPills extends ConsumerWidget {
  const _StatusPills();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final state = ref.watch(startButtonSelectorStateProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isStart = ref.watch(runTimeProvider.select((time) => time != null));
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final groupName = mode == Mode.direct
        ? null
        : ref.watch(currentMainGroupNameProvider);
    final delay = groupName == null
        ? null
        : ref.watch(getDelayProvider(proxyName: groupName));

    final (dotColor, stateText) = isSmartStopped
        ? (colorScheme.outline, appLocalizations.coreSuspended)
        : state.isInit && !state.hasProfile
        ? (colorScheme.outline, appLocalizations.checkOrAddProfile)
        : isStart
        ? (
            tokens?.secondary ?? colorScheme.primary,
            appLocalizations.coreConnected,
          )
        : (colorScheme.outline, appLocalizations.serviceReady);

    return Row(
      children: [
        _Pill(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: dotColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                stateText,
                style: context.textTheme.labelSmall?.copyWith(
                  color: tokens?.textPrimary ?? colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        _Pill(
          onTap: () => showOutboundModeSheet(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                switch (mode) {
                  Mode.rule => Icons.alt_route_rounded,
                  Mode.global => Icons.language_rounded,
                  Mode.direct => Icons.east_rounded,
                },
                size: 14,
                color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                Intl.message(mode.name),
                style: context.textTheme.labelSmall?.copyWith(
                  color: tokens?.textPrimary ?? colorScheme.onSurface,
                ),
              ),
              if (delay != null && delay > 0) ...[
                const SizedBox(width: 6),
                Text(
                  '$delay ms',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: tokens?.secondary ?? colorScheme.primary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _Pill({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final decoration = BoxDecoration(
      color: (tokens?.surface ?? context.colorScheme.surfaceContainerHigh)
          .withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(StarRailRadius.pill),
      border: Border.all(
        color: (tokens?.glowLine ?? Colors.white).withValues(alpha: 0.14),
      ),
    );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: child,
    );
    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: padded);
    }
    return DecoratedBox(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(StarRailRadius.pill),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: padded),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The orbit: rings + dots painted, the core is the connection switch.
// ---------------------------------------------------------------------------

/// Ring radii as fractions of the orbit's half-size, outermost first.
const orbitRingFractions = [0.97, 0.80, 0.63];

/// Radius of the tappable core, as a fraction of the half-size.
const orbitCoreFraction = 0.46;

/// Where a dot sits on its ring: [angle] in radians, standard
/// canvas orientation (0 = east, positive angles clockwise).
Offset orbitDotOffset(Size size, double radiusFraction, double angle) {
  final center = Offset(size.width / 2, size.height / 2);
  final radius = math.min(size.width, size.height) / 2 * radiusFraction;
  return center + Offset(math.cos(angle), math.sin(angle)) * radius;
}

/// The exit dot starts at the top of the inner ring and travels
/// with the rotation phase (T345: the inner ring is the node /
/// delay ring; the outer and middle rings carry arcs now).
double orbitExitAngle(double phase) => -math.pi / 2 + phase * 2 * math.pi;

/// The chain dot rides the inner ring beside the exit dot,
/// offset so the two hops never overlap at phase 0.
double orbitChainAngle(double phase) => math.pi * 0.78 + phase * 2 * math.pi;

/// Full-scale rate for the middle ring's speed arcs: 100 MB/s
/// in bytes per second (T353). The mapping is logarithmic over
/// the decades from [orbitSpeedLogFloorBytes] to this ceiling —
/// a linear gauge left KB/s rates at a zero-length arc, which
/// read as no function at all on a real device; on the log
/// scale 5 KB/s already sweeps ~14% of the ring and 50 MB/s
/// ~94%, while the fraction stays an honest gauge of the rate
/// against the broadband ceiling, not a history chart.
const orbitSpeedFullScaleBytes = 100000000;

/// Bottom of the middle ring's log scale: 1 KB/s in bytes per
/// second. Rates at or below it paint no arc — a sub-KB/s
/// trickle reads as idle.
const orbitSpeedLogFloorBytes = 1000;

/// Fraction of the middle ring a byte rate fills (T345, log
/// scale since T353).
double orbitSpeedFraction(num bytesPerSecond) {
  if (bytesPerSecond <= orbitSpeedLogFloorBytes) return 0;
  final decades =
      math.log(orbitSpeedFullScaleBytes / orbitSpeedLogFloorBytes) /
      math.ln10;
  final filled =
      math.log(bytesPerSecond / orbitSpeedLogFloorBytes) / math.ln10;
  return (filled / decades).clamp(0.0, 1.0).toDouble();
}

/// Delay colour tiers for the inner ring's exit dot (T353):
/// under 100 ms green, 100–300 ms amber, over 300 ms red —
/// the same amber/red the subscription warning levels use.
/// An unknown or untested delay keeps [fallback], the ring's
/// neutral tone: no measurement, no verdict colour.
Color orbitDelayColor(int? delayMs, Color fallback) {
  if (delayMs == null || delayMs <= 0) return fallback;
  if (delayMs < 100) return const Color(0xFF22C55E);
  if (delayMs <= 300) return const Color(0xFFF59E0B);
  return const Color(0xFFE11D48);
}

/// Sweep (radians, clockwise from the top) of the outer ring's
/// subscription arc for a used ratio (T345).
double orbitSubscriptionSweep(double usedRatio) =>
    usedRatio.clamp(0.0, 1.0).toDouble() * 2 * math.pi;

class OrbitPainter extends CustomPainter {
  final double phase;
  final bool active;
  final bool hasChain;

  /// Used-quota ratio of the current subscription, drawn as an
  /// arc on the outer ring; null paints no arc (no profile, or
  /// an unlimited plan with no ratio to draw).
  final double? subscriptionUsed;
  final Color subscriptionColor;

  /// Live rate fractions for the middle ring's opposed arcs,
  /// already mapped through [orbitSpeedFraction].
  final double upFraction;
  final double downFraction;

  /// Colour of the inner ring's exit dot, resolved through
  /// [orbitDelayColor] — the delay tier of the current node,
  /// or the neutral tone while no delay is known.
  final Color exitColor;

  final Color glowLine;
  final Color primary;
  final Color secondary;

  const OrbitPainter({
    required this.phase,
    required this.active,
    required this.hasChain,
    required this.subscriptionUsed,
    required this.subscriptionColor,
    required this.upFraction,
    required this.downFraction,
    required this.exitColor,
    required this.glowLine,
    required this.primary,
    required this.secondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final half = math.min(size.width, size.height) / 2;

    // Soft lit field behind the core while traffic flows.
    if (active) {
      canvas.drawCircle(
        center,
        half * orbitCoreFraction * 1.25,
        Paint()..color = secondary.withValues(alpha: 0.07),
      );
    }

    // T353: the outer ring is a gauge — a dark track band the
    // bright subscription arc rides in, so even a sliver of arc
    // reads against its track at a glance. The middle and inner
    // rings keep their plain hairlines.
    const ringAlphas = [0.16, 0.26, 0.38];
    for (final (index, fraction) in orbitRingFractions.indexed) {
      canvas.drawCircle(
        center,
        half * fraction,
        Paint()
          ..color = glowLine.withValues(
            alpha: active ? ringAlphas[index] : 0.10,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = index == 0 ? 3.2 : 1.4,
      );
    }

    // Instrument ticks on the outer ring (no numerals — the ring
    // is a state carrier, not a dial to read). Kept faint since
    // T353: the gauge arc must read before the decoration does.
    final tickPaint = Paint()
      ..color = glowLine.withValues(alpha: active ? 0.18 : 0.10)
      ..strokeWidth = 1.2;
    for (var i = 0; i < 24; i++) {
      final angle = i * math.pi / 12;
      final outer = orbitDotOffset(size, orbitRingFractions[0], angle);
      final inner = orbitDotOffset(
        size,
        orbitRingFractions[0] - (i % 6 == 0 ? 0.055 : 0.03),
        angle,
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    void arc(
      double ringFraction,
      double sweep,
      Color color, {
      double width = 3,
    }) {
      if (sweep == 0) return;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: half * ringFraction),
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..color = color.withValues(alpha: active ? 0.95 : 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    // Outer ring: the subscription's used quota, clockwise from
    // the top. It is drawn at rest too — the quota is a fact
    // about the plan, not about the running core. T353: the arc
    // runs a touch proud of its track and carries a head dot at
    // its end, so a few-percent reading still lands as a mark
    // on the gauge instead of vanishing into the ring. The
    // proportion itself stays the true used ratio.
    final used = subscriptionUsed;
    if (used != null) {
      final sweep = orbitSubscriptionSweep(used);
      arc(orbitRingFractions[0], sweep, subscriptionColor, width: 3.4);
      if (sweep > 0) {
        final head = orbitDotOffset(
          size,
          orbitRingFractions[0],
          -math.pi / 2 + sweep,
        );
        canvas.drawCircle(
          head,
          3.4,
          Paint()
            ..color = subscriptionColor.withValues(
              alpha: active ? 1 : 0.85,
            ),
        );
      }
    }

    // Middle ring: the live rates as opposed arcs — download
    // clockwise (secondary), upload counter-clockwise (primary).
    // Rates exist only while the core runs.
    if (active) {
      arc(orbitRingFractions[1], downFraction * 2 * math.pi, secondary);
      arc(orbitRingFractions[1], -upFraction * 2 * math.pi, primary);
    }

    // Inner ring dots (T353): the exit is a filled dot in its
    // delay-tier colour; the chain hop is a hollow ring in the
    // primary tone — shape, not just colour, tells the two
    // apart, and the exit's colour is a reading, not decoration.
    void exitDot(double fraction, double angle, Color color) {
      final offset = orbitDotOffset(size, fraction, angle);
      if (active) {
        canvas.drawCircle(
          offset,
          9,
          Paint()..color = color.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(
        offset,
        4.4,
        Paint()..color = color.withValues(alpha: active ? 1 : 0.35),
      );
    }

    void chainDot(double fraction, double angle, Color color) {
      final offset = orbitDotOffset(size, fraction, angle);
      if (active) {
        canvas.drawCircle(
          offset,
          6.5,
          Paint()..color = color.withValues(alpha: 0.18),
        );
      }
      canvas.drawCircle(
        offset,
        3.8,
        Paint()
          ..color = color.withValues(alpha: active ? 1 : 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    // Inner ring: the node dots — exit, and the chain hop when
    // the current profile runs one.
    exitDot(orbitRingFractions[2], orbitExitAngle(phase), exitColor);
    if (hasChain) {
      chainDot(orbitRingFractions[2], orbitChainAngle(phase), primary);
    }
  }

  @override
  bool shouldRepaint(OrbitPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.active != active ||
      oldDelegate.hasChain != hasChain ||
      oldDelegate.subscriptionUsed != subscriptionUsed ||
      oldDelegate.subscriptionColor != subscriptionColor ||
      oldDelegate.upFraction != upFraction ||
      oldDelegate.downFraction != downFraction ||
      oldDelegate.exitColor != exitColor ||
      oldDelegate.glowLine != glowLine ||
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary;
}

class _OrbitRings extends StatefulWidget {
  final bool rotating;
  final bool active;
  final bool hasChain;
  final double? subscriptionUsed;
  final Color subscriptionColor;
  final double upFraction;
  final double downFraction;
  final Color exitColor;
  final StarRailTokens tokens;

  const _OrbitRings({
    required this.rotating,
    required this.active,
    required this.hasChain,
    required this.subscriptionUsed,
    required this.subscriptionColor,
    required this.upFraction,
    required this.downFraction,
    required this.exitColor,
    required this.tokens,
  });

  @override
  State<_OrbitRings> createState() => _OrbitRingsState();
}

class _OrbitRingsState extends State<_OrbitRings>
    with SingleTickerProviderStateMixin {
  // One revolution per 90 s: the slowest motion that still reads
  // as an orbit. The controller is the hero's only continuous
  // animation; it runs solely while connected, on-screen
  // (TickerMode) and allowed by the system reduce-motion setting —
  // in every other state the painter is fully static.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  );

  @override
  void initState() {
    super.initState();
    if (widget.rotating) _controller.repeat();
  }

  @override
  void didUpdateWidget(_OrbitRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rotating == oldWidget.rotating) return;
    if (widget.rotating) {
      _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, _) => CustomPaint(
          painter: OrbitPainter(
            phase: _controller.value,
            active: widget.active,
            hasChain: widget.hasChain,
            subscriptionUsed: widget.subscriptionUsed,
            subscriptionColor: widget.subscriptionColor,
            upFraction: widget.upFraction,
            downFraction: widget.downFraction,
            exitColor: widget.exitColor,
            glowLine: widget.tokens.glowLine,
            primary: widget.tokens.primary,
            secondary: widget.tokens.secondary,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _OrbitCore extends ConsumerStatefulWidget {
  const _OrbitCore();

  @override
  ConsumerState<_OrbitCore> createState() => _OrbitCoreState();
}

class _OrbitCoreState extends ConsumerState<_OrbitCore> {
  // The start button's exact interaction state pattern: presses are
  // locked while a toggle is in flight and the core shows the
  // optimistic state until the real provider lands.
  bool _isDisabled = false;
  bool? _optimisticStart;

  void _handleStart() async {
    if (_isDisabled) return;
    final newState =
        ref.read(isSmartStoppedProvider) || ref.read(runTimeProvider) == null;
    setState(() {
      _isDisabled = true;
      _optimisticStart = newState;
    });
    try {
      await globalState.appController.updateStatus(newState);
    } catch (e) {
      commonPrint.error('updateStatus failed: $e');
      globalState.showNotifier(serviceToggleFailureNotice(e));
    } finally {
      if (mounted) {
        setState(() {
          _isDisabled = false;
          _optimisticStart = null;
        });
      }
    }
  }

  Future<void> _handleLongPress() async {
    final isStart = ref.read(runTimeProvider) != null;
    if (!isStart) return;
    final result = await globalState.showMessage(
      title: appLocalizations.restartCoreTitle,
      message: TextSpan(text: appLocalizations.restartCoreDesc),
    );
    if (result == true) {
      await globalState.appController.restartCore();
      globalState.showNotifier(appLocalizations.success);
    }
  }

  void _handleShowAddProfile() {
    showExtend(
      context,
      builder: (_, type) {
        return AdaptiveSheetScaffold(
          type: type,
          body: AddProfileView(context: context),
          title: appLocalizations.add,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(startButtonSelectorStateProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isRestarting = ref.watch(isRestartingCoreProvider);
    final isStart = ref.watch(runTimeProvider.select((time) => time != null));
    final displayStart = isSmartStopped ? false : (_optimisticStart ?? isStart);
    final canPress = state.isInit && state.hasProfile && !_isDisabled;
    final hasNoProfile =
        state.isInit && !state.hasProfile && !_isDisabled && !isSmartStopped;

    final profile = ref.watch(currentProfileProvider);
    final chainHealth = ref.watch(chainCardHealthProvider).value;
    final hasChain =
        profile != null && (chainHealth?.containsKey(profile.id) ?? false);

    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final onScreen = TickerMode.valuesOf(context).enabled;
    final rotating = displayStart && !reduceMotion && onScreen;

    // The outer ring's data: the current subscription's used
    // ratio, coloured with the subscription bar's own warning
    // thresholds and colours (#299, as _UsageBar paints them).
    final usage = profile == null ? null : ProfileUsage.of(profile);
    final usedRatio = usage?.ratio;
    final subscriptionColor = usedRatio == null
        ? tokens.secondary
        : switch (usageWarningLevel(usedRatio)) {
            UsageWarningLevel.normal => tokens.primary,
            UsageWarningLevel.warning => const Color(0xFFF59E0B),
            UsageWarningLevel.critical => const Color(0xFFE11D48),
          };

    // The inner ring's exit dot carries the current node's
    // delay tier (T353) — the same delay feed the status pill
    // and the node line read, resolved through orbitDelayColor.
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final groupName = mode == Mode.direct
        ? null
        : ref.watch(currentMainGroupNameProvider);
    final delay = groupName == null
        ? null
        : ref.watch(getDelayProvider(proxyName: groupName));
    final exitColor = orbitDelayColor(delay, tokens.secondary);

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // T345: the orbit gives up diameter to the console
          // strip below it; the hero's total height is unchanged.
          final diameter = math.min(constraints.maxWidth, 224.0);
          final coreDiameter = diameter * orbitCoreFraction;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // T371: the outer ring's two endpoints step off
              // the ring — remaining days on the left, remaining
              // traffic on the right, captioned and full-width
              // at the ring's own width, never squeezed onto
              // the arc.
              SizedBox(
                width: diameter,
                child: const _OrbitEndpointLabels(),
              ),
              const SizedBox(height: 2),
              SizedBox.square(
                dimension: diameter,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: ValueListenableBuilder<int>(
                        valueListenable: dashboardRefreshManager.tick1s,
                        builder: (_, _, _) {
                          final traffics = ref.read(trafficsProvider).list;
                          final last = traffics.isEmpty ? null : traffics.last;
                          return _OrbitRings(
                            rotating: rotating,
                            active: displayStart,
                            hasChain: hasChain,
                            subscriptionUsed: usedRatio,
                            subscriptionColor: subscriptionColor,
                            upFraction: orbitSpeedFraction(last?.up.value ?? 0),
                            downFraction: orbitSpeedFraction(
                              last?.down.value ?? 0,
                            ),
                            exitColor: exitColor,
                            tokens: tokens,
                          );
                        },
                      ),
                    ),
                    Container(
                      width: coreDiameter,
                      height: coreDiameter,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.surface.withValues(alpha: 0.92),
                        border: Border.all(
                          color: displayStart
                              ? tokens.secondary.withValues(alpha: 0.65)
                              : tokens.glowLine.withValues(alpha: 0.18),
                          width: 1.6,
                        ),
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: canPress
                              ? _handleStart
                              : hasNoProfile
                              ? _handleShowAddProfile
                              : null,
                          onLongPress: canPress && !isSmartStopped
                              ? _handleLongPress
                              : null,
                          child: _CoreContent(
                            state: state,
                            displayStart: displayStart,
                            isRestarting: isRestarting,
                            isDisabled: _isDisabled,
                            isSmartStopped: isSmartStopped,
                            tokens: tokens,
                            runTime: () => ref.read(runTimeProvider),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              const _HeroNodeLine(),
              const SizedBox(height: 4),
              const _HeroControlRow(),
              const SizedBox(height: 10),
              const _HeroSubscriptionBand(),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The console strip under the orbit (T345): the current node, the
// subscription remaining, the live speed readout and the two
// running switches — each the single presentation of its data on
// this page, each wired to the very provider / sheet / page the
// retired tiles used. Presentation only; no new state anywhere.
// ---------------------------------------------------------------------------

/// The current exit node: status light, node name and live delay
/// in a pill that opens the existing group sheet (the two-step
/// node selection, unchanged); the group · detected-region line
/// under it is the retired exit tile's chain line, word for word
/// the same DetectionState readout.
///
/// T360: the line is also the network detection's single home
/// now — the detection tile is retired into it. The line itself
/// never had a tap (the pill above carries group selection,
/// untouched), so the line's tap opens the very IP detail
/// dialog the tile opened, with the tile's gear menu riding in
/// it (detectionActions); with no detection result yet, the
/// tap is the re-detect action itself. The detected location
/// now presents exactly once on this page — here.

/// The outer ring's endpoint labels (T371): the subscription's
/// remaining days (left) and remaining traffic (right), read
/// from the same ProfileUsage the ring's arc and the
/// subscription card read — a second presentation of neither:
/// the card is no longer in the default layout, so these labels
/// are the remaining readout's home on this page. Days keep the
/// shared three-band threshold colour; an unlimited plan shows
/// its infinity mark instead of a byte count.
class _OrbitEndpointLabels extends ConsumerWidget {
  const _OrbitEndpointLabels();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    final usage = profile == null ? null : ProfileUsage.of(profile);
    if (usage == null) return const SizedBox.shrink();
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final days = subscriptionRemainingPresentation(context, usage);
    final remaining = usage.remaining;
    Widget endpoint(String caption, String value, Color? valueColor) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            caption,
            maxLines: 1,
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            style: context.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? tokens?.textPrimary ?? colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        endpoint(
          appLocalizations.subscriptionRemaining,
          days.text,
          days.color,
        ),
        endpoint(
          appLocalizations.remainingTraffic,
          remaining == null ? '∞' : TrafficValue(value: remaining).show,
          null,
        ),
      ],
    );
  }
}

/// The subscription band under the console strip (T371): the
/// current profile's name and last-update time on one line,
/// tapping through to the profiles page where the profile's
/// sync and editing live — the concept's 环下订阅带. With no
/// profile it carries the same add-profile invitation the
/// subscription card's empty state carries.
class _HeroSubscriptionBand extends ConsumerWidget {
  const _HeroSubscriptionBand();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final profile = ref.watch(currentProfileProvider);
    final name = profile?.label ?? profile?.id ?? appLocalizations.profile;
    final updated = profile?.lastUpdateDate?.lastUpdateTimeDesc;
    return _Pill(
      onTap: () => globalState.appController.toProfiles(),
      child: Row(
        children: [
          Icon(
            Icons.folder_shared_outlined,
            size: 14,
            color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            appLocalizations.profile,
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: tokens?.textPrimary ?? colorScheme.onSurface,
              ),
            ),
          ),
          if (updated != null) ...[
            const SizedBox(width: 8),
            Text(
              updated,
              maxLines: 1,
              style: context.textTheme.labelSmall?.copyWith(
                color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right,
            size: 16,
            color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// The node pill's inner row (T364): status light, node name,
/// delay readout. The layout contract is that the delay owns a
/// fixed slot at the right — it is a plain non-flex child laid
/// out at its intrinsic width before the name is sized, so a
/// long node name can only ever ellipsize itself, never push
/// the delay out or shrink it; no font-size shrinking anywhere.
/// The name takes whatever width remains (Flexible, one line,
/// ellipsis). The full name stays reachable: the proxies
/// page's long-press menu header wraps it in full (T368).
class NodePillRow extends StatelessWidget {
  const NodePillRow({super.key, this.leading, required this.name, this.delay});

  /// The status-light slot (the caller passes NodeStatusLight).
  final Widget? leading;

  /// The display name, already flag-collapsed by the caller.
  final String name;

  /// The latest measured delay in ms; the readout renders only
  /// for a positive measurement, exactly as before.
  final int? delay;

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final delay = this.delay;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 4)],
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: tokens?.textPrimary ?? colorScheme.onSurface,
            ),
          ),
        ),
        if (delay != null && delay > 0) ...[
          const SizedBox(width: 6),
          Text(
            '$delay ms',
            maxLines: 1,
            softWrap: false,
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.secondary ?? colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ],
    );
  }
}

class _HeroNodeLine extends ConsumerWidget {
  const _HeroNodeLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    if (mode == Mode.direct) {
      return Center(
        child: _Pill(
          child: Text(
            appLocalizations.direct,
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.textPrimary ?? colorScheme.onSurface,
            ),
          ),
        ),
      );
    }
    final groupName = ref.watch(currentMainGroupNameProvider);
    if (groupName == null) return const SizedBox.shrink();
    final nodeName = ref.watch(
      getProxyCardStateProvider(groupName).select((state) => state.proxyName),
    );
    final delay = ref.watch(getDelayProvider(proxyName: groupName));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: _Pill(
            onTap: () => showGroupProxySheet(context, groupName),
            child: NodePillRow(
              leading: const NodeStatusLight(compact: true),
              // T362: a name that repeats its own leading flag
              // segment shows one flag in this row.
              name: collapseRepeatedLeadingFlag(nodeName),
              delay: delay,
            ),
          ),
        ),
        const SizedBox(height: 3),
        ValueListenableBuilder<NetworkDetectionState>(
          valueListenable: detectionState.state,
          builder: (_, state, _) {
            final ipInfo = state.ipInfo;
            final location = ipInfo == null
                ? ''
                : [
                    ipInfo.country,
                    if (ipInfo.city != ipInfo.country) ipInfo.city,
                  ].where((item) => item?.isNotEmpty ?? false).join(' · ');
            final text = [
              groupName,
              if (location.isNotEmpty) location,
            ].join(' · ');
            if (text.isEmpty) return const SizedBox.shrink();
            return InkWell(
              onTap: () {
                final rawIpInfo = detectionState.rawIpInfo;
                if (rawIpInfo != null) {
                  showIpDetailDialog(
                    context,
                    rawIpInfo.ip,
                    preloaded: rawIpInfo,
                    showRisk: detectionState.riskyIp.value == rawIpInfo.ip,
                    detectionActions: true,
                  );
                } else {
                  detectionState.manualRefresh();
                }
              },
              borderRadius: BorderRadius.circular(4),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// The control row: live speed readout on the left (tap opens
/// the speed-test page, as the retired speed tile did), the
/// VPN/TUN and system-proxy switches on the right.
class _HeroControlRow extends StatelessWidget {
  const _HeroControlRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _HeroSpeedReadout()),
        const _HeroTunSwitch(),
        const SizedBox(width: 10),
        const _HeroSystemProxySwitch(),
      ],
    );
  }
}

class _HeroSpeedReadout extends ConsumerWidget {
  const _HeroSpeedReadout();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    Widget value(TrafficValue trafficValue, IconData icon, Color iconColor) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 2),
          Text(
            trafficValue.showValue,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              height: 1,
              color: tokens?.textPrimary ?? colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 2),
          Text(
            '${trafficValue.showUnit}/s',
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    }

    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(StarRailRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => BaseNavigator.push(context, const SpeedTestPage()),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          // The two value groups keep their natural size wherever
          // the control row has room; on narrow fields (or wide
          // locales) the readout scales down as one unit instead
          // of overflowing the row.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ValueListenableBuilder<int>(
              valueListenable: dashboardRefreshManager.tick1s,
              builder: (_, _, _) {
                final traffics = ref.read(trafficsProvider).list;
                final traffic = traffics.isEmpty ? Traffic() : traffics.last;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    value(
                      traffic.down,
                      Icons.arrow_downward_rounded,
                      tokens?.secondary ?? colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    value(
                      traffic.up,
                      Icons.arrow_upward_rounded,
                      tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// One labelled switch in the control row: the label opens the
/// same settings sheet the retired quick-option buttons opened;
/// the switch writes through the same provider call they used.
class _HeroSwitch extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onLabelTap;

  const _HeroSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onLabelTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onLabelTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: tokens?.textPrimary ?? context.colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        Switch(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _HeroTunSwitch extends ConsumerWidget {
  const _HeroTunSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (system.isAndroid) {
      final enable = ref.watch(
        vpnSettingProvider.select((state) => state.enable),
      );
      return _HeroSwitch(
        label: 'VPN',
        value: enable,
        onChanged: (value) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(enable: value));
        },
        onLabelTap: () => showVpnSheet(context),
      );
    }
    final enable = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    return _HeroSwitch(
      label: appLocalizations.tun,
      value: enable,
      onChanged: (value) {
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((state) => state.copyWith.tun(enable: value));
      },
      onLabelTap: () => showTunSheet(context),
    );
  }
}

class _HeroSystemProxySwitch extends ConsumerWidget {
  const _HeroSystemProxySwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (system.isAndroid) {
      final enable = ref.watch(
        vpnSettingProvider.select((state) => state.systemProxy),
      );
      return _HeroSwitch(
        label: appLocalizations.systemProxy,
        value: enable,
        onChanged: (value) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(systemProxy: value));
        },
        onLabelTap: () => showSystemProxySheet(context),
      );
    }
    final enable = ref.watch(
      networkSettingProvider.select((state) => state.systemProxy),
    );
    return _HeroSwitch(
      label: appLocalizations.systemProxy,
      value: enable,
      onChanged: (value) {
        ref
            .read(networkSettingProvider.notifier)
            .updateState((state) => state.copyWith(systemProxy: value));
      },
      onLabelTap: () => showSystemProxySheet(context),
    );
  }
}

class _CoreContent extends StatelessWidget {
  final StartButtonSelectorState state;
  final bool displayStart;
  final bool isRestarting;
  final bool isDisabled;
  final bool isSmartStopped;
  final StarRailTokens tokens;
  final int? Function() runTime;

  const _CoreContent({
    required this.state,
    required this.displayStart,
    required this.isRestarting,
    required this.isDisabled,
    required this.isSmartStopped,
    required this.tokens,
    required this.runTime,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    if (isSmartStopped) {
      return _CoreLabel(
        icon: Icons.pause_circle_outline,
        iconColor: colorScheme.outline,
        text: appLocalizations.coreSuspended,
        textColor: colorScheme.outline,
      );
    }
    if (!state.isInit || isDisabled || isRestarting) {
      return Center(
        child: SpinKitThreeBounce(color: tokens.secondary, size: 20),
      );
    }
    if (!state.hasProfile) {
      return _CoreLabel(
        icon: Icons.power_settings_new,
        iconColor: colorScheme.onSurfaceVariant,
        text: appLocalizations.checkOrAddProfile,
        textColor: tokens.textSecondary,
      );
    }
    if (!displayStart) {
      return _CoreLabel(
        icon: Icons.power_settings_new,
        iconColor: colorScheme.onSurfaceVariant,
        text: appLocalizations.serviceReady,
        textColor: tokens.textSecondary,
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.power_settings_new, size: 34, color: tokens.secondary),
        const SizedBox(height: 6),
        Text(
          appLocalizations.coreConnected,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        // Same 1 s tick the start button's runtime readout uses.
        ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) => Text(
            _formatRunTime(runTime()),
            style: context.textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _CoreLabel extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;

  const _CoreLabel({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: iconColor),
          const SizedBox(height: 6),
          Text(
            text,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// The start button's runtime format, kept byte-identical so the
/// core and the tile always read the same uptime.
String _formatRunTime(int? timeStamp) {
  if (timeStamp == null) return '00:00:00';
  final diff = timeStamp / 1000;
  int inHours = (diff / 3600).floor();
  int inMinutes = (diff / 60 % 60).floor();
  int inSeconds = (diff % 60).floor();
  if (inHours > 999) {
    inHours = 999;
    inMinutes = 59;
    inSeconds = 59;
  }
  final hourStr = inHours < 100
      ? inHours.toString().padLeft(2, '0')
      : inHours.toString().padLeft(3, '0');
  return '$hourStr:${inMinutes.toString().padLeft(2, '0')}:${inSeconds.toString().padLeft(2, '0')}';
}
