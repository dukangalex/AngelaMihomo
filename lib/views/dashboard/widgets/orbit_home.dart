import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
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
                  // T394 (user, desktop screenshot: 「这块也要是
                  // 半透明的」): the hero panel takes the same
                  // glass tier as every card in the app — the
                  // variant's raw surface token laid over the
                  // field painting, the exact compositing
                  // CommonCard performs over the page (card.dart
                  // getBackgroundColor). One shared widget
                  // serves both form factors, so desktop and
                  // mobile land on the same standard in both
                  // brightnesses; the T357 clean field still
                  // masks the backdrop's constellation graphics
                  // beneath the glass.
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: variant.surface),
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
    // hero's own content is unchanged. T394: the field now
    // wears the card-tier glass over its painting (see
    // HeroCleanField), so the panel reads translucent like
    // every other card while the mask still holds.
    // T395+T397: the hero's top pill row is gone entirely —
    // the state pill duplicated the core's own readout (the
    // core's is kept), and the mode pill moved down into the
    // control row without its delay number. The hero is the
    // clean field and the orbit, nothing above them.
    // T403 (user): the hero block takes the cards' corners —
    // the whole stack is clipped to the CommonCard shape
    // (RoundedSuperellipseBorder at the shared
    // commonCardRadius token, never a look-alike number) and
    // takes the same resting 1px outline a glass CommonCard
    // paints, so the panel reads as one card among the page's
    // cards. The wrapper adds no size: the card's top edge
    // lands exactly where the hero field starts today
    // (T398's risen placement is untouched), the glass token
    // and the orbit inside are unchanged, and the T357 mask
    // still covers the card's whole interior — only the four
    // corner notches open onto the page backdrop, exactly as
    // the gaps around every other card do (the T400 guardian
    // watermark lives at the page's bottom right, far outside
    // this header's bounds, and stays masked inside it).
    final zodiac = context.zodiac;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(commonCardRadius),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ClipPath(
          clipper: ShapeBorderClipper(shape: shape),
          child: const Stack(
            children: [
              Positioned.fill(child: HeroCleanField()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [_OrbitCore()],
              ),
            ],
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: Colors.transparent,
                shape: RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.circular(commonCardRadius),
                  side: zodiac != null
                      ? BorderSide(
                          color: zodiac.variant.outline,
                          strokeAlign: BorderSide.strokeAlignInside,
                        )
                      : BorderSide.none,
                ),
              ),
            ),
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

/// Widest orbit diameter. T456 final form: the orbit grows
/// to 320 and swallows the fixed rows that used to sit under
/// it (node line, mode chip, both switches), so the hero's
/// total height — the square alone — lands below the old
/// orbit + rows stack (~335), and the subscription card and
/// readout band sit fully in the first screen.
const orbitDiameterCap = 320.0;

/// Ring radii as fractions of the orbit's half-size, outermost
/// first. T456: the gaps between rings are readout bands —
/// each band is ~0.16 of the half-size (~26 px at the capped
/// diameter), wide enough for one line of direct-read text.
/// The ring lines themselves are plain tracks: no arcs, no
/// colour coding, no orbiting dots (user: the dots and their
/// rotation are deleted outright, they only burned power).
const orbitRingFractions = [0.97, 0.81, 0.65];

/// Radius of the tappable core, as a fraction of the half-size.
/// T456: at the 320 cap this keeps the core's absolute size
/// (~106) at its pre-rework diameter, so the core's content
/// (power, state, runtime) is untouched.
const orbitCoreFraction = 0.33;

/// Delay colour tiers for the inner band's delay readout
/// (T353 tiers, kept): under 100 ms green, 100–300 ms amber,
/// over 300 ms red — the same tiers the node pill's delay
/// text uses. An unknown or untested delay keeps [fallback],
/// the neutral tone: no measurement, no verdict colour.
Color orbitDelayColor(int? delayMs, Color fallback) {
  if (delayMs == null || delayMs <= 0) return fallback;
  if (delayMs < 100) return const Color(0xFF22C55E);
  if (delayMs <= 300) return const Color(0xFFF59E0B);
  return const Color(0xFFE11D48);
}

class OrbitPainter extends CustomPainter {
  final bool active;
  final Color glowLine;

  const OrbitPainter({required this.active, required this.glowLine});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final half = math.min(size.width, size.height) / 2;

