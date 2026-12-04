import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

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
import 'traced_bands.dart';
import 'traced_infinity.dart';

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

class OrbitHomeHero extends ConsumerWidget {
  const OrbitHomeHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    // bottom-right clear for the guardian watermark.
    // T512 v2 (2026-12-03) anchored the satellite to
    // a taller hero's lower-left; T512 v3 (same day,
    // user: the pulled-apart pair reads inharmonious —
    // 「这比例不谐调」) supersedes both placements: the
    // two dials compose an infinity sign — the big dial
    // upper-right, the Ø213 satellite lower-left, their
    // centres on one diagonal, rims kissing at the
    // diagonal's midpoint so the two outlines flow as
    // one ∞ — and the pair, as one group, sits centred
    // in the hero's height. The shield is clipped to a
    // halo disc around each dial, so the backdrop's
    // watermark layers stay visible everywhere else.
    // T512 v4 (same day, user, on the generated ∞
    // concept sketch — the meaning is right, now lay
    // it out properly): the kiss becomes a true
    // crossing. The centres close to 245 so the two
    // outer tracks cross at two points, and two weave
    // patches alternate the over-under: between the
    // dial and the satellite, a clean-field slug erases
    // the dial's track where the satellite's track
    // crosses it at 130° (satellite over dial); above
    // the satellite, a second slug plus a redrawn dial
    // track segment carries the dial over the
    // satellite at 318°. The node run steps aside for
    // the crossing sector (see _ArcNodeItem).
    // T512 v5 (same day, user, on a reference image
    // approved over the diagonal concept): the ∞
    // stands upright — dial upper loop, satellite
    // lower loop, tracks crossing at the waist (dial
    // frame 86.7°/104.2°), the same two weave patches
    // re-aimed at the new crossings (satellite over
    // dial at 104.2°, dial over satellite at the
    // satellite-frame 288.6° crossing). The vertical
    // closing is gentler (253 down the axis): the
    // satellite's track bottoms out at 150.8 from the
    // dial's centre, clear of the node run's ink, so
    // the node run reclaims its centred 90° seat.
    // The
    // two cards that used to sit under the hero are gone:
    // the unlock check and the toolbox live as the two
    // side entries inside the dial's inner band, and the
    // subscription card's nine fields live in the
    // satellite (see SubscriptionSatellite).
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final diameter = math.min(width, orbitDiameterCap);
        // T512 v3 (T512 infinity composition, user
        // 2026-12-03: compose the two dials as an
        // infinity sign — 「用无限的符号组合」): the dial
        // sits upper-right, the satellite lower-left,
        // their centres on one diagonal at the kiss
        // distance (the radii's sum less the 2dp kiss),
        // so the rims meet at the diagonal's midpoint
        // and the two outlines read as one ∞. The
        // diagonal is as shallow as the column allows:
        // at 65° the pair's horizontal span just fills
        // the column; on a narrower column the span
        // clamps and the diagonal steepens at the same
        // kiss distance instead of pushing a rim off
        // the edge. The hero keeps the body height
        // (v2's real-screen frame) and the pair, as one
        // group, centres in it — the screen reads full
        // by the group's own mass and balance, not by
        // pulling the two dials apart.
        // T512 v4: the distance closes to the true
        // crossing (see orbitInfinityDistanceRatio);
        // the diagonal, the clamping and the group
        // centring are v3's, unchanged.
        // T512 v5 (same day, user, on a reference
        // image approved as the canonical form —
        // 「这个造型就很酷」, superseding the diagonal):
        // the ∞ stands upright. The dial is the upper
        // loop, centred in the column; the satellite is
        // the lower loop, dropped straight down the
        // axis by the vertical distance and shifted a
        // touch left (see the constants), so the pair
        // reads as the reference's vertical figure —
        // two three-line loops whose tracks cross at
        // the waist — while the lower-right watermark
        // zone stays clear. The satellite's span nests
        // inside the dial's, so the dial's width is the
        // group's; the pair centres in the hero's
        // height as before.
        // T512 v8 (same day, user's final ruling on
        // the v3 concept image + the real-device dark
        // screenshot, diagonal direction corrected
        // 06:17: 「大盘左上、卫星右下」): the diagonal
        // returns — dial upper-left, satellite
        // lower-right — but the dials no longer touch:
        // the centres open to orbitRibbonDistanceRatio
        // (330 at D=320, a 63.5dp rim gap) and the ∞ is
        // carried by a glass ribbon laid around the
        // pair (see _InfinityRibbonPainter), crossing
        // once in the gap, its leaf tips at the
        // diagonal's upper-left and lower-right ends.
        // Every entry, band and tap zone of both dials
        // is the production layout's, unmoved; v7's
        // four-ring satellite and the teardrop warps
        // are retired, and with the rims apart the
        // v4/v5 ring-crossing weave patches retire
        // too. The diagonal's sideways run is v3's
        // clamp: the pair's horizontal span (sideways
        // run + the two radii) just fills the column;
        // a narrower column clamps the run and the
        // axis steepens at the same centre distance.
        // The pair centres as one group in the hero's
        // height, as since v3. The guardian trio keeps
        // its production seat at the page's lower-right
        // corner, outside the satellite and below the
        // ribbon's lower tip (see the painter for the
        // tip length that clearance sets).
        // T512 v9 (same day, user 2026-12-03 07:19,
        // two-image ruling; home-design-spec.md is the
        // single source): the dials' seats, sizes and
        // the 330 distance are v8's, unchanged — what
        // changes is the ribbon's form (figure ①'s own
        // ∞: leaf tips off the axis, one shared waist,
        // see the painter) and the guardian trio's
        // seat, which moves to the page's lower-left
        // corner (see zodiac_guardians.dart).
        // T512 v15 (user ruling 2026-12-03, 做法定版）:
        // the composition is the traced figure itself
        // (traced_infinity.dart) — one rigid rotation
        // onto the page diagonal and one scale; the two
        // holes' poles are the discs' centres and the
        // ink's bbox, rotated with the figure, centres
        // in the hero. Each disc's painted box is its
        // traced outline's own extent square about its
        // pole; the sizes the faces are built from are
        // the fraction bases (see the constants).
        var axisScale = diameter / 320;
        var figureScale = orbitTracedFigureScale * axisScale;
        final rho = (orbitTracedAxisDeg - _tracedBetaDeg) * math.pi / 180;
        final cosRho = math.cos(rho);
        final sinRho = math.sin(rho);
        // The traced frame's placement: the dial pole
        // lands on the origin; every other point rides
        // the same rotation and scale (the ribbon
        // painter applies the identical map).
        Offset place(Offset norm) {
          final d = norm - tracedDialPole;
          return Offset(
                d.dx * cosRho - d.dy * sinRho,
                d.dx * sinRho + d.dy * cosRho,
              ) *
              figureScale;
        }

        // T512 v17: the group centres on the rotated
        // ink's own bbox, measured over the figure
        // loops' points — centring on the ink bbox
        // RECTANGLE's rotated corners (the v15/v16 way)
        // skewed the group left: the rectangle's empty
        // corners (the figure is diagonal, its bbox
        // corners are) pushed the true ink to a 2dp left
        // margin against 31dp on the right. Measured on
        // the loops, the margins balance.
        (Offset, Offset) measureInk() {
          var min = place(tracedFigureLoops.first.first);
          var max = min;
          for (final loop in tracedFigureLoops) {
            for (final point in loop) {
              final p = place(point);
              min = Offset(
                math.min(min.dx, p.dx),
                math.min(min.dy, p.dy),
              );
              max = Offset(
                math.max(max.dx, p.dx),
                math.max(max.dy, p.dy),
              );
            }
          }
          return (min, max);
        }

