import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// TextDirection is hidden from intl: the arc layout uses
// dart:ui's (via the framework exports), intl's same-named
// bidi class would shadow it.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/views/connection/connections.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;

import 'core_status_dialog.dart';
import 'intranet_ip.dart';
import 'node_status_light.dart';
import 'profile_info.dart';
import 'quick_options.dart';
import 'tile.dart';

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
                  // T511 (user ruling 2026-12-02): the T394
                  // surface-glass layer is gone with the hero's
                  // card form — the field is now the T357 mask
                  // and nothing else: the backdrop's own base
                  // layers repainted at page alignment, no glass
                  // tint, no panel. What the page shows over
                  // the header zone is the page background
                  // itself, so the frameless dial reads as
                  // standing on the page while the constellation
                  // graphics stay masked out of the zone.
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
    // constellation graphics out of the header zone; the
    // hero's own content is unchanged.
    // T395+T397: the hero's top pill row is gone entirely —
    // the state pill duplicated the core's own readout (the
    // core's is kept), and the mode pill moved down into the
    // control row without its delay number.
    // T403 is superseded (2026-12-02 user ruling, T511/T512):
    // the hero's rounded-rectangle card container, its
    // outline and its T394 glass are all retired — the header
    // is the dial body alone, standing on the page. The
    // HeroCleanField stays as the invisible T357 shield under
    // the dial and the satellite: it repaints the page
    // background at page alignment so no constellation
    // graphic can enter the zone, and its layer is pure
    // background — no glass, no border, no seam.
    //
    // T511/T512: the header is one Stack — the shield at
    // the bottom, the frameless 320 dial, and the
    // subscription satellite tucked against the dial's
    // lower-left rim (120° at a kiss of 2dp) with the
    // bottom-right clear for the guardian watermark. The
    // two cards that used to sit under the hero are gone:
    // the unlock check and the toolbox live as the two
    // side entries inside the dial's inner band, and the
    // subscription card's nine fields live in the
    // satellite (see SubscriptionSatellite).
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final diameter = math.min(width, orbitDiameterCap);
        final satelliteDiameter = diameter * orbitSatelliteDiameterRatio;
        final satelliteDistance = diameter * orbitSatelliteDistanceRatio;
        final center = Offset(width / 2, diameter / 2);
        final satelliteCenter = Offset(
          center.dx + satelliteDistance * math.cos(orbitSatelliteAngleRad),
          center.dy + satelliteDistance * math.sin(orbitSatelliteAngleRad),
        );
        final height = satelliteCenter.dy + satelliteDiameter / 2;
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned.fill(child: HeroCleanField()),
              Positioned(
                left: (width - diameter) / 2,
                top: 0,
                width: diameter,
                height: diameter,
                child: const _OrbitCore(),
              ),
              Positioned(
                // The kiss geometry puts the satellite's left
                // edge a hair past the column on the narrowest
                // screens (below ~322dp the 16dp page padding
                // no longer covers it) — clamp it to the
                // column's edge there. At 320dp the shift is
                // ~1.6dp and the kiss reads unchanged.
                left: math.max(
                  0,
                  satelliteCenter.dx - satelliteDiameter / 2,
                ),
                top: satelliteCenter.dy - satelliteDiameter / 2,
                child: SubscriptionSatellite(diameter: satelliteDiameter),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The subscription satellite's geometry, as a share of the
/// big dial's diameter: Ø134 at D=320, its centre on the
/// 120° ray (screen polar: down-left) at a centre-to-centre
/// distance of 225 — the dial's radius plus the satellite's
/// minus the 2dp kiss. Its right edge therefore lands at
/// the dial centre's x minus 45.5, inside the dx+40 ruling,
/// and the bottom-right of the header stays clear for the
/// guardian watermark.
const orbitSatelliteDiameterRatio = 134 / 320;
const orbitSatelliteDistanceRatio = 225 / 320;
const orbitSatelliteAngleRad = 120 * math.pi / 180;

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
/// first. The ring lines are plain tracks: no arcs, no colour
/// coding, no orbiting dots (user: the dots and their rotation
/// are deleted outright, they only burned power). T457: the
/// band readout chips T456 put between the rings (live rates,
/// connection count) are deleted again — on a real device they
/// read as duplicates of the subscription card's rate stack
/// and the readout band's active-connection count below, so
/// the bands are empty track space once more and each number
/// keeps exactly one home on this page. T478: the two inner
/// lines stand at thirds of the core-to-rim span, so the
/// three bands take equal space (see the band mids below).
const orbitRingFractions = [0.97, 0.7567, 0.5433];

/// Radius of the tappable core, as a fraction of the half-size.
/// T456: at the 320 cap this keeps the core's absolute size
/// (~106) at its pre-rework diameter, so the core's content
/// (power, state, runtime) is untouched.
const orbitCoreFraction = 0.33;

/// Band mid radii as fractions of the half-size (T458): every
/// fixed item lives at the radial middle of its band — the
/// outer band (between ring 0.97 and ring 0.7567) at 0.8633,
/// the middle band (0.7567 / 0.5433) at 0.65, the innermost
/// band (inner ring 0.5433 / core edge 0.33) at 0.4367 —
/// touching no ring line, per the user's 「所有显示在环空
/// 间的中间」.
///
/// T478 (user, 2026-12-01, real-device screenshot: make the
/// ring outside the switches smaller, the three rings
/// equidistant, every band's space the same, taps easier):
/// the span from the core edge (0.33) to the outer ring
/// (0.97) is tiled in thirds — 0.2133 of radial space per
/// band — so the band mids are equally spaced by the same
/// 0.2133. Before, the innermost band took 0.32 of space
/// against the other bands' 0.16, which read loose around
/// the switches. The outer ring, the dial diameter and the
/// core keep their sizes; only the two inner ring lines and
/// the band mids move. The switch bead and track (T467's
/// shared spec) still sit well inside the innermost band,
/// and the band's inner edge keeps a clear gap to the core.
const orbitOuterBandFraction = 0.8633;
const orbitMiddleBandFraction = 0.65;
const orbitInnerBandFraction = 0.4367;

/// The satellite keeps the big dial's own ring ladder minus
/// its innermost track: two tracks (outer, middle) plus the
/// core disc's border make its three stroked circles, and
/// the two bands it paints — outer (name/expiry) and middle
/// (usage/update) — sit on the same 0.8633 / 0.65
/// centre-lines as the big dial's. The innermost band's
/// content (the update time) is redistributed onto the
/// middle band's bottom arc, so the satellite is three
/// layers exactly like the big dial (T511/T512, user ruling
/// 2026-12-02).
const orbitSatelliteRingFractions = [0.97, 0.7567];

/// The satellite core's speed run (T512 follow-ups,
/// user rulings 2026-12-02): the two rates ride ONE
/// bottom arc centred on 90° inside the core disc
/// (whose radius is 0.5433 in these units), side by
/// side — the download first, the upload after the
/// ' · ' joiner — the big dial's own bottom-run form
/// (today's traffic · active connections) at core
/// scale. The arc is the outer of the two arcs the
/// rates rode separately before the join: the pair
/// together needs its room, and its glyphs end clear
/// of the core border.
const orbitSatelliteSpeedFraction = 0.46;

/// The speed run's span cap, in radians of arc: the
/// combined run is two readouts wide, so its cap is
/// wider than a single rate's was. The layout's
/// fit-to-span shrinks the pair together to the cap
/// (never truncating above the shared fit floor), so
/// a fast link's wide readout bends wider instead of
/// running off the core's sides.
const orbitSatelliteSpeedSpanRad = 4.0;

/// T511/T512 (user ruling 2026-12-02): in light mode the
/// dial's own palette steps one notch deeper — the revised
/// sample's light face read washed out (ring lines, arc
/// runs and the satellite's strokes all pale). The step
/// stays inside the existing palette, on the dial subtree
/// only: the secondary text tone rises to the line tone
/// (lightTextSecondary 0xFF6B639F → lightLine 0xFF3B2E7A)
/// and the pale primary base to the anchor core line
/// (lightPrimaryBase 0xFF96C3F5 → lightCore 0xFF4E8FD6).
/// The shared light tokens are never edited; the dark face
/// is untouched (this returns the tokens unchanged).
StarRailTokens deepenDialTokens(StarRailTokens tokens) {
  if (tokens.brightness != Brightness.light) return tokens;
  return tokens.copyWith(
    textSecondary: StarRailColors.lightLine,
    primary: StarRailColors.lightCore,
  );
}

/// The innermost band's two switch rows (T458, mockup v21):
/// each row is laid out from its label's measured width and
/// centred as a unit on the dial's top (VPN/TUN) or bottom
/// (system proxy) point, so the pair stays in 180° rotation
/// in every language — the top row reads switch-then-label,
/// the bottom row label-first with its switch right after
/// the last glyph. Angles are screen polar (0 = east,
/// 90 = south, 270 = north).
///
/// T467 (the user's call): one switch spec for both rows.
/// The mockup itself had drawn the segments unequal (30°
/// top, 24° bottom) and the build had copied that, bead
/// insets included (5° / 3°) — on the real device the pair
/// read as two different switches. Both rows now share the
/// single span and bead inset below (with the stroke width
/// and bead radius already shared inside _ArcSwitchRow);
/// the label width still only centres the row, it never
/// sizes the segment.
const orbitSwitchSpanDeg = 30.0;
const orbitSwitchBeadInsetDeg = 5.0;
const orbitSwitchLabelGapDeg = 6.0;
const orbitSwitchRowMaxSpanDeg = 120.0;

/// T511 fix (2026-12-02, found on the re-recorded
/// goldens): the two switch rows' labels are long in some
/// locales ("System Proxy" spans 72° in English) and the
/// side entries' medallions sat on the side points
/// (180°/0°) — the unlock medallion covered the
/// system-proxy label's first glyphs ("Sy") and the
/// toolbox label all but touched the system-proxy switch
/// segment (0.2° clear). The entries therefore sit in the
/// middle of the free arc each side leaves, computed here
/// from the rows' measured widths — never hard-coded, so
/// any locale's labels fit. Each unit is capped to its
/// sector and its label shrinks to fit, the dial's own
/// grammar: long arc runs shrink, never ellipsise, nothing
/// is truncated.
const orbitSideEntrySectorAirDeg = 5.0;

/// One measurement for a switch row's label, shared by
/// _ArcSwitchRow (what it paints) and the side entries'
/// sector computation (what the rows leave free) — a single
/// definition, so the sectors always match the paint.
({TextStyle style, _ArcLayout layout}) _switchRowLabel(
  BuildContext context,
  String label,
  double scale,
  double radius,
) {
  final tokens = context.starRail;
  final style = (context.textTheme.labelSmall ?? const TextStyle()).copyWith(
    fontSize: 12.5 * scale,
    fontWeight: FontWeight.w600,
    color: tokens?.textPrimary ?? context.colorScheme.onSurface,
    letterSpacing: 0,
  );
  const labelBudgetDeg =
      orbitSwitchRowMaxSpanDeg - orbitSwitchSpanDeg - orbitSwitchLabelGapDeg;
  final layout = _layoutArcText(
    [_ArcTextSegment(label, style)],
    letterSpacing: 1.5 * scale,
    maxAdvance: radius * labelBudgetDeg * math.pi / 180,
    fitToMax: true,
  );
  return (style: style, layout: layout);
}

/// The two free arcs on the innermost band, from the switch
/// rows' fitted label widths. The row geometry pins the
/// label centres (system-proxy 108°, TUN 288°) whatever the
/// locale; only the widths move, so the sector edges are:
///   left  [108 + sys/2, 252 - tun/2]
///   right [288 + tun/2, 72 - sys/2 (+360)]
/// Returns each sector's centre and width in degrees.
({
  double leftCenterDeg,
  double leftWidthDeg,
  double rightCenterDeg,
  double rightWidthDeg,
})
_sideEntrySectors({
  required double sysLabelDeg,
  required double tunLabelDeg,
}) {
  final leftLo = 108 + sysLabelDeg / 2;
  final leftHi = 252 - tunLabelDeg / 2;
  final rightLo = 288 + tunLabelDeg / 2;
  final rightHi = 72 - sysLabelDeg / 2 + 360;
  return (
    leftCenterDeg: (leftLo + leftHi) / 2,
    leftWidthDeg: leftHi - leftLo,
    rightCenterDeg: (rightLo + rightHi) / 2 % 360,
    rightWidthDeg: rightHi - rightLo,
  );
}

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
  final List<double> ringFractions;
  final bool isLight;

  const OrbitPainter({
    required this.active,
    required this.glowLine,
    this.ringFractions = orbitRingFractions,
    this.isLight = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final half = math.min(size.width, size.height) / 2;

    // T456: the rings are plain tracks now — three hairline
    // circles and nothing else. The gauge arcs, instrument
    // ticks and orbiting dots the painter used to draw are
    // deleted with their rotation animation (user: pure
    // decoration, and it burned power). T457: the band readout
    // chips are deleted too (duplicates of the card and band
    // below); the bands stay empty.
    // T511/T512 (user ruling 2026-12-02): the light face
    // steps one notch deeper — the revised sample's light
    // tracks read washed out, so the light ladder is
    // [0.24, 0.36, 0.50] against the dark [0.16, 0.26,
    // 0.38] (inactive 0.16 against 0.10). The satellite
    // passes its own two-track ladder through ringFractions.
    final ringAlphas = isLight ? [0.24, 0.36, 0.50] : [0.16, 0.26, 0.38];
    for (final (index, fraction) in ringFractions.indexed) {
      canvas.drawCircle(
        center,
        half * fraction,
        Paint()
          ..color = glowLine.withValues(
            alpha: active ? ringAlphas[index] : (isLight ? 0.16 : 0.10),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = index == 0 ? 2.2 : 1.4,
      );
    }
  }

  @override
  bool shouldRepaint(OrbitPainter oldDelegate) =>
      oldDelegate.active != active ||
      oldDelegate.glowLine != glowLine ||
      oldDelegate.ringFractions != ringFractions ||
      oldDelegate.isLight != isLight;
}

class _OrbitRings extends StatelessWidget {
  final bool active;
  final StarRailTokens tokens;
  final List<double> ringFractions;

  const _OrbitRings({
    required this.active,
    required this.tokens,
    this.ringFractions = orbitRingFractions,
  });

  @override
  Widget build(BuildContext context) {
    // T456: no AnimationController anywhere in the hero — the
    // 90-second rotation is deleted with its dots. The tracks
    // repaint only when the active flag or the theme tone
    // changes (OrbitPainter.shouldRepaint).
    return RepaintBoundary(
      child: CustomPaint(
        painter: OrbitPainter(
          active: active,
          glowLine: tokens.glowLine,
          ringFractions: ringFractions,
          isLight: tokens.brightness == Brightness.light,
        ),
        child: const SizedBox.expand(),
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

  // T457: the hero's own connection-count poll (a tick2s
  // listener feeding the inner band's chip) is deleted with
  // the chip it existed for. T470: the count's home is the
  // middle band's stats item below (_ArcStatsItem), which
  // keeps its own feed of the same getConnectionsSummary
  // endpoint; the core itself still does not poll.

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

    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    // T511/T512: the dial subtree (rings, arc runs, core
    // and both side entries) reads the deepened light
    // palette through a Theme override — every descendant
    // that looks up context.starRail gets it, while the
    // shared tokens and every other surface keep the
    // untouched ladder. The zodiac extension rides along
    // unchanged.
    final dialTokens = deepenDialTokens(tokens);
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        extensions: [
          ...theme.extensions.values.where((e) => e is! StarRailTokens),
          dialTokens,
        ],
      ),
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
          // T456 final form: the hero is this square alone;
          // everything the retired under-orbit rows carried
          // lives inside it. T458 (user, mockups v1-21): the
          // fixed items stop being rectangular chips and pills
          // parked in the circle — each now lives at the radial
          // middle of its own band, its text bending glyph by
          // glyph with the arc, the two switches drawn as a
          // highlighted arc segment of the innermost band's own
          // track with a bead riding it:
          //   outer band top    — the group · detected-region
          //     line (tap: IP detail / re-detect)
          //   outer band bottom — the current node: status dot,
          //     name, delay (tap: the group sheet; the dot's
          //     own tap runs the global delay test — T479
          //     division, see _ArcNodeItem)
          //   middle band top   — the outbound mode's value
          //     (tap: the mode sheet)
          //   innermost band, top row    — VPN/TUN switch arc,
          //     its label right after it along the arc
          //   innermost band, bottom row — the system-proxy
          //     label, its switch arc right after its last glyph
          //     (the top row rotated 180°, centred on the
          //     dial's bottom point)
          //   centre            — the core: power, state, runtime
          // Every item is the same presentation of the same
          // provider data with the same tap behaviour it had as
          // a chip or pill (T456 function table, items 1-6);
          // only the presentation moved onto the arcs.
          final diameter = math.min(constraints.maxWidth, orbitDiameterCap);
          final coreDiameter = diameter * orbitCoreFraction;
          // T511 fix (2026-12-02): the side entries sit in
          // the middle of the free arc each side leaves —
          // the switch rows' labels are long in some locales
          // and the side points fall inside their span (the
          // unlock medallion covered the system-proxy
          // label's first glyphs in English). The sectors
          // come from the rows' measured widths, so they
          // track any locale; each unit is capped to its
          // sector (air reserved) and its label shrinks to
          // fit. The TUN row's label is platform-dependent,
          // exactly as _ArcTunItem picks it.
          final half = diameter / 2;
          final scale = diameter / 348;
          final innerRadius = half * orbitInnerBandFraction;
          final sysLabelDeg =
              _switchRowLabel(
                    context,
                    appLocalizations.systemProxy,
                    scale,
                    innerRadius,
                  ).layout.total /
                  innerRadius *
                  180 /
                  math.pi;
          final tunLabel = system.isAndroid
              ? appLocalizations.vpn
              : appLocalizations.tun;
          final tunLabelDeg =
              _switchRowLabel(context, tunLabel, scale, innerRadius)
                      .layout
                      .total /
                  innerRadius *
                  180 /
                  math.pi;
          final sectors = _sideEntrySectors(
            sysLabelDeg: sysLabelDeg,
            tunLabelDeg: tunLabelDeg,
          );
          return SizedBox.square(
            dimension: diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: _OrbitRings(active: displayStart, tokens: tokens),
                ),
                Positioned.fill(child: _ArcGroupItem(diameter: diameter)),
                Positioned.fill(child: _ArcModeItem(diameter: diameter)),
                Positioned.fill(child: _ArcTunItem(diameter: diameter)),
                Positioned.fill(child: _ArcSysProxyItem(diameter: diameter)),
                // T470: the four readouts ride the middle band
                // (see _ArcStatsItem).
                Positioned.fill(child: _ArcStatsItem(diameter: diameter)),
                // T511 (sample): the unlock-check and toolbox
                // entries move onto the dial — one in each
                // free sector of the innermost band, the arcs
                // the two switch rows leave (see the sector
                // computation above; the side points
                // themselves fall inside the rows' span in
                // long-label locales). Their targets sit above
                // the stats item's (the side sectors are
                // theirs; the stats centres stay clear by
                // geometry) and below the node item's, whose
                // T480 order argument is untouched.
                Positioned.fill(
                  child: _ArcSideEntry(
                    diameter: diameter,
                    centerAngleDeg: sectors.leftCenterDeg,
                    maxUnitDeg:
                        sectors.leftWidthDeg - orbitSideEntrySectorAirDeg,
                    icon: Icons.link_rounded,
                    label: appLocalizations.mediaUnlock,
                    entryKey: const ValueKey('heroArcUnlock'),
                    onTap: () => BaseNavigator.push(
                      context,
                      const MediaUnlockPage(),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: _ArcSideEntry(
                    diameter: diameter,
                    centerAngleDeg: sectors.rightCenterDeg,
                    maxUnitDeg:
                        sectors.rightWidthDeg - orbitSideEntrySectorAirDeg,
                    icon: Icons.handyman_outlined,
                    label: appLocalizations.toolbox,
                    entryKey: const ValueKey('heroArcToolbox'),
                    onTap: () =>
                        BaseNavigator.push(context, const ToolboxPage()),
                  ),
                ),
                // T480: the node item sits above the stats
                // item — the reverse of T470's order, for the
                // marker's sake. T470 feared the node target's
                // wide rectangle swallowing the bottom stats'
                // taps; that fear was about centres, and the
                // centres are safe by geometry: the stats
                // targets ride the middle circle (their
                // centres never pass the dial's bottom point
                // of that circle), while the node rectangle's
                // top edge stops below it, so every stats
                // centre stays hittable. What the old order
                // did swallow was the marker itself: moved to
                // the node run's tail and enlarged (T480), its
                // centre lands in the connections target's
                // corner padding on long node names — a
                // precise target losing to a neighbour's
                // padding is exactly the mis-tap the user
                // reported. Only padding slivers change hands
                // here; no painted glyph of either item sits
                // in the contested strip.
                Positioned.fill(child: _ArcNodeItem(diameter: diameter)),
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
                        tokens: dialTokens,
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The node pill's inner row (T364) is retained as a widget: it
// still carries its own layout contract test. On the hero
// itself, T458 presents the node as a curved run on the outer
// band's bottom arc (see _ArcNodeItem below) — same data, same
// taps, no pill.
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// T458: the fixed items on the arcs. Every item sits at the
// radial middle of its band and its text bends glyph by glyph
// with the arc — top-arc glyphs stand on the arc (tops out),
// bottom-arc glyphs hang from it (tops toward the centre) and
// still read left to right. The two switches are not capsules:
// each is a highlighted segment of the innermost band's own
// track with a bead riding it — bead at the reading-downstream
// end is on, at the upstream end is off, and the segment dims
// when off. Everything is painted statically and repaints only
// when the provider state it mirrors changes; there is no
// animation anywhere in this section.
// ---------------------------------------------------------------------------

/// Splits [text] into grapheme-like clusters so arc layout
/// never tears a flag (regional-indicator pair), a ZWJ sequence
/// or a combining mark apart.
List<String> _arcGraphemes(String text) {
  bool isRegional(int r) => r >= 0x1F1E6 && r <= 0x1F1FF;
  bool isExtender(int r) =>
      (r >= 0x0300 && r <= 0x036F) ||
      (r >= 0xFE00 && r <= 0xFE0F) ||
      (r >= 0x1F3FB && r <= 0x1F3FF);
  final runes = text.runes.toList();
  final out = <String>[];
  var i = 0;
  while (i < runes.length) {
    var end = i + 1;
    if (isRegional(runes[i]) &&
        end < runes.length &&
        isRegional(runes[end])) {
      end++;
    }
    while (end < runes.length &&
        (isExtender(runes[end]) || runes[end] == 0x200D)) {
      final joiner = runes[end] == 0x200D;
      end++;
      if (joiner && end < runes.length) end++;
    }
    out.add(String.fromCharCodes(runes.sublist(i, end)));
    i = end;
  }
  return out;
}

class _ArcTextSegment {
  final String text;
  final TextStyle style;

  const _ArcTextSegment(this.text, this.style);
}

class _ArcLaidItem {
  final TextPainter? painter;
  final Color? dotColor;
  final double width;
  double advance = 0;

  _ArcLaidItem.text(this.painter, this.width) : dotColor = null;

  _ArcLaidItem.dot(this.dotColor, this.width) : painter = null;
}

class _ArcLayout {
  final List<_ArcLaidItem> items;
  final double total;

  /// The factor the run's text was scaled by (T480's
  /// fit-to-span, on top of any caller-passed fontScale):
  /// 1 when nothing had to shrink. A caller that lays a
  /// fitted run out in pieces reads it back so the pieces
  /// share the parent run's scale.
  final double fitScale;

  const _ArcLayout(this.items, this.total, [this.fitScale = 1]);
}

/// T480's fit floor: a run that fits its span shrinks its
/// text to the span instead of truncating (the user's word:
/// every readout shows in full), but never below this
/// factor — past it the flex truncation takes over again,
/// so an absurd input degrades the old way instead of
/// shrinking to illegibility.
const _minArcFitScale = 0.7;

/// Lays a run of styled segments out along an arc: one
/// [TextPainter] per grapheme, advances in arc-length pixels.
/// When the run exceeds [maxAdvance], the [flexSegment]'s
/// glyphs are dropped from its end and an ellipsis takes their
/// place (the node name's T364 contract: the name shrinks, the
/// delay slot never does) — unless [fitToMax] is set, in which
/// case the run first shrinks its text to the span and shows
/// in full (T480: every readout but the half-shown intranet
/// address shows whole; truncation is the fallback past
/// [_minArcFitScale]). [dotColor] adds a status dot item of
/// [dotDiameter] — at the run's head, or at its tail when
/// [dotTrailing] (T480: the node marker stands after the
/// delay, clear of the name the sheet tap owns); [dotGap]
/// adds extra advance on top of the letter spacing just
/// before the dot, so the marker stands clear of the glyph
/// beside it (T479). [fontScale] pre-scales the text (a
/// sub-run matching a fitted parent run's scale); the dot
/// itself never scales — its size is spec (T479).
_ArcLayout _layoutArcText(
  List<_ArcTextSegment> segments, {
  required double letterSpacing,
  double maxAdvance = double.infinity,
  int flexSegment = 0,
  Color? dotColor,
  double dotDiameter = 0,
  double dotGap = 0,
  bool dotTrailing = false,
  bool fitToMax = false,
  double fontScale = 1,
}) {
  TextStyle scaledStyle(TextStyle style, double f) =>
      f == 1 || style.fontSize == null
      ? style
      : style.copyWith(fontSize: style.fontSize! * f);

  List<List<_ArcLaidItem>> buildSegments(double f) {
    final perSegment = <List<_ArcLaidItem>>[];
    for (final segment in segments) {
      final style = scaledStyle(segment.style, f);
      final items = <_ArcLaidItem>[];
      for (final glyph in _arcGraphemes(segment.text)) {
        final painter = TextPainter(
          text: TextSpan(text: glyph, style: style),
          textDirection: TextDirection.ltr,
        )..layout();
        items.add(_ArcLaidItem.text(painter, painter.width));
      }
      perSegment.add(items);
    }
    return perSegment;
  }

  List<_ArcLaidItem> flatten(List<List<_ArcLaidItem>> perSegment) => [
    if (dotColor != null && !dotTrailing)
      _ArcLaidItem.dot(dotColor, dotDiameter),
    for (final items in perSegment) ...items,
    if (dotColor != null && dotTrailing)
      _ArcLaidItem.dot(dotColor, dotDiameter),
  ];

  // Advance taken by item [i] at text scale [f]: its width
  // plus the spacing after it — the letter spacing, and for
  // the item just before the dot the extra [dotGap] as well
  // (the dot itself when it leads, the last glyph when it
  // trails).
  double advanceOf(List<_ArcLaidItem> items, int i, double f) {
    var advance =
        items[i].width + (i < items.length - 1 ? letterSpacing * f : 0);
    if (dotColor != null && items.length > 1) {
      final gapIndex = dotTrailing ? items.length - 2 : 0;
      if (i == gapIndex) advance += dotGap * f;
    }
    return advance;
  }

  double totalOf(List<_ArcLaidItem> items, double f) {
    var t = 0.0;
    for (final (i, _) in items.indexed) {
      t += advanceOf(items, i, f);
    }
    return t;
  }

  var f = fontScale;
  var perSegment = buildSegments(f);
  var total = totalOf(flatten(perSegment), f);

  if (fitToMax && total > maxAdvance) {
    // Shrink to fit, the dot keeping its size: the scaled
    // part of the total is everything but the dot's own
    // width, so the factor that lands the run on the span
    // solves directly — except glyph advances do not scale
    // perfectly linearly (hinting rounds them, and a long
    // run accumulates the rounding), so the solved factor
    // can land a few pixels over and the truncation below
    // would eat whole glyphs for a rounding error. Iterate
    // on the measured total, aiming a hair under the span,
    // until the run truly fits or the floor is reached.
    final dotWidth = dotColor != null ? dotDiameter : 0.0;
    final target = maxAdvance * 0.999;
    for (
      var pass = 0;
      pass < 6 && total > target && f > _minArcFitScale;
      pass++
    ) {
      final scaled = total - dotWidth;
      if (scaled <= 0) break;
      var next = f * (target - dotWidth) / scaled;
      if (next < _minArcFitScale) next = _minArcFitScale;
      if (next >= f) break;
      f = next;
      perSegment = buildSegments(f);
      total = totalOf(flatten(perSegment), f);
    }
  }

  if (perSegment.isNotEmpty && total > maxAdvance) {
    final flex = perSegment[flexSegment];
    final ellipsisPainter = TextPainter(
      text: TextSpan(
        text: '…',
        style: scaledStyle(segments[flexSegment].style, f),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    var truncated = false;
    while (flex.isNotEmpty &&
        totalOf(flatten(perSegment), f) +
                ellipsisPainter.width +
                letterSpacing * f >
            maxAdvance) {
      flex.removeLast();
      truncated = true;
    }
    if (truncated) {
      flex.add(_ArcLaidItem.text(ellipsisPainter, ellipsisPainter.width));
    }
    while (totalOf(flatten(perSegment), f) > maxAdvance &&
        perSegment.last.isNotEmpty) {
      perSegment.last.removeLast();
    }
    total = totalOf(flatten(perSegment), f);
  }

  final items = flatten(perSegment);
  for (final (i, item) in items.indexed) {
    item.advance = advanceOf(items, i, f);
  }
  return _ArcLayout(items, totalOf(items, f), f);
}

/// Paints a laid-out arc text run centred on [centerAngleDeg]
/// (screen polar: 0 = east, 90 = south, 270 = north) at
/// [radius]. Top runs ([bottom] false) read with increasing
/// angle, glyph tops outward; bottom runs read left to right
/// with decreasing angle, glyph tops toward the centre.
class _ArcTextPainter extends CustomPainter {
  final _ArcLayout layout;
  final double radius;
  final double centerAngleDeg;
  final bool bottom;
  final String signature;

  /// Spin source for the status marker's ring (T466): the node
  /// item's animation controller, listened to through the
  /// painter's repaint stream so a spinning ring repaints this
  /// layer only, never the widget tree. Null for runs without
  /// a marker.
  final Animation<double>? dotSpin;

  /// Whether a delay test is running: the marker's ring is a
  /// gapped arc rotating with [dotSpin]; at rest it is a plain
  /// concentric ring and nothing animates.
  final bool dotSpinning;

  const _ArcTextPainter({
    required this.layout,
    required this.radius,
    required this.centerAngleDeg,
    required this.bottom,
    required this.signature,
    this.dotSpin,
    this.dotSpinning = false,
  }) : super(repaint: dotSpin);

  /// The status marker (T466, the user's call): a concentric
  /// pair inside the dot's existing slot — the status colour's
  /// solid centre dot, ringed by a softer circle of the same
  /// colour. While a delay test runs the ring opens into a
  /// gapped arc and rotates (the gap is what makes the turn
  /// visible); the moment the test ends it closes and stops.
  void _paintStatusMarker(Canvas canvas, Offset pos, _ArcLaidItem item) {
    final color = item.dotColor!;
    final radius = item.width / 2;
    final strokeWidth = math.max(1.1, radius * 0.3);
    final ringRect = Rect.fromCircle(
      center: pos,
      radius: radius - strokeWidth / 2,
    );
    if (dotSpinning) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.95);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate((dotSpin?.value ?? 0) * math.pi * 2);
      canvas.translate(-pos.dx, -pos.dy);
      canvas.drawArc(ringRect, -math.pi / 2, math.pi * 1.5, false, ringPaint);
      canvas.restore();
    } else {
      canvas.drawCircle(
        pos,
        radius - strokeWidth / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..color = color.withValues(alpha: 0.55),
      );
    }
    canvas.drawCircle(pos, radius * 0.42, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final centerRad = centerAngleDeg * math.pi / 180;
    var consumed = 0.0;
    for (final item in layout.items) {
      final offset = layout.total / 2 - consumed - item.width / 2;
      final ang = bottom
          ? centerRad + offset / radius
          : centerRad - offset / radius;
      final pos = center + Offset(math.cos(ang), math.sin(ang)) * radius;
      final painter = item.painter;
      if (painter == null) {
        _paintStatusMarker(canvas, pos, item);
      } else {
        canvas.save();
        canvas.translate(pos.dx, pos.dy);
        canvas.rotate(bottom ? ang - math.pi / 2 : ang + math.pi / 2);
        painter.paint(
          canvas,
          Offset(-painter.width / 2, -painter.height / 2),
        );
        canvas.restore();
      }
      consumed += item.advance;
    }
  }

  // The paint layers never take hits: each item's tap
  // targets are separate widgets above them, and a full-dial
  // paint layer that hit-tested true would swallow the taps
  // meant for the items painted below it in the stack.
  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ArcTextPainter oldDelegate) =>
      oldDelegate.signature != signature ||
      oldDelegate.radius != radius ||
      oldDelegate.centerAngleDeg != centerAngleDeg ||
      oldDelegate.bottom != bottom ||
      oldDelegate.dotSpinning != dotSpinning ||
      oldDelegate.dotSpin != dotSpin;
}

/// One arc switch: a highlighted segment of the band's own
/// track plus the bead riding it (T458定版造型 — no capsule).
class _ArcSwitchPainter extends CustomPainter {
  final double radius;
  final double startDeg;
  final double endDeg;
  final double beadDeg;
  final double strokeWidth;
  final double beadRadius;
  final Color segmentColor;
  final Color beadColor;

  const _ArcSwitchPainter({
    required this.radius,
    required this.startDeg,
    required this.endDeg,
    required this.beadDeg,
    required this.strokeWidth,
    required this.beadRadius,
    required this.segmentColor,
    required this.beadColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startDeg * math.pi / 180,
      (endDeg - startDeg) * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = segmentColor,
    );
    final beadRad = beadDeg * math.pi / 180;
    final beadPos =
        center + Offset(math.cos(beadRad), math.sin(beadRad)) * radius;
    canvas.drawCircle(beadPos, beadRadius, Paint()..color = beadColor);
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_ArcSwitchPainter oldDelegate) =>
      oldDelegate.beadDeg != beadDeg ||
      oldDelegate.segmentColor != segmentColor ||
      oldDelegate.beadColor != beadColor ||
      oldDelegate.radius != radius ||
      oldDelegate.startDeg != startDeg ||
      oldDelegate.endDeg != endDeg;
}

/// A transparent tap target centred on a point of the dial
/// ([angleDeg] at [bandFraction] of the half-size). The switch
/// targets are 58 across — past the 48 dp floor the spec sets
/// for the switches — while their painted segment stays at the
/// mockup's visual length.
class _ArcHitTarget extends StatelessWidget {
  final double diameter;
  final double bandFraction;
  final double angleDeg;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool? semanticsToggled;

  const _ArcHitTarget({
    super.key,
    required this.diameter,
    required this.bandFraction,
    required this.angleDeg,
    required this.width,
    required this.height,
    required this.onTap,
    this.semanticsLabel,
    this.semanticsToggled,
  });

  @override
  Widget build(BuildContext context) {
    final half = diameter / 2;
    final rad = angleDeg * math.pi / 180;
    final c = Offset(
      half + half * bandFraction * math.cos(rad),
      half + half * bandFraction * math.sin(rad),
    );
    return Positioned(
      left: c.dx - width / 2,
      top: c.dy - height / 2,
      width: width,
      height: height,
      child: Semantics(
        container: true,
        button: true,
        label: semanticsLabel,
        toggled: semanticsToggled,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// The outbound mode's value on the middle band's top arc
/// (function table item 4): the same mode word the retired
/// chip showed, the same tap into the mode sheet — the chip's
/// icon and pill are gone, the word itself bends with the arc.
class _ArcModeItem extends ConsumerWidget {
  final double diameter;

  const _ArcModeItem({required this.diameter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final half = diameter / 2;
    final scale = diameter / 348;
    final text = Intl.message(mode.name);
    final style = (context.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: 13.5 * scale,
          color: tokens?.textPrimary ?? context.colorScheme.onSurface,
          letterSpacing: 0,
        );
    final layout = _layoutArcText(
      [_ArcTextSegment(text, style)],
      letterSpacing: 3 * scale,
    );
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcTextPainter(
              layout: layout,
              radius: half * orbitMiddleBandFraction,
              centerAngleDeg: 270,
              bottom: false,
              signature: 'mode|$text|${style.color}|${style.fontSize}',
            ),
          ),
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcMode'),
          diameter: diameter,
          bandFraction: orbitMiddleBandFraction,
          angleDeg: 270,
          width: 104,
          height: 46,
          onTap: () => showOutboundModeSheet(context),
          semanticsLabel: text,
        ),
      ],
    );
  }
}

/// The group · detected-region line on the outer band's top
/// arc (function table item 3): same DetectionState readout,
/// same tap — IP detail dialog when a result exists, the
/// re-detect action when none does. Hidden in direct mode,
/// where the node item alone presents the direct state,
/// exactly as the retired node line behaved.
class _ArcGroupItem extends ConsumerWidget {
  final double diameter;

  const _ArcGroupItem({required this.diameter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    if (mode == Mode.direct) return const SizedBox.shrink();
    final groupName = ref.watch(currentMainGroupNameProvider);
    if (groupName == null) return const SizedBox.shrink();
    final half = diameter / 2;
    final scale = diameter / 348;
    final radius = half * orbitOuterBandFraction;
    return ValueListenableBuilder<NetworkDetectionState>(
      valueListenable: detectionState.state,
      builder: (ctx, state, _) {
        final tokens = ctx.starRail;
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
        final style = (ctx.textTheme.labelMedium ?? const TextStyle())
            .copyWith(
              fontSize: 14 * scale,
              color: tokens?.textPrimary ?? ctx.colorScheme.onSurface,
              letterSpacing: 0,
            );
        final layout = _layoutArcText(
          [_ArcTextSegment(text, style)],
          letterSpacing: 1 * scale,
          maxAdvance: radius * 2.2,
          fitToMax: true,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ArcTextPainter(
                  layout: layout,
                  radius: radius,
                  centerAngleDeg: 270,
                  bottom: false,
                  signature:
                      'group|$text|${style.color}|${style.fontSize}|${layout.fitScale}',
                ),
              ),
            ),
            _ArcHitTarget(
              key: const ValueKey('heroArcGroup'),
              diameter: diameter,
              bandFraction: orbitOuterBandFraction,
              angleDeg: 270,
              width: math.min(layout.total + 36, diameter * 0.94),
              height: 46,
              onTap: () {
                final rawIpInfo = detectionState.rawIpInfo;
                if (rawIpInfo != null) {
                  showIpDetailDialog(
                    ctx,
                    rawIpInfo.ip,
                    preloaded: rawIpInfo,
                    showRisk: detectionState.riskyIp.value == rawIpInfo.ip,
                    detectionActions: true,
                  );
                } else {
                  detectionState.manualRefresh();
                }
              },
              semanticsLabel: text,
            ),
          ],
        );
      },
    );
  }
}

/// The current node on the outer band's bottom arc (function
/// table items 1, 2 and 10): node name, live delay and the
/// status marker in one curved run, the marker standing
/// after the delay (T480). The marker's colour is
/// [resolveNodeLightStatus] over the status light's
/// anchor-group delay, as the light inside the retired pill
/// resolved it. Tap division (T479, the user's word at
/// real-device acceptance on 2026-12-01, correcting T476
/// which had swapped the pair the wrong way): the marker's
/// own zone runs/cancels the global delay test — tap the
/// concentric marker to test; the wide run — name and
/// delay — opens the group sheet showing the current group.
/// In direct mode the run is the direct label alone.
///
/// T466 (the user's call): the marker is a concentric pair —
/// centre dot plus ring, in the status colour — and its ring
/// rotates while a delay test runs (the global test controller
/// running, or the anchor's delay entry sitting at the
/// in-flight 0 — the status light's own spin condition), then
/// stops the moment the run ends. Nothing animates at rest.
/// T479 enlarges the marker (slot 0.034 → 0.054 of the
/// diameter, tap zone 46 → 52). T480 (the user's word at
/// final4 acceptance: the marker still caught stray taps at
/// the run's head) moves it to the run's tail — after the
/// delay, with the same clear gap before it — and grows it
/// again to 0.084 of the diameter (tap zone 52 → 56): as
/// large as the outer band holds, the band spanning 0.2133
/// of the half-size between its ring lines, so at the 320
/// cap the 26.9 dp marker keeps ~3.6 dp of air on either
/// side. The run fits its span by shrinking, never by
/// truncating the name.
class _ArcNodeItem extends ConsumerStatefulWidget {
  final double diameter;

  const _ArcNodeItem({required this.diameter});

  @override
  ConsumerState<_ArcNodeItem> createState() => _ArcNodeItemState();
}

class _ArcNodeItemState extends ConsumerState<_ArcNodeItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// The global delay test's running flag, mirrored from its
  /// ChangeNotifier so this item rebuilds only when the flag
  /// flips, not on every progress report.
  bool _testRunning = proxies_common.globalDelayTestController.isRunning;

  @override
  void initState() {
    super.initState();
    proxies_common.globalDelayTestController.addListener(_onTestStateChanged);
  }

  @override
  void dispose() {
    proxies_common.globalDelayTestController.removeListener(
      _onTestStateChanged,
    );
    _spinController.dispose();
    super.dispose();
  }

  void _onTestStateChanged() {
    final running = proxies_common.globalDelayTestController.isRunning;
    if (running != _testRunning) {
      setState(() => _testRunning = running);
    }
  }

  void _applySpin(bool wantSpin) {
    if (wantSpin && !_spinController.isAnimating) {
      _spinController.repeat();
    } else if (!wantSpin && _spinController.isAnimating) {
      _spinController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final diameter = widget.diameter;
    final half = diameter / 2;
    final scale = diameter / 348;
    final radius = half * orbitOuterBandFraction;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    if (mode == Mode.direct) {
      final style = (context.textTheme.labelSmall ?? const TextStyle())
          .copyWith(
            fontSize: 13 * scale,
            fontWeight: FontWeight.w600,
            color: tokens?.textPrimary ?? colorScheme.onSurface,
            letterSpacing: 0,
          );
      final text = appLocalizations.direct;
      final layout = _layoutArcText(
        [_ArcTextSegment(text, style)],
        letterSpacing: 1 * scale,
      );
      _applySpin(false);
      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _ArcTextPainter(
                layout: layout,
                radius: radius,
                centerAngleDeg: 90,
                bottom: true,
                signature: 'direct|${style.color}|${style.fontSize}',
              ),
            ),
          ),
        ],
      );
    }
    final groupName = ref.watch(currentMainGroupNameProvider);
    if (groupName == null) {
      _applySpin(false);
      return const SizedBox.shrink();
    }
    final nodeName = ref.watch(
      getProxyCardStateProvider(groupName).select((state) => state.proxyName),
    );
    final delay = ref.watch(getDelayProvider(proxyName: groupName));
    // The status dot's data path is the status light's own:
    // running flag + the anchor group's delay, resolved by the
    // same helper the light uses, coloured by the same variant
    // status tokens.
    final isRunning = ref.watch(
      runTimeProvider.select((value) => value != null),
    );
    final visibleGroups = ref.watch(
      currentGroupsStateProvider.select((state) => state.value),
    );
    final anchor = nodeLightAnchorGroup(
      mode: mode,
      visibleGroups: visibleGroups,
    );
    final anchorDelay = anchor == null
        ? null
        : ref.watch(getDelayProvider(proxyName: anchor.name));
    final status = resolveNodeLightStatus(
      isRunning: isRunning,
      delay: anchorDelay,
    );
    final variant = context.zodiac?.variant;
    final dotColor = variant != null
        ? switch (status) {
            NodeLightStatus.available => variant.success,
            NodeLightStatus.unavailable => variant.error,
            NodeLightStatus.testing => variant.warning,
            NodeLightStatus.unknown => variant.disabled,
          }
        : switch (status) {
            NodeLightStatus.available => const Color(0xFF2E9E4F),
            NodeLightStatus.unavailable => colorScheme.error,
            NodeLightStatus.testing => const Color(0xFFC57F0A),
            NodeLightStatus.unknown => colorScheme.onSurfaceVariant
                .withValues(alpha: 0.45),
          };
    final nameStyle = (context.textTheme.titleSmall ?? const TextStyle())
        .copyWith(
          fontSize: 15 * scale,
          fontWeight: FontWeight.w600,
          color: tokens?.textPrimary ?? colorScheme.onSurface,
          letterSpacing: 0,
        );
    final delayStyle = (context.textTheme.labelSmall ?? const TextStyle())
        .copyWith(
          fontSize: 15 * scale,
          fontWeight: FontWeight.w600,
          color: tokens?.secondary ?? colorScheme.primary,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final displayName = collapseRepeatedLeadingFlag(nodeName);
    final layout = _layoutArcText(
      [
        _ArcTextSegment(displayName, nameStyle),
        if (delay != null && delay > 0)
          _ArcTextSegment(' $delay ms', delayStyle),
      ],
      letterSpacing: 1 * scale,
      maxAdvance: radius * 2.2,
      dotColor: dotColor,
      dotDiameter: diameter * 0.084,
      dotGap: 16 * scale,
      dotTrailing: true,
      fitToMax: true,
    );
    final dotWidth = layout.items.last.width;
    final dotAngleDeg =
        90 - (layout.total - dotWidth) / 2 / radius * 180 / math.pi;
    // The marker's spin condition is the status light's own:
    // the global test is running, or the anchor's delay entry
    // sits at the in-flight 0 (status testing).
    final spinning = _testRunning || status == NodeLightStatus.testing;
    _applySpin(spinning);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcTextPainter(
              layout: layout,
              radius: radius,
              centerAngleDeg: 90,
              bottom: true,
              signature:
                  'node|$displayName|$delay|$dotColor|${nameStyle.fontSize}|${layout.fitScale}',
              dotSpin: _spinController,
              dotSpinning: spinning,
            ),
          ),
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcNode'),
          diameter: diameter,
          bandFraction: orbitOuterBandFraction,
          angleDeg: 90,
          width: math.min(layout.total + 36, diameter * 0.94),
          height: 50,
          onTap: () => showGroupProxySheet(context, groupName),
          semanticsLabel: displayName,
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcNodeLight'),
          diameter: diameter,
          bandFraction: orbitOuterBandFraction,
          angleDeg: dotAngleDeg,
          width: 56,
          height: 56,
          onTap: () {
            if (proxies_common.globalDelayTestController.isRunning) {
              proxies_common.cancelGlobalDelayTest();
            } else {
              unawaited(proxies_common.globalDelayTest());
            }
          },
        ),
      ],
    );
  }
}

