/// T516 (production, 2026-12-03): the upright ribbon
/// figure-8 home hero, built to the user's
/// construction prompt (t516-construction-prompt-
/// 2026-12-03.md, the ruling spec): a mathematical
/// construction in a 1280x1552 design space — two
/// circles C1=(615,395), C2=(624,1144); three line
/// groups R0/R1/R2 whose upper and lower arcs are
/// joined by the two inner common tangents, forming
/// one continuous figure-8 stroke per group; the
/// upper-left-to-lower-right diagonal passes UNDER
/// at the waist (cut by a difference clip, never a
/// solid block); a five-stop desaturated deep-jewel
/// gradient (deep emerald -> deep teal -> deep blue,
/// user 2026-12-03 20:45);
/// two tapered decorative arcs (R=315). The upper
/// loop carries the connection group (12 entries),
/// the lower loop the subscription group (7). Text
/// rides the track centrelines (upper tracks forward
/// from 12 o'clock, lower tracks on the reversed
/// 6-o'clock path so it reads upright). Twelve
/// zodiac glyphs (the Unicode signs as-is) ride the
/// open track between the outer line (R2) and the
/// decorative arcs, centred in that track (r=288 /
/// 288.5) over the arcs' own spans — six per side in
/// zodiac order, each in its own theme colour, and
/// tap-switch the app theme (user annotation
/// 2026-12-03 20:42). [RibbonEightHero] is the pure
/// presentation widget driven by [RibbonEightData];
/// [RibbonHomeHero] below wires it to the live
/// providers, replacing the orbit hero with no
/// change to behaviour, taps or data (user
/// 2026-12-03 20:39: only the figure differs).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/rendering.dart' show BoxHitTestEntry;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
// TextDirection is hidden from intl: the arc layout uses
// dart:ui's (via the framework exports), intl's same-named
// bidi class would shadow it.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import 'traced_panel_data.g.dart';
import 'profile_info.dart';
import 'quick_options.dart';
import 'core_status_dialog.dart';
import 'intranet_ip.dart';
import 'tile.dart';
import 'package:angelamihomo/pages/speed_test.dart';
import 'package:angelamihomo/pages/toolbox/traffic_stats.dart';
import 'package:angelamihomo/views/connection/connections.dart';

/// All 19 home entries plus interaction state for the
/// ribbon figure-8 hero. [RibbonHomeHero] fills this
/// from the live providers; tests can drive the same
/// widget with fixture data.
class RibbonEightData {
  // Upper loop — connection group.
  final String groupLine; // node-select row (group · place)
  final String todayTraffic;
  final String memoryInfo;
  final String activeConnections;
  final String intranetIp; // half-masked, as production shows it
  final String toolboxLabel;
  final String modeLabel;
  final String tunLabel;
  final bool tunOn;
  final String sysProxyLabel;
  final bool sysProxyOn;
  final String unlockLabel;
  // T525: the node presentation rides the hole's
  // top inner arc as one row (name + delay), with
  // the small concentric speed-test button at the
  // row's end (user rulings 2026-12-04, superseding
  // the T521 centre-disc presentation): name and
  // delay travel separately so the row can set the
  // delay's digits in the fixed bright green.
  // [nodeDelay] is the bare value text ('230 ms');
  // null = no reading yet.
  final String nodeName;
  final String? nodeDelay;
  final String statusText; // core state line, upper hole
  final bool statusLit; // status dot lit (connected)
  final String? durationText; // elapsed run time, if running

  // T521: the home layout settings (版面设置),
  // resolved by the production wrapper from the
  // persisted AppSettingProps; fixtures take the
  // defaults, which are the shipped presentation.
  // [bandFillAlpha] null = the per-brightness
  // default; [labelColor] null = the default ink;
  // [customBackgroundActive] only turns on the
  // text halo that keeps labels readable over a
  // user-picked background image.
  final double? bandFillAlpha;
  final double trackWidth;
  final double fontScale;
  final Color? labelColor;
  final bool customBackgroundActive;

  // Lower loop — subscription group. The usage
  // pieces are nullable: a profile without usage
  // data (or no profile at all) simply omits them.
  final String subscriptionName;
  final String updatedAgo;
  final String? remaining;
  final String? total;
  final String? expiry;
  final String? downRate;
  final String? upRate;

  /// The subscription wheel's live state: it spins
  /// while a refresh runs and dims when the current
  /// profile cannot refresh; its tap refreshes the
  /// subscription (null = inert, the fixture case).
  final bool wheelUpdating;
  final bool wheelEnabled;
  final VoidCallback? onWheelTap;

  final VoidCallback onPower;
  final VoidCallback? onPowerLongPress;
  final VoidCallback onSelectNode;
  final VoidCallback? onGroupLongPress;
  final VoidCallback onTestNode;
  final VoidCallback onMode;
  final VoidCallback onToggleTun;
  final VoidCallback? onTunLongPress;
  final VoidCallback onToggleSysProxy;
  final VoidCallback? onSysProxyLongPress;
  final VoidCallback onUnlock;
  final VoidCallback onToolbox;
  final VoidCallback onLowerCentre;
  final VoidCallback onLowerSelect;

  // T520: the readout taps the retired orbit hero
  // carried and the first ribbon build dropped —
  // restored so no painted entry is inert: memory
  // opens its dialog, the intranet address its
  // detail sheet, today's traffic the stats page,
  // the connection count the connections sheet, and
  // the two rates the speed-test page.
  final VoidCallback onMemory;
  final VoidCallback onIntranetIp;
  final VoidCallback onTodayTraffic;
  final VoidCallback onConnections;
  final VoidCallback onSpeedTest;

  /// The active zodiac theme id (zodiac_themes_data),
  /// whose icon in the outer track shows the selected
  /// state; tapping any icon reports its sign id here.
  final String activeZodiac;
  final void Function(String signId) onZodiacTap;

  const RibbonEightData({
    required this.groupLine,
    required this.todayTraffic,
    required this.memoryInfo,
    required this.activeConnections,
    required this.intranetIp,
    required this.toolboxLabel,
    required this.modeLabel,
    required this.tunLabel,
    required this.tunOn,
    required this.sysProxyLabel,
    required this.sysProxyOn,
    required this.unlockLabel,
    required this.nodeName,
    required this.nodeDelay,
    required this.statusText,
    required this.statusLit,
    required this.durationText,
    this.bandFillAlpha,
    this.trackWidth = 1.0,
    this.fontScale = 1.0,
    this.labelColor,
    this.customBackgroundActive = false,
    required this.subscriptionName,
    required this.updatedAgo,
    required this.remaining,
    required this.total,
    required this.expiry,
    required this.downRate,
    required this.upRate,
    this.wheelUpdating = false,
    this.wheelEnabled = false,
    this.onWheelTap,
    required this.onPower,
    this.onPowerLongPress,
    required this.onSelectNode,
    this.onGroupLongPress,
    required this.onTestNode,
    required this.onMode,
    required this.onToggleTun,
    this.onTunLongPress,
    required this.onToggleSysProxy,
    this.onSysProxyLongPress,
    required this.onUnlock,
    required this.onToolbox,
    required this.onLowerCentre,
    required this.onLowerSelect,
    required this.onMemory,
    required this.onIntranetIp,
    required this.onTodayTraffic,
    required this.onConnections,
    required this.onSpeedTest,
    required this.activeZodiac,
    required this.onZodiacTap,
  });
}

/// The twelve signs in zodiac order (ids as in
/// zodiac_themes_data, glyphs as the app's wheel
/// already uses them).
const List<(String, String)> kZodiacSigns = [
  ('aries', '♈'),
  ('taurus', '♉'),
  ('gemini', '♊'),
  ('cancer', '♋'),
  ('leo', '♌'),
  ('virgo', '♍'),
  ('libra', '♎'),
  ('scorpio', '♏'),
  ('sagittarius', '♐'),
  ('capricorn', '♑'),
  ('aquarius', '♒'),
  ('pisces', '♓'),
];

/// T521 （版面设置·字体颜色）: the preset label
/// colours for the home figure's text labels.
/// Each preset carries a dark-field and a
/// light-field value, both tuned to sit with the
/// blue-and-white porcelain lines; the numeric
/// values are never affected (they stay bright
/// green). A null id means 跟随默认 — the figure's
/// own ink colours.
const List<(String, Color, Color)> kHomeLabelPresets = [
  ('cobalt', Color(0xFF8FB4EE), Color(0xFF1E4E9E)),
  ('teal', Color(0xFF7FD1C0), Color(0xFF14705E)),
  ('violet', Color(0xFFC4A7E8), Color(0xFF6D43A8)),
  ('ochre', Color(0xFFEBC07F), Color(0xFF9A6414)),
  ('silver', Color(0xFFC9D4DC), Color(0xFF54626E)),
];

/// Resolves a stored label-colour preset id to
/// the colour for [brightness]; null when the id
/// is null or unknown （跟随默认）.
Color? resolveHomeLabelColor(String? id, Brightness brightness) {
  if (id == null) return null;
  for (final (pid, darkColor, lightColor) in kHomeLabelPresets) {
    if (pid == id) {
      return brightness == Brightness.dark ? darkColor : lightColor;
    }
  }
  return null;
}

/// Segment identifiers for the arc-text seats and the
/// tap probes.
enum RibbonSeg {
  groupLine,
  todayTraffic,
  memoryInfo,
  activeConnections,
  intranetIp,
  toolbox,
  mode,
  tun,
  sysProxy,
  unlock,
  subscriptionName,
  expiry,
  downRate,
  upRate,
  remaining,
  total,
  nodeName,
}

/// A chain of path windows treated as one
/// continuous track: each entry rides a window
/// [start, end] of one path's metric, and
/// [tangentAt] walks the entries in order. The
/// outer tracks are laid out on chains built from
/// the band's own centreline pieces, so their
/// glyphs follow the ribbon through the waist
/// tangents instead of drifting off a bare circle
/// (T521: the memory and intranet-IP entries used
/// to leave the band exactly where the circle and
/// the ribbon part ways).
class _PathChain {
  final List<({PathMetric metric, double start, double end})> entries;
  final double length;

  _PathChain._(this.entries, this.length);

  factory _PathChain(List<(Path, double, double)> parts) {
    final entries = <({PathMetric metric, double start, double end})>[];
    var total = 0.0;
    for (final (path, start, end) in parts) {
      // computeMetrics() iterables are single-use
      // in the test environment (an isEmpty probe
      // poisons them) — materialise once, then read.
      final metrics = path.computeMetrics().toList();
      if (metrics.isEmpty) continue;
      final metric = metrics.first;
      final s = start.clamp(0.0, metric.length);
      final e = end.clamp(s, metric.length);
      entries.add((metric: metric, start: s, end: e));
      total += e - s;
    }
    return _PathChain._(entries, total);
  }

  /// The (position, travel-direction angle) at
  /// chain length [s], design space.
  (Offset, double) tangentAt(double s) {
    var rest = s.clamp(0.0, length);
    for (final entry in entries) {
      final span = entry.end - entry.start;
      if (rest <= span || identical(entry, entries.last)) {
        final t = entry.metric.getTangentForOffset(entry.start + rest);
        if (t == null) return (Offset.zero, 0);
        return (t.position, math.atan2(t.vector.dy, t.vector.dx));
      }
      rest -= span;
    }
    final last = entries.last;
    final t = last.metric.getTangentForOffset(last.end);
    if (t == null) return (Offset.zero, 0);
    return (t.position, math.atan2(t.vector.dy, t.vector.dx));
  }
}