    // T456: the rings are plain tracks now — three hairline
    // circles and nothing else. All data lives in the bands
    // between them as direct-read text (OrbitBandReadouts);
    // the gauge arcs, instrument ticks and orbiting dots the
    // painter used to draw are deleted with their rotation
    // animation (user: pure decoration, and it burned power).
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
          ..strokeWidth = index == 0 ? 2.2 : 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(OrbitPainter oldDelegate) =>
      oldDelegate.active != active || oldDelegate.glowLine != glowLine;
}

class _OrbitRings extends StatelessWidget {
  final bool active;
  final StarRailTokens tokens;

  const _OrbitRings({required this.active, required this.tokens});

  @override
  Widget build(BuildContext context) {
    // T456: no AnimationController anywhere in the hero — the
    // 90-second rotation is deleted with its dots. The tracks
    // repaint only when the active flag or the theme tone
    // changes (OrbitPainter.shouldRepaint); the band readouts
    // rebuild only when their data values change.
    return RepaintBoundary(
      child: CustomPaint(
        painter: OrbitPainter(active: active, glowLine: tokens.glowLine),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// The band readouts (T456, user: use the space between the
/// rings and show the numbers directly — no arc-length or
/// colour encoding on the rings themselves). Two chips in
/// the core face's own material sit centred in the bands:
/// the live rates (down/up pair, evenly split around the
/// centre) in the outer band's top, the active-connection
/// count in the inner band's top. One type level for both —
/// 12.5 w600, tabular figures — a step below the core's
/// state title, a step above its runtime line. A chip
/// occludes the track lines behind its text, so a readout
/// never strikes through a ring and never truncates. The
/// exit delay is NOT here: its single home is the node
/// pill's delay slot, inside the ring below the core.
class OrbitBandReadouts extends StatelessWidget {
  final String downText;
  final String upText;
  final String connectionsText;
  final StarRailTokens tokens;

  const OrbitBandReadouts({
    super.key,
    required this.downText,
    required this.upText,
    required this.connectionsText,
    required this.tokens,
  });

  Widget _chip(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: tokens.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: tokens.textSecondary,
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.0,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final half = constraints.maxWidth / 2;
        // Band centre distances from the square's top/bottom
        // edges: the mid-radius of each band, as a fraction
        // of the half-size, mirrored off the edge.
        final outerBandInset =
            half * (1 - (orbitRingFractions[0] + orbitRingFractions[1]) / 2);
        final innerBandInset =
            half * (1 - (orbitRingFractions[1] + orbitRingFractions[2]) / 2);
        // Half the chip height (12.5 text + 2*2.5 padding).
        const chipHalf = 8.75;
        return Stack(
          children: [
            Positioned(
              top: outerBandInset - chipHalf,
              left: 0,
              right: 0,
              child: Center(
                child: _chip(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('↓ $downText', style: baseStyle),
                      const SizedBox(width: 14),
                      Text('↑ $upText', style: baseStyle),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: innerBandInset - chipHalf,
              left: 0,
              right: 0,
              child: Center(
                child: _chip(Text(connectionsText, style: baseStyle)),
              ),
            ),
          ],
        );
      },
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

  // T456: the inner band's connection count. Fed by the same
  // connections summary the readout band reads, polled on the
  // dashboard's existing 2 s refresh tick (the manager that
  // already drives the band) through the core's 4 s summary
  // cache (shared with the FCM status tile), and applied only
  // when the total actually changes — an idle hero rebuilds
  // nothing and repaints nothing. First value lands on the
  // first tick after the hero mounts (within one tick of the
  // page opening, exactly like the band's own count).
  int _connectionsTotal = 0;
  bool _connectionsFetching = false;
  // Captured in build (where ref is safe) for the tick-driven
  // poll, which can fire while the widget is deactivating.
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    dashboardRefreshManager.tick2s.addListener(_pollConnections);
  }

  @override
  void dispose() {
    dashboardRefreshManager.tick2s.removeListener(_pollConnections);
    super.dispose();
  }

  Future<void> _pollConnections() async {
    if (!mounted || _connectionsFetching) return;
    if (!_isRunning) {
      if (_connectionsTotal != 0) {
        setState(() => _connectionsTotal = 0);
      }
      return;
    }
    _connectionsFetching = true;
    try {
      final summary = await clashCore.getConnectionsSummary(
        maxAge: const Duration(seconds: 4),
      );
      if (mounted && summary.total != _connectionsTotal) {
        setState(() => _connectionsTotal = summary.total);
      }
    } catch (_) {
      // Keep the last count, exactly as the readout band does.
    } finally {
      _connectionsFetching = false;
    }
  }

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
    _isRunning = isStart;
    final canPress = state.isInit && state.hasProfile && !_isDisabled;
    final hasNoProfile =
        state.isInit && !state.hasProfile && !_isDisabled && !isSmartStopped;

    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);

    // T456 band data — all from feeds the app already keeps:
    // the live rates from the traffics feed (the core pushes
    // a sample while it runs; the watch rebuilds this subtree
    // only when a new sample lands), the connection count
    // from _pollConnections above. The subscription's numbers
    // are NOT here: the card below owns them alone. The exit
    // delay is read by the node line itself, as it always was.
    final traffics = ref.watch(trafficsProvider).list;
    final lastTraffic = traffics.isEmpty ? null : traffics.last;

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // T456 final form: the hero is this square alone.
          // Everything the retired under-orbit rows carried
          // lives inside it now, each at its one home:
          //   outer band top  — the live rates chip
          //   inner band top  — the connection-count chip
          //   inner ring top  — the outbound-mode chip
          //   left / right mid — the VPN and system-proxy
          //     switches (vertical, on the chips' material, so
          //     no track line runs under a fingertip target)
          //   bottom centre   — the node line: node pill
          //     (name + delay, tap into group selection) over
          //     the group · detected-region line (tap into the
          //     IP detail dialog)
          //   centre          — the core: power, state, runtime
          // The rows below the orbit are deleted outright, not
          // hidden — nothing under the square repeats them.
          final diameter = math.min(constraints.maxWidth, orbitDiameterCap);
          final half = diameter / 2;
          final coreDiameter = diameter * orbitCoreFraction;
          return SizedBox.square(
            dimension: diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: _OrbitRings(active: displayStart, tokens: tokens),
                ),
                if (displayStart)
                  Positioned.fill(
                    child: OrbitBandReadouts(
                      downText:
                          '${(lastTraffic?.down ?? const TrafficValue()).show}/s',
                      upText:
                          '${(lastTraffic?.up ?? const TrafficValue()).show}/s',
                      connectionsText:
                          '${appLocalizations.connections} $_connectionsTotal',
                      tokens: tokens,
                    ),
                  ),
                // Mode chip: centred at -0.50 of the half-size,
                // inside the inner ring's top.
                Positioned(
                  top: half * 0.5 - 15,
                  left: 0,
                  right: 0,
                  child: const Center(child: _HeroModeChip()),
                ),
                // Switches: centred at (±0.65, 0) of the
                // half-size. Each stack's chip is ~68x56, so
                // the nearest approach is ~29 px from the
                // core's edge and ~21 px inside the outer
                // ring — no track line under the target, and
                // the two targets sit a full core-width apart,
                // so a thumb cannot land on both.
                Positioned(
                  left: half * 0.35 - 34,
                  top: half - 28,
                  child: const _HeroTunSwitch(),
                ),
                Positioned(
                  right: half * 0.35 - 34,
                  top: half - 28,
                  child: const _HeroSystemProxySwitch(),
                ),
                // Node line: centred at +0.66 of the half-size;
                // width-capped so its pill stays inside the
                // outer ring's chord at that depth (the name
                // ellipsises inside the pill, as it always has;
                // the delay slot is fixed).
                Positioned(
                  top: half + half * 0.66 - 26,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: diameter * 0.72),
                      child: const _HeroNodeLine(),
                    ),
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
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The node line (T345's console strip, moved inside the orbit
// by T456): the current node pill and the group · region line
// under it — each the single presentation of its data on this
// page, each wired to the very provider / sheet / page it
// always used. Presentation only; no new state anywhere.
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

/// The outbound-mode chip: mode icon + mode word, tappable
/// into the mode sheet (the retired top-right pill's exact
/// behavior, minus its delay readout).
class _HeroModeChip extends ConsumerWidget {
  const _HeroModeChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    return _Pill(
      onTap: () => showOutboundModeSheet(context),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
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
          ],
        ),
      ),
    );
  }
}

/// One labelled switch (T456: standing in the ring at the
/// core's side): the label opens the same settings sheet the
/// retired quick-option buttons opened; the switch writes
/// through the same provider call they used.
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
    // T456: in the ring the switch stands vertical — switch
    // over label — on the band chips' own material, so the
    // track lines never run under the fingertip target and
    // the whole ~68x56 chip reads as one control. The label
    // keeps its own tap into the settings sheet; the switch
    // writes through the same provider call as always.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: tokens?.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            value: value,
            onChanged: onChanged,
          ),
          Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(8),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onLabelTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 72),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: context.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color:
                            tokens?.textPrimary ??
                            context.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
        Icon(Icons.power_settings_new, size: 30, color: tokens.secondary),
        const SizedBox(height: 4),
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