/// The intranet address's ring face (T470, the user's
/// twice-stated privacy rule): the first six characters and
/// an ellipsis — '192.16…' — never the full address. The
/// detail sheet the tap opens keeps the full address and
/// gateway, exactly as before.
String _maskIntranetIp(String ip) =>
    ip.length > 6 ? '${ip.substring(0, 6)}…' : ip;

/// The four live readouts on the middle band (T470, user —
/// mockup 23 approved): memory on the left arc, the intranet
/// address (half-shown, see _maskIntranetIp) on the right
/// arc, today's traffic and the active-connection count
/// sharing the bottom arc; the band's top arc keeps the
/// outbound mode. This item is the readout band's heir, not
/// a new collector: it reads the very sources the band read
/// (todayTrafficProvider, localNetworkProvider, and the
/// tick2s poll of clashCore's connections summary + memory)
/// and every tap lands where the band's cell landed —
/// traffic → the traffic stats page, connections → the
/// connections sheet, memory → the memory dialog (average,
/// trend, core-status entry and all), intranet → the
/// intranet detail sheet. With the band retired (T470) and
/// the tiles gone (T469), each of the four data points now
/// presents exactly once in the app: here.
///
/// T480 (user, final4 acceptance): the memory and bottom
/// runs fit their spans by shrinking — never by dropping
/// the unit to an ellipsis, as the real device showed —
/// and their spans widen a notch (1.05 → 1.10, 1.8 → 1.85
/// of the radius). The intranet run is the standing
/// exception: its face is the T470 half-showing itself,
/// mask first, and it keeps the old layout untouched.
class _ArcStatsItem extends ConsumerStatefulWidget {
  final double diameter;