/// One measured arc-text item on a track circle:
/// its glyphs with their advance widths (design
/// units) and the angular span it occupies.
class ArcItem {
  final RibbonSeg? seg;
  final String text;
  final List<(String, double)> glyphs; // (char, width)
  final double thetaStart; // reading-direction start
  final double thetaEnd;
  final double thetaCentre;
  final bool isSwitch;
  final bool switchOn;

  // T521: path-following tracks (the two outer
  // tracks ride the band's true centreline — arc
  // plus tangent segments — not a bare circle).
  // For those items the layout precomputes, in
  // design space: every glyph's centre and
  // rotation, the separator dot's placement, the
  // item's centre point (its tap seat) and its
  // hit polygon. Circle-track items leave these
  // null and keep the theta fields above.
  final List<(Offset, double)>? glyphPos;
  final (Offset, double)? sepPos;
  final Offset? centrePoint;
  final Path? hitPolygon;

  /// T525: for switch items on path-following
  /// tracks, the state dot's design-space seat (on
  /// the reading-leading side of the item, in the
  /// separator gap) — the circular tracks compute
  /// theirs from the thetas instead.
  final Offset? dotPos;

  const ArcItem({
    required this.seg,
    required this.text,
    required this.glyphs,
    required this.thetaStart,
    required this.thetaEnd,
    required this.thetaCentre,
    this.isSwitch = false,
    this.switchOn = false,
    this.glyphPos,
    this.sepPos,
    this.centrePoint,
    this.hitPolygon,
    this.dotPos,
  });

  double get thetaMin => math.min(thetaStart, thetaEnd);
  double get thetaMax => math.max(thetaStart, thetaEnd);
}

/// A text track: a circle (design-space centre and
/// radius) whose items are laid out as one run,
/// centred on [anchorDeg] (screen polar degrees:
/// 0 east, 90 south, 180 west, 270 north). [forward]
/// runs read with increasing angle (upper tracks);
/// reversed runs read with decreasing angle so the
/// bottom text stays upright (lower tracks).
class ArcRun {
  final Offset centre;
  final double radius;
  final bool forward;
  final double fontSize;
  final List<ArcItem> items;

  /// T525: for path-following runs, the chain
  /// offset the run is centred on and the run's
  /// total measured width (design units) — the
  /// geometry reads the node row's end back from
  /// these to seat the speed-test button.
  final double apexS;
  final double totalWidth;

  const ArcRun({
    required this.centre,
    required this.radius,
    required this.forward,
    required this.fontSize,
    required this.items,
    this.apexS = 0,
    this.totalWidth = 0,
  });
}

/// The constructed figure. T525 rework (2026-12-04):
/// the geometry is no longer a self-invented
/// construction — every strand, channel, decorative
/// arc and seat is traced point-by-point from the
/// user's approved reference drawing (see
/// traced_panel_data.g.dart and the samples2 audit:
/// three thin lines, two empty channels, the waist
/// crossing at 49.8% of the figure height, aspect
/// 2.116, and the figure-8 strand swap — the upper
/// loop's line k is the lower loop's line 2-k).
/// All design-space (viewBox 1280x1552) geometry is
/// computed once here; the painter draws in design
/// units under the fit transform, and hit paths are
/// the same shapes transformed into hero coordinates.
class RibbonEightGeometry {
  // ---- Traced construction constants ----
  static const Offset c1 = Offset(615, 416);
  static const Offset c2 = Offset(623, 1115);

  /// The traced line width (15 design units — the
  /// reference's thin lines, not a band stroke).
  static const double strokeWidth = 15;
  static const double vbWidth = 1280;
  static const double vbHeight = 1552;

  /// T520: the arc-text readability floor in
  /// logical pixels — the smallest size the painted
  /// track text may take on a device, whatever the
  /// contain fit does to the figure's scale
  /// (system small-text magnitude: labelSmall 11).
  static const double minArcTextDp = 11.0;

  /// The power (start) button at the upper hole's
  /// centre (user ruling 2026-12-04: the hole centre
  /// is the start key — the big node speed-test disc
  /// is retired; the status / duration stack sits
  /// under the button, inside the same hole).
  static Offset get powerButtonCentre => c1 + const Offset(0, -21);
  static const double powerButtonRadius = 44;

  /// The small concentric speed-test button at the
  /// node row's end on the hole's top inner arc:
  /// Ø34 design units ≈ the approved sample's
  /// Ø19.4dp at the sample's fit scale.
  static const double speedButtonRadius = 17;

  /// Design-space bounds of the whole figure at
  /// track-width factor [w], computed from the
  /// (data-independent) traced stroke paths alone,
  /// so the production wrapper can size itself to
  /// the figure's own aspect before any data exists.
  static final Map<double, Rect> _boundsCache = {};

  static Rect designBoundsFor(double w) {
    final key = (w.clamp(0.85, 1.10) * 200).round() / 200;
    return _boundsCache.putIfAbsent(key, () {
      final spread = (key - 1) * kTracedPitch;
      final strands = _spreadStrands(spread);
      final paths = <Path>[
        for (final pts in strands) _pathOf(pts),
        _taperedPolygon(
          _spreadAbout(kTracedArcTop, c1, 2 * spread),
          kTracedArcTopW,
        ),
        _taperedPolygon(
          _spreadAbout(kTracedArcBot, c2, 2 * spread),
          kTracedArcBotW,
        ),
      ];
      return _sampleBounds(paths).inflate(strokeWidth / 2 + 1);
    });
  }

  /// Figure width / height in design space at the
  /// default track width.
  static double get designAspect {
    final db = designBoundsFor(1.0);
    return db.width / db.height;
  }

  /// T520: the hero's contain-fit box for a content
  /// column [maxWidth] wide and [availableHeight]
  /// of vertical room (the space between the app
  /// bar and the floating bottom bar, less the
  /// dashboard's own top padding): the figure
  /// scales to fit BOTH bounds and centres, so the
  /// whole 8 — bottom readout row included — stays
  /// inside the visible page on any screen ratio
  /// instead of running under the bottom bar, as
  /// the width-only sizing did on the user's phone.
  static Size containSize({
    required double maxWidth,
    required double availableHeight,
    double trackWidth = 1.0,
  }) {
    final db = designBoundsFor(trackWidth);
    final widthCap = math.min(maxWidth, 470.0);
    final scale = math.min(
      (widthCap - 8) / db.width,
      (availableHeight - 16) / db.height,
    );
    if (scale <= 0) return Size(widthCap, 0);
    return Size(db.width * scale + 8, db.height * scale + 16);
  }

  /// Fit transform: hero = origin + design * scale.
  final double scale;
  final Offset origin;

  final Rect figureBounds;
  final Offset upperCentre; // mapped C1
  final Offset lowerCentre; // mapped C2
  final Offset upperHoleCentre; // power-tap point
  final Offset lowerHoleCentre; // lower-centre tap point
  final double holeRadiusUpper; // power circle, hero px
  final double holeRadiusLower;

  // The small concentric speed-test button at the
  // node row's end, and the power button at the
  // upper hole's centre.
  final Offset nodeButtonCentre; // hero px (speed-test button)
  final double nodeButtonRadius; // hero px
  final Offset powerCentre; // hero px (power button)
  final double powerRadius; // hero px

  /// Design-space centre of the speed-test button
  /// (the painter draws its rings there).
  final Offset speedCentreDesign;

  /// Centre of the zodiac wheel widget (hero px).
  final Offset wheelCentre;

  /// Stroke paths in design units: the three traced
  /// strands, each one continuous polyline whose
  /// waist cut is already in the traced data (the
  /// under diagonal simply has no points across the
  /// over band), so no clip is needed any more.
  final List<Path> mainPaths;
  final List<Path> underPaths;

  /// Kept for the painter's layering: with the
  /// traced strands the under diagonal arrives
  /// pre-cut, so the clip is empty and its
  /// complement covers everything (a no-op clip).
  final Path underClip;
  final Path underClipComplement;

  /// Tapered decorative-arc polygons (design units).
  final List<Path> decoPaths;

  /// The six text tracks with measured items (the
  /// five band tracks of the construction plus the
  /// node row on the upper hole's top inner arc).
  final List<ArcRun> runs;

  /// Design-space bounds of the whole figure
  /// (sampled from the paths; Path.getBounds
  /// overestimates arcs in this SDK).
  final Rect designBounds;

  final Map<RibbonSeg, Offset> seats;
  final Map<String, Offset> zodiacSeats;
  final Map<String, double> zodiacTangents;
  final Offset bandProbePoint;

  /// The band face as two exact strip polygons
  /// (design units) — the two traced channel faces
  /// between the three strands. Together they tile
  /// the band exactly; the translucent porcelain
  /// fills them so the page shows through the band
  /// and nowhere else. (The second design batch's
  /// glass hangs on these two paths — D15.)
  final Path bandFaceMain;
  final Path bandFaceUnder;

  const RibbonEightGeometry._({
    required this.scale,
    required this.origin,
    required this.figureBounds,
    required this.upperCentre,
    required this.lowerCentre,
    required this.upperHoleCentre,
    required this.lowerHoleCentre,
    required this.holeRadiusUpper,
    required this.holeRadiusLower,
    required this.nodeButtonCentre,
    required this.nodeButtonRadius,
    required this.powerCentre,
    required this.powerRadius,
    required this.speedCentreDesign,
    required this.wheelCentre,
    required this.mainPaths,
    required this.underPaths,
    required this.underClip,
    required this.underClipComplement,
    required this.decoPaths,
    required this.runs,
    required this.designBounds,
    required this.seats,
    required this.zodiacSeats,
    required this.zodiacTangents,
    required this.bandProbePoint,
    required this.bandFaceMain,
    required this.bandFaceUnder,
  });

  Offset map(Offset design) => origin + design * scale;

  static double _ang(Offset v) => math.atan2(v.dy, v.dx);

  // ---- Traced point plumbing ----

  /// Moves [p] radially away from [centre] by
  /// [amount] design units (negative pulls inward).
  static Offset _spreadPoint(Offset p, Offset centre, double amount) {
    final v = p - centre;
    final d = v.distance;
    if (d == 0) return p;
    return centre + v * ((d + amount) / d);
  }

  static List<Offset> _spreadAbout(
    List<Offset> pts,
    Offset centre,
    double amount,
  ) {
    if (amount == 0) return pts;
    return [for (final p in pts) _spreadPoint(p, centre, amount)];
  }

  /// The three strands under the 版面设置 track-width
  /// spread (one pitch-step per rank): at each
  /// station of the shared parameter grid, the
  /// strand nearest its loop centre keeps its
  /// traced place, the next moves one step, the
  /// outer two steps. The ranking is per-station, so
  /// the figure-8 swap (a strand that is the inner
  /// line above the waist is the outer line below
  /// it) is honoured on both loops. At the default
  /// factor the traced points are used untouched.
  static List<List<Offset>> _spreadStrands(double spread) {
    if (spread == 0) {
      return [kTracedStrand0, kTracedStrand1, kTracedStrand2];
    }
    final out = <List<Offset>>[<Offset>[], <Offset>[], <Offset>[]];
    for (var i = 0; i < kTracedStrand0.length; i++) {
      final pts = [kTracedStrand0[i], kTracedStrand1[i], kTracedStrand2[i]];
      final centre = (pts[1] - c1).distance <= (pts[1] - c2).distance ? c1 : c2;
      final dists = [for (final p in pts) (p - centre).distance];
      final order = [0, 1, 2]..sort((a, b) => dists[a].compareTo(dists[b]));
      final rank = [0, 0, 0];
      for (var r = 0; r < 3; r++) {
        rank[order[r]] = r;
      }
      for (var k = 0; k < 3; k++) {
        out[k].add(_spreadPoint(pts[k], centre, rank[k] * spread));
      }
    }
    return out;
  }