        var (inkMin, inkMax) = measureInk();
        // T512 follow-up (PR #130 CI, narrow columns):
        // the traced figure's ink bbox is 378.8dp wide
        // at full scale — wider than a 320/360dp column,
        // so the strands ran past the page edge (probe
        // at 360dp: strand pixels on both screen edges,
        // the satellite name cut mid-word). Scale the
        // whole composition uniformly to the column:
        // figure, faces, type and hit zones all shrink
        // by the same factor, so every seat angle,
        // distance and proportion is preserved and no
        // strand is ever cut by the page edge. At 393dp+
        // the fit is 1 and nothing moves — all pinned
        // geometry (t456/t458/t396/t511/t466/t480) runs
        // at 400dp+ viewports.
        final columnFit = math.min(
          1.0,
          width / (inkMax.dx - inkMin.dx),
        );
        if (columnFit < 1) {
          axisScale *= columnFit;
          figureScale *= columnFit;
          (inkMin, inkMax) = measureInk();
        }
        final groupWidth = inkMax.dx - inkMin.dx;
        final groupHeight = inkMax.dy - inkMin.dy;
        final screenHeight = MediaQuery.sizeOf(context).height;
        final height = math.max(
          screenHeight - orbitHeroTopAllowance - orbitHeroBottomAllowance,
          groupHeight,
        );
        final groupLeft = (width - groupWidth) / 2;
        final groupTop = (height - groupHeight) / 2;
        final dialCenter = Offset(
          groupLeft - inkMin.dx,
          groupTop - inkMin.dy,
        );
        final satelliteCenter = dialCenter + place(tracedSatellitePole);
        final isLight = Theme.of(context).brightness == Brightness.light;
        final dialShape = buildTracedShape(
          satellite: false,
          scale: figureScale,
          axisDeg: orbitTracedAxisDeg,
        );
        final satelliteShape = buildTracedShape(
          satellite: true,
          scale: figureScale,
          axisDeg: orbitTracedAxisDeg,
        );
        // T512 v16: the painted boxes and the field
        // halo now measure to the strand stack's outer
        // edge (the whole ring is the face now), not
        // the hole's edge as in v15.
        final dialExtent = _tracedExtent(
          dialShape[orbitBandStackOuterKey]!,
        );
        final satelliteExtent = _tracedExtent(
          satelliteShape[orbitBandStackOuterKey]!,
        );
        // T512 follow-up (PR #130 CI): the satellite's
        // extent square (2×175) is wider than a narrow
        // column all by itself, so its layout box could
        // never fit the overflow test's
        // satellite-inside-hero bound at 320–412dp — its
        // right edge ran up to 76dp past the hero. The
        // figure, its seats and its text stay exactly as
        // v17: only the box's width clamps to the column.
        // The box stays centred on the pole and keeps
        // the full extent height, so the hero.bottom −
        // satellite.bottom 25.4dp pin (T456/T511) and the
        // 351.5dp / 71.3° seat (T511) hold; the droplet
        // paints past the narrowed box under Clip.none
        // (see SubscriptionSatellite), so no pixel moves.
        // The shell tap narrows with the box — the
        // droplet's outer slivers stop taking taps at
        // narrow widths; the core zones are untouched.
        final satelliteFrameHalfWidth = math.min(
          satelliteExtent,
          math.min(width - satelliteCenter.dx, satelliteCenter.dx),
        );
        return SizedBox(
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The clean field no longer blankets the
              // whole hero: clipped to a halo disc
              // around each dial, it still keeps the
              // constellation art off the two dials
              // (T357), while the backdrop itself —
              // glyph watermark, guardian figure and
              // name plate in the lower-right the layout
              // reserves for them — stays visible across
              // the rest of the taller hero.
              Positioned.fill(
                child: ClipPath(
                  clipper: _HeroFieldClipper(
                    dialCenter: dialCenter,
                    dialRadius: dialExtent + orbitFieldHalo,
                    satelliteCenter: satelliteCenter,
                    satelliteRadius: satelliteExtent + orbitFieldHalo,
                  ),
                  child: const HeroCleanField(),
                ),
              ),
              // T512 v16: the traced ∞ figure paints
              // ABOVE both discs (it is the top layer of
              // the stack below) — at the waist the two
              // discs' boxes overlap, and the strands
              // must keep their traced form and weave
              // there instead of being covered by a
              // disc's glass. Pure decoration: it
              // carries no entry and takes no hits.
              Positioned(
                left: dialCenter.dx - dialExtent,
                top: dialCenter.dy - dialExtent,
                width: dialExtent * 2,
                height: dialExtent * 2,
                child: _OrbitCore(
                  shape: dialShape,
                  baseDiameter: orbitTracedDialBaseDiameter * axisScale,
                  extent: dialExtent * 2,
                  coreFraction: orbitTracedDialCoreFraction,
                  ringFractions: const [],
                ),
              ),
              Positioned(
                left: satelliteCenter.dx - satelliteFrameHalfWidth,
                top: satelliteCenter.dy - satelliteExtent,
                child: SubscriptionSatellite(
                  diameter: orbitTracedSatelliteBaseDiameter * axisScale,
                  shape: satelliteShape,
                  frameSize: Size(
                    satelliteFrameHalfWidth * 2,
                    satelliteExtent * 2,
                  ),
                  speedFraction: orbitTracedSatelliteSpeedFraction,
                  ringFractions: const [],
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _InfinityRibbonPainter(
                      dialCenter: dialCenter,
                      satelliteCenter: satelliteCenter,
                      scale: figureScale,
                      isLight: isLight,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// T512 v3: the hero clean field's mask — a halo
/// disc around each of the two dials. Everywhere else
/// inside the hero the page backdrop itself shows
/// through: glyph watermark, guardian figure and name
/// plate included.
class _HeroFieldClipper extends CustomClipper<Path> {
  final Offset dialCenter;
  final double dialRadius;
  final Offset satelliteCenter;
  final double satelliteRadius;

  const _HeroFieldClipper({
    required this.dialCenter,
    required this.dialRadius,
    required this.satelliteCenter,
    required this.satelliteRadius,
  });

  @override
  Path getClip(Size size) {
    return Path()
      ..addOval(Rect.fromCircle(center: dialCenter, radius: dialRadius))
      ..addOval(
        Rect.fromCircle(center: satelliteCenter, radius: satelliteRadius),
      );
  }

  @override
  bool shouldReclip(_HeroFieldClipper oldClipper) {
    return oldClipper.dialCenter != dialCenter ||
        oldClipper.dialRadius != dialRadius ||
        oldClipper.satelliteCenter != satelliteCenter ||
        oldClipper.satelliteRadius != satelliteRadius;
  }
}

/// T512 v8: the ∞ ribbon of the user's final
/// ruling — a glass band laid around the separated
/// pair, in the v3 concept sketch's material (mint →
/// cyan → deep-sea-blue, translucent, glowing). The
/// strands wrapped the two round dials from leaf tip
/// to leaf tip and crossed once in the rim gap, the
/// first redrawn over the second on a soft contact
/// shadow (the weave), under a small star flare.
///
/// T512 v9 (T512, user 2026-12-03 07:19, two-image
/// ruling; the single source is hidden_files'
/// home-design-spec.md): the leaf tips left the axis
/// for figure ①'s own seats — up-right of the dial,
/// below-left of the satellite — and the band widened
/// to 32 with its centrelines stepped out.
///
/// T512 v10 (T512, user 2026-12-03 07:59, figure ①
/// re-issued and named — 「造型啊，我要的造型」):
/// v9's two open strands read as streamlines winding
/// past the dials, their rings never closing. Figure
/// ①'s form is two complete ribbon loops, one closed
/// ring around each dial — near-teardrop in shape, a
/// band passing on every side of its dial — joined
/// at one woven waist crossing into a single ∞. The
/// leaf tips are the rings' own extensions, not free
/// band tails: with the picture turned onto the
/// upper-left / lower-right diagonal, the dial ring's
/// tip reaches out to the upper-left and the
/// satellite ring's tip to the lower-right (figure
/// ①'s upright original turned counter-clockwise:
/// its upper-right tip lands upper-left, its
/// lower-left tip lower-right). The painter now
/// traces one lemniscate in two halves — the
/// satellite loop and the dial loop, each an open
/// centreline from the crossing, around its dial and
/// back to the crossing — so every side of each dial
/// carries band, the two halves cross at the waist
/// at a true angle, and the dial loop is redrawn
/// over the satellite loop in a small window on a
/// contact shadow (the weave), under the concept's
/// star flare. Band width rides per anchor: the full
/// 32 around the wraps and through the crossing,
/// tapering to a point at the two leaf tips, which
/// are vertices of their rings. Paint only, static —
/// the ribbon never animates and takes no hits; it
/// is painted under both dials, so a centreline may
/// tuck its inner edge beneath a rim's glass but it
/// never reaches a glyph (the dial's outermost ink
/// tops out at ≈145.6, the satellite's at ≈101.4), a
/// switch or a core. On the satellite's east the
/// page's edge is only ≈123 from its centre, so the
/// loop's outer glow runs off the frame there — the
/// loop itself is closed; the frame crops the glow,
/// as it already did in v9.
/// T512 v11 (T512, user 2026-12-03 08:42, v10 shot
/// down as 「丑」): v10's structure stands — twin
/// closed loops, woven waist, leaf tips at the same
/// seats — but its material and proportion failed:
/// the band read as a thick opaque plastic tube, the
/// loops floated a wide margin off their dials so the
/// whole figure bloated, the dial's green band was
/// flat paint, and the page's floor ran green. The
/// fix is material, not form. The loops pull in to
/// hug their dials (inner-edge clearance to the
/// outermost ink back at v9's verified scale — ≈13–16
/// on the dial, ≈7–9 on the satellite) and the leaf
/// tips lengthen and sharpen (narrow 15-wide shoulders
/// into a 2-wide vertex). The band itself is painted
/// as glass now: a low-alpha layered body the page
/// shows through, a bright rim line on each edge, a
/// specular streak riding the light-side edge — the
/// concept's blown-glass read instead of a filled
/// tube. The glow shrinks and cools toward blue so
/// the floor keeps figure ①'s deep blue-violet key.
/// T512 v12 (T512, user 2026-12-03 09:32): the
/// user pinned a new ideal — a multi-strand line ∞
/// (several even-spaced thin lines along the
/// trajectory, tapering at the ends, mint → cyan →
/// blue down the figure). The glass band is retired
/// wholesale: the painter below now runs four thin
/// strands along these same centrelines, converging
/// at the leaf vertices as the width profile closes,
/// crossing the waist as continuous lines. Figure
/// ① remains the reference for the dial faces'
/// material only.
/// T512 v13 (T512, user 2026-12-03 09:40/09:44):
/// v12 still drew v11's twin closed circles with
/// strands on them — the wrong family. The reference
/// is a lemniscate: two teardrop loops of one
/// continuous figure-eight, three strands, a woven
/// waist, open staggered ends. v13 rebuilt the
/// painter on a single closed spline trajectory.
/// T512 v14 (T512, user 2026-12-03 10:06/10:07):
/// two rulings land together. The discs themselves
/// become teardrops following the figure (see
/// [buildTracedShape]), and the bundle's ends are
/// corrected against the reference once more: the
/// strands are OPEN curves with four staggered tip
/// sites — the two far caps and both waist flanks —
/// not a closed loop with two tails glued on. The
/// painter below therefore draws the trajectory's
/// three strands with the waist weave, plus one open
/// arc per loop riding a pitch outside its flank and
/// ending in two tapered tips of its own; the
/// trajectory, its anchors and the discs' contours
/// share the one geometry defined next.
/// T512 v15 shared geometry: there is none — by the
/// user's 做法定版 ruling (2026-12-03, after v14 was shot
/// down as 「太糟糕了」) the figure's geometry is TRACED
/// from the reference image, never constructed: no
/// lemniscate, no Catmull-Rom anchors, no polar offsets.
/// The traced loops, the two holes' band contours, the
/// poles and the inradii live in traced_infinity.dart;
/// what follows is only the frame arithmetic that seats
/// them on the page (one rigid rotation + one scale,
/// shared by the painter and both discs).

/// The figure's own axis angle in the traced frame
/// (upper pole -> lower pole), degrees.
final double _tracedBetaDeg =
    math.atan2(
      tracedSatellitePole.dy - tracedDialPole.dy,
      tracedSatellitePole.dx - tracedDialPole.dx,
    ) *
    180 /
    math.pi;

/// A traced outline's extent: its farthest sample from
/// the pole — the disc's painted box is the square of
/// twice this about the pole.
double _tracedExtent(TeardropContour contour) =>
    contour.points.map((p) => p.distance).reduce(math.max);

/// Cumulative arc lengths of a cyclic sample ring (one
/// extra entry: arc.last is the full cycle length).
List<double> _cyclicArc(List<Offset> points) {
  final arc = <double>[0];
  for (var i = 1; i <= points.length; i++) {
    arc.add(
      arc.last + (points[i % points.length] - points[i - 1]).distance,
    );
  }
  return arc;
}

/// T512 v14: one teardrop contour of a disc — the
/// ribbon trajectory's own loop, offset inward by the
/// depth the band fraction implies, closed at its
/// waist-side point, and expressed in the disc's own
/// frame (centre at the origin, dp at the disc's
/// rendered diameter, ordered by increasing screen
/// polar angle so arc position grows with polar
/// angle). The discs are teardrops now (user ruling
/// 2026-12-03 10:06: 「盘跟着图走」— the disc follows
/// the figure, its belly outward, narrowing toward
/// the waist), and every band, ring line and arc run
/// of the disc rides these contours instead of
/// circles; the core stays a circle at the belly
/// centre, as ruled.
class TeardropContour {
  /// The contour's samples, centre at the origin.
  final List<Offset> points;

  /// Cumulative arc length at each sample (arc[i] is
  /// the length at points[i]; the closing segment back
  /// to points.first completes [total]).
  final List<double> arc;

  /// Each sample's screen polar angle in degrees,
  /// unwrapped to increase along [points] (the first
  /// sample's angle is in [0, 360), later ones may
  /// exceed 360).
  final List<double> polars;

  final double total;

  /// Identity for painter repaint checks: everything
  /// the contour was built from.
  final String key;

  const TeardropContour._(
    this.points,
    this.arc,
    this.polars,
    this.total,
    this.key,
  );

  /// The point at arc position [s] (wraps cyclically).
  Offset pointAt(double s) {
    final n = points.length;
    var x = s % total;
    if (x < 0) x += total;
    var lo = 0;
    var hi = n - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      if (arc[mid] <= x) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    final i = lo;
    final segLen = (i + 1 < n ? arc[i + 1] : total) - arc[i];
    final t = segLen <= 0 ? 0.0 : (x - arc[i]) / segLen;
    return Offset.lerp(points[i], points[(i + 1) % n], t)!;
  }

  /// The arc position whose polar angle is [deg]
  /// (degrees, screen polar). The contour is star-
  /// convex about its centre and its samples are
  /// polar-ordered, so the crossing is unique up to
  /// the samples' sub-degree wiggle.
  double arcAtPolar(double deg) {
    final n = points.length;
    var target = deg % 360;
    if (target < 0) target += 360;
    while (target < polars.first) {
      target += 360;
    }
    while (target >= polars.first + 360) {
      target -= 360;
    }
    for (var i = 0; i < n; i++) {
      final a = polars[i];
      final b = i + 1 < n ? polars[i + 1] : polars.first + 360;
      if (target >= a && target <= b) {
        final span = b - a;
        final t = span <= 0 ? 0.0 : (target - a) / span;
        final arcB = i + 1 < n ? arc[i + 1] : total;
        return arc[i] + (arcB - arc[i]) * t;
      }
    }
    return 0;
  }

  /// The point at polar angle [deg] — the contour's
  /// seat for an item the circular face placed by
  /// angle alone.
  Offset pointAtPolar(double deg) => pointAt(arcAtPolar(deg));

  /// The outward unit normal at arc position [s]:
  /// perpendicular to the tangent, pointing away from
  /// the centre. Arc position grows with polar angle
  /// (clockwise on screen), so the outward side is
  /// the tangent rotated a quarter turn back.
  Offset outwardNormalAt(double s) {
    final t = pointAt(s + 1.5) - pointAt(s - 1.5);
    final len = t.distance;
    if (len == 0) return const Offset(1, 0);
    final n = Offset(t.dy / len, -t.dx / len);
    final p = pointAt(s);
    return n.dx * p.dx + n.dy * p.dy < 0 ? -n : n;
  }

  /// The contour as a path about [centre].
  Path pathAbout(Offset centre) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = points[i] + centre;
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }
}

/// T512 v15: one traced contour as a [TeardropContour]
/// — the table builder the teardrop versions shared,
/// fed with traced points in the disc's frame (pole at
/// the origin): order by polar angle, drop the samples
/// whose polar angle backtracks against the traversal,
/// resample uniformly by arc length (256 samples) and
/// build the arc/polar tables.
TeardropContour _tracedContourFromPoints(List<Offset> frame, String key) {
  // Order by increasing polar angle: a traced loop may
  // traverse polar-decreasing — reverse it so one
  // convention serves both discs.
  var signed = 0.0;
  for (var i = 0; i < frame.length; i++) {
    final a = frame[i];
    final b = frame[(i + 1) % frame.length];
    signed +=
        (math.atan2(b.dy, b.dx) - math.atan2(a.dy, a.dx) + math.pi) %
            (2 * math.pi) -
        math.pi;
  }
  final ordered = signed < 0 ? frame.reversed.toList() : frame;
  // Polar cleanup: where the outline turns tighter
  // than the samples resolve, a few polar angles
  // backtrack; drop them — the polyline chords across
  // the dip (a few dp at most) and the contour stays
  // star-convex for the polar lookups.
  final unwrapped = <double>[];
  var acc = 0.0;
  var prevA = math.atan2(ordered.first.dy, ordered.first.dx);
  unwrapped.add(prevA);
  for (var i = 1; i < ordered.length; i++) {
    final a = math.atan2(ordered[i].dy, ordered[i].dx);
    var step = a - prevA;
    while (step < -math.pi) {
      step += 2 * math.pi;
    }
    while (step > math.pi) {
      step -= 2 * math.pi;
    }
    acc += step;
    prevA = a;
    unwrapped.add(unwrapped.first + acc);
  }
  final cleaned = <Offset>[];
  var runningMax = double.negativeInfinity;
  for (var i = 0; i < ordered.length; i++) {
    if (unwrapped[i] < runningMax - 0.5 * math.pi / 180) continue;
    runningMax = math.max(runningMax, unwrapped[i]);
    cleaned.add(ordered[i]);
  }
  // Resample uniformly by arc length (256 samples)
  // and build the tables.
  final arcRaw = _cyclicArc(cleaned);
  final total = arcRaw.last;
  const sampleCount = 256;
  final points = <Offset>[];
  var seg = 0;
  for (var sIdx = 0; sIdx < sampleCount; sIdx++) {
    final x = total * sIdx / sampleCount;
    while (seg < cleaned.length - 1 && arcRaw[seg + 1] < x) {
      seg++;
    }
    final segLen = arcRaw[seg + 1] - arcRaw[seg];
    final t = segLen <= 0 ? 0.0 : (x - arcRaw[seg]) / segLen;
    points.add(
      Offset.lerp(cleaned[seg], cleaned[(seg + 1) % cleaned.length], t)!,
    );
  }
  final arc = <double>[
    for (var i = 0; i < sampleCount; i++) total * i / sampleCount,
  ];
  final polars = <double>[];
  var unwrappedDeg = 0.0;
  var prev = math.atan2(points.first.dy, points.first.dx) * 180 / math.pi;
  if (prev < 0) prev += 360;
  polars.add(prev);
  for (var i = 1; i < sampleCount; i++) {
    var deg = math.atan2(points[i].dy, points[i].dx) * 180 / math.pi;
    if (deg < 0) deg += 360;
    var step = deg - prev;
    while (step < -180) {
      step += 360;
    }
    while (step > 180) {
      step -= 360;
    }
    unwrappedDeg += step;
    prev = deg;
    polars.add(polars.first + unwrappedDeg);
  }
  return TeardropContour._(points, arc, polars, total, key);
}

/// T512 v15 (user ruling 2026-12-03, 做法定版）: one
/// disc's band contours, from the traced hole (see
/// traced_infinity.dart): each ladder fraction's traced
/// loop carried from the figure's frame into the disc's
/// screen frame — rotated by (axisDeg − the figure's
/// own axis angle) about the hole's pole and scaled by
/// [scale] (dp per traced unit). The 0.97 contour IS
/// the hole itself: the disc's outer edge is the loop's
/// inner edge, the disc fills its loop exactly.
Map<double, TeardropContour> buildTracedShape({
  required bool satellite,
  required double scale,
  required double axisDeg,
}) {
  // T512 v16: the band contours (traced_bands.dart)
  // overlay the v15 ladder — the two gap midlines take
  // the 0.8633/0.65 keys, the v16 inner ladder takes
  // 0.5433/0.4367, and the glass/stack edges ride the
  // extra keys (1.21 stack outer edge, 1.31–1.34 gap
  // edges). The traced figure itself is untouched.
  final contours = satellite
      ? {...tracedSatelliteContours, ...tracedSatelliteBandContours}
      : {...tracedDialContours, ...tracedDialBandContours};
  final pole = satellite ? tracedSatellitePole : tracedDialPole;
  final rho = (axisDeg - _tracedBetaDeg) * math.pi / 180;
  final cosRho = math.cos(rho);
  final sinRho = math.sin(rho);
  return {
    for (final e in contours.entries)
      e.key: _tracedContourFromPoints(
        [
          for (final p in e.value)
            Offset(
              ((p.dx - pole.dx) * cosRho - (p.dy - pole.dy) * sinRho) *
                  scale,
              ((p.dx - pole.dx) * sinRho + (p.dy - pole.dy) * cosRho) *
                  scale,
            ),
        ],
        'trace|${satellite ? 'sat' : 'dial'}|${e.key}|$scale|$axisDeg',
      ),
  };
}

/// The standalone seat (the satellite's default shape
/// when no hero seats it): the traced shape at the
/// size whose equivalent diameter — twice the hole's
/// inradius over the 0.97 line — is [diameter], on the
/// seat [phiDeg] names (the pair's axis at phiDeg − 90,
/// the v14 convention kept for the default caller).
Map<double, TeardropContour> buildTeardropShape({
  required bool satellite,
  required double diameter,
  required double phiDeg,
}) {
  final inradius = satellite
      ? tracedSatelliteInradius
      : tracedDialInradius;
  return buildTracedShape(
    satellite: satellite,
    scale: diameter * 0.97 / 2 / inradius,
    axisDeg: phiDeg - 90,
  );
}

/// T512 v15 (user ruling 2026-12-03, 做法定版）: the ∞
/// painter — the traced figure itself, nothing else.
/// One even-odd fill of the reference's own boundary
/// loops (traced_infinity.dart): three strands to a
/// loop, the woven waist gaps, the four open staggered
/// ends — all of it is in the traced loops, so there is
/// no strand, weave or taper machinery left to get
/// wrong. The gradient runs along the figure's axis in
/// the colours sampled off the reference (mint at the
/// top through teal and cyan to blue at the bottom).
/// Pure decoration: it carries no entry and takes no
/// hits.
class _InfinityRibbonPainter extends CustomPainter {
  final Offset dialCenter;
  final Offset satelliteCenter;

  /// The figure's scale: dp per traced unit.
  final double scale;
  final bool isLight;

  const _InfinityRibbonPainter({
    required this.dialCenter,
    required this.satelliteCenter,
    required this.scale,
    required this.isLight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final axis = satelliteCenter - dialCenter;
    final rho =
        math.atan2(axis.dy, axis.dx) - _tracedBetaDeg * math.pi / 180;
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final loop in tracedFigureLoops) {
      for (var i = 0; i < loop.length; i++) {
        final p = loop[i];
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
    }
    canvas.save();
    canvas.translate(dialCenter.dx, dialCenter.dy);
    canvas.rotate(rho);
    canvas.scale(scale);
    canvas.translate(-tracedDialPole.dx, -tracedDialPole.dy);
    // The gradient, in the traced frame: down the
    // figure's axis from the ink's top centre to its
    // bottom centre, in the reference's sampled colours.
    final cx = tracedInkBbox.center.dx;
    final shader = ui.Gradient.linear(
      Offset(cx, tracedInkBbox.top),
      Offset(cx, tracedInkBbox.bottom),
      const [
        Color(0xFF35F476),
        Color(0xFF14E7C4),
        Color(0xFF09D3ED),
        Color(0xFF0BA4F8),
      ].map((c) => c.withValues(alpha: 0.95)).toList(),
      const [0, 0.38, 0.68, 1],
    );
    if (!isLight) {
      // A soft under-glow in deep sky (dark floor
      // only), drawn from the same fill — the weave
      // gaps and the open ends stay open in the glow
      // too. The sigma is in traced units: 4.5 dp at
      // the reference scale.
      // T512 v17: the strands are thinned (see
      // traced_infinity.dart), so the glow firms up a
      // step — the thin lines keep their presence on
      // the dark floor from the glow, as the ruling
      // (2026-12-03 12:40) prescribes.
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFF38BDF8).withValues(alpha: 0.36)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            4.5 / orbitTracedFigureScale,
          ),
      );
    }
    canvas.drawPath(path, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InfinityRibbonPainter oldDelegate) =>
      oldDelegate.dialCenter != dialCenter ||
      oldDelegate.satelliteCenter != satelliteCenter ||
      oldDelegate.scale != scale ||
      oldDelegate.isLight != isLight;
}

/// The subscription satellite's geometry.
/// SAMPLE (T512 satellite-bigger, user 2026-12-03: the
/// Ø134 satellite reads too small on a real device) —
/// v1 stepped the diameter 134 → 176 on the kiss formula.
/// T512 v2 (same day, user-fixed size and real-screen
/// composition): the satellite is two thirds of the big
/// dial — Ø213 at D=320 (320 × 2/3) — anchored to the
/// hero's lower-left while the hero took the body
/// height. T512 v3 (same day, user: the pulled-apart
/// pair reads inharmonious — compose the two dials as
/// an infinity sign, 「用无限的符号组合」): the size
/// stays Ø213, but the placement is the ∞ diagonal —
/// dial upper-right, satellite lower-left, centres on
/// one diagonal at the kiss distance (264.5 at D=320:
/// the radii's sum 266.5 less the same 2dp kiss the
/// pair has always kept), rims meeting at the
/// diagonal's midpoint, the pair centred as one group
/// in the hero's height. The diagonal runs at 65° —
/// the shallowest angle at which the pair's span still
/// fits the column; narrower columns steepen it at the
/// same kiss distance (see OrbitHomeHero). The v1/v2
/// placement constants are retired; the pre-sample
/// polar pair below stays declared for the production
/// hero-height test that reads it.
const orbitSatelliteDiameterRatio = 213 / 320;

/// T512 v4 (T512, user 2026-12-03, on the approved
/// ∞ concept sketch — 「这个意思对了，但是做好排版」):
/// the kiss is retired. v3's 264.5 (radii sum 266.5
/// less 2) left the two dials merely touching at one
/// tangent point — two separate circles, not an ∞.
/// The centres now close to 245, a 21.5dp overlap, so
/// the two 0.97 ring tracks genuinely cross at two
/// points (dial-frame 100°/130°, satellite-frame
/// 318°/272°) and the pair reads as one lemniscate.
/// 245 is also the clearance optimum: the satellite's
/// outer track bottoms out at 141.7 from the dial's
/// centre — inside the outer band but short of every
/// other band — and the dial's outer track bottoms
/// out at 85 from the satellite's centre, crossing
/// only its outer band, never the usage band (inner
/// edge 80.6). The weave at the two crossings is
/// painted by the hero's two weave patches (see
/// OrbitHomeHero): at the 130° crossing the satellite
/// passes over the dial, at the 318° crossing the
/// dial passes over the satellite — the alternating
/// over-under of a real ∞.
const orbitInfinityDistanceRatio = 245 / 320;
const orbitInfinityAngleRad = 65 * math.pi / 180;

/// T512 v5 (T512, user 2026-12-03, reference image
/// approved as the canonical form — the upright ∞):
/// the satellite drops straight down from the dial's
/// centre by 253 (centres 254.1 apart with the
/// sideways shift below; the discs overlap 12.4 along
/// the centre line) and shifts 24 left. The distance
/// is the vertical waist's clearance point: the two
/// outer tracks cross at dial-frame 86.7°/104.2° —
/// close enough together to read as the figure's
/// single waist knot, far enough apart for the weave
/// patches to alternate across them — while the
/// satellite's track bottoms out at 150.8 from the
/// dial's centre, 5.7 clear of the node run's ink
/// (tops out at ≈145.1), so the node run keeps its
/// centred seat; and the dial's track bottoms out at
/// 98.9 from the satellite's centre, crossing only
/// its outer band. The 24 left shift keeps the lower
/// loop's right edge 15 clear of the glyph
/// watermark's zone (the guardian figure stands below
/// the loop's bottom, clear in height as well).
const orbitVerticalDistanceRatio = 253 / 320;
const orbitVerticalSatelliteDxRatio = -24 / 320;

/// T512 v8 (T512, user's final ruling 2026-12-03):
/// the pair separates for the ribbon — centres 330
/// apart at D=320 (the radii's sum 266.5 plus a
/// 63.5dp rim gap), on v3's 65° diagonal clamped to
/// the column. The v4/v5 weave sectors retire with
/// the ring crossings they served: at this distance
/// the two dials' tracks never meet, and the only
/// crossing left is the ribbon's own, in the gap.
const orbitRibbonDistanceRatio = 330 / 320;

/// T512 v15 (user ruling 2026-12-03, 做法定版）: the
/// traced figure's seat — its scale at the reference
/// width (dp per traced unit; the source image's height
/// is 1) and the page diagonal the discs' axis stands
/// on (dial -> satellite, degrees below horizontal).
/// The fit, computed from the traced data: at this
/// scale the rotated ink stands 884 tall (inside the
/// 914 capture with the hero's top padding), both
/// traced discs clear the 379 column with their span
/// centred (dial x 22..233, satellite x 139..357), and
/// all four open ends land inside the column; the ink
/// bbox's empty corners overhang and the strand sweeps
/// clip at the hero's edges, as the reference's own
/// sweeps leave its frame.
/// T512 v16 (user ruling 2026-12-03, 排版定版）: the
/// composition pulls back to the v13 magnitude — the
/// discs are the page's protagonists, the whole strand
/// stack stays inside the column and nothing clips at
/// the page edges. At this scale the rotated ink stands
/// 643 tall and 388 wide (inside the 411 column with
/// ~11 to spare on each side), the poles stand 330
/// apart, and the dial's long axis (belly to tip,
/// strand stack included) measures ≈330 — the Ø320
/// class the ruling names.
/// T512 v17 (user rulings 2026-12-03 12:34 + 12:40):
/// the figure data is regenerated (see
/// traced_infinity.dart) — strands thinned, loops
/// re-proportioned (dial ×1.05, satellite ×0.92). The
/// seat scale first rose to 760 with the room the
/// thinning freed, but at 760 the dial belly's ink
/// crosses the page's left edge (measured on the v17
/// first render: strand pixels at x=0 over a ~80dp
/// stretch), so the scale settles back at the v16
/// magnitude — with the slimmer figure (ink 0.4253 of
/// frame against v15's 0.4398) the margins land wider
/// than v16's ~11.5 a side, and the poles stand ≈330
/// apart again.
const orbitTracedFigureScale = 733.0;
const orbitTracedAxisDeg = 70.0;

/// T512 v15: the two discs' fraction bases — the
/// diameter every band budget, font scale and core is
/// computed from (the painted boxes are the traced
/// outlines' own extent squares, larger). The dial's
/// base is set by its core: the core's content is
/// fixed-size (power glyph + state + runtime, ≈Ø76
/// minimum), so the base makes the core Ø80
/// (80 / orbitCoreFraction). The satellite's base is
/// set by its glyph scale on a near-equal hole; its
/// core keeps orbitSatelliteCoreFraction of the base
/// (Ø80 as well).
/// T512 v16: the dial's base grows 242 → 300 — the
/// whole-ring layout's runs ride the gap bands outside
/// the hole, and the base carries their budgets, font
/// scales and the core. The core itself is Ø90 at this
/// seat (see orbitTracedDialCoreFraction): the v16
/// inner ladder (kappa 0.25) keeps its flank 52 clear
/// of the core's 45 radius, and the fixed-size core
/// content (power glyph + state + runtime) fits whole.
/// T512 v17: the dial's base reaches the full 320 —
/// every dial font back at its production size before
/// fit — and the satellite's base rises 160 → 205
/// (0.962 of its Ø213 production seat), so every
/// satellite readout renders at 0.962 of production
/// before its fit, and fit is scale-invariant here (the
/// runs' budgets and their text grow together), which
/// keeps every satellite size at ≥0.9 of production.
/// The satellite core grows with the base to Ø102.5
/// (orbitSatelliteCoreFraction of the base); the v17
/// ladder's flank ≈53.6 at the settled figure scale
/// keeps clear of the core's 51.25 radius, and the
/// speeds' arc (0.38 of the core) plus their glyph
/// height stay inside the disc.
const orbitTracedDialBaseDiameter = 320.0;
const orbitTracedSatelliteBaseDiameter = 205.0;

/// T512 v16: the hero dial's core fraction (the
/// standalone/production face keeps orbitCoreFraction).
const orbitTracedDialCoreFraction = 0.30;

/// T512 v16 seat adjustments the teardrop forces
/// (measured on the traced bands, see the v16 report):
/// the node run and the bottom stats run centre off
/// the bottom point so no glyph wraps the dial's tip
/// (the tip stands at polar 70° on the bottom runs'
/// contours); the system-proxy row centres at 112° for
/// the same reason; the satellite's name run centres
/// at 288° so its first glyph clears the satellite's
/// tip (polar 250° on its outer gap band).
/// T512 v17: the name centre moves 288° → 330° and
/// its span trims 1.74 → 1.50 nominal radii (at the
/// satellite call site) — on the first v17 render the
/// name's first glyphs sat under the waist-side open
/// strand end, which lands on the outer band at polar
/// ≈290° (measured on the golden; the run spans ≈64°
/// of polar, so its low end must start past ≈300°).
/// The run now rides the satellite's top-right
/// shoulder; the span trim costs fit here and in
/// production alike (the seat code is shared), so the
/// rendered size ratio to production is unchanged.
const orbitTracedNodeCenterDeg = 118.0;
const orbitTracedStatsBottomDeg = 122.0;
const orbitTracedSysRowCenterDeg = 112.0;
const orbitTracedSatNameCenterDeg = 330.0;

/// T512 v16: the band map's extra keys (see
/// traced_bands.dart) — the strand stack's outer edge
/// and the two gap bands' edges, for the glass painter,
/// the painted boxes and the field clipper.
const orbitBandStackOuterKey = 1.21;
const orbitBandGapOutOuterKey = 1.31;
const orbitBandGapOutInnerKey = 1.32;
const orbitBandGapInOuterKey = 1.33;
const orbitBandGapInInnerKey = 1.34;

/// T512 v15: the hero satellite's speed-run radius
/// fraction. At the traced seat the glyphs ride the
/// 160/120 scale against an Ø80 core: the standalone
/// 0.40 puts the fixture run's ink 1.6dp past the
/// core's inner lip (probe-measured), so the hero
/// seat tightens the radius to 0.38 — ink ≈0.5dp
/// inside the lip on the fixture pair. The standalone
/// seat keeps 0.40 (its widest pair fits whole).
const orbitTracedSatelliteSpeedFraction = 0.38;
const orbitHeroTopAllowance = 96.0;
const orbitHeroBottomAllowance = 88.0;
const orbitFieldHalo = 24.0;
const orbitSatelliteDistanceRatio = 246 / 320;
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

/// SAMPLE (T512 material ruling, user 2026-12-03): both
/// cores — the big dial's and the satellite's — are
/// translucent now, under the same material logic as the
/// bands: the clean field shows through the core disc
/// too, and the border ring stays. The near-opaque
/// surface @0.92 the two cores used to share is retired;
/// this one alpha serves both dials.
const orbitCoreSurfaceAlpha = 0.5;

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
/// T512 v11: the wide glass band's span — from the
/// innermost track out to the outermost, so the
/// shipping face's outer and middle lanes both ride
/// on figure ①'s glass; the inner lane gets a fainter
/// tint of the same material inside the third track.
const orbitWideBandInnerFraction = 0.5433;
const orbitWideBandOuterFraction = 0.97;
const orbitInnerTintInnerFraction = 0.345;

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

/// T512 v14: the satellite core disc's diameter as
/// a fraction of the satellite's — 0.5433 while the
/// face was circular (the disc grew to the innermost
/// track, 2026-12-02 ruling), stepped in to 0.50 with
/// the teardrop: the inner track is a teardrop
/// contour now, dipping to ≈0.47 of the half-size on
/// the flanks, and a 0.5433 circle's rim would cut
/// across the middle runs' ink where they swing
/// toward the waist (probe-measured box clearance
/// −5.1/−7.0 at the old size). At 0.50 every middle
/// run's ink clears the rim (report, fourteenth
/// version) and the speed run still lands inside.
const orbitSatelliteCoreFraction = 0.50;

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
///
/// T512 v3 (T512, user 2026-12-03): at Ø213 the
/// run's ink outer edge all but touched the core
/// border's inner lip (raster-measured margin
/// ≈0.0dp), so the radius steps in — 0.46 → 0.43.
/// The fit is bought with radius × span, so the
/// radius alone cannot pay for the margin: the
/// widest run (both rates at 1023.50 MB/s) would
/// fall under the 0.7 fit floor and truncate. The
/// span cap below widens to pay the fit back —
/// at 0.43 × 4.6 the widest case fits at ≈0.76,
/// the standing fixture rides at full size, and
/// its ink outer edge lands ≈1.4dp inside the lip
/// (raster-measured; see the sample report).
/// T512 v14: 0.43 → 0.40, the companion step to
/// the core disc's move to 0.50 (see
/// orbitSatelliteCoreFraction): at the smaller disc
/// the run's ink outer edge keeps ≈1.6dp inside the
/// border's inner lip, and the span cap below still
/// pays the fit (the widest pair fits at ≈0.81).
/// T512 v15: this stays the standalone seat's
/// calibration (probe-verified: the widest pair fits
/// at 0.706, ink 1.55 inside the lip); the hero's
/// traced seat overrides it with
/// orbitTracedSatelliteSpeedFraction (see there).
const orbitSatelliteSpeedFraction = 0.40;

/// The speed run's span cap, in radians of arc: the
/// combined run is two readouts wide, so its cap is
/// wider than a single rate's was. The layout's
/// fit-to-span shrinks the pair together to the cap
/// (never truncating above the shared fit floor), so
/// a fast link's wide readout bends wider instead of
/// running off the core's sides. T512 v3: 4.0 →
/// 4.6, the companion step to the radius's move
/// above (see orbitSatelliteSpeedFraction).
const orbitSatelliteSpeedSpanRad = 4.6;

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
/// T512 v17: the reserved air trims 5° → 2.5° — on
/// the traced hole the flanks' free sectors run short
/// (the teardrop's arc concentrates at the belly), and
/// the toolbox label fell to fit 0.785 against it; the
/// trimmed air plus a tighter entry letter spacing (at
/// the hero call sites) bring it back over 0.9 without
/// moving any seat.
const orbitSideEntrySectorAirDeg = 2.5;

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

  /// T512 v14: the disc's teardrop contours keyed by
  /// fraction — when set, the tracks follow them
  /// instead of circles (the core keeps its circle).
  final Map<double, TeardropContour>? contours;

  const OrbitPainter({
    required this.active,
    required this.glowLine,
    this.ringFractions = orbitRingFractions,
    this.isLight = false,
    this.contours,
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
      final paint = Paint()
        ..color = glowLine.withValues(
          alpha: active ? ringAlphas[index] : (isLight ? 0.16 : 0.10),
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = index == 0 ? 2.2 : 1.4;
      final contour = contours?[fraction];
      if (contour != null) {
        canvas.drawPath(contour.pathAbout(center), paint);
      } else {
        canvas.drawCircle(center, half * fraction, paint);
      }
    }
  }

  @override
  bool shouldRepaint(OrbitPainter oldDelegate) =>
      oldDelegate.active != active ||
      oldDelegate.glowLine != glowLine ||
      oldDelegate.ringFractions != ringFractions ||
      oldDelegate.isLight != isLight ||
      oldDelegate.contours?.length != contours?.length ||
      (contours ?? const {}).entries.any(
        (e) => oldDelegate.contours?[e.key]?.key != e.value.key,
      );
}

/// T512 v16 (T512, user ruling 2026-12-03, 排版定版）:
/// the whole-ring layout's glass — the dial face's
/// base colour lives ONLY on the three usable faces:
/// the outer gap band, the inner gap band and the
/// hole's inner ring, each a region between two
/// traced contours. The three strands get no glass at
/// all: they are the bands' boundary lines, and the
/// traced figure paints them, in their traced form,
/// on top of everything. One vertical gradient and
/// one diagonal sheen wash the union of the regions;
/// T512 v17: with the gap bands' glass withdrawn,
/// this painter now backs only each disc's hole inner
/// ring (see the call sites); the specular streak that
/// rode the inner gap band is retired with it. (The v11
/// _WideBandPainter is retired with the layout it
/// backed.)
class _TracedGlassPainter extends CustomPainter {
  /// (outer, inner) contour pairs, outermost first.
  final List<(TeardropContour, TeardropContour)> regions;
  final List<Color> colors;
  final double alpha;

  const _TracedGlassPainter({
    required this.regions,
    required this.colors,
    required this.alpha,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final body = Path()..fillType = PathFillType.evenOdd;
    Rect? rect;
    for (final (outer, inner) in regions) {
      body
        ..addPath(outer.pathAbout(center), Offset.zero)
        ..addPath(inner.pathAbout(center), Offset.zero);
      for (final p in outer.points) {
        final r = Rect.fromCenter(center: p + center, width: 0, height: 0);
        rect = rect == null ? r : rect.expandToInclude(r);
      }
    }
    final bounds = rect ?? Rect.fromCircle(center: center, radius: 1);
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final c in colors) c.withValues(alpha: alpha)],
        ).createShader(bounds),
    );
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.13),
            Colors.white.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.10),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(_TracedGlassPainter oldDelegate) =>
      oldDelegate.alpha != alpha ||
      oldDelegate.regions.length != regions.length ||
      regions.indexed.any(
        (e) =>
            oldDelegate.regions[e.$1].$1.key != e.$2.$1.key ||
            oldDelegate.regions[e.$1].$2.key != e.$2.$2.key,
      );
}