  const _ArcStatsItem({required this.diameter});

  @override
  ConsumerState<_ArcStatsItem> createState() => _ArcStatsItemState();
}

class _ArcStatsItemState extends ConsumerState<_ArcStatsItem> {
  // The band's T411 discipline carries over: the last
  // readings live in statics, so a remount (an edit-mode
  // change ahead of the hero, a drag's feedback copy) never
  // resets the face to 0 / '—' until the next tick lands.
  static int _lastConnections = 0;
  static TrafficValue? _lastMemory;
  int _connections = _lastConnections;
  TrafficValue? _memory = _lastMemory;
  late final VoidCallback _tickListener;
  Timer? _initTimer;
  bool _isUpdating = false;

  // The memory dialog's average and trend, sampled on the
  // same rule the band (and the tile before it) used: one
  // sample per 2s tick, a 10-minute average window, 30
  // points of trend. Static, like the values above.
  static final List<(DateTime, int)> _memorySamples = [];
  static final List<double> _memoryHistory = [];
  static const _averageWindow = Duration(minutes: 10);

  static void _recordMemorySample(int value) {
    final now = DateTime.now();
    _memorySamples
      ..add((now, value))
      ..removeWhere((sample) => now.difference(sample.$1) > _averageWindow);
    pushDashboardSample(_memoryHistory, value.toDouble(), max: 30);
  }