  /// The two channel centrelines under the same
  /// spread: at each station the nearer channel
  /// moves half a step, the farther one a step and
  /// a half, tracking the strands they run between.
  static List<List<Offset>> _spreadChannels(double spread) {
    if (spread == 0) return [kTracedChannel0, kTracedChannel1];
    final out0 = <Offset>[];
    final out1 = <Offset>[];
    for (var i = 0; i < kTracedChannel0.length; i++) {
      final a = kTracedChannel0[i];
      final b = kTracedChannel1[i];
      final centre = (a - c1).distance <= (a - c2).distance ? c1 : c2;
      final da = (a - centre).distance;
      final db = (b - centre).distance;
      if (da <= db) {
        out0.add(_spreadPoint(a, centre, 0.5 * spread));
        out1.add(_spreadPoint(b, centre, 1.5 * spread));
      } else {
        out0.add(_spreadPoint(a, centre, 1.5 * spread));
        out1.add(_spreadPoint(b, centre, 0.5 * spread));
      }
    }
    return [out0, out1];
  }

  static Path _pathOf(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path;
  }

  /// The band face between two adjacent strand
  /// point lists: one strand forward, the other
  /// back, closed — the polygon stays inside the
  /// lines by construction (the samples2 method).
  static Path _stripOf(List<Offset> a, List<Offset> b) {
    final path = Path()..moveTo(a.first.dx, a.first.dy);
    for (final p in a.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in b.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  /// A tapered decorative-arc polygon from a traced
  /// centreline and its per-point widths.
  static Path _taperedPolygon(List<Offset> pts, List<double> widths) {
    final left = <Offset>[];
    final right = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final p0 = pts[math.max(0, i - 1)];
      final p1 = pts[math.min(pts.length - 1, i + 1)];
      var d = p1 - p0;
      final len = d.distance;
      d = len == 0 ? const Offset(1, 0) : d / len;
      final n = Offset(-d.dy, d.dx) * (widths[i] / 2);
      left.add(pts[i] + n);
      right.add(pts[i] - n);
    }
    final path = Path()..moveTo(left.first.dx, left.first.dy);
    for (final p in left.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    for (final p in right.reversed) {
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  /// Splits a traced point list at its jumps (the
  /// waist cuts in the channel centrelines).
  static List<List<Offset>> _splitRuns(List<Offset> pts, double maxStep) {
    final runs = <List<Offset>>[];
    var cur = <Offset>[pts.first];
    for (var i = 1; i < pts.length; i++) {
      if ((pts[i] - pts[i - 1]).distance > maxStep) {
        runs.add(cur);
        cur = <Offset>[];
      }
      cur.add(pts[i]);
    }
    if (cur.isNotEmpty) runs.add(cur);
    return runs;
  }

  /// The run whose centroid sits nearest [centre].
  static List<Offset> _runNearest(List<List<Offset>> runs, Offset centre) {
    List<Offset>? best;
    var bestDist = double.infinity;
    for (final run in runs) {
      if (run.length < 8) continue;
      var cx = 0.0, cy = 0.0;
      for (final p in run) {
        cx += p.dx;
        cy += p.dy;
      }
      final centroid = Offset(cx / run.length, cy / run.length);
      final d = (centroid - centre).distance;
      if (d < bestDist) {
        bestDist = d;
        best = run;
      }
    }
    return best ?? runs.first;
  }

  static List<Offset> _longestRun(List<List<Offset>> runs) {
    var best = runs.first;
    for (final run in runs) {
      if (run.length > best.length) best = run;
    }
    return best;
  }

  static int _nearestIndex(List<Offset> pts, Offset target) {
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < pts.length; i++) {
      final d = (pts[i] - target).distance;
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  static _PathChain _chainOf(List<Offset> pts) =>
      _PathChain([(_pathOf(pts), 0, double.infinity)]);

  /// The chain offset whose point sits at
  /// [targetAngle] (radians, screen polar) around
  /// [centre] — the traced tracks' apex, found by
  /// sampling, exactly as the samples2 renderer did.
  static double _apexS(_PathChain chain, Offset centre, double targetAngle) {
    var bestS = 0.0;
    var bestDiff = double.infinity;
    const samples = 720;
    for (var i = 0; i <= samples; i++) {
      final s = chain.length * i / samples;
      final (pos, _) = chain.tangentAt(s);
      var diff = (_ang(pos - centre) - targetAngle).abs();
      if (diff > math.pi) diff = 2 * math.pi - diff;
      if (diff < bestDiff) {
        bestDiff = diff;
        bestS = s;
      }
    }
    return bestS;
  }

  static TextStyle _measureStyle(double fontSize, {bool bold = false}) =>
      TextStyle(
        fontFamily: 'NotoSansSC',
        fontFamilyFallback: const ['NotoSansSymbols'],
        fontSize: fontSize,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
      );

  static List<(String, double)> _measure(String text, TextStyle style) {
    final out = <(String, double)>[];
    for (final ch in text.characters) {
      final tp = TextPainter(
        text: TextSpan(text: ch, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      out.add((ch, tp.width));
    }
    return out;
  }

  /// Lays out one path-following track on [chain],
  /// centred on the chain length [apexS] (the
  /// arc's top or bottom point). Same sizing rule
  /// as the circular runs: grow to the target size,
  /// shrink toward the chain's room if longer,
  /// never below [minFontSize], never truncate.
  /// Every glyph's centre and rotation, the
  /// separator placements, the item seats and the
  /// hit polygons are precomputed in design space.
  static ArcRun _layoutPathRun({
    required Offset centre,
    required double radius,
    required _PathChain chain,
    required double apexS,
    required double fontSize,
    required double minFontSize,
    required double halfW,
    required List<(RibbonSeg?, String, bool, bool)> pieces,
  }) {
    var effectiveFont = math.max(fontSize, minFontSize);
    List<(RibbonSeg?, String, bool, bool, List<(String, double)>)> measureAll(
      double font,
    ) {
      final style = _measureStyle(font);
      return [
        for (final p in pieces) (p.$1, p.$2, p.$3, p.$4, _measure(p.$2, style)),
      ];
    }

    double totalOf(
      List<(RibbonSeg?, String, bool, bool, List<(String, double)>)> m,
      double sepLen,
    ) =>
        m.fold<double>(
          0,
          (a, x) => a + x.$5.fold<double>(0, (b, g) => b + g.$2),
        ) +
        sepLen * (m.length - 1);

    var style = _measureStyle(effectiveFont);
    var sepLen = _measure(' · ', style).fold<double>(0, (a, g) => a + g.$2);
    var measured = measureAll(effectiveFont);
    var total = totalOf(measured, sepLen);
    final room = 2 * math.min(apexS, chain.length - apexS);
    if (total > room && total > 0) {
      final fitted = math.max(minFontSize, effectiveFont * room / total);
      if (fitted != effectiveFont) {
        effectiveFont = fitted;
        style = _measureStyle(effectiveFont);
        sepLen = _measure(' · ', style).fold<double>(0, (a, g) => a + g.$2);
        measured = measureAll(effectiveFont);
        total = totalOf(measured, sepLen);
      }
    }

    Path hitPolygon(double s0, double s1) {
      final a = math.max(0.0, s0 - 3);
      final b = math.min(chain.length, s1 + 3);
      final steps = math.max(2, ((b - a) / 12).ceil());
      final left = <Offset>[];
      final right = <Offset>[];
      for (var i = 0; i <= steps; i++) {
        final s = a + (b - a) * i / steps;
        final (pos, ang) = chain.tangentAt(s);
        final n = Offset(-math.sin(ang), math.cos(ang));
        left.add(pos + n * halfW);
        right.add(pos - n * halfW);
      }
      final path = Path()..moveTo(left.first.dx, left.first.dy);
      for (final p in left.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      for (final p in right.reversed) {
        path.lineTo(p.dx, p.dy);
      }
      return path..close();
    }

    final items = <ArcItem>[];
    var cursor = apexS - total / 2;
    for (var i = 0; i < measured.length; i++) {
      final (seg, text, isSw, swOn, glyphs) = measured[i];
      final len = glyphs.fold<double>(0, (a, x) => a + x.$2);
      final start = cursor;
      final glyphPos = <(Offset, double)>[];
      var walked = 0.0;
      for (final (_, w) in glyphs) {
        glyphPos.add(chain.tangentAt(start + walked + w / 2));
        walked += w;
      }
      final centrePt = chain.tangentAt(start + len / 2).$1;
      (Offset, double)? sepPos;
      if (i < measured.length - 1) {
        sepPos = chain.tangentAt(start + len + sepLen / 2);
      }
      items.add(
        ArcItem(
          seg: seg,
          text: text,
          glyphs: glyphs,
          thetaStart: 0,
          thetaEnd: 0,
          thetaCentre: 0,
          isSwitch: isSw,
          switchOn: swOn,
          glyphPos: glyphPos,
          sepPos: sepPos,
          centrePoint: centrePt,
          hitPolygon: hitPolygon(start, start + len),
          dotPos: isSw ? chain.tangentAt(math.max(0.0, start - 11)).$1 : null,
        ),
      );
      cursor += len + sepLen;
    }
    return ArcRun(
      centre: centre,
      radius: radius,
      forward: true,
      fontSize: effectiveFont,
      items: items,
      apexS: apexS,
      totalWidth: total,
    );
  }

  factory RibbonEightGeometry.build(Size size, RibbonEightData data) {
    // The 版面设置 factors, clamped to their
    // guarded ranges where they are consumed.
    final trackW = data.trackWidth.clamp(0.85, 1.10);
    final fontScale = data.fontScale.clamp(0.90, 1.25);
    final spread = (trackW - 1) * kTracedPitch;

    final strands = _spreadStrands(spread);
    final channels = _spreadChannels(spread);
    final strandPaths = [for (final pts in strands) _pathOf(pts)];
    // The band face: the two traced channel faces
    // between the three strands (D15 interface —
    // the glass batch hangs on these two paths).
    final bandFaceMain = _stripOf(strands[0], strands[1]);
    final bandFaceUnder = _stripOf(strands[1], strands[2]);
    final decoPaths = [
      _taperedPolygon(
        _spreadAbout(kTracedArcTop, c1, 2 * spread),
        kTracedArcTopW,
      ),
      _taperedPolygon(
        _spreadAbout(kTracedArcBot, c2, 2 * spread),
        kTracedArcBotW,
      ),
    ];

    // Design-space bounds of the whole figure,
    // sampled along the paths (Path.getBounds
    // inflates large-sweep arcs in this SDK).
    final db = _sampleBounds([
      ...strandPaths,
      ...decoPaths,
    ]).inflate(strokeWidth / 2 + 1);

    // The traced strands arrive pre-cut at the
    // waist, so the painter's under-diagonal clip
    // has nothing to cut: empty clip, full-cover
    // complement.
    final underClip = Path();
    final underClipComplement = Path()..addRect(db.inflate(600));

    final scale = math.min(
      (size.width - 8) / db.width,
      (size.height - 16) / db.height,
    );
    // T520: the arc-text readability floor, in
    // design units at this fit: painted arc text
    // never goes below [minArcTextDp] logical
    // pixels on the device, however small the
    // contain fit makes the figure.
    final minFont = minArcTextDp / scale;

    // Text chains from the traced channel
    // centrelines. Channel 0 is the inner channel
    // on the upper loop and — by the figure-8 swap
    // — the outer channel on the lower loop;
    // channel 1 is the reverse. The under channel
    // (0) is cut at the waist into two loop runs
    // plus a stub; the over channel (1) runs
    // continuous through the crossing, where it is
    // split into its upper and lower parts. Every
    // chain below is in reading direction.
    // The traced channels are single walks whose
    // sampling gaps reach ~20 units; the only true
    // breaks are the ~50-unit waist jumps, so the
    // split threshold sits between the two.
    final ch0Runs = _splitRuns(channels[0], 25);
    final upperInnerPts = _runNearest(ch0Runs, c1);
    final lowerOuterPts = _runNearest(ch0Runs, c2);
    final ch1Long = _longestRun(_splitRuns(channels[1], 25));
    final crossIdx = _nearestIndex(ch1Long, kTracedCrossing);
    final upperOuterPts = ch1Long.sublist(0, crossIdx + 1);
    final lowerInnerPts = ch1Long.sublist(crossIdx);
    final upperOuter = _chainOf(upperOuterPts);
    final upperInner = _chainOf(upperInnerPts);
    final lowerInner = _chainOf(lowerInnerPts);
    final lowerOuter = _chainOf(lowerOuterPts);
    // The traced subscription arc runs right-to-left
    // along the hole's bottom; the path layout's
    // flip handling (tangent pointing left at the
    // apex) is what makes the name read upright
    // left-to-right — the points stay in traced
    // order, exactly as the approved sample drew
    // them.
    final subChain = _chainOf(kTracedSubArc);
    final nodeChain = _chainOf(kTracedNodeRow);

    // The node row (user ruling 2026-12-04): the
    // current node's name and its delay ride the
    // upper hole's top inner arc as one run; the
    // small speed-test button sits at the row's end
    // (below). The name always shows in full — the
    // layout shrinks toward the floor, never
    // truncates.
    final nodeRowText = data.nodeDelay == null
        ? data.nodeName
        : '${data.nodeName}  ${data.nodeDelay}';
    final runs = <ArcRun>[
      _layoutPathRun(
        centre: c1,
        radius: 234,
        chain: upperOuter,
        apexS: _apexS(upperOuter, c1, -math.pi / 2),
        fontSize: 27 * fontScale,
        minFontSize: minFont,
        halfW: 28,
        pieces: [
          (RibbonSeg.intranetIp, data.intranetIp, false, false),
          (RibbonSeg.activeConnections, data.activeConnections, false, false),
          (RibbonSeg.groupLine, data.groupLine, false, false),
          (RibbonSeg.todayTraffic, data.todayTraffic, false, false),
          (RibbonSeg.memoryInfo, data.memoryInfo, false, false),
        ],
      ),
      _layoutPathRun(
        centre: c1,
        radius: 178,
        chain: upperInner,
        apexS: _apexS(upperInner, c1, -math.pi / 2),
        fontSize: 28 * fontScale,
        minFontSize: minFont,
        halfW: 28,
        pieces: [
          (RibbonSeg.toolbox, data.toolboxLabel, false, false),
          (RibbonSeg.mode, data.modeLabel, false, false),
          (RibbonSeg.tun, data.tunLabel, true, data.tunOn),
          (RibbonSeg.sysProxy, data.sysProxyLabel, true, data.sysProxyOn),
          (RibbonSeg.unlock, data.unlockLabel, false, false),
        ],
      ),
      _layoutPathRun(
        centre: c2,
        radius: 178,
        chain: lowerInner,
        apexS: _apexS(lowerInner, c2, math.pi / 2),
        fontSize: 28 * fontScale,
        minFontSize: minFont,
        halfW: 28,
        pieces: [
          if (data.remaining != null)
            (RibbonSeg.remaining, data.remaining!, false, false),
          if (data.total != null) (RibbonSeg.total, data.total!, false, false),
        ],
      ),
      _layoutPathRun(
        centre: c2,
        radius: 234,
        chain: lowerOuter,
        apexS: _apexS(lowerOuter, c2, math.pi / 2),
        fontSize: 27 * fontScale,
        minFontSize: minFont,
        halfW: 28,
        pieces: [
          if (data.expiry != null)
            (RibbonSeg.expiry, data.expiry!, false, false),
          if (data.downRate != null)
            (RibbonSeg.downRate, data.downRate!, false, false),
          if (data.upRate != null)
            (RibbonSeg.upRate, data.upRate!, false, false),
        ],
      ),
      // The subscription name rides the lower
      // hole's bottom inner arc (user 2026-12-03
      // 20:48), on its own traced arc.
      _layoutPathRun(
        centre: c2,
        radius: 102,
        chain: subChain,
        apexS: _apexS(subChain, c2, math.pi / 2),
        fontSize: 30 * fontScale,
        minFontSize: minFont,
        halfW: 22,
        pieces: [
          (RibbonSeg.subscriptionName, data.subscriptionName, false, false),
        ],
      ),
      _layoutPathRun(
        centre: c1,
        radius: 107,
        chain: nodeChain,
        apexS: _apexS(nodeChain, c1, -math.pi / 2),
        fontSize: 23 * fontScale,
        minFontSize: minFont,
        halfW: 20,
        pieces: [(RibbonSeg.nodeName, nodeRowText, false, false)],
      ),
    ];
    final nodeRun = runs.last;
    final speedCentre = nodeChain
        .tangentAt(
          nodeRun.apexS + nodeRun.totalWidth / 2 + 9 + speedButtonRadius,
        )
        .$1;

    Offset onCircle(Offset c, double r, double theta) =>
        c + Offset(math.cos(theta), math.sin(theta)) * r;

    Offset mapPt(Offset design) => Offset(
      (size.width - db.width * scale) / 2 + (design.dx - db.left) * scale,
      (size.height - db.height * scale) / 2 + (design.dy - db.top) * scale,
    );
    final seats = <RibbonSeg, Offset>{};
    for (final run in runs) {
      for (final item in run.items) {
        final seg = item.seg;
        if (seg == null) continue;
        // Path-following items carry their seat
        // directly; circular items sit on their
        // run's circle at the item's centre angle.
        seats[seg] = mapPt(
          item.centrePoint ??
              onCircle(run.centre, run.radius, item.thetaCentre),
        );
      }
    }

    // Zodiac glyphs ride the traced open track
    // between the outer line and the decorative
    // arcs — the seats are the samples2 renderer's
    // own picks on that track (kTracedZodiacSeats),
    // re-seated on the possibly-spread track here.
    // The glyphs stand upright, as in the approved
    // sample.
    final zodiacSeats = <String, Offset>{};
    final zodiacTangents = <String, double>{};
    void seatSigns(List<Offset> track, int startIdx) {
      for (var i = 0; i < 6; i++) {
        final base = kTracedZodiacSeats[startIdx + i];
        var best = track.first;
        var bestDist = double.infinity;
        for (final p in track) {
          final d = (p - base).distance;
          if (d < bestDist) {
            bestDist = d;
            best = p;
          }
        }
        final id = kZodiacSigns[startIdx + i].$1;
        zodiacSeats[id] = mapPt(best);
        zodiacTangents[id] = 0;
      }
    }

    seatSigns(_spreadAbout(kTracedSymTop, c1, 2 * spread), 0);
    seatSigns(_spreadAbout(kTracedSymBot, c2, 2 * spread), 6);

    // A point on the band that hits nothing (the
    // tap-silence probe): the middle strand's
    // topmost point — on a line, between the two
    // channels' hit bands.
    var probe = strands[1].first;
    for (final p in strands[1]) {
      if (p.dy < probe.dy) probe = p;
    }

    final figureBounds = Rect.fromLTWH(
      (size.width - db.width * scale) / 2,
      (size.height - db.height * scale) / 2,
      db.width * scale,
      db.height * scale,
    );

    return RibbonEightGeometry._(
      scale: scale,
      origin: mapPt(Offset.zero),
      figureBounds: figureBounds,
      upperCentre: mapPt(c1),
      lowerCentre: mapPt(c2),
      upperHoleCentre: mapPt(powerButtonCentre),
      lowerHoleCentre: mapPt(c2 + const Offset(0, -20)),
      holeRadiusUpper: 96 * scale,
      holeRadiusLower: 100 * scale,
      nodeButtonCentre: mapPt(speedCentre),
      nodeButtonRadius: speedButtonRadius * scale,
      powerCentre: mapPt(powerButtonCentre),
      powerRadius: powerButtonRadius * scale,
      speedCentreDesign: speedCentre,
      // The subscription update button (the zodiac
      // wheel) at the lower hole's centre, with the
      // update time straight under it — the samples2
      // placement (user ruling 2026-12-04).
      wheelCentre: mapPt(c2 + const Offset(0, -56)),
      mainPaths: strandPaths,
      underPaths: const [],
      underClip: underClip,
      underClipComplement: underClipComplement,
      decoPaths: decoPaths,
      runs: runs,
      designBounds: db,
      seats: seats,
      zodiacSeats: zodiacSeats,
      zodiacTangents: zodiacTangents,
      bandProbePoint: mapPt(probe),
      bandFaceMain: bandFaceMain,
      bandFaceUnder: bandFaceUnder,
    );
  }

  /// Bounds of a set of paths, sampled via path
  /// metrics (tight, unlike Path.getBounds for
  /// large-sweep arcs).
  static Rect _sampleBounds(List<Path> paths) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final p in paths) {
      for (final metric in p.computeMetrics()) {
        final n = math.max(2, (metric.length / 6).ceil());
        for (var i = 0; i <= n; i++) {
          final tangent = metric.getTangentForOffset(metric.length * i / n);
          if (tangent == null) continue;
          final pt = tangent.position;
          minX = math.min(minX, pt.dx);
          maxX = math.max(maxX, pt.dx);
          minY = math.min(minY, pt.dy);
          maxY = math.max(maxY, pt.dy);
        }
      }
    }
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  /// The item carrying [seg], with its run.
  (ArcRun, ArcItem)? _findItem(RibbonSeg seg) {
    for (final run in runs) {
      for (final item in run.items) {
        if (item.seg == seg) return (run, item);
      }
    }
    return null;
  }

  /// Hit path (hero coordinates) for the item
  /// carrying [seg]. Path-following items use the
  /// polygon sampled from their track chain at
  /// layout time; circular items get an annular
  /// sector. Switch items get extra room on their
  /// reading-leading side, where the state dot
  /// sits.
  Path hitPathFor(RibbonSeg seg) {
    final found = _findItem(seg);
    if (found == null) return Path();
    final (run, item) = found;
    final poly = item.hitPolygon;
    if (poly != null) {
      final matrix = Matrix4.identity()
        ..translateByDouble(origin.dx, origin.dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
      return poly.transform(matrix.storage);
    }
    final halfW = run.radius < 120 ? 16.0 : 17.5;
    var a0 = item.thetaMin, a1 = item.thetaMax;
    final pad = 2.2 * math.pi / 180;
    a0 -= pad;
    a1 += pad;
    if (item.isSwitch) {
      final extra = 4.5 * math.pi / 180;
      if (run.forward) {
        a0 -= extra;
      } else {
        a1 += extra;
      }
    }
    final centreH = map(run.centre);
    final path = Path()
      ..arcTo(
        Rect.fromCircle(center: centreH, radius: (run.radius + halfW) * scale),
        a0,
        a1 - a0,
        true,
      )
      ..arcTo(
        Rect.fromCircle(center: centreH, radius: (run.radius - halfW) * scale),
        a1,
        -(a1 - a0),
        false,
      )
      ..close();
    return path;
  }

  /// A hero-space circle path.
  Path circlePath(Offset centreDesign, double radiusDesign) {
    return Path()..addOval(
      Rect.fromCircle(center: map(centreDesign), radius: radiusDesign * scale),
    );
  }
}

/// The figure painter: strokes the constructed
/// bands under the fit transform (design units),
/// clips the under diagonal at the waist crossing,
/// fills the tapered decorative arcs, then lays the
/// track texts, switch state dots, zodiac glyphs
/// and the two centre stacks.
class _RibbonPainter extends CustomPainter {
  final RibbonEightData data;
  final RibbonEightGeometry geo;
  final bool dark;

  /// T526: the glass specular edge colour, resolved by
  /// the hero from the ambient StarRail glow-line token
  /// so a constellation theme switch re-tints the
  /// glass edge in the same frame (audit D9). Falls
  /// back to plain white where no token rides.
  final Color glassEdge;

  const _RibbonPainter(
    this.data,
    this.geo, {
    required this.dark,
    this.glassEdge = const Color(0xFFFFFFFF),
  });

  /// T521 (user ruling 2026-12-04 05:57): the
  /// lines are blue-and-white porcelain — cobalt
  /// blue strokes over a porcelain-white ground,
  /// replacing the deep jewel-green ramp. On dark
  /// fields the cobalt runs bright with a
  /// porcelain highlight so it never sinks into
  /// the ground; on light fields it runs deep,
  /// like cobalt under glaze.
  static const _rampColorsDark = [
    Color(0xFF8FB4EE),
    Color(0xFF5B8DEF),
    Color(0xFF3D6FD1),
    Color(0xFF2B52A8),
    Color(0xFF24478F),
  ];
  static const _rampColorsLight = [
    Color(0xFF2B62B8),
    Color(0xFF1E4E9E),
    Color(0xFF1B4390),
    Color(0xFF173A7D),
    Color(0xFF14336E),
  ];
  static const _rampStops = [0.0, 0.30, 0.55, 0.80, 1.0];

  List<Color> get _rampColors => dark ? _rampColorsDark : _rampColorsLight;

  /// Solid cobalt for small drawn furniture (the
  /// node button's rings).
  Color get _cobalt => dark ? const Color(0xFF5B8DEF) : const Color(0xFF1E4E9E);

  /// Text labels: a soft ink white on dark fields,
  /// a blue-black ink on light ones — unless the
  /// 版面设置 label colour is set, which then rules
  /// the labels (values stay bright green either
  /// way, user ruling 2026-12-04 06:01).
  Color get _text =>
      data.labelColor ??
      (dark ? const Color(0xFFE9EDEA) : const Color(0xFF1E2A2C));
  Color get _dim {
    final label = data.labelColor;
    if (label != null) return label.withValues(alpha: 0.65);
    return dark ? const Color(0xFF95A39E) : const Color(0xFF68767A);
  }

  /// T521 (user ruling 2026-12-04 05:54): every
  /// numeric value on the home figure is bright
  /// green — vivid but not fluorescent, tuned per
  /// field brightness.
  Color get _valueGreen =>
      dark ? const Color(0xFF3ECF8E) : const Color(0xFF0C8A4E);

  /// T521: the band face itself is a porcelain
  /// fill at a clearly visible translucency — the
  /// page (or the user's custom background) shows
  /// through it and the 8 reads as glass, while
  /// strokes, text, glyphs and state dots stay at
  /// full strength. The stored setting is a
  /// normalized 0..1 value; the mapping keeps even
  /// its lowest stop plainly translucent-but-there,
  /// never invisible and never opaque.
  double get _bandFillAlpha {
    final v = (data.bandFillAlpha ?? 0.5).clamp(0.0, 1.0);
    return dark ? 0.08 + v * 0.34 : 0.26 + v * 0.50;
  }

  Color get _bandFillColor =>
      dark ? const Color(0xFFF5F2EA) : const Color(0xFFFAF7F0);

  /// Over a custom background photo the text gets
  /// a soft shadow cushion so it stays readable on
  /// busy images (user ruling 2026-12-04 06:03) —
  /// colours themselves do not change.
  List<Shadow>? get _textShadows => data.customBackgroundActive
      ? [
          Shadow(
            color: dark ? const Color(0x8C000000) : const Color(0xA6FFFFFF),
            blurRadius: 5,
          ),
        ]
      : null;

  /// The lit-state emerald for the status dots.
  static const _lit = Color(0xFF2FA37C);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(geo.origin.dx, geo.origin.dy);
    canvas.scale(geo.scale);
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [for (final color in _rampColors) color.withValues(alpha: 0.95)],
      stops: _rampStops,
    ).createShader(geo.designBounds);
    final bandPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = RibbonEightGeometry.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // T521: the porcelain band fill — the exact
    // strip polygons of the band face; the under
    // diagonal's fill is cut at the waist crossing
    // by the same clip as its lines.
    //
    // T526 (Apple-design batch 2): the band face is
    // glass now — the hero stack samples the backdrop
    // under the exact band-face clip (blur + saturation,
    // see RibbonEightHero), so the painter no longer
    // lays the full porcelain fill. What stays is a
    // whisper of the porcelain tint — its alpha still
    // driven by the user's layout transparency setting
    // through the T521 mapping, scaled to the glass
    // calibration (dark 0.10 / light 0.16 at the
    // default stop) so arc text keeps its ground — and
    // a specular edge along the face outline, bright
    // at the top and fading down, the static
    // approximation of lensing. The edge colour is the
    // ambient glow-line token, never a baked white.
    final bandFill = Paint()
      ..color = _bandFillColor.withValues(
        alpha: _bandFillAlpha * (dark ? 0.4 : 0.31),
      );
    final glassEdgeShader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        glassEdge.withValues(alpha: dark ? 0.65 : 0.85),
        glassEdge.withValues(alpha: 0.10),
        glassEdge.withValues(alpha: dark ? 0.28 : 0.40),
      ],
      stops: const [0.0, 0.45, 1.0],
    ).createShader(geo.designBounds);
    final glassEdgePaint = Paint()
      ..shader = glassEdgeShader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round;
    // Porcelain highlight: a hair of white light
    // riding the line centres, the glaze shine.
    final highlight = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (!dark) {
      // Light fields: the deep-toned lines carry a
      // very light drop shadow (user 2026-12-03
      // 20:45), one soft pass offset down-left of a
      // hair, under everything else.
      final shadowStroke = Paint()
        ..color = const Color(0x1622302C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = RibbonEightGeometry.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      final shadowFill = Paint()
        ..color = const Color(0x1622302C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.save();
      canvas.translate(0, 1.6);
      canvas.save();
      canvas.clipPath(geo.underClipComplement);
      for (final p in geo.underPaths) {
        canvas.drawPath(p, shadowStroke);
      }
      canvas.restore();
      for (final p in geo.mainPaths) {
        canvas.drawPath(p, shadowStroke);
      }
      for (final p in geo.decoPaths) {
        canvas.drawPath(p, shadowFill);
      }
      canvas.restore();
    }
    if (dark) {
      // Dark fields: the glow stays restrained —
      // a narrow, low-alpha halo in cobalt, never
      // a neon bloom.
      final glow = Paint()
        ..color = const Color(0x1A3D6FD1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = RibbonEightGeometry.strokeWidth + 5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      for (final p in geo.mainPaths) {
        canvas.drawPath(p, glow);
      }
    }
    // Band tint first (the exact face polygons, over
    // the hero's glass sample), the specular edge on
    // the same outlines, then the lines.
    canvas.save();
    canvas.clipPath(geo.underClipComplement);
    canvas.drawPath(geo.bandFaceUnder, bandFill);
    canvas.drawPath(geo.bandFaceUnder, glassEdgePaint);
    canvas.restore();
    canvas.drawPath(geo.bandFaceMain, bandFill);
    canvas.drawPath(geo.bandFaceMain, glassEdgePaint);
    // The under diagonal is cut where the over
    // diagonal crosses it: a difference clip, so
    // the page background shows through the notch.
    canvas.save();
    canvas.clipPath(geo.underClipComplement);
    for (final p in geo.underPaths) {
      canvas.drawPath(p, bandPaint);
    }
    canvas.restore();
    for (final p in geo.mainPaths) {
      canvas.drawPath(p, bandPaint);
    }
    canvas.save();
    canvas.clipPath(geo.underClipComplement);
    for (final p in geo.underPaths) {
      canvas.drawPath(p, highlight);
    }
    canvas.restore();
    for (final p in geo.mainPaths) {
      canvas.drawPath(p, highlight);
    }
    final fillPaint = Paint()..shader = shader;
    for (final p in geo.decoPaths) {
      canvas.drawPath(p, fillPaint);
    }

    _paintZodiac(canvas);
    _paintRuns(canvas);
    _paintCentres(canvas);
    canvas.restore();
  }

  TextStyle _trackStyle(ArcRun run, {double alpha = 1}) => TextStyle(
    fontFamily: 'NotoSansSC',
    fontFamilyFallback: const ['NotoSansSymbols'],
    fontSize: run.fontSize,
    fontWeight: FontWeight.w500,
    color: _text.withValues(alpha: alpha),
    shadows: _textShadows,
  );

  /// Digits and their companions (decimal point,
  /// thousands comma, colon, percent) are the
  /// numeric part of a value — bright green per
  /// the T521 ruling; letters and unit words stay
  /// label-coloured.
  static bool _isValueChar(String ch) =>
      ch.length == 1 && '0123456789.,:%'.contains(ch);

  TextStyle _glyphStyle(ArcRun run, String ch, {required bool dimmed}) {
    final base = _trackStyle(run, alpha: dimmed ? 0.45 : 1);
    if (_isValueChar(ch)) {
      return base.copyWith(
        color: _valueGreen.withValues(alpha: dimmed ? 0.45 : 1),
        // T523 (research item 9): live numbers never jitter —
        // tabular figures on every value glyph. The batch-1
        // straight-painted delay readout inside the old speed
        // button is gone with the traced geometry; the delay
        // now rides the node row's arc, so the tabular intent
        // lives here, on the arc painter's value style.
        fontFeatures: const [FontFeature.tabularFigures()],
      );
    }
    return base;
  }

  void _glyph(
    Canvas canvas,
    String ch,
    Offset centre,
    double radius,
    double theta,
    TextStyle style, {
    required bool topsOut,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: ch, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final p = centre + Offset(math.cos(theta), math.sin(theta)) * radius;
    canvas.save();
    canvas.translate(p.dx, p.dy);
    // Upper (forward) runs read with glyph tops
    // pointing away from the centre; lower (reversed)
    // runs read with tops toward the centre, so the
    // bottom text stays upright (the prompt's
    // reversed-path rule).
    canvas.rotate(theta + (topsOut ? math.pi / 2 : -math.pi / 2));
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  /// A glyph at an explicit design-space position
  /// with an explicit rotation — the path-following
  /// tracks' glyphs, whose seats come from the
  /// track chain's tangents.
  void _glyphAt(
    Canvas canvas,
    String ch,
    Offset pos,
    double rotation,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: ch, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(rotation);
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  void _paintRuns(Canvas canvas) {
    for (final run in geo.runs) {
      final dirSign = run.forward ? 1.0 : -1.0;
      for (var i = 0; i < run.items.length; i++) {
        final item = run.items[i];
        final dimmed = item.isSwitch && !item.switchOn;
        final glyphPos = item.glyphPos;
        if (glyphPos != null) {
          // Path-following track: every glyph rides
          // its precomputed chain seat and rotation.
          for (var g = 0; g < item.glyphs.length; g++) {
            final (ch, _) = item.glyphs[g];
            final (pos, ang) = glyphPos[g];
            _glyphAt(
              canvas,
              ch,
              pos,
              ang,
              _glyphStyle(run, ch, dimmed: dimmed),
            );
          }
          final sep = item.sepPos;
          if (sep != null) {
            _glyphAt(canvas, '·', sep.$1, sep.$2, _trackStyle(run));
          }
          // Switch state dot on the reading-leading
          // side (T525: the inner tracks are
          // path-following now; the dot keeps the
          // circular tracks' presentation).
          if (item.isSwitch && item.dotPos != null) {
            final dotCentre = item.dotPos!;
            if (item.switchOn) {
              canvas.drawCircle(dotCentre, 5.5, Paint()..color = _lit);
            } else {
              canvas.drawCircle(
                dotCentre,
                5.5,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.7
                  ..color = _text.withValues(alpha: 0.55),
              );
            }
          }
          continue;
        }
        var walked = 0.0;
        for (final (ch, w) in item.glyphs) {
          final theta =
              item.thetaStart + dirSign * (walked + w / 2) / run.radius;
          _glyph(
            canvas,
            ch,
            run.centre,
            run.radius,
            theta,
            _glyphStyle(run, ch, dimmed: dimmed),
            topsOut: run.forward,
          );
          walked += w;
        }
        if (item.isSwitch) {
          final thetaDot = item.thetaStart - dirSign * 11 / run.radius;
          final dotCentre =
              run.centre +
              Offset(math.cos(thetaDot), math.sin(thetaDot)) * run.radius;
          if (item.switchOn) {
            canvas.drawCircle(dotCentre, 4.6, Paint()..color = _lit);
          } else {
            canvas.drawCircle(
              dotCentre,
              4.6,
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.7
                ..color = _text.withValues(alpha: 0.55),
            );
          }
        }
        // Separator dot between this item and the
        // next, centred in the gap between the runs.
        if (i < run.items.length - 1) {
          final next = run.items[i + 1];
          final thetaMid = (item.thetaEnd + next.thetaStart) / 2;
          _glyph(
            canvas,
            '·',
            run.centre,
            run.radius,
            thetaMid,
            _trackStyle(run),
            topsOut: run.forward,
          );
        }
      }
    }
  }

  void _paintZodiac(Canvas canvas) {
    for (final (id, glyph) in kZodiacSigns) {
      // Design-space seat: recompute from the hero
      // seat through the inverse fit transform.
      final heroSeat = geo.zodiacSeats[id];
      final tan = geo.zodiacTangents[id];
      if (heroSeat == null || tan == null) continue;
      final seat = (heroSeat - geo.origin) / geo.scale;
      final selected = id == data.activeZodiac;
      // Each glyph renders in its own sign's theme
      // colour, pressed into the page's tonal range
      // (user 2026-12-03 20:45): hue kept, saturation
      // capped, lightness held in a deep band, so no
      // sign shouts over the figure. The selected
      // sign keeps a disc — warm paper, not a stark
      // white — with its coloured glyph on top.
      final raw = resolveZodiacTheme(
        id,
      ).variantFor(dark ? Brightness.dark : Brightness.light).primary;
      final hsl = HSLColor.fromColor(raw);
      final signColor = hsl
          .withSaturation(hsl.saturation.clamp(0.15, 0.55))
          .withLightness(hsl.lightness.clamp(0.34, dark ? 0.60 : 0.46))
          .toColor();
      canvas.save();
      canvas.translate(seat.dx, seat.dy);
      canvas.rotate(tan);
      if (selected) {
        canvas.drawCircle(
          Offset.zero,
          16.5,
          Paint()..color = const Color(0xFFF4F1E9).withValues(alpha: 0.95),
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: glyph,
          style: TextStyle(
            fontFamily: 'NotoSansSC',
            fontFamilyFallback: const ['NotoSansSymbols'],
            fontSize: 27,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: signColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  void _paintStraight(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style,
  ) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
  }

  /// Straight text whose numeric characters ride
  /// the bright value green while the rest keeps
  /// [style]'s colour (T521 value rule).
  void _paintMixedStraight(
    Canvas canvas,
    String text,
    Offset centre,
    TextStyle style,
  ) {
    final spans = <TextSpan>[];
    for (final ch in text.split('')) {
      spans.add(
        TextSpan(
          text: ch,
          style: _isValueChar(ch) ? style.copyWith(color: _valueGreen) : style,
        ),
      );
    }
    final tp = TextPainter(
      text: TextSpan(style: style, children: spans),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centre - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintCentres(Canvas canvas) {
    final c1 = RibbonEightGeometry.c1;
    final c2 = RibbonEightGeometry.c2;
    // T525 (user rulings 2026-12-04): the node name
    // and its delay ride the hole's top inner arc
    // as a run (see the runs); at the row's end
    // sits the small concentric speed-test button —
    // deep-green rings, bright-green core, no text
    // inside (the delay rides the row beside it).
    // T526 integration (D15): the small button stays
    // plain concentric rings — no glass; the glass
    // disc moved to the power button below.
    final sc = geo.speedCentreDesign;
    final ringColor = dark ? const Color(0xFF1F9D66) : const Color(0xFF0A6E3C);
    canvas.drawCircle(
      sc,
      RibbonEightGeometry.speedButtonRadius,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.9,
    );
    canvas.drawCircle(
      sc,
      RibbonEightGeometry.speedButtonRadius * 0.62,
      Paint()
        ..color = ringColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(sc, 8.8, Paint()..color = _valueGreen);
    // The upper hole's centre is the power (start)
    // button. T526 integration (user rulings
    // 2026-12-04): the glass disc lives here, not
    // on the retired big speed-test button — the
    // hero stack samples the backdrop under a disc
    // clip at this exact centre/radius, so the
    // painter lays no flat porcelain fill any more;
    // a whisper of the disc tint and a specular arc
    // ride over the sample instead, then the cobalt
    // ring and the power glyph in the bright value
    // green. The status / duration stack under it
    // stays part of the power zone.
    final pc = RibbonEightGeometry.powerButtonCentre;
    canvas.drawCircle(
      pc,
      RibbonEightGeometry.powerButtonRadius,
      Paint()
        ..color = (dark ? const Color(0xFF171138) : const Color(0xFFFFFFFF))
            .withValues(alpha: dark ? 0.25 : 0.30),
    );
    final discRect = Rect.fromCircle(
      center: pc,
      radius: RibbonEightGeometry.powerButtonRadius - 7,
    );
    final discSpecular = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          glassEdge.withValues(alpha: dark ? 0.75 : 0.9),
          glassEdge.withValues(alpha: 0),
        ],
      ).createShader(discRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(discRect, -2.35, 1.5, false, discSpecular);
    canvas.drawCircle(
      pc,
      RibbonEightGeometry.powerButtonRadius,
      Paint()
        ..color = _cobalt
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    final glyphPaint = Paint()
      ..color = _valueGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: pc, radius: 16.6),
      -math.pi / 2 + 0.6,
      math.pi * 2 - 1.2,
      false,
      glyphPaint,
    );
    canvas.drawLine(
      pc + const Offset(0, -23),
      pc + const Offset(0, -6),
      glyphPaint,
    );
    // Power zone: status dot + state text, then
    // the elapsed time under it — the duration is
    // a value, so it rides the bright green whole.
    final statusStyle = TextStyle(
      fontFamily: 'NotoSansSC',
      fontSize: 30,
      fontWeight: FontWeight.w600,
      color: _text,
      shadows: _textShadows,
    );
    final statusText = data.statusText;
    final tp = TextPainter(
      text: TextSpan(text: statusText, style: statusStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    const dotR = 5.5;
    final statusCentre = c1 + const Offset(0, 53);
    final lineW = dotR * 2 + 9 + tp.width;
    final startX = statusCentre.dx - lineW / 2;
    canvas.drawCircle(
      Offset(startX + dotR, statusCentre.dy),
      dotR,
      Paint()..color = data.statusLit ? _lit : _dim.withValues(alpha: 0.6),
    );
    tp.paint(
      canvas,
      Offset(startX + dotR * 2 + 9, statusCentre.dy - tp.height / 2),
    );
    if (data.durationText != null) {
      _paintStraight(
        canvas,
        data.durationText!,
        c1 + const Offset(0, 95),
        TextStyle(
          fontFamily: 'NotoSansSC',
          fontSize: 38,
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: _valueGreen,
          shadows: _textShadows,
        ),
      );
    }
    // Lower centre: the update time sits straight
    // under the update button (the zodiac wheel
    // widget, placed by the hero at geo.wheelCentre
    // — tapping it updates the current
    // subscription, user ruling 2026-12-04); the
    // subscription name itself arcs along the
    // hole's bottom inner arc — see the runs. Its
    // digits are values: bright green, the rest
    // stays dim.
    _paintMixedStraight(
      canvas,
      data.updatedAgo,
      c2 + const Offset(0, 42),
      TextStyle(
        fontFamily: 'NotoSansSC',
        fontSize: 24,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: _dim,
        shadows: _textShadows,
      ),
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.data != data || old.dark != dark || old.glassEdge != glassEdge;
}

/// A leaf render object that claims taps only inside
/// [path] (hero-local coordinates) and only when the
/// gesture stays within touch slop — ribbons and
/// gaps outside the interactive shapes stay silent
/// and never swallow scrolls or taps.
class _PathHitTarget extends LeafRenderObjectWidget {
  final Path path;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  const _PathHitTarget({
    required this.path,
    required this.onTap,
    this.onLongPress,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPathHit(path, onTap, onLongPress);

  @override
  void updateRenderObject(BuildContext context, _RenderPathHit renderObject) {
    renderObject
      ..path = path
      ..onTap = onTap
      ..onLongPress = onLongPress;
  }
}

class _RenderPathHit extends RenderBox {
  Path path;
  VoidCallback onTap;
  VoidCallback? onLongPress;
  Offset? _downAt;
  Timer? _longTimer;
  bool _longFired = false;

  _RenderPathHit(this.path, this.onTap, this.onLongPress);

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => path.contains(position);

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      _downAt = event.localPosition;
      _longFired = false;
      final longPress = onLongPress;
      if (longPress != null) {
        _longTimer?.cancel();
        _longTimer = Timer(const Duration(milliseconds: 500), () {
          if (_downAt != null) {
            _longFired = true;
            longPress();
          }
        });
      }
    } else if (event is PointerUpEvent) {
      _longTimer?.cancel();
      final down = _downAt;
      _downAt = null;
      if (!_longFired &&
          down != null &&
          (event.localPosition - down).distance < 18 &&
          path.contains(event.localPosition)) {
        onTap();
      }
    } else if (event is PointerCancelEvent) {
      _longTimer?.cancel();
      _downAt = null;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {}
}

/// T526: clips the band's glass backdrop sample to
/// the exact band face (main + under polygons under
/// the geometry's own fit transform). Because the
/// clip is rebuilt from [RibbonEightGeometry] on
/// every layout, a future geometry replacement
/// re-hangs the material on the new faces with no
/// coordinate edits here (audit D15).
class BandFaceClipper extends CustomClipper<Path> {
  final RibbonEightGeometry geo;
  const BandFaceClipper(this.geo);

  @override
  Path getClip(Size size) {
    final m = Matrix4.identity()
      ..translateByDouble(geo.origin.dx, geo.origin.dy, 0.0, 1.0)
      ..scaleByDouble(geo.scale, geo.scale, 1.0, 1.0);
    return Path()
      ..addPath(geo.bandFaceMain.transform(m.storage), Offset.zero)
      ..addPath(geo.bandFaceUnder.transform(m.storage), Offset.zero);
  }

  @override
  bool shouldReclip(covariant BandFaceClipper oldClipper) =>
      oldClipper.geo != geo;
}

/// The ribbon figure-8 hero: the constructed figure
/// with the full 19 entries and the production tap
/// division, driven entirely by [RibbonEightData].
class RibbonEightHero extends StatelessWidget {
  final RibbonEightData data;
  const RibbonEightHero({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final geo = RibbonEightGeometry.build(size, data);
        final targets = <Widget>[
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.groupLine),
            onTap: data.onSelectNode,
            onLongPress: data.onGroupLongPress,
          ),
          // T525: the node name on the hole's top
          // inner arc carries the node-select tap
          // (the small button beside it tests).
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.nodeName),
            onTap: data.onSelectNode,
          ),
          // T520: the four upper readouts carry the
          // taps the orbit hero gave them — memory
          // dialog, intranet sheet, traffic stats,
          // connections sheet. They ride the same
          // outer track as the group line; their
          // annular bands do not overlap its.
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.memoryInfo),
            onTap: data.onMemory,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.intranetIp),
            onTap: data.onIntranetIp,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.todayTraffic),
            onTap: data.onTodayTraffic,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.activeConnections),
            onTap: data.onConnections,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.toolbox),
            onTap: data.onToolbox,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.mode),
            onTap: data.onMode,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.tun),
            onTap: data.onToggleTun,
            onLongPress: data.onTunLongPress,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.sysProxy),
            onTap: data.onToggleSysProxy,
            onLongPress: data.onSysProxyLongPress,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.unlock),
            onTap: data.onUnlock,
          ),
          // T525: the small concentric button at the
          // node row's end is the speed-test tap; the
          // power button at the hole's centre and the
          // status / duration zone under it keep the
          // power tap and its long-press. The three
          // circles do not overlap.
          _PathHitTarget(
            path: Path()
              ..addOval(
                Rect.fromCircle(
                  center: geo.nodeButtonCentre,
                  radius: geo.nodeButtonRadius + 6,
                ),
              ),
            onTap: data.onTestNode,
          ),
          _PathHitTarget(
            path: geo.circlePath(
              RibbonEightGeometry.powerButtonCentre,
              RibbonEightGeometry.powerButtonRadius,
            ),
            onTap: data.onPower,
            onLongPress: data.onPowerLongPress,
          ),
          _PathHitTarget(
            path: geo.circlePath(
              RibbonEightGeometry.c1 + const Offset(0, 74),
              46,
            ),
            onTap: data.onPower,
            onLongPress: data.onPowerLongPress,
          ),
          _PathHitTarget(
            path: geo.circlePath(RibbonEightGeometry.c2, 100),
            onTap: data.onLowerCentre,
          ),
          // The subscription name arcs along the
          // hole's bottom inner arc, just outside the
          // centre circle; it stacks above the circle
          // so a tap on the name lands on the same
          // lower-centre action.
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.subscriptionName),
            onTap: data.onLowerCentre,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.expiry),
            onTap: data.onLowerSelect,
          ),
          // T520: the lower readouts likewise —
          // remaining / total land on the profiles
          // page (the orbit satellite's shell tap),
          // and the two rates open the speed-test
          // page, exactly as the satellite core's
          // speed readout did.
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.remaining),
            onTap: data.onLowerSelect,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.total),
            onTap: data.onLowerSelect,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.downRate),
            onTap: data.onSpeedTest,
          ),
          _PathHitTarget(
            path: geo.hitPathFor(RibbonSeg.upRate),
            onTap: data.onSpeedTest,
          ),
          for (final (id, _) in kZodiacSigns)
            if (geo.zodiacSeats[id] != null)
              _PathHitTarget(
                path: Path()
                  ..addOval(
                    Rect.fromCircle(
                      center: geo.zodiacSeats[id]!,
                      radius: math.max(15.0, 17 * geo.scale),
                    ),
                  ),
                onTap: () => data.onZodiacTap(id),
              ),
        ];
        return SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(
            children: [
              // T526 (Apple-design batch 2): the glass
              // material layer. The band's backdrop
              // sample is clipped to the geometry's own
              // band-face paths — the material hangs on
              // the paths, never on baked coordinates,
              // so when the panel line (T525) replaces
              // the figure's geometry the glass follows
              // the new faces automatically (audit D15).
              // The power (start) button's disc samples
              // likewise, at the geometry's power
              // centre/radius — the glass button object
              // is the power key (user rulings
              // 2026-12-04); the small speed-test button
              // at the node row's end stays plain. The
              // painter above lays only the calibrated
              // tint + specular edge over these samples.
              Positioned.fill(
                child: ClipPath(
                  clipper: BandFaceClipper(geo),
                  child: BackdropFilter(
                    filter: glassFilter(sigma: 13),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              Positioned(
                left: geo.powerCentre.dx - geo.powerRadius,
                top: geo.powerCentre.dy - geo.powerRadius,
                width: geo.powerRadius * 2,
                height: geo.powerRadius * 2,
                child: ClipOval(
                  child: BackdropFilter(
                    filter: glassFilter(sigma: 14),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _RibbonPainter(
                    data,
                    geo,
                    dark: dark,
                    glassEdge:
                        context.starRail?.glowLine ??
                        const Color(0xFFFFFFFF),
                  ),
                ),
              ),
              ...targets,
              // The zodiac wheel rides above the lower
              // centre stack (name + time are painted
              // under it in the painter). In production
              // it is the subscription update button —
              // the lower hole's centre (user ruling
              // 2026-12-04) — so it stacks after the
              // hit targets: its tap must win over the
              // lower-centre circle beneath it.
              Positioned(
                left: geo.wheelCentre.dx - 16,
                top: geo.wheelCentre.dy - 16,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: data.onWheelTap,
                  child: ZodiacWheelUpdateIcon(
                    updating: data.wheelUpdating,
                    dimmed: !data.wheelEnabled,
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

/// The start button's runtime format, kept byte-identical
/// so the hero and the button always read the same uptime
/// (carried over from the orbit hero unchanged).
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

/// The intranet address's face (the user's twice-stated
/// privacy rule): the first six characters and an
/// ellipsis — '192.16…' — never the full address.
String _maskIntranetIp(String ip) =>
    ip.length > 6 ? '${ip.substring(0, 6)}…' : ip;

/// The subscription expiry line, exactly as the
/// satellite composed it.
String _ribbonExpiryText(ProfileUsage usage) {
  final at = usage.expireAt;
  if (at == null) return appLocalizations.infiniteTime;
  final date = at.show;
  if (usage.isExpired) return '$date (${appLocalizations.expired})';
  final days = usage.daysLeft;
  if (days != null) return '$date ($days ${appLocalizations.days(days)})';
  return date;
}

/// T516 (production): the ribbon figure-8 hero wired to
/// the live providers, heading the dashboard in place of
/// the orbit hero. Nothing here owns business logic:
/// every readout and tap runs the exact provider path
/// the orbit hero (and the start button / satellite
/// before it) used — the hero is a relocation of the
/// dashboard's existing capabilities into the new
/// figure, never a second implementation of them
/// (user 2026-12-03 20:39: only the figure differs).
///
/// Tap division (the approved v19c sample contract):
/// power circle — start/stop, long-press restarts the
/// core; node line (name + delay on the upper hole's
/// top arc) — test the current node's delay, the node
/// following the current subscription's main group
/// (user 2026-12-03 20:59); group line — the group
/// sheet (node selection); the two switch runs toggle
/// their providers directly; lower centre + name —
/// the profiles page; expiry — the profiles page; the
/// wheel — refresh the current subscription; the
/// twelve zodiac glyphs — write the zodiac theme id
/// to the same theme setting the theme page writes,
/// re-theming the whole app and its watermark.
/// T520 completes the division with the orbit hero's
/// remaining taps, restored after the real-device
/// review found them inert: memory — its dialog;
/// intranet IP — its detail sheet; today's traffic —
/// the traffic stats page; active connections — the
/// connections sheet; remaining / total — the
/// profiles page; the two rates — the speed-test
/// page; group line long-press — the IP detail
/// dialog (or re-detect); switch long-press — the
/// VPN / TUN / system-proxy settings sheets.
class RibbonHomeHero extends ConsumerStatefulWidget {
  const RibbonHomeHero({super.key});

  @override
  ConsumerState<RibbonHomeHero> createState() => _RibbonHomeHeroState();
}

class _RibbonHomeHeroState extends ConsumerState<RibbonHomeHero> {
  // The start button's exact interaction state pattern:
  // presses are locked while a toggle is in flight and
  // the core shows the optimistic state until the real
  // provider lands (from _OrbitCoreState, unchanged).
  bool _isDisabled = false;
  bool? _optimisticStart;

  // The stats poll's last readings live in statics, so
  // a remount never resets the face to 0 / '—' until
  // the next tick lands (from _ArcStatsItemState).
  static int _lastConnections = 0;
  static TrafficValue? _lastMemory;
  int _connections = _lastConnections;
  TrafficValue? _memory = _lastMemory;
  bool _pollingStats = false;
  Timer? _initTimer;

  // T520: the memory dialog's average and trend,
  // sampled on the same rule the orbit hero's stats
  // item (and the band and tile before it) used:
  // one sample per 2 s tick, a 10-minute average
  // window, 30 points of trend. Static, like the
  // values above.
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

  /// The memory readout's dialog, restored with the
  /// readout's tap (T520): current value, the
  /// 10-minute average, the trend line, and the
  /// core-status entry — the orbit hero's dialog
  /// verbatim in content.
  void _showMemoryInfoDialog(BuildContext context) {
    globalState.showCommonDialog<void>(
      child: CommonDialog(
        title: appLocalizations.memoryInfo,
        actions: [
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
  void initState() {
    super.initState();
    dashboardRefreshManager.tick2s.addListener(_pollStats);
    dashboardRefreshManager.tick1s.addListener(_onSecondTick);
    detectionState.state.addListener(_onDetectionChanged);
    _initTimer = Timer(const Duration(milliseconds: 1000), _pollStats);
  }

  @override
  void dispose() {
    _initTimer?.cancel();
    dashboardRefreshManager.tick2s.removeListener(_pollStats);
    dashboardRefreshManager.tick1s.removeListener(_onSecondTick);
    detectionState.state.removeListener(_onDetectionChanged);
    super.dispose();
  }

  void _onSecondTick() {
    // The painted run time and the live rates advance
    // on the same 1 s tick the start button's readout
    // and the satellite's speed arc used.
    if (mounted && ref.read(runTimeProvider) != null) {
      setState(() {});
    }
  }

  void _onDetectionChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pollStats() async {
    if (!mounted || _pollingStats) return;
    _pollingStats = true;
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
      _pollingStats = false;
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
      // T523: semantic haptics (research item 19) — a connect
      // that landed earns the success tap, a stop the plain
      // toggle tap; failure is reported in the catch below.
      if (newState) {
        AppHaptics.success();
      } else {
        AppHaptics.toggle();
      }
    } catch (e) {
      AppHaptics.error();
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
    final l10n = appLocalizations;
    final selector = ref.watch(startButtonSelectorStateProvider);
    final isSmartStopped = ref.watch(isSmartStoppedProvider);
    final isRestarting = ref.watch(isRestartingCoreProvider);
    final runTime = ref.watch(runTimeProvider);
    final isStart = runTime != null;
    final displayStart = isSmartStopped ? false : (_optimisticStart ?? isStart);
    final canPress = selector.isInit && selector.hasProfile && !_isDisabled;
    final hasNoProfile =
        selector.isInit &&
        !selector.hasProfile &&
        !_isDisabled &&
        !isSmartStopped;
    final busy = !selector.isInit || isRestarting || _isDisabled;

    final statusText = isSmartStopped
        ? l10n.coreSuspended
        : busy
        ? ''
        : hasNoProfile
        ? l10n.checkOrAddProfile
        : !displayStart
        ? l10n.serviceReady
        : l10n.coreConnected;

    // --- Upper loop: connection group ---
    final mode = ref.watch(patchClashConfigProvider.select((s) => s.mode));
    final groupName = ref.watch(currentMainGroupNameProvider);
    final detection = detectionState.state.value;
    var groupLine = '';
    if (groupName != null) {
      final ipInfo = detection.ipInfo;
      final location = mode == Mode.direct || ipInfo == null
          ? ''
          : [
              ipInfo.country,
              if (ipInfo.city != ipInfo.country) ipInfo.city,
            ].where((item) => item?.isNotEmpty ?? false).join(' · ');
      groupLine = [groupName, if (location.isNotEmpty) location].join(' · ');
    }
    // T521: the node name and its delay are two
    // separate values now — the concentric button
    // at the upper hole presents them merged, and
    // the hole-top arc no longer carries a combined
    // node line at all.
    String nodeName;
    String? nodeDelay;
    if (mode == Mode.direct) {
      nodeName = l10n.direct;
      nodeDelay = null;
    } else if (groupName == null) {
      nodeName = '';
      nodeDelay = null;
    } else {
      final rawName = ref.watch(
        getProxyCardStateProvider(groupName).select((s) => s.proxyName),
      );
      final delay = ref.watch(getDelayProvider(proxyName: groupName));
      nodeName = collapseRepeatedLeadingFlag(rawName);
      nodeDelay = delay != null && delay > 0 ? '$delay ms' : null;
    }

    // T521 版面设置： the five home-layout settings,
    // read live so the settings sheet's changes
    // land on the figure the moment they move.
    final homeOpacity = ref.watch(
      appSettingProvider.select((s) => s.homeLayoutOpacity),
    );
    final homeTrackWidth = ref.watch(
      appSettingProvider.select((s) => s.homeTrackWidth),
    );
    final homeFontScale = ref.watch(
      appSettingProvider.select((s) => s.homeFontScale),
    );
    final homeLabelColorId = ref.watch(
      appSettingProvider.select((s) => s.homeLabelColorId),
    );
    final homeBackgroundName = ref.watch(
      appSettingProvider.select((s) => s.homeBackgroundName),
    );
    final watermarkOn = ref.watch(
      appSettingProvider.select((s) => s.dashboardWatermark),
    );

    final isAndroid = system.isAndroid;
    final tunOn = isAndroid
        ? ref.watch(vpnSettingProvider.select((s) => s.enable))
        : ref.watch(patchClashConfigProvider.select((s) => s.tun.enable));
    final sysProxyOn = isAndroid
        ? ref.watch(vpnSettingProvider.select((s) => s.systemProxy))
        : ref.watch(networkSettingProvider.select((s) => s.systemProxy));

    final todayTraffic = ref.watch(todayTrafficProvider).value;
    final network = ref.watch(localNetworkProvider);
    final intranet = network == null
        ? '…'
        : network.ip.isEmpty
        ? l10n.noNetwork
        : _maskIntranetIp(network.ip);

    // --- Lower loop: subscription group ---
    final profile = ref.watch(currentProfileProvider);
    final usage = profile == null ? null : ProfileUsage.of(profile);
    final traffics = ref.read(trafficsProvider).list;
    final traffic = traffics.isEmpty ? Traffic() : traffics.last;
    final canRefresh =
        profile != null &&
        !profile.isUpdating &&
        !(profile.type == ProfileType.file &&
            profile.providerSubscriptions.isEmpty);

    final data = RibbonEightData(
      groupLine: groupLine,
      todayTraffic:
          '${l10n.todayTraffic} ${todayTraffic == null ? '—' : TrafficValue(value: todayTraffic).show}',
      memoryInfo: '${l10n.memoryInfo} ${_memory?.show ?? '—'}',
      activeConnections: '${l10n.connection} $_connections',
      intranetIp: '${l10n.intranetIP} $intranet',
      toolboxLabel: l10n.toolbox,
      modeLabel: Intl.message(mode.name),
      tunLabel: l10n.tun,
      tunOn: tunOn,
      sysProxyLabel: l10n.systemProxy,
      sysProxyOn: sysProxyOn,
      unlockLabel: l10n.mediaUnlock,
      nodeName: nodeName,
      nodeDelay: nodeDelay,
      bandFillAlpha: homeOpacity,
      trackWidth: homeTrackWidth,
      fontScale: homeFontScale,
      labelColor: resolveHomeLabelColor(
        homeLabelColorId,
        Theme.of(context).brightness,
      ),
      customBackgroundActive: homeBackgroundName != null,
      statusText: statusText,
      statusLit: displayStart && !busy,
      durationText: displayStart && !busy ? _formatRunTime(runTime) : null,
      subscriptionName: profile == null
          ? l10n.profile
          : (profile.label ?? profile.id),
      updatedAgo: profile?.lastUpdateDate?.lastUpdateTimeDesc ?? '',
      remaining: usage?.remaining != null
          ? '${l10n.usageRemainingLabel} ${TrafficValue(value: usage!.remaining!).show}'
          : null,
      total: usage != null
          ? '${l10n.usageTotalLabel} ${usage.totalText}'
          : null,
      expiry: usage != null
          ? '${l10n.usageExpiryLabel} ${_ribbonExpiryText(usage)}'
          : null,
      downRate: '↓ ${traffic.down.show}/s',
      upRate: '↑ ${traffic.up.show}/s',
      wheelUpdating: profile?.isUpdating ?? false,
      wheelEnabled: canRefresh,
      onWheelTap: canRefresh
          ? () => refreshProfileSubscription(context, ref, profile)
          : null,
      onPower: hasNoProfile
          ? _handleShowAddProfile
          : canPress
          ? _handleStart
          : () {},
      onPowerLongPress: _handleLongPress,
      onSelectNode: groupName == null
          ? () {}
          : () => showGroupProxySheet(context, groupName),
      onTestNode: mode == Mode.direct || groupName == null
          ? () {}
          : () => proxies_common.testSwitchedGroupDelay(groupName),
      onMode: () => showOutboundModeSheet(context),
      onToggleTun: () {
        AppHaptics.toggle();
        if (isAndroid) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState((state) => state.copyWith(enable: !state.enable));
        } else {
          ref
              .read(patchClashConfigProvider.notifier)
              .updateState((state) => state.copyWith.tun(enable: !tunOn));
        }
      },
      onToggleSysProxy: () {
        AppHaptics.toggle();
        if (isAndroid) {
          ref
              .read(vpnSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(systemProxy: !state.systemProxy),
              );
        } else {
          ref
              .read(networkSettingProvider.notifier)
              .updateState(
                (state) => state.copyWith(systemProxy: !state.systemProxy),
              );
        }
      },
      onUnlock: () => BaseNavigator.push(context, const MediaUnlockPage()),
      onToolbox: () => BaseNavigator.push(context, const ToolboxPage()),
      onLowerCentre: () => globalState.appController.toProfiles(),
      onLowerSelect: () => globalState.appController.toProfiles(),
      // T520 restorations (the orbit hero's division,
      // dropped by the first ribbon build): the four
      // upper readouts and the two rates carry their
      // taps again, and the group line's long-press
      // restores the IP detail dialog / re-detect the
      // old group item carried on its tap (its tap
      // now opens the group sheet, per the approved
      // sample division). The switch rows' long-press
      // restores their settings sheets (VPN / TUN /
      // system proxy) without touching the tap, which
      // toggles, per the standing switch ruling.
      onMemory: () => _showMemoryInfoDialog(context),
      onIntranetIp: () => showIntranetIpInfoSheet(context),
      onTodayTraffic: () =>
          BaseNavigator.push(context, const TrafficStatsPage()),
      onConnections: () => showExtend(
        context,
        builder: (_, _) => const ConnectionsView(respectCurrentPage: false),
      ),
      onSpeedTest: () => BaseNavigator.push(context, const SpeedTestPage()),
      onGroupLongPress: () {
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
      onTunLongPress: () {
        if (isAndroid) {
          showVpnSheet(context);
        } else {
          showTunSheet(context);
        }
      },
      onSysProxyLongPress: () => showSystemProxySheet(context),
      activeZodiac: ref.watch(
        themeSettingProvider.select((s) => s.zodiacTheme),
      ),
      onZodiacTap: (id) {
        ref
            .read(themeSettingProvider.notifier)
            .updateState((state) => state.copyWith(zodiacTheme: id));
      },
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // T520: contain-fit against the visible page,
        // not just the column width. The dashboard's
        // scroll column hands an unbounded height, so
        // the room is computed from the window: the
        // full height less the status bar and app bar
        // above, the floating bottom bar's reserve
        // below, and the scroll view's own top
        // padding. The figure then fits between the
        // bars on any screen ratio — on the user's
        // 360x800 phone the width-only sizing made a
        // ~726dp hero for a ~620dp room and the
        // bottom readout row slid under the bar.
        final media = MediaQuery.of(context);
        final isMobile = ref.watch(isMobileViewProvider);
        final bottomReserve = isMobile
            ? getFloatingBottomBarReserveHeight(context)
            : 0.0;
        // T521: the in-page watermark strip under
        // the hero takes its height out of the
        // hero's room, so the figure still fits
        // between the bars whole.
        final stripReserve = watermarkOn ? 76.0 : 0.0;
        final availableHeight =
            media.size.height -
            media.padding.top -
            kToolbarHeight -
            bottomReserve -
            stripReserve -
            16;
        final size = RibbonEightGeometry.containSize(
          maxWidth: constraints.maxWidth,
          availableHeight: availableHeight,
          trackWidth: homeTrackWidth,
        );
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: size.width,
                height: size.height,
                child: Stack(
                  children: [
                    // The hero zone carries no constellation
                    // line layer: the clean field repaints the
                    // backdrop's base + glow layers at page
                    // alignment over the zone (T357 mechanism;
                    // the big watermark layer is deleted
                    // app-wide, T521). With a custom
                    // background the clean field stands down
                    // entirely — the user's photo is the
                    // field, and the translucent band shows
                    // it through.
                    if (homeBackgroundName == null)
                      const Positioned.fill(child: HeroCleanField()),
                    RibbonEightHero(data: data),
                    if (busy)
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, inner) {
                            final geo = RibbonEightGeometry.build(
                              Size(inner.maxWidth, inner.maxHeight),
                              data,
                            );
                            return Stack(
                              children: [
                                Positioned(
                                  left: geo.upperHoleCentre.dx - 17,
                                  top: geo.upperHoleCentre.dy - 40,
                                  child: SpinKitThreeBounce(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    size: 34,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              // T521: the small watermark trio lives
              // in the page on the dashboard — the
              // shared backdrop's own trio is gated
              // off here (the hero's clean field
              // covers its seat), and this strip
              // seats it whole inside the page,
              // clear of every edge (on the real
              // device the backdrop trio was clipped
              // by the right screen edge).
              if (watermarkOn) HomeWatermarkStrip(themeId: data.activeZodiac),
            ],
          ),
        );
      },
    );
  }
}

/// The dashboard's in-page small watermark trio:
/// the guardian line art, the sign name and its
/// date range, seated at the lower right of a
/// fixed-height strip under the hero — the same
/// three pieces the shared backdrop paints on
/// other pages, here fully inside the page.
class HomeWatermarkStrip extends StatelessWidget {
  final String themeId;

  const HomeWatermarkStrip({super.key, required this.themeId});

  @override
  Widget build(BuildContext context) {
    final guardian = zodiacGuardianForTheme(themeId);
    if (guardian == null) return const SizedBox(height: 76);
    final brightness = Theme.of(context).brightness;
    final locale = Localizations.localeOf(context);
    final sign = zodiacGuardianSignName(themeId, locale);
    final dateRange = zodiacDateRangeLabel(themeId, locale);
    final textStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.62),
    );
    return SizedBox(
      key: const Key('home-watermark-strip'),
      height: 76,
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Opacity(
              opacity: brightness == Brightness.dark ? 0.5 : 0.6,
              child: SvgPicture.asset(
                guardian.assetPathFor(brightness),
                width: 58,
                height: 58,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(sign, style: textStyle),
                const SizedBox(height: 2),
                Text(dateRange, style: textStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