class _OrbitRings extends StatelessWidget {
  final bool active;
  final StarRailTokens tokens;
  final List<double> ringFractions;

  /// T512 v14: teardrop contours for the tracks
  /// (see [OrbitPainter.contours]).
  final Map<double, TeardropContour>? contours;

  const _OrbitRings({
    required this.active,
    required this.tokens,
    this.ringFractions = orbitRingFractions,
    this.contours,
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
          contours: contours,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _OrbitCore extends ConsumerStatefulWidget {
  /// T512 v14: the dial's teardrop contours, built by
  /// the hero from the ∞ geometry at this dial's seat.
  final Map<double, TeardropContour> shape;

  /// T512 v15: the fraction base the face's sizes are
  /// computed from (the traced disc's base diameter) and
  /// the painted extent (the traced outline's own
  /// extent square). Null outside the hero, where the
  /// laid-out square is both.
  final double? baseDiameter;
  final double? extent;

  /// T512 v16: the core's fraction of the base at
  /// this seat (the hero's traced seat passes
  /// orbitTracedDialCoreFraction; elsewhere the
  /// production orbitCoreFraction).
  final double? coreFraction;

  /// T512 v16: the ring tracks at this seat — the
  /// hero passes none: the traced strands ARE the
  /// tracks now (the whole-ring layout), so the dial
  /// draws no ring lines of its own.
  final List<double>? ringFractions;

  const _OrbitCore({
    required this.shape,
    this.baseDiameter,
    this.extent,
    this.coreFraction,
    this.ringFractions,
  });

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
          // T512 v15: the sizes ride the fraction base
          // (the traced disc's base diameter); the painted
          // square is the traced outline's extent.
          final diameter =
              widget.baseDiameter ??
              math.min(constraints.maxWidth, orbitDiameterCap);
          final coreDiameter =
              diameter * (widget.coreFraction ?? orbitCoreFraction);
          // T512 v16: the painted box's half — the
          // frame every hit target's centre is expressed
          // in (the painters centre on the box; the
          // targets must too, or they drift by the
          // base/box difference).
          final frameHalf = (widget.extent ?? diameter) / 2;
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
          final sysLabelTotal = _switchRowLabel(
            context,
            appLocalizations.systemProxy,
            scale,
            innerRadius,
          ).layout.total;
          final tunLabel = system.isAndroid
              ? appLocalizations.vpn
              : appLocalizations.tun;
          final tunLabelTotal = _switchRowLabel(
            context,
            tunLabel,
            scale,
            innerRadius,
          ).layout.total;
          // T512 v14: the sectors are arc lengths on
          // the innermost band's teardrop contour. Each
          // switch row spans its (label + gap + switch)
          // arc centred on the bottom/top point; the
          // free sectors are what the two rows leave on
          // each side — the circular face's degree
          // sectors carried into arc space, so they
          // track any locale exactly as before.
          final innerContour = widget.shape[orbitInnerBandFraction]!;
          final rowGapArc =
              innerRadius * orbitSwitchLabelGapDeg * math.pi / 180;
          final rowSwitchArc =
              innerRadius * orbitSwitchSpanDeg * math.pi / 180;
          final sBottom = innerContour.arcAtPolar(
            orbitTracedSysRowCenterDeg,
          );
          final sTop = innerContour.arcAtPolar(270);
          final sysRowArc = sysLabelTotal + rowGapArc + rowSwitchArc;
          final tunRowArc = tunLabelTotal + rowGapArc + rowSwitchArc;
          final leftLo = sBottom + sysRowArc / 2;
          final leftHi = sTop - tunRowArc / 2;
          final rightLo = sTop + tunRowArc / 2;
          final rightHi = sBottom - sysRowArc / 2 + innerContour.total;
          final airArc =
              innerRadius * orbitSideEntrySectorAirDeg * math.pi / 180;
          final leftCenterArc = (leftLo + leftHi) / 2;
          // T512 v17: the widths wrap-correct against
          // the contour's total — the v17 ladder contours
          // walk the other way round, so the raw
          // differences come out negative / over-total;
          // the true free sectors measure 76.2 (the west
          // flank, arc-starved where the teardrop runs
          // steep) and 164.9 (the east flank).
          final leftWidthArc =
              (leftHi - leftLo) % innerContour.total;
          final rightCenterArc = (rightLo + rightHi) / 2;
          final rightWidthArc =
              (rightHi - rightLo) % innerContour.total;
          return SizedBox.square(
            dimension: widget.extent ?? diameter,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // T512 v11: figure ①'s wide glass band
                // under the shipping bands — the outer
                // and middle lanes ride on green glass;
                // every item keeps its shipping seat
                // (08:44 ruling).
                // T512 v12 (09:32 ruling): the green
                // lives on this ring band only — the
                // inner lane's green tint layer is gone,
                // so the inner zone and the core keep
                // the shipping face's own layered base
                // colours (deep base on dark, light base
                // on light) instead of reading as one
                // filled green disc.
                // T512 v16 (排版定版）: the glass no
                // longer fills one wide band — it backs
                // exactly the three usable faces of the
                // whole-ring layout: the outer gap band,
                // the inner gap band and the hole's
                // inner ring (hole edge to the glass
                // inner contour). The three strands stay
                // bare: the traced figure paints over
                // them on top of everything.
                // T512 v17 (user ruling 2026-12-03
                // 12:44): the gap bands carry NO colour
                // at all — their glass is withdrawn
                // whole, the type sits straight on the
                // page's own ground (light type on the
                // dark floor, dark type on the light
                // floor), and colour lives on the strands
                // alone. Only the hole's inner ring
                // keeps its face base, as before.
                Positioned.fill(
                  child: CustomPaint(
                    painter: _TracedGlassPainter(
                      regions: [
                        (
                          widget.shape[orbitWideBandOuterFraction]!,
                          widget.shape[orbitWideBandInnerFraction]!,
                        ),
                      ],
                      colors: const [
                        Color(0xFF6EE7B7),
                        Color(0xFF34D399),
                        Color(0xFF0D9488),
                      ],
                      alpha: tokens.brightness == Brightness.light
                          ? 0.92
                          : 0.84,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: _OrbitRings(
                    active: displayStart,
                    tokens: tokens,
                    ringFractions:
                        widget.ringFractions ?? orbitRingFractions,
                    contours: widget.shape,
                  ),
                ),
                Positioned.fill(
                  child: _ArcGroupItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
                Positioned.fill(
                  child: _ArcModeItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
                Positioned.fill(
                  child: _ArcTunItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
                Positioned.fill(
                  child: _ArcSysProxyItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
                // T470: the four readouts ride the middle band
                // (see _ArcStatsItem).
                Positioned.fill(
                  child: _ArcStatsItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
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
                    frameHalf: frameHalf,
                    labelLetterSpacingFactor: 1.0,
                    contour: innerContour,
                    centerArc: rightCenterArc,
                    // T512 v17: capped by the roomier
                    // sector — this entry sits in the
                    // arc-starved west sector (see the
                    // toolbox call below).
                    maxUnitArc:
                        math.max(leftWidthArc, rightWidthArc) - airArc,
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
                    frameHalf: frameHalf,
                    labelLetterSpacingFactor: 1.0,
                    contour: innerContour,
                    centerArc: leftCenterArc,
                    // T512 v17: the toolbox sits in the
                    // EAST free sector (164.9 of arc) and
                    // is capped by it — through v16 it was
                    // capped by the west sector's width by
                    // an arc-space mix-up and its label
                    // fell to the readable floor (fit
                    // 0.785). The unlock entry sits in the
                    // west sector (76.2, arc-starved) and
                    // keeps the same generous cap: its unit
                    // overflows that sector by ≈8dp onto
                    // the two switch segments' ends, which
                    // the renders show clear by ≥4dp in
                    // both themes — the alternative, a
                    // 0.78-fit label, is the worse fault
                    // against the size floor.
                    maxUnitArc: rightWidthArc - airArc,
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
                Positioned.fill(
                  child: _ArcNodeItem(
                    diameter: diameter,
                    shape: widget.shape,
                    frameHalf: frameHalf,
                  ),
                ),
                Container(
                  width: coreDiameter,
                  height: coreDiameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // T512 v17 (user ruling 2026-12-03
                    // 12:42): the core's ring line is
                    // gone — the power glyph and its
                    // readouts sit straight on the disc
                    // face over this faint same-family
                    // base tint, fused with the teardrop
                    // instead of wearing a circle of
                    // their own. The tap target, the
                    // press ripple and the long-press are
                    // unchanged; only the standing ring
                    // is retired.
                    color: tokens.surface.withValues(
                      alpha: orbitCoreSurfaceAlpha,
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
                        // T512 follow-up (PR #130 CI): the core's
                        // content is fixed-size while the disc
                        // shrinks with the figure's narrow-column
                        // fit — at 320dp the disc is 73dp and the
                        // label's 80dp column overflowed by 7dp.
                        // Scale the content with the disc so it
                        // always fits; at full size the factor
                        // is 1 and nothing moves.
                        contentScale:
                            coreDiameter /
                            (orbitTracedDialBaseDiameter *
                                orbitTracedDialCoreFraction),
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
///
/// T512 v14: when [contour] is set the run rides the
/// disc's teardrop contour instead of the circle — the
/// centre is [centerArc] (an arc position on the contour,
/// which the caller resolves from the seat's polar angle),
/// glyphs step along the contour's arc length and stand on
/// its outward normal. [radius] keeps its nominal value
/// (the tests' probes and the layout budgets read it).
class _ArcTextPainter extends CustomPainter {
  final _ArcLayout layout;
  final double radius;
  final double centerAngleDeg;
  final bool bottom;
  final String signature;

  /// T512 v14: the teardrop contour this run rides,
  /// and its centre's arc position on it. Both null on
  /// the circular path.
  final TeardropContour? contour;
  final double? centerArc;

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
    this.contour,
    this.centerArc,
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
    final contour = this.contour;
    if (contour != null) {
      // T512 v14: the teardrop path — glyphs step
      // along the contour's arc and stand on its
      // outward normal (top runs) or against it
      // (bottom runs), the circular painter's own
      // convention carried onto the new outline.
      final sC = centerArc ?? contour.arcAtPolar(centerAngleDeg);
      var consumed = 0.0;
      for (final item in layout.items) {
        final mid = bottom
            ? sC + layout.total / 2 - consumed - item.width / 2
            : sC - layout.total / 2 + consumed + item.width / 2;
        final pos = center + contour.pointAt(mid);
        final painter = item.painter;
        if (painter == null) {
          _paintStatusMarker(canvas, pos, item);
        } else {
          final normal = contour.outwardNormalAt(mid);
          final nu = math.atan2(normal.dy, normal.dx);
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(bottom ? nu - math.pi / 2 : nu + math.pi / 2);
          painter.paint(
            canvas,
            Offset(-painter.width / 2, -painter.height / 2),
          );
          canvas.restore();
        }
        consumed += item.advance;
      }
      return;
    }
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
      oldDelegate.dotSpin != dotSpin ||
      oldDelegate.contour?.key != contour?.key ||
      oldDelegate.centerArc != centerArc;
}

/// One arc switch: a highlighted segment of the band's own
/// track plus the bead riding it (T458定版造型 — no capsule).
/// T512 v14: with [contour] set, the segment and bead ride
/// the teardrop contour between [startArc] and [endArc]
/// (arc positions; [beadArc] the bead's), the degree fields
/// keeping their nominal circular values unused.
class _ArcSwitchPainter extends CustomPainter {
  final double radius;
  final double startDeg;
  final double endDeg;
  final double beadDeg;
  final double strokeWidth;
  final double beadRadius;
  final Color segmentColor;
  final Color beadColor;

  /// T512 v14 teardrop seat (see the class note).
  final TeardropContour? contour;
  final double? startArc;
  final double? endArc;
  final double? beadArc;

  const _ArcSwitchPainter({
    required this.radius,
    required this.startDeg,
    required this.endDeg,
    required this.beadDeg,
    required this.strokeWidth,
    required this.beadRadius,
    required this.segmentColor,
    required this.beadColor,
    this.contour,
    this.startArc,
    this.endArc,
    this.beadArc,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final contour = this.contour;
    if (contour != null) {
      final s0 = startArc!;
      final s1 = endArc!;
      final path = Path();
      final steps = math.max(2, ((s1 - s0) / 2).ceil());
      for (var i = 0; i <= steps; i++) {
        final p = center + contour.pointAt(s0 + (s1 - s0) * i / steps);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = segmentColor,
      );
      canvas.drawCircle(
        center + contour.pointAt(beadArc!),
        beadRadius,
        Paint()..color = beadColor,
      );
      return;
    }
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
      oldDelegate.endDeg != endDeg ||
      oldDelegate.contour?.key != contour?.key ||
      oldDelegate.startArc != startArc ||
      oldDelegate.endArc != endArc ||
      oldDelegate.beadArc != beadArc;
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

  /// T512 v14: an explicit centre (disc-box
  /// coordinates) for targets that sit on a teardrop
  /// contour; when set it replaces the polar seat.
  final Offset? centerOffset;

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
    this.centerOffset,
  });

  @override
  Widget build(BuildContext context) {
    final half = diameter / 2;
    final rad = angleDeg * math.pi / 180;
    final c =
        centerOffset ??
        Offset(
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

/// T512 production port: a hit target shaped as a strip
/// of a teardrop contour. The arc items' painted strips
/// curve with the contour, and at the teardrop's
/// compressed bottom and flanks the axis-aligned
/// rectangles the circular face used reach across the
/// neighbouring band and steal its centre — the side
/// entries' rectangles covered the traffic centre, the
/// node rectangle covered the connections centre. The
/// strip follows the contour, so each target takes only
/// its own band's ground; the widget's box is the
/// strip's bounding box, so finders and centre taps
/// keep working on the same seats.
class _ArcStripHitTarget extends StatelessWidget {
  final TeardropContour contour;
  final double centerArc;
  final double arcSpan;
  final double halfWidth;

  /// The contour's origin in the parent stack's
  /// coordinates (the dial box's centre offset).
  final Offset origin;

  /// The strip's centre point in the parent stack's
  /// coordinates (the contour point at [centerArc],
  /// offset by [origin]). The widget's box keeps the
  /// strip bounding box's size but centres on this
  /// point: a curved strip's bounding-box centre can
  /// fall off the strip entirely (the bottom stats run
  /// wraps the teardrop's compressed bottom), while
  /// the centre point is on the centreline by
  /// construction, so centre taps always land.
  final Offset center;
  final VoidCallback? onTap;
  final String? semanticsLabel;

  const _ArcStripHitTarget({
    super.key,
    required this.contour,
    required this.centerArc,
    required this.arcSpan,
    required this.halfWidth,
    required this.origin,
    required this.center,
    required this.onTap,
    this.semanticsLabel,
  });

  Path _stripPath() {
    const steps = 32;
    final s0 = centerArc - arcSpan / 2;
    final outer = <Offset>[];
    final inner = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final s = s0 + arcSpan * i / steps;
      final p = contour.pointAt(s) + origin;
      final n = contour.outwardNormalAt(s);
      outer.add(p + n * halfWidth);
      inner.add(p - n * halfWidth);
    }
    final path = Path()..moveTo(outer.first.dx, outer.first.dy);
    for (final p in outer.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in inner.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  Widget build(BuildContext context) {
    final path = _stripPath();
    final bounds = path.getBounds();
    final box = Rect.fromCenter(
      center: center,
      width: bounds.width,
      height: bounds.height,
    );
    final local = path.shift(-box.topLeft);
    return Positioned(
      left: box.left,
      top: box.top,
      width: box.width,
      height: box.height,
      child: Semantics(
        container: true,
        button: true,
        label: semanticsLabel,
        child: ClipPath(
          clipper: _FixedPathClipper(local),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _FixedPathClipper extends CustomClipper<Path> {
  final Path path;

  const _FixedPathClipper(this.path);

  @override
  Path getClip(Size size) => path;

  @override
  bool shouldReclip(_FixedPathClipper oldClipper) =>
      oldClipper.path != path;
}

/// The outbound mode's value on the middle band's top arc
/// (function table item 4): the same mode word the retired
/// chip showed, the same tap into the mode sheet — the chip's
/// icon and pill are gone, the word itself bends with the arc.
class _ArcModeItem extends ConsumerWidget {
  final double diameter;

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcModeItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.starRail;
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final half = diameter / 2;
    final boxHalf = frameHalf ?? half;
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
    final contour = shape[orbitMiddleBandFraction]!;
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
              contour: contour,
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
          centerOffset:
              contour.pointAtPolar(270) + Offset(boxHalf, boxHalf),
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcGroupItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    if (mode == Mode.direct) return const SizedBox.shrink();
    final groupName = ref.watch(currentMainGroupNameProvider);
    if (groupName == null) return const SizedBox.shrink();
    final half = diameter / 2;
    final boxHalf = frameHalf ?? half;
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
        final contour = shape[orbitOuterBandFraction]!;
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
                  contour: contour,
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
              centerOffset:
                  contour.pointAtPolar(270) + Offset(boxHalf, boxHalf),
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcNodeItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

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
    final boxHalf = widget.frameHalf ?? half;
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
                centerAngleDeg: orbitTracedNodeCenterDeg,
                bottom: true,
                signature: 'direct|${style.color}|${style.fontSize}',
                contour: widget.shape[orbitOuterBandFraction],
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
      maxAdvance: radius * 1.35,
      dotColor: dotColor,
      // T512 v16: the marker shrinks to the gap
      // band that now carries the run — the band is
      // ~16dp wide at the traced seat, so the marker
      // is 0.05 of the base (15dp), still centred on
      // the band's midline with its 56dp tap zone
      // unchanged. (T480's 0.084 sized it to the old
      // in-hole outer band, which no longer exists.)
      dotDiameter: diameter * 0.05,
      dotGap: 16 * scale,
      dotTrailing: true,
      fitToMax: true,
    );
    // T512 v4 (T512) stepped this run aside to 76°
    // for the diagonal crossing, whose track swept
    // this band down to radius 141.7. T512 v5 (the
    // upright ∞) retires the step-aside: the vertical
    // waist's track bottoms out at 150.8 from the
    // centre, 5.7 clear of the run's ink (tops out at
    // ≈145.1), so the run reclaims its centred seat —
    // the same 90° the direct mode's short run kept
    // throughout.
    // T512 v16: the run centres at 118° on the
    // outer gap band — at 90° its tip-side end wrapped
    // the teardrop's tip (polar 70° on this contour).
    const nodeCenterDeg = orbitTracedNodeCenterDeg;
    final contour = widget.shape[orbitOuterBandFraction]!;
    final dotWidth = layout.items.last.width;
    // T512 v14: the marker's seat on the contour —
    // the run's low-arc end (the bottom run reads from
    // its high end down), the dot's own width in from
    // the end, exactly where the circular face's
    // dotAngleDeg put it.
    final dotArc =
        contour.arcAtPolar(nodeCenterDeg) -
        layout.total / 2 +
        dotWidth / 2;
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
              centerAngleDeg: nodeCenterDeg,
              bottom: true,
              signature:
                  'node|$displayName|$delay|$dotColor|${nameStyle.fontSize}|${layout.fitScale}',
              dotSpin: _spinController,
              dotSpinning: spinning,
              contour: contour,
            ),
          ),
        ),
        _ArcStripHitTarget(
          key: const ValueKey('heroArcNode'),
          contour: contour,
          centerArc: contour.arcAtPolar(nodeCenterDeg),
          arcSpan: layout.total + 24,
          halfWidth: 16,
          origin: Offset(boxHalf, boxHalf),
          center:
              contour.pointAtPolar(nodeCenterDeg) + Offset(boxHalf, boxHalf),
          onTap: () => showGroupProxySheet(context, groupName),
          semanticsLabel: displayName,
        ),
        _ArcHitTarget(
          key: const ValueKey('heroArcNodeLight'),
          diameter: diameter,
          bandFraction: orbitOuterBandFraction,
          angleDeg: nodeCenterDeg,
          width: 56,
          height: 56,
          centerOffset: contour.pointAt(dotArc) + Offset(boxHalf, boxHalf),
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcStatsItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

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
    final boxHalf = widget.frameHalf ?? half;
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

    final contour = widget.shape[orbitMiddleBandFraction]!;

    CustomPaint arcRun(_ArcLayout layout, double centerAngleDeg, bool bottom, String signature) {
      return CustomPaint(
        painter: _ArcTextPainter(
          layout: layout,
          radius: radius,
          centerAngleDeg: centerAngleDeg,
          bottom: bottom,
          signature: signature,
          contour: contour,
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
      maxAdvance: radius * 1.5,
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
    // T512 v14: the two tap zones' centres ride the
    // contour's arc, split from the bottom run's centre
    // by the same advances the circular face converted
    // to angles.
    // T512 v16: the bottom run centres at 122° on
    // the inner gap band, clear of the tip at 70°.
    final sBottom = contour.arcAtPolar(orbitTracedStatsBottomDeg);
    final trafficArc = sBottom + bottomLayout.total / 2 - trafficAdvance / 2;
    final connectionsArc =
        sBottom - bottomLayout.total / 2 + connectionsAdvance / 2;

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
            orbitTracedStatsBottomDeg,
            true,
            'statBottom|$trafficText|$_connections|${labelStyle.color}|${labelStyle.fontSize}|${bottomLayout.fitScale}',
          ),
        ),
        _ArcStripHitTarget(
          key: const ValueKey('heroArcStatMemory'),
          contour: contour,
          centerArc: contour.arcAtPolar(180),
          arcSpan: memoryLayout.total + 16,
          halfWidth: 15,
          origin: Offset(boxHalf, boxHalf),
          center: contour.pointAtPolar(180) + Offset(boxHalf, boxHalf),
          onTap: () => _showMemoryInfoDialog(context),
          semanticsLabel: '${appLocalizations.memoryInfo} $memoryText',
        ),
        _ArcStripHitTarget(
          key: const ValueKey('heroArcStatIntranet'),
          contour: contour,
          centerArc: contour.arcAtPolar(0),
          arcSpan: intranetLayout.total + 16,
          halfWidth: 15,
          origin: Offset(boxHalf, boxHalf),
          center: contour.pointAtPolar(0) + Offset(boxHalf, boxHalf),
          onTap: () => showIntranetIpInfoSheet(context),
          semanticsLabel: '${appLocalizations.intranetIP} $intranet',
        ),
        _ArcStripHitTarget(
          key: const ValueKey('heroArcStatTraffic'),
          contour: contour,
          centerArc: trafficArc,
          arcSpan: trafficAdvance + 16,
          halfWidth: 15,
          origin: Offset(boxHalf, boxHalf),
          center: contour.pointAt(trafficArc) + Offset(boxHalf, boxHalf),
          onTap: () => BaseNavigator.push(context, const TrafficStatsPage()),
          semanticsLabel: '${appLocalizations.todayTraffic} $trafficText',
        ),
        _ArcStripHitTarget(
          key: const ValueKey('heroArcStatConnections'),
          contour: contour,
          centerArc: connectionsArc,
          arcSpan: connectionsAdvance + 16,
          halfWidth: 15,
          origin: Offset(boxHalf, boxHalf),
          center: contour.pointAt(connectionsArc) + Offset(boxHalf, boxHalf),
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the innermost band's teardrop contour
  /// — the row is laid out along its arc (the circular
  /// face's degree layout carried into arc lengths).
  final TeardropContour contour;

  const _ArcSwitchRow({
    required this.diameter,
    required this.label,
    required this.value,
    required this.onToggle,
    required this.onLabelTap,
    required this.bottom,
    required this.switchKey,
    required this.labelKey,
    required this.contour,
    this.frameHalf,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final half = diameter / 2;
    final boxHalf = frameHalf ?? half;
    final scale = diameter / 348;
    final radius = half * orbitInnerBandFraction;
    // The row (switch + gap + label) is centred as a unit on
    // the dial's top or bottom point and laid out from the
    // label's measured width, so a long localised label can
    // never run into its switch — the switch always starts
    // one gap after the label's last glyph. The measurement
    // is shared with the side entries' sector computation
    // (see _switchRowLabel).
    // T512 v14: the layout runs along the teardrop
    // contour's arc — the spans are the circular face's
    // degree spans at this band's nominal radius, read
    // as arc lengths; the switch sits at the row's
    // low-arc end on both rows, the label on the other
    // side of the gap, exactly as the degrees laid out.
    final (style: labelStyle, layout: labelLayout) = _switchRowLabel(
      context,
      label,
      scale,
      radius,
    );
    final gapArc = radius * orbitSwitchLabelGapDeg * math.pi / 180;
    final switchArc = radius * orbitSwitchSpanDeg * math.pi / 180;
    final beadInsetArc = radius * orbitSwitchBeadInsetDeg * math.pi / 180;
    final rowArc = labelLayout.total + gapArc + switchArc;
    final rowCentreArc = contour.arcAtPolar(bottom ? orbitTracedSysRowCenterDeg : 270);
    final switchStartArc = rowCentreArc - rowArc / 2;
    final switchEndArc = switchStartArc + switchArc;
    final double beadOnArc;
    final double beadOffArc;
    final double labelCentreArc;
    if (bottom) {
      labelCentreArc = rowCentreArc + rowArc / 2 - labelLayout.total / 2;
      beadOnArc = switchStartArc + beadInsetArc;
      beadOffArc = switchEndArc - beadInsetArc;
    } else {
      labelCentreArc = switchEndArc + gapArc + labelLayout.total / 2;
      beadOnArc = switchEndArc - beadInsetArc;
      beadOffArc = switchStartArc + beadInsetArc;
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
              centerAngleDeg: bottom ? orbitTracedSysRowCenterDeg : 270,
              bottom: bottom,
              signature:
                  'swlabel|$label|${labelStyle.color}|${labelLayout.total}',
              contour: contour,
              centerArc: labelCentreArc,
            ),
          ),
        ),
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcSwitchPainter(
              radius: radius,
              startDeg: 0,
              endDeg: 0,
              beadDeg: 0,
              strokeWidth: 10 * scale,
              beadRadius: 9 * scale,
              segmentColor: segmentColor,
              beadColor: beadColor,
              contour: contour,
              startArc: switchStartArc,
              endArc: switchEndArc,
              beadArc: value ? beadOnArc : beadOffArc,
            ),
          ),
        ),
        _ArcHitTarget(
          key: labelKey,
          diameter: diameter,
          bandFraction: orbitInnerBandFraction,
          angleDeg: bottom ? orbitTracedSysRowCenterDeg : 270,
          width: labelLayout.total + 32,
          height: 48,
          onTap: onLabelTap,
          centerOffset:
              contour.pointAt(labelCentreArc) + Offset(boxHalf, boxHalf),
        ),
        _ArcHitTarget(
          key: switchKey,
          diameter: diameter,
          bandFraction: orbitInnerBandFraction,
          angleDeg: bottom ? orbitTracedSysRowCenterDeg : 270,
          width: 58,
          height: 58,
          onTap: () => onToggle(!value),
          semanticsLabel: label,
          semanticsToggled: value,
          centerOffset:
              contour.pointAt((switchStartArc + switchEndArc) / 2) +
              Offset(boxHalf, boxHalf),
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcTunItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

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
        contour: shape[orbitInnerBandFraction]!,
        frameHalf: frameHalf,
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
      contour: shape[orbitInnerBandFraction]!,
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

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  /// T512 v14: the disc's teardrop contours.
  final Map<double, TeardropContour> shape;

  const _ArcSysProxyItem({
    required this.diameter,
    required this.shape,
    this.frameHalf,
  });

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
        contour: shape[orbitInnerBandFraction]!,
        frameHalf: frameHalf,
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
      contour: shape[orbitInnerBandFraction]!,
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

  /// The core disc's scale against its 96dp design size —
  /// the content's fixed sizes ride it so the label never
  /// overflows a shrunken disc (see the call site).
  final double contentScale;

  const _CoreContent({
    required this.state,
    required this.displayStart,
    required this.isRestarting,
    required this.isDisabled,
    required this.isSmartStopped,
    required this.tokens,
    required this.runTime,
    required this.contentScale,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final s = contentScale;
    if (isSmartStopped) {
      return _CoreLabel(
        icon: Icons.pause_circle_outline,
        iconColor: colorScheme.outline,
        text: appLocalizations.coreSuspended,
        textColor: colorScheme.outline,
        scale: s,
      );
    }
    if (!state.isInit || isDisabled || isRestarting) {
      return Center(
        child: SpinKitThreeBounce(
          color: tokens.secondary,
          size: 20 * s,
        ),
      );
    }
    if (!state.hasProfile) {
      return _CoreLabel(
        icon: Icons.power_settings_new,
        iconColor: colorScheme.onSurfaceVariant,
        text: appLocalizations.checkOrAddProfile,
        textColor: tokens.textSecondary,
        scale: s,
      );
    }
    if (!displayStart) {
      return _CoreLabel(
        icon: Icons.power_settings_new,
        iconColor: colorScheme.onSurfaceVariant,
        text: appLocalizations.serviceReady,
        textColor: tokens.textSecondary,
        scale: s,
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.power_settings_new,
          size: 30 * s,
          color: tokens.secondary,
        ),
        SizedBox(height: 4 * s),
        Text(
          appLocalizations.coreConnected,
          textScaler: TextScaler.linear(s),
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: tokens.textPrimary,
          ),
        ),
        SizedBox(height: 2 * s),
        // Same 1 s tick the start button's runtime readout uses.
        ValueListenableBuilder<int>(
          valueListenable: dashboardRefreshManager.tick1s,
          builder: (_, _, _) => Text(
            _formatRunTime(runTime()),
            textScaler: TextScaler.linear(s),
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

  /// Same scale as _CoreContent's contentScale — the label's
  /// fixed icon and text ride the disc size.
  final double scale;

  const _CoreLabel({
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12 * scale),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34 * scale, color: iconColor),
          SizedBox(height: 6 * scale),
          Text(
            text,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.linear(scale),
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

  /// T512 v14: the innermost band's teardrop contour,
  /// the unit's centre as an arc position on it, and the
  /// free sector's width as an arc length (the circular
  /// face's degree seats carried into arc space).
  final TeardropContour contour;
  final double centerArc;

  /// The free sector's width in arc length (air already
  /// reserved by the caller): the unit is capped to it,
  /// its label shrinking to fit — so the entry can never
  /// run into the switch rows whatever the locale's
  /// label lengths.
  final double maxUnitArc;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Key entryKey;

  /// The label's letter spacing as a multiple of the
  /// seat scale; the shipping face keeps its 1.5 (the
  /// field default). T512 v17: the traced hero passes
  /// 1.0 — the teardrop's side sectors run short and
  /// the spacing is the cheapest width the label can
  /// give back (see orbitSideEntrySectorAirDeg).
  final double labelLetterSpacingFactor;

  /// T512 v16: the painted box's half-size — hit
  /// targets centre on the box, not on the fraction
  /// base (see _OrbitCore's frameHalf).
  final double? frameHalf;

  const _ArcSideEntry({
    required this.diameter,
    required this.contour,
    required this.centerArc,
    required this.maxUnitArc,
    required this.icon,
    required this.label,
    required this.onTap,
    required this.entryKey,
    this.frameHalf,
    this.labelLetterSpacingFactor = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.starRail;
    final colorScheme = context.colorScheme;
    final half = diameter / 2;
    final boxHalf = frameHalf ?? half;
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
    final gapArc = radius * orbitSwitchLabelGapDeg * math.pi / 180;
    // The unit is capped to its free sector (maxUnitArc,
    // air already reserved by the caller): the medallion
    // and the gap are fixed, so the label takes what is
    // left and shrinks to fit it — the dial's own grammar,
    // never truncated. The 24° floor (in arc length at
    // this band's nominal radius) keeps a readable label
    // even in the narrowest possible sector.
    final labelBudgetArc = math.max(
      radius * 24 * math.pi / 180,
      maxUnitArc - medallionSize - gapArc,
    );
    final labelLayout = _layoutArcText(
      [_ArcTextSegment(label, labelStyle)],
      letterSpacing: labelLetterSpacingFactor * scale,
      maxAdvance: labelBudgetArc,
      fitToMax: true,
    );
    final unitArc = medallionSize + gapArc + labelLayout.total;
    // Reading order on both sides (bottom: false): the
    // first item stands at the unit's low-arc end —
    // medallion first, the label after it. The unit is
    // centred in its free sector (centerArc), not on
    // the side point: in long-label locales the side
    // point falls inside the switch rows' span, and the
    // medallion would cover the neighbouring label
    // (T511 fix, 2026-12-02).
    final medallionArc = centerArc - unitArc / 2 + medallionSize / 2;
    final labelArc = centerArc + unitArc / 2 - labelLayout.total / 2;
    final mCenter = contour.pointAt(medallionArc) + Offset(boxHalf, boxHalf);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _ArcTextPainter(
              layout: labelLayout,
              radius: radius,
              centerAngleDeg: 0,
              bottom: false,
              signature:
                  'sideEntry|$label|${labelStyle.color}|${labelLayout.total}',
              contour: contour,
              centerArc: labelArc,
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
        // T512 production port: the target is the unit's
        // own contour strip, not the unitArc-tall rectangle
        // the circular face used — on the teardrop's flank
        // that rectangle reached down over the bottom
        // stats run and stole the traffic centre.
        _ArcStripHitTarget(
          key: entryKey,
          contour: contour,
          centerArc: centerArc,
          arcSpan: unitArc + 6,
          halfWidth: 16,
          origin: Offset(boxHalf, boxHalf),
          center: contour.pointAt(centerArc) + Offset(boxHalf, boxHalf),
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

/// T512 v16: the satellite shell's clip — the traced
/// ring's own outline (the strand stack's outer edge)
/// instead of the v15 circle. The circle inscribed the
/// extent square and, where the two discs' boxes
/// overlap at the waist, covered the dial's node
/// marker zone; the traced outline stops at the
/// satellite's own strands (its tip ends ~17dp short
/// of the marker), so each disc keeps its own taps.
class _SatelliteShellClipper extends CustomClipper<Path> {
  final TeardropContour contour;

  const _SatelliteShellClipper({required this.contour});

  @override
  Path getClip(Size size) =>
      contour.pathAbout(Offset(size.width / 2, size.height / 2));

  @override
  bool shouldReclip(_SatelliteShellClipper oldClipper) =>
      oldClipper.contour.key != contour.key;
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
///   outer band bottom — the update time (the card's
///                       subtitle, time alone on the face)
///   middle band left  — total (label + value)
///   middle band right — remaining (label + value)
///   middle band bottom — the expiry line (label, date, days)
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

  /// T512 v14: the satellite's teardrop contours.
  /// The hero passes the shape seated on the pair's
  /// diagonal; standalone use builds the default seat
  /// (belly toward 65°, the hero's own diagonal at the
  /// reference width).
  final Map<double, TeardropContour>? shape;

  /// T512 v15: the painted extent — the traced
  /// outline's own extent square about the pole. Null
  /// in standalone use, where the box is [diameter].
  /// The tap shell's inscribed circle is the extent
  /// circle, which contains the teardrop outline, so
  /// the shell's reach matches the disc's own reach.
  /// T512 follow-up (PR #130 CI): the hero passes a
  /// width-clamped frame instead of the extent square —
  /// same full extent height, width clamped to the
  /// column so the box fits the overflow test's
  /// satellite-inside-hero bound. The frame stays
  /// centred on the pole and every painter centres on
  /// the canvas, so the paint is unaffected; it spills
  /// past the narrowed box under Clip.none.
  final Size? frameSize;

  /// T512 v15: the speed run's radius fraction at
  /// this seat (see orbitTracedSatelliteSpeedFraction).
  /// Null keeps the standalone calibration.
  final double? speedFraction;

  /// T512 v16: the ring tracks at this seat — the
  /// hero passes none (the traced strands are the
  /// tracks); standalone keeps the two-track ladder.
  final List<double>? ringFractions;

  const SubscriptionSatellite({
    super.key,
    this.diameter = 213,
    this.shape,
    this.frameSize,
    this.speedFraction,
    this.ringFractions,
  });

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
    // T512 v14: this disc's teardrop contours (see
    // the field note).
    final shape =
        this.shape ??
        buildTeardropShape(satellite: true, diameter: diameter, phiDeg: 155);

    // The satellite's arc runs and core readouts scale with
    // its diameter (sample v2 Ø213 = 1.775× the Ø120
    // base), so no glyph is ever clipped by the disc edge.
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
          contour: shape[bandFraction],
        ),
        child: const SizedBox.expand(),
      );
    }

    final visuals = <Widget>[
      // T512 v11: figure ①'s wide glass band in blue,
      // under the shipping face's own lanes (08:44
      // ruling — the seats are the current face's).
      // T512 v17 (user ruling 2026-12-03 12:44): the
      // gap bands' glass is withdrawn whole, like the
      // dial's — the satellite's runs sit straight on
      // the page's ground and colour lives on the
      // strands alone. Only the hole's inner ring keeps
      // its face base, as before.
      Positioned.fill(
        child: CustomPaint(
          painter: _TracedGlassPainter(
            regions: [
              (
                shape[orbitWideBandOuterFraction]!,
                shape[orbitWideBandInnerFraction]!,
              ),
            ],
            colors: const [
              Color(0xFF7DD3FC),
              Color(0xFF38BDF8),
              Color(0xFF1D4ED8),
            ],
            alpha: dialTokens.brightness == Brightness.light ? 0.92 : 0.84,
          ),
        ),
      ),
      // The disc body: no face fill at all — the satellite
      // takes the big dial's own transparency treatment
      // (SAMPLE, user 2026-12-03: the satellite must be as
      // see-through as the big dial). The dial paints no
      // disc under its bands, only the ring tracks over the
      // clean field; the satellite now does the same, so
      // the page background shows through its bands.
      // The core is a surfaced disc on both dials, and
      // since the same day's material ruling it is
      // translucent on both too — surface at
      // orbitCoreSurfaceAlpha, identical here and on the
      // big core (T512 v17: both cores' border rings
      // are retired by the 2026-12-03 12:42 ruling).
      Positioned.fill(
        child: _OrbitRings(
          active: profile != null,
          tokens: dialTokens,
          ringFractions: ringFractions ?? orbitSatelliteRingFractions,
          contours: shape,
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
      // T512 v14: the disc steps in to
      // orbitSatelliteCoreFraction (see its note) — the
      // track it grew to is a teardrop contour now.
      // T512 v17 (user ruling 2026-12-03 12:42): the
      // core disc's border ring is gone, like the big
      // core's — the wheel and its speed readouts sit
      // straight on the disc face over the faint surface
      // tint, fused with the teardrop; nothing functional
      // changes.
      Center(
        child: Container(
          width: diameter * orbitSatelliteCoreFraction,
          height: diameter * orbitSatelliteCoreFraction,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dialTokens.surface.withValues(alpha: orbitCoreSurfaceAlpha),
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
            orbitTracedSatNameCenterDeg,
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
              maxAdvance: half * orbitOuterBandFraction * 1.50,
              fitToMax: true,
            ),
            orbitOuterBandFraction,
            orbitTracedSatNameCenterDeg,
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
                // T512 v17 production port: at the traced
                // seat the satellite's base is 205, not the
                // standalone 213, and the v16 seating puts
                // the expiry on the middle band with the
                // side runs — the 2.4 budget (159.9 here)
                // falls under the English expiry's floor-fit
                // need (≈185) and the label ellipsized to
                // "Ex…" again (t480 caught it). The span
                // rises to 2.80 (budget 186.6), which lands
                // the fit just above the 0.7 floor with the
                // text whole.
                maxAdvance: half * orbitMiddleBandFraction * 2.80,
                fitToMax: true,
              ),
              orbitMiddleBandFraction,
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
                // T512 v17 production port: with the expiry
                // widened on this same band (see above), the
                // side runs trim to 1.95 and their centres
                // step 6° further from the bottom (206°/334°)
                // — at 2.1/200° the Total run's tail painted
                // over the expiry's head on the traced
                // satellite (t480 golden check). Both side
                // texts still show whole (fit ≈0.89).
                maxAdvance: half * orbitMiddleBandFraction * 1.95,
                fitToMax: true,
              ),
              orbitMiddleBandFraction,
              206,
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
                  // T512 v17 production port: the centre
                  // steps to 334° like the Total run's, but
                  // the span stays 2.1 — "Remaining" is the
                  // longest side label and 1.95 ellipsized
                  // it (t480).
                  maxAdvance: half * orbitMiddleBandFraction * 2.1,
                  fitToMax: true,
                ),
                orbitMiddleBandFraction,
                334,
                false,
                'satRem|${appLocalizations.usageRemainingLabel} $remainingText',
              ),
            ),
          );
        }
      }
      // T512 v16 (排版定版）: the update time moves to
      // the OUTER gap band's bottom arc — the inner gap
      // band's bottom now carries the expiry line (the
      // task book seats total/remaining/expiry together
      // on the middle band). The card's subtitle joined
      // the time to the source name, but the source name
      // does not fit with the side runs in full and the
      // name arc already carries the profile's name up
      // top — so the painted subtitle is the time alone,
      // and the full "time · source" line lives in the
      // satellite's semantics label (and one tap away, on
      // the profiles page).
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
                maxAdvance: half * orbitOuterBandFraction * 1.45,
                fitToMax: true,
              ),
              orbitOuterBandFraction,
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

    final satellite = SizedBox(
      width: frameSize?.width ?? diameter,
      height: frameSize?.height ?? diameter,
      child: Stack(
        // T512 follow-up (PR #130 CI): the frame is
        // width-clamped to the column, so the arc runs'
        // glyphs — which stand a few dp proud of the
        // contour — paint past the box instead of being
        // cut.
        clipBehavior: Clip.none,
        children: [
          // The shell tap, under everything (the card's map:
          // inner zones win their own areas, every other point
          // of the disc goes to the profiles page).
          Positioned.fill(
            child: ClipPath(
              clipper: _SatelliteShellClipper(
                contour: shape[orbitBandStackOuterKey]!,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => globalState.appController.toProfiles(),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                clipBehavior: Clip.none,
                children: visuals,
              ),
            ),
          ),
          Center(
            child: _SatelliteCore(
              tokens: dialTokens,
              diameter: diameter,
              speedFraction: speedFraction ?? orbitSatelliteSpeedFraction,
            ),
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

  /// The speed run's radius fraction at this seat
  /// (orbitSatelliteSpeedFraction standalone, the
  /// traced seat's override in the hero).
  final double speedFraction;

  const _SatelliteCore({
    required this.tokens,
    required this.diameter,
    required this.speedFraction,
  });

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
    final coreDiameter = diameter * orbitSatelliteCoreFraction;
    final speedRadius = half * speedFraction;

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