  int get _memoryAverage {
    final now = DateTime.now();
    final recent = [
      for (final (time, value) in _memorySamples)
        if (now.difference(time) <= _averageWindow) value,
    ];
    if (recent.isEmpty) return _memory?.value ?? 0;
    return recent.reduce((a, b) => a + b) ~/ recent.length;
  }

  @override
  void initState() {
    super.initState();
    _tickListener = _update;
    dashboardRefreshManager.tick2s.addListener(_tickListener);
    _initTimer = Timer(const Duration(milliseconds: 1000), _update);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    dashboardRefreshManager.tick2s.removeListener(_tickListener);
    super.dispose();
  }

  Future<void> _update() async {
    if (!mounted || _isUpdating) return;
    _isUpdating = true;
    try {
      final summary = await clashCore.getConnectionsSummary();
      final memoryValue = await clashCore.getMemory();
      if (mounted) {
        setState(() {
          _connections = _lastConnections = summary.total;
          if (memoryValue > 0) {
            _memory = _lastMemory = TrafficValue(value: memoryValue);
            _recordMemorySample(memoryValue);
          }
        });
      }
    } catch (_) {
      // Keep the last values, exactly as the band did.
    } finally {
      _isUpdating = false;
    }
  }

  void _showMemoryInfoDialog(BuildContext context) {
    globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: appLocalizations.memoryInfo,
        actions: [
          // The core status sheet's entry, inherited from the
          // memory tile through the band: it lives here so
          // retiring both loses nothing.
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              showCoreStatusDialog(context);
            },
            child: Text(appLocalizations.coreStatus),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
            },
            child: Text(appLocalizations.confirm),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _memory?.show ?? '—',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              appLocalizations.dashboardAverage(
                TrafficValue(value: _memoryAverage).show,
              ),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (_memoryHistory.length > 1) ...[
              const SizedBox(height: 10),
              SizedBox(
                height: 36,
                child: DashboardTrendLine(values: _memoryHistory),
              ),
            ],
            const SizedBox(height: 8),
            Text(appLocalizations.memoryInfoDesc),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final diameter = widget.diameter;
    final half = diameter / 2;
    final scale = diameter / 348;
    final radius = half * orbitMiddleBandFraction;
    final todayTraffic = ref.watch(todayTrafficProvider).value;
    final network = ref.watch(localNetworkProvider);
    final intranet = network == null
        ? '…'
        : network.ip.isEmpty
        ? appLocalizations.noNetwork
        : _maskIntranetIp(network.ip);
    final memoryText = _memory?.show ?? '—';
    final trafficText = todayTraffic == null
        ? '—'
        : TrafficValue(value: todayTraffic).show;
    final labelStyle = (context.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: 12.5 * scale,
          color: tokens?.textSecondary ?? colorScheme.onSurfaceVariant,
          letterSpacing: 0,
        );
    final valueStyle = (context.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: 12.5 * scale,
          fontWeight: FontWeight.w600,
          color: tokens?.textPrimary ?? colorScheme.onSurface,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    CustomPaint arcRun(_ArcLayout layout, double centerAngleDeg, bool bottom, String signature) {
      return CustomPaint(
        painter: _ArcTextPainter(
          layout: layout,
          radius: radius,
          centerAngleDeg: centerAngleDeg,
          bottom: bottom,
          signature: signature,
        ),
      );
    }

    // Left arc: memory. Right arc: intranet. Both read along
    // the band's curve (bottom: false) — the left run climbs,
    // the right run descends, as in mockup 23.
    final memorySegments = [
      _ArcTextSegment('${appLocalizations.memoryInfo} ', labelStyle),
      _ArcTextSegment(memoryText, valueStyle),
    ];
    final memoryLayout = _layoutArcText(
      memorySegments,
      letterSpacing: 1 * scale,
      maxAdvance: radius * 1.10,
      flexSegment: 1,
      fitToMax: true,
    );
    final intranetSegments = [
      _ArcTextSegment('${appLocalizations.intranetIP} ', labelStyle),
      _ArcTextSegment(intranet, valueStyle),
    ];
    final intranetLayout = _layoutArcText(
      intranetSegments,
      letterSpacing: 1 * scale,
      maxAdvance: radius * 1.05,
      flexSegment: 1,
    );

    // Bottom arc: today's traffic, then the connection
    // count, one run with two tap zones.
    final trafficLabel = _ArcTextSegment(
      '${appLocalizations.todayTraffic} ',
      labelStyle,
    );
    final trafficValue = _ArcTextSegment(trafficText, valueStyle);
    final connectionsLabel = _ArcTextSegment(
      '${appLocalizations.connection} ',
      labelStyle,
    );
    final connectionsValue = _ArcTextSegment('$_connections', valueStyle);
    final bottomLayout = _layoutArcText(
      [
        trafficLabel,
        trafficValue,
        _ArcTextSegment(' · ', labelStyle),
        connectionsLabel,
        connectionsValue,
      ],
      letterSpacing: 1 * scale,
      maxAdvance: radius * 1.85,
      flexSegment: 1,
      fitToMax: true,
    );
    // The two tap zones split the bottom run between them,
    // so their advances are laid out at the parent run's
    // fitted scale (T480) — at any other scale the zone
    // centres would drift off the painted glyphs.
    final trafficAdvance = _layoutArcText(
      [trafficLabel, trafficValue],
      letterSpacing: 1 * scale,
      fontScale: bottomLayout.fitScale,
    ).total;
    final connectionsAdvance = _layoutArcText(
      [connectionsLabel, connectionsValue],
      letterSpacing: 1 * scale,
      fontScale: bottomLayout.fitScale,
    ).total;
    final trafficAngleDeg =
        90 +
        (bottomLayout.total / 2 - trafficAdvance / 2) /
            radius *
            180 /
            math.pi;
    final connectionsAngleDeg =
        90 -
        (bottomLayout.total / 2 - connectionsAdvance / 2) /
            radius *
            180 /
            math.pi;

    return Stack(
      children: [
        Positioned.fill(
          child: arcRun(
            memoryLayout,
            180,
            false,
            'statMem|$memoryText|${labelStyle.color}|${labelStyle.fontSize}|${memoryLayout.fitScale}',
          ),
        ),
        Positioned.fill(
          child: arcRun(
            intranetLayout,
            0,
            false,
            'statIp|$intranet|${labelStyle.color}|${labelStyle.fontSize}',
          ),
        ),
        Positioned.fill(
          child: arcRun(
            bottomLayout,
            90,
            true,
            'statBottom|$trafficText|$_connections|${labelStyle.color}|${labelStyle.fontSize}|${bottomLayout.fitScale}',
          ),
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcStatMemory'),
          diameter: diameter,
          bandFraction: orbitMiddleBandFraction,
          angleDeg: 180,
          width: math.min(memoryLayout.total + 28, diameter * 0.44),
          height: 42,
          onTap: () => _showMemoryInfoDialog(context),
          semanticsLabel: '${appLocalizations.memoryInfo} $memoryText',
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcStatIntranet'),
          diameter: diameter,
          bandFraction: orbitMiddleBandFraction,
          angleDeg: 0,
          width: math.min(intranetLayout.total + 28, diameter * 0.44),
          height: 42,
          onTap: () => showIntranetIpInfoSheet(context),
          semanticsLabel: '${appLocalizations.intranetIP} $intranet',
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcStatTraffic'),
          diameter: diameter,
          bandFraction: orbitMiddleBandFraction,
          angleDeg: trafficAngleDeg,
          width: trafficAdvance + 28,
          height: 42,
          onTap: () => BaseNavigator.push(context, const TrafficStatsPage()),
          semanticsLabel: '${appLocalizations.todayTraffic} $trafficText',
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcStatConnections'),
          diameter: diameter,
          bandFraction: orbitMiddleBandFraction,
          angleDeg: connectionsAngleDeg,
          width: connectionsAdvance + 28,
          height: 42,
          onTap: () => showExtend(
            context,
            builder: (_, _) =>
                const ConnectionsView(respectCurrentPage: false),
          ),
          semanticsLabel: '${appLocalizations.connection} $_connections',
        ),
      ],
    );
  }
}

/// One innermost-band switch row, shared by the VPN/TUN row
/// (top: switch first, label after it) and the system-proxy
/// row (bottom: label first, switch after its last glyph —
/// the top row rotated 180°). The label's tap opens the same
/// settings sheet the retired chips opened; the switch target
/// writes through the same provider call (function table
/// items 5 and 6).
class _ArcSwitchRow extends StatelessWidget {
  final double diameter;
  final String label;
  final bool value;
  final ValueChanged<bool> onToggle;
  final VoidCallback onLabelTap;

  /// True for the bottom row (system proxy): label first,
  /// switch after it; false for the top row (VPN/TUN).
  final bool bottom;
  final Key switchKey;
  final Key labelKey;

  const _ArcSwitchRow({
    required this.diameter,
    required this.label,
    required this.value,
    required this.onToggle,
    required this.onLabelTap,
    required this.bottom,
    required this.switchKey,
    required this.labelKey,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final half = diameter / 2;
    final scale = diameter / 348;
    final radius = half * orbitInnerBandFraction;
    // The row (switch + gap + label) is centred as a unit on
    // the dial's top or bottom point and laid out from the
    // label's measured width, so a long localised label can
    // never run into its switch — the switch always starts
    // one gap after the label's last glyph. The measurement
    // is shared with the side entries' sector computation
    // (see _switchRowLabel).
    final (style: labelStyle, layout: labelLayout) = _switchRowLabel(
      context,
      label,
      scale,
      radius,
    );
    final labelDeg = labelLayout.total / radius * 180 / math.pi;
    final rowDeg = labelDeg + orbitSwitchLabelGapDeg + orbitSwitchSpanDeg;
    final double switchStartDeg;
    final double switchEndDeg;
    final double beadOnDeg;
    final double beadOffDeg;
    final double labelCenterDeg;
    if (bottom) {
      labelCenterDeg = 90 + rowDeg / 2 - labelDeg / 2;
      switchStartDeg = 90 - rowDeg / 2;
      switchEndDeg = switchStartDeg + orbitSwitchSpanDeg;
      beadOnDeg = switchStartDeg + orbitSwitchBeadInsetDeg;
      beadOffDeg = switchEndDeg - orbitSwitchBeadInsetDeg;
    } else {
      switchStartDeg = 270 - rowDeg / 2;
      switchEndDeg = switchStartDeg + orbitSwitchSpanDeg;
      labelCenterDeg = switchEndDeg + orbitSwitchLabelGapDeg + labelDeg / 2;
      beadOnDeg = switchEndDeg - orbitSwitchBeadInsetDeg;
      beadOffDeg = switchStartDeg + orbitSwitchBeadInsetDeg;
    }
    final segmentColor = context.colorScheme.primary.withValues(
      alpha: value ? 0.78 : 0.30,
    );
    final beadColor = value
        ? (tokens?.secondary ?? const Color(0xFF5EEAD4))
        : (tokens?.textSecondary ?? context.colorScheme.onSurfaceVariant)
              .withValues(alpha: 0.85);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcTextPainter(
              layout: labelLayout,
              radius: radius,
              centerAngleDeg: labelCenterDeg,
              bottom: bottom,
              signature:
                  'swlabel|$label|${labelStyle.color}|${labelLayout.total}',
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcSwitchPainter(
              radius: radius,
              startDeg: switchStartDeg,
              endDeg: switchEndDeg,
              beadDeg: value ? beadOnDeg : beadOffDeg,
              strokeWidth: 10 * scale,
              beadRadius: 9 * scale,
              segmentColor: segmentColor,
              beadColor: beadColor,
            ),
          ),
        ),
        _ArcHitTarget(
          key: labelKey,
          diameter: diameter,
          bandFraction: orbitInnerBandFraction,
          angleDeg: labelCenterDeg,
          width: labelLayout.total + 32,
          height: 48,
          onTap: onLabelTap,
        ),
        _ArcHitTarget(
          key: switchKey,
          diameter: diameter,
          bandFraction: orbitInnerBandFraction,
          angleDeg: (switchStartDeg + switchEndDeg) / 2,
          width: 58,
          height: 58,
          onTap: () => onToggle(!value),
          semanticsLabel: label,
          semanticsToggled: value,
        ),
      ],
    );
  }
}

/// The VPN (Android) / TUN (desktop) switch row on the
/// innermost band's top arc: switch segment first, its label
/// right after it along the arc. Same providers, same writes,
/// same sheets as the retired _HeroTunSwitch.
class _ArcTunItem extends ConsumerWidget {
  final double diameter;

  const _ArcTunItem({required this.diameter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (system.isAndroid) {
      final enable = ref.watch(
        vpnSettingProvider.select((state) => state.enable),
      );
      return _ArcSwitchRow(
        diameter: diameter,
        label: appLocalizations.vpn,
        value: enable,
        onToggle: (value) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(enable: value));
        },
        onLabelTap: () => showVpnSheet(context),
        bottom: false,
        switchKey: const ValueKey('heroArcTunSwitch'),
        labelKey: const ValueKey('heroArcTunLabel'),
      );
    }
    final enable = ref.watch(
      patchClashConfigProvider.select((state) => state.tun.enable),
    );
    return _ArcSwitchRow(
      diameter: diameter,
      label: appLocalizations.tun,
      value: enable,
      onToggle: (value) {
        ref
            .read(patchClashConfigProvider.notifier)
            .updateState((state) => state.copyWith.tun(enable: value));
      },
      onLabelTap: () => showTunSheet(context),
      bottom: false,
      switchKey: const ValueKey('heroArcTunSwitch'),
      labelKey: const ValueKey('heroArcTunLabel'),
    );
  }
}

/// The system-proxy switch row on the innermost band's bottom
/// arc: its label first, the switch segment right after the
/// label's last glyph — the top row rotated 180°, the whole
/// row centred on the dial's bottom point. Same providers,
/// same writes, same sheet as the retired
/// _HeroSystemProxySwitch.
class _ArcSysProxyItem extends ConsumerWidget {
  final double diameter;

  const _ArcSysProxyItem({required this.diameter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (system.isAndroid) {
      final enable = ref.watch(
        vpnSettingProvider.select((state) => state.systemProxy),
      );
      return _ArcSwitchRow(
        diameter: diameter,
        label: appLocalizations.systemProxy,
        value: enable,
        onToggle: (value) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(systemProxy: value));
        },
        onLabelTap: () => showSystemProxySheet(context),
        bottom: true,
        switchKey: const ValueKey('heroArcSysProxySwitch'),
        labelKey: const ValueKey('heroArcSysProxyLabel'),
      );
    }
    final enable = ref.watch(
      networkSettingProvider.select((state) => state.systemProxy),
    );
    return _ArcSwitchRow(
      diameter: diameter,
      label: appLocalizations.systemProxy,
      value: enable,
      onToggle: (value) {
        ref
            .read(networkSettingProvider.notifier)
            .updateState((state) => state.copyWith(systemProxy: value));
      },
      onLabelTap: () => showSystemProxySheet(context),
      bottom: true,
      switchKey: const ValueKey('heroArcSysProxySwitch'),
      labelKey: const ValueKey('heroArcSysProxyLabel'),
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

// ---------------------------------------------------------------------------
// T511 (sample): the two side entries on the innermost band.
// ---------------------------------------------------------------------------

/// One side entry of the innermost band (T511 sample): a small
/// medallion riding the band at the side point, its label
/// bending along the arc right after it — the switch rows'
/// own grammar (shape first, label after it along the reading
/// direction), one entry centred on each side point (180 =
/// the unlock check, 0 = the toolbox). The two switch rows
/// own the band's top and bottom arcs; the side sectors are
/// the only free arc the band has, and the unit (medallion +
/// gap + label, ~70°) sits inside them with air on both
/// sides. Reading follows the dial's rotational grammar: the
/// left run climbs, the right run descends, medallion first
/// in reading order on both sides — the same 180° symmetry
/// the switch rows and the middle band's side runs keep.
/// The tap is one target over the whole unit; it replaces
/// the retired under-dial cards' entrances (the media-unlock
/// card and the toolbox shortcut tile), whose pages are
/// unchanged.
class _ArcSideEntry extends StatelessWidget {
  final double diameter;
  final double centerAngleDeg;

  /// The free sector's width (air already reserved by the
  /// caller): the unit is capped to it, its label shrinking
  /// to fit — so the entry can never run into the switch
  /// rows whatever the locale's label lengths.
  final double maxUnitDeg;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Key entryKey;

  const _ArcSideEntry({
    required this.diameter,
    required this.centerAngleDeg,
    required this.maxUnitDeg,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.entryKey,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final half = diameter / 2;
    final scale = diameter / 348;
    final radius = half * orbitInnerBandFraction;
    final labelStyle = (context.textTheme.labelSmall ?? const TextStyle())
        .copyWith(
          fontSize: 12.5 * scale,
          fontWeight: FontWeight.w600,
          color: tokens?.textPrimary ?? colorScheme.onSurface,
          letterSpacing: 0,
        );
    final medallionSize = diameter * 0.088;
    final medallionDeg = medallionSize / radius * 180 / math.pi;
    // The unit is capped to its free sector (maxUnitDeg,
    // air already reserved by the caller): the medallion
    // and the gap are fixed, so the label takes what is
    // left and shrinks to fit it — the dial's own grammar,
    // never truncated. The 24° floor keeps a readable label
    // even in the narrowest possible sector (both switch
    // rows at their 120° cap leave 60° sectors; medallion
    // + gap + floor is 53°).
    final labelBudgetDeg = math.max(
      24,
      maxUnitDeg - medallionDeg - orbitSwitchLabelGapDeg,
    );
    final labelLayout = _layoutArcText(
      [_ArcTextSegment(label, labelStyle)],
      letterSpacing: 1.5 * scale,
      maxAdvance: radius * labelBudgetDeg * math.pi / 180,
      fitToMax: true,
    );
    final labelDeg = labelLayout.total / radius * 180 / math.pi;
    final unitDeg = medallionDeg + orbitSwitchLabelGapDeg + labelDeg;
    // Reading order on both sides (bottom: false): the first
    // item stands at the unit's low-angle end — medallion
    // first, the label after it. The unit is centred in its
    // free sector (centerAngleDeg), not on the side point:
    // in long-label locales the side point falls inside the
    // switch rows' span, and the medallion would cover the
    // neighbouring label (T511 fix, 2026-12-02).
    final medallionCenterDeg =
        centerAngleDeg - unitDeg / 2 + medallionDeg / 2;
    final labelCenterDeg = centerAngleDeg + unitDeg / 2 - labelDeg / 2;
    final mRad = medallionCenterDeg * math.pi / 180;
    final mCenter = Offset(
      half + radius * math.cos(mRad),
      half + radius * math.sin(mRad),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcTextPainter(
              layout: labelLayout,
              radius: radius,
              centerAngleDeg: labelCenterDeg,
              bottom: false,
              signature:
                  'sideEntry|$label|${labelStyle.color}|${labelLayout.total}',
            ),
          ),
        ),
        Positioned(
          left: mCenter.dx - medallionSize / 2,
          top: mCenter.dy - medallionSize / 2,
          width: medallionSize,
          height: medallionSize,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: (tokens?.surface ?? colorScheme.surface).withValues(
                alpha: 0.92,
              ),
              border: Border.all(
                color: (tokens?.secondary ?? colorScheme.primary).withValues(
                  alpha: 0.55,
                ),
                width: 1.3,
              ),
            ),
            child: Icon(
              icon,
              size: diameter * 0.05,
              color: tokens?.textPrimary ?? colorScheme.onSurface,
            ),
          ),
        ),
        _ArcHitTarget(
          key: entryKey,
          diameter: diameter,
          bandFraction: orbitInnerBandFraction,
          angleDeg: centerAngleDeg,
          width: 52,
          height: radius * unitDeg * math.pi / 180 + 16,
          onTap: onTap,
          semanticsLabel: label,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// T512 (sample): the subscription card as the big dial's satellite.
// ---------------------------------------------------------------------------

/// The expiry line's text, byte-identical to the subscription
/// card's (its _RemainingLine wording: concrete date, the
/// remaining-days count in brackets, the long-term wording
/// when a plan has no expiry, the expired mark when past).
String _satelliteExpiryText(ProfileUsage usage) {
  final at = usage.expireAt;
  if (at == null) return appLocalizations.infiniteTime;
  final date = at.show;
  if (usage.isExpired) return '$date (${appLocalizations.expired})';
  final days = usage.daysLeft;
  if (days != null) return '$date ($days ${appLocalizations.days(days)})';
  return date;
}

/// T512: the subscription card re-presented as a miniature
/// orbit — the big dial's satellite. Same profile data, same
/// presentation helpers, same gesture map as
/// SubscriptionCard; only the surface changes, into the
/// dial's own visual language (two ring tracks plus the
/// core's border, glyph-bent arc text, the zodiac wheel at
/// the core) — three layers exactly like the big dial, after
/// the 2026-12-02 user ruling retired the sample's fourth:
///   outer band top    — the profile name
///   outer band bottom — the expiry line (label, date, days)
///   middle band left  — total (label + value)
///   middle band right — remaining (label + value)
///   middle band bottom — the card's whole subtitle
///                       (relative update time · source name)
///   core              — the wheel refresh button over the
///                       live speed run (the two rates side
///                       by side on one arc in the core)
/// The innermost band is gone: the core disc grows to its
/// track radius (0.5433 of the diameter), so the band's
/// content is redistributed onto the middle band and the
/// satellite reads as outer band / middle band / core.
/// All nine of the card's fields are present; nothing is
/// truncated — long arc runs shrink to fit (the dial's own
/// grammar), never ellipsised.
/// Gesture map, the card's own (T372/T390/T432): the wheel
/// refreshes the subscription, the speed run opens the
/// speed-test page, and every other point of the disc takes
/// the shell's whole-page route to the profiles page — the
/// update line is pure display whose taps fall through to
/// the shell, exactly as on the card.
class SubscriptionSatellite extends ConsumerWidget {
  final double diameter;

  const SubscriptionSatellite({super.key, this.diameter = 134});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens =
        context.starRail ??
        StarRailTokens.forBrightness(Theme.of(context).brightness);
    // T511/T512: the satellite reads the same deepened
    // light palette as the big dial (see deepenDialTokens).
    final dialTokens = deepenDialTokens(tokens);
    final profile = ref.watch(currentProfileProvider);
    final half = diameter / 2;

    // The satellite's arc runs and core readouts scale with
    // its diameter (production Ø134 = 1.1167× the Ø120
    // sample), so no glyph is ever clipped by the disc edge.
    final scale = diameter / 120;
    final labelStyle = (context.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: 9 * scale,
          color: dialTokens.textSecondary,
          letterSpacing: 0,
        );
    final valueStyle = (context.textTheme.labelMedium ?? const TextStyle())
        .copyWith(
          fontSize: 9.5 * scale,
          fontWeight: FontWeight.w600,
          color: dialTokens.textPrimary,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        );

    CustomPaint arcRun(
      _ArcLayout layout,
      double bandFraction,
      double centerAngleDeg,
      bool bottom,
      String signature,
    ) {
      return CustomPaint(
        painter: _ArcTextPainter(
          layout: layout,
          radius: half * bandFraction,
          centerAngleDeg: centerAngleDeg,
          bottom: bottom,
          signature: signature,
        ),
        child: const SizedBox.expand(),
      );
    }

    final visuals = <Widget>[
      // The disc body: the satellite's own glass face, so the
      // big dial's rings never show through it where the two
      // overlap. T511/T512: no rim — the frameless ruling
      // reaches the satellite too, so the disc has a fill and
      // nothing else; the ring tracks and the core border
      // carry the structure, like the big dial's.
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dialTokens.surface.withValues(alpha: 0.94),
          ),
        ),
      ),
      Positioned.fill(
        child: _OrbitRings(
          active: profile != null,
          tokens: dialTokens,
          ringFractions: orbitSatelliteRingFractions,
        ),
      ),
      // The core's circle, drawn under the core's buttons.
      // T511/T512 (user ruling 2026-12-02): the satellite is
      // three layers like the big dial — the core disc grows
      // to the innermost track's radius (0.5433 of the
      // diameter), so the innermost band is the core itself
      // and its border is the third stroked circle. The
      // middle band's centre-line stays 0.65, so the usage
      // runs do not move.
      Center(
        child: Container(
          width: diameter * 0.5433,
          height: diameter * 0.5433,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dialTokens.surface.withValues(alpha: 0.92),
            border: Border.all(
              color: dialTokens.glowLine.withValues(
                alpha: dialTokens.brightness == Brightness.light ? 0.55 : 0.35,
              ),
              width: 1.2,
            ),
          ),
        ),
      ),
    ];

    if (profile == null) {
      visuals.add(
        Positioned.fill(
          child: arcRun(
            _layoutArcText(
              [
                _ArcTextSegment(
                  appLocalizations.profile,
                  valueStyle.copyWith(fontSize: 10.5 * scale),
                ),
              ],
              letterSpacing: 0.8 * scale,
            ),
            orbitOuterBandFraction,
            270,
            false,
            'satNull|${valueStyle.color}',
          ),
        ),
      );
    } else {
      final usage = ProfileUsage.of(profile);
      final name = profile.label ?? profile.id;
      visuals.add(
        Positioned.fill(
          child: arcRun(
            _layoutArcText(
              [
                _ArcTextSegment(
                  name,
                  valueStyle.copyWith(fontSize: 10.5 * scale),
                ),
              ],
              letterSpacing: 0.8 * scale,
              maxAdvance: half * orbitOuterBandFraction * 1.95,
              fitToMax: true,
            ),
            orbitOuterBandFraction,
            270,
            false,
            'satName|$name',
          ),
        ),
      );
      if (usage != null) {
        final expiryText = _satelliteExpiryText(usage);
        final expiryColor =
            subscriptionRemainingPresentation(context, usage).color;
        visuals.add(
          Positioned.fill(
            child: arcRun(
              _layoutArcText(
                [
                  _ArcTextSegment(
                    '${appLocalizations.usageExpiryLabel} ',
                    labelStyle,
                  ),
                  _ArcTextSegment(
                    expiryText,
                    valueStyle.copyWith(color: expiryColor),
                  ),
                ],
                letterSpacing: 0.8 * scale,
                // T511/T512: the expiry's span is 2.4, not
                // 2.0 — the English label + date + day count
                // ("Expires 2027-11-22 (353 days)") needs
                // ~172dp and the 2.0 span (130dp) ate the
                // label down to "Expir…" even at the fit
                // floor (T480: every readout shows whole).
                // The outer band carries nothing else down
                // here, so the wider bottom arc has no
                // neighbour to meet.
                maxAdvance: half * orbitOuterBandFraction * 2.4,
                fitToMax: true,
              ),
              orbitOuterBandFraction,
              90,
              true,
              'satExpiry|${appLocalizations.usageExpiryLabel} $expiryText',
            ),
          ),
        );
        visuals.add(
          Positioned.fill(
            child: arcRun(
              _layoutArcText(
                [
                  _ArcTextSegment(
                    '${appLocalizations.usageTotalLabel} ',
                    labelStyle,
                  ),
                  _ArcTextSegment(usage.totalText, valueStyle),
                ],
                letterSpacing: 0.8 * scale,
                // T511/T512: the side runs' span is 2.1,
                // not 1.45 — the English labels need it
                // ("Total 1024.00 GB" shrank to "To…" at
                // 1.45, and "Remaining 1024.00 GB" still
                // lost its tail at 1.9, even at the fit
                // floor). The runs sit 20° up from dead
                // left/right (200°/340°, mirrored) so the
                // bottom arc keeps its clear gap — the
                // middle band's three runs need 337dp of a
                // 274dp band at full size, so the spans are
                // what buys the room.
                maxAdvance: half * orbitMiddleBandFraction * 2.1,
                fitToMax: true,
              ),
              orbitMiddleBandFraction,
              200,
              false,
              'satTotal|${appLocalizations.usageTotalLabel} ${usage.totalText}',
            ),
          ),
        );
        final remaining = usage.remaining;
        if (remaining != null) {
          final remainingText = TrafficValue(value: remaining).show;
          visuals.add(
            Positioned.fill(
              child: arcRun(
                _layoutArcText(
                  [
                    _ArcTextSegment(
                      '${appLocalizations.usageRemainingLabel} ',
                      labelStyle,
                    ),
                    _ArcTextSegment(remainingText, valueStyle),
                  ],
                  letterSpacing: 0.8 * scale,
                  maxAdvance: half * orbitMiddleBandFraction * 2.1,
                  fitToMax: true,
                ),
                orbitMiddleBandFraction,
                340,
                false,
                'satRem|${appLocalizations.usageRemainingLabel} $remainingText',
              ),
            ),
          );
        }
      }
      // T511/T512: the innermost band is retired with the
      // satellite's fourth layer — the update time rides the
      // middle band's bottom arc, at the same 8.5 size it
      // had. The card's subtitle joined the time to the
      // source name, but the source name does not fit the
      // middle band with both side runs in full (the three
      // runs need 337dp of a 274dp band) and the name arc
      // already carries the profile's name up top — so the
      // painted subtitle is the time alone, and the full
      // "time · source" line lives in the satellite's
      // semantics label (and one tap away, on the profiles
      // page). The side runs sit 20° up so the bottom arc
      // keeps a clear gap on both sides.
      final subtitle = profile.lastUpdateDate?.lastUpdateTimeDesc ?? '';
      if (subtitle.isNotEmpty) {
        visuals.add(
          Positioned.fill(
            child: arcRun(
              _layoutArcText(
                [
                  _ArcTextSegment(
                    subtitle,
                    labelStyle.copyWith(fontSize: 8.5 * scale),
                  ),
                ],
                letterSpacing: 0.8 * scale,
                maxAdvance: half * orbitMiddleBandFraction * 1.45,
                fitToMax: true,
              ),
              orbitMiddleBandFraction,
              90,
              true,
              'satSub|$subtitle',
            ),
          ),
        );
      }
    }

    // The painted subtitle carries the update time alone
    // (see above); the full "time · source" line rides the
    // satellite's semantics label, so the source name stays
    // reachable to assistive tech — and one tap away, on the
    // profiles page the shell tap opens.
    final semanticsUsage = profile == null
        ? null
        : ProfileUsage.of(profile);
    final semanticsSubtitle = [
      if ((profile?.lastUpdateDate?.lastUpdateTimeDesc ?? '').isNotEmpty)
        profile!.lastUpdateDate!.lastUpdateTimeDesc,
      if ((semanticsUsage?.primarySourceName ?? '').isNotEmpty)
        semanticsUsage!.primarySourceName!,
    ].join(' · ');

    final satellite = SizedBox.square(
      dimension: diameter,
      child: Stack(
        children: [
          // The shell tap, under everything (the card's map:
          // inner zones win their own areas, every other point
          // of the disc goes to the profiles page).
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => globalState.appController.toProfiles(),
              ),
            ),
          ),
          Positioned.fill(child: IgnorePointer(child: Stack(children: visuals))),
          Center(
            child: _SatelliteCore(tokens: dialTokens, diameter: diameter),
          ),
        ],
      ),
    );
    if (semanticsSubtitle.isEmpty) return satellite;
    return Semantics(label: semanticsSubtitle, child: satellite);
  }
}

/// The satellite core's interactive stack: the zodiac wheel
/// refresh button over the live speed readout — the
/// subscription card's two inner gesture zones, at satellite
/// scale, keeping their own taps (refresh / speed-test page)
/// exactly as on the card.
///
/// T512 follow-up (user ruling 2026-12-02): the two speeds
/// no longer run as straight rows — they bend along the
/// core's own arc, laid out with the same arc-text
/// machinery as every other run on the dial. A second
/// ruling the same day put them side by side on ONE
/// bottom arc centred on 90° — download first, upload
/// after the ' · ' joiner — the big dial's bottom-run
/// form, instead of two concentric arcs. One layout
/// fits the pair to the arc's span together, so the two
/// rates always match in size. The stack is sized to
/// the core disc itself, so the arc painter's canvas
/// centre is the core's centre and the run stays
/// concentric with the border it bends inside.
class _SatelliteCore extends ConsumerWidget {
  final StarRailTokens tokens;
  final double diameter;

  const _SatelliteCore({required this.tokens, required this.diameter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // T511/T512: the core's readouts scale with the
    // satellite's diameter (see SubscriptionSatellite).
    final scale = diameter / 120;
    final profile = ref.watch(currentProfileProvider);
    final canRefresh =
        profile != null &&
        !profile.isUpdating &&
        !(profile.type == ProfileType.file &&
            profile.providerSubscriptions.isEmpty);

    final half = diameter / 2;
    // The core disc's own diameter (see the disc in
    // SubscriptionSatellite): this stack fills it exactly,
    // so the centre of every canvas below is the core's
    // centre.
    final coreDiameter = diameter * 0.5433;
    final speedRadius = half * orbitSatelliteSpeedFraction;

    // The styles zero their letter spacing, like every
    // other style on the dial: the arc layout adds its
    // own spacing between glyphs, and the theme's
    // built-in labelSmall spacing would otherwise leak
    // into every glyph's advance and eat the fit budget.
    final valueStyle = (context.textTheme.labelSmall ?? const TextStyle())
        .copyWith(
          fontWeight: FontWeight.w600,
          fontSize: 9.5 * scale,
          color: tokens.textPrimary,
          letterSpacing: 0,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
    final unitStyle = (context.textTheme.labelSmall ?? const TextStyle())
        .copyWith(
          fontSize: 8 * scale,
          color: tokens.textSecondary,
          letterSpacing: 0,
        );

    _ArcLayout speedsLayout(Traffic traffic) {
      // One run, both rates: arrow + value + unit per
      // rate, the big dial's ' · ' joiner between them.
      // The letter spacing runs tighter than the bands'
      // 0.8: inside the core's small radius every point of
      // advance costs fit scale, and the pair must stay at
      // the satellite's small-text tier, not shrink toward
      // the fit floor. flexSegment is the download value —
      // each rate's own flex segment when they rode apart —
      // so past the fit floor the first value gives ground
      // before anything else does.
      return _layoutArcText(
        [
          _ArcTextSegment(
            '↓',
            valueStyle.copyWith(color: tokens.secondary),
          ),
          _ArcTextSegment(' ${traffic.down.showValue}', valueStyle),
          _ArcTextSegment(' ${traffic.down.showUnit}/s', unitStyle),
          _ArcTextSegment(' · ', unitStyle),
          _ArcTextSegment(
            '↑',
            valueStyle.copyWith(color: tokens.textSecondary),
          ),
          _ArcTextSegment(' ${traffic.up.showValue}', valueStyle),
          _ArcTextSegment(' ${traffic.up.showUnit}/s', unitStyle),
        ],
        letterSpacing: 0.4 * scale,
        maxAdvance: speedRadius * orbitSatelliteSpeedSpanRad,
        flexSegment: 1,
        fitToMax: true,
      );
    }

    CustomPaint speedRun(_ArcLayout layout, double radius, String signature) {
      return CustomPaint(
        painter: _ArcTextPainter(
          layout: layout,
          radius: radius,
          centerAngleDeg: 90,
          bottom: true,
          signature: signature,
        ),
        child: const SizedBox.expand(),
      );
    }

    final buttonSize = 26 * scale;
    // The tap zone starts just under the refresh button and
    // runs to the core's bottom edge: the same division the
    // straight rows kept (button, then the readout's own
    // zone, the disc's remaining rim to the shell tap).
    final zoneTop = 2 * scale + buttonSize + 1;

    return SizedBox.square(
      dimension: coreDiameter,
      child: Stack(
        children: [
          // The speed arc, repainted on the one-second
          // tick like the straight rows were. The readout is
          // painted, so its line also rides a semantics
          // label (the dial's own pattern for painted runs).
          Positioned.fill(
            child: ValueListenableBuilder<int>(
              valueListenable: dashboardRefreshManager.tick1s,
              builder: (_, _, _) {
                final traffics = ref.read(trafficsProvider).list;
                final traffic = traffics.isEmpty ? Traffic() : traffics.last;
                return Semantics(
                  container: true,
                  label:
                      '↓ ${traffic.down.show}/s · ↑ ${traffic.up.show}/s',
                  child: speedRun(
                    speedsLayout(traffic),
                    speedRadius,
                    'satSpeeds|${traffic.down.show}/s · ${traffic.up.show}/s',
                  ),
                );
              },
            ),
          ),
          // The readout's tap zone (the speed-test page),
          // over the arcs it presents.
          Positioned(
            left: 4 * scale,
            right: 4 * scale,
            top: zoneTop,
            bottom: 0,
            child: Material(
              type: MaterialType.transparency,
              borderRadius: BorderRadius.circular(StarRailRadius.pill),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    BaseNavigator.push(context, const SpeedTestPage()),
              ),
            ),
          ),
          // The refresh button, top centre of the core.
          Positioned(
            left: 0,
            right: 0,
            top: 2 * scale,
            child: Center(
              child: IconButton(
                onPressed: canRefresh
                    ? () => refreshProfileSubscription(context, ref, profile)
                    : null,
                tooltip: appLocalizations.update,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(
                  minWidth: buttonSize,
                  minHeight: buttonSize,
                  maxWidth: buttonSize,
                  maxHeight: buttonSize,
                ),
                icon: ZodiacWheelUpdateIcon(
                  updating: profile?.isUpdating ?? false,
                  dimmed: !canRefresh && !(profile?.isUpdating ?? false),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
