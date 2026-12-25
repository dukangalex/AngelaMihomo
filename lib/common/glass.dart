import 'dart:ui';

// dart:ui Image (the bake) must win over the Image widget.
import 'package:material_ui/material_ui.dart' hide Image;

/// Glass material helpers (Apple-design batch 2, T526;
/// research items 2/3 — the Liquid Glass approximation).
///
/// The material is a backdrop sample — blur plus a
/// saturation lift — never a plain translucent fill:
/// surfaces built from it read as glass over the page
/// instead of as tinted plastic. The filter composition
/// and its parameters are the house recipe calibrated
/// in the batch-2 samples (blur sigma 13, saturation
/// ×1.35); call sites pick a sigma for their area
/// (small floating pieces can afford a touch more).
///
/// Area discipline (fusion spec, material table): glass
/// belongs on small floating pieces — the capsule tab
/// bar, the power (start) button, the long-press preview —
/// plus the ribbon band face, whose clip follows the
/// geometry's own band-face paths. Content surfaces
/// (cards, sheets) keep the translucent fill tokens;
/// the app never paves whole screens with backdrop
/// filters.
///
/// Colours are never baked into this file: every glass
/// surface takes its tint from the ambient semantic /
/// zodiac tokens at build time, so a constellation
/// theme switch propagates to the glass faces in the
/// same frame as everywhere else (audit D9).

/// The saturation matrix of the glass recipe: raises
/// colour saturation by [s] around the Rec. 601 luma
/// weights (the same weights the batch-2 sample
/// calibration used).
List<double> glassSaturationMatrix(double s) {
  const lumR = 0.213, lumG = 0.715, lumB = 0.072;
  return <double>[
    lumR + (1 - lumR) * s,
    lumG - lumG * s,
    lumB - lumB * s,
    0,
    0,
    lumR - lumR * s,
    lumG + (1 - lumG) * s,
    lumB - lumB * s,
    0,
    0,
    lumR - lumR * s,
    lumG - lumG * s,
    lumB + (1 - lumB) * s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}

/// Saturation + contrast + shadow lift in one matrix
/// (Telegram-iOS eyebrow report, first batch, 2026-12-23:
/// the colour matrix is what keeps frost clear instead of
/// muddy — diagonal gain for contrast, cross-channel
/// subtraction against saturation collapse, and a small
/// constant lift so dark content still reads bright
/// through the glass). [lift] is in 0..1 colour units.
List<double> glassColorMatrix({
  double saturation = 1.35,
  double contrast = 1.0,
  double lift = 0.0,
}) {
  final sat = glassSaturationMatrix(saturation);
  final offset = lift * 255 + (1 - contrast) * 127.5;
  return <double>[
    for (var row = 0; row < 3; row++) ...[
      sat[row * 5] * contrast,
      sat[row * 5 + 1] * contrast,
      sat[row * 5 + 2] * contrast,
      0,
      offset,
    ],
    0,
    0,
    0,
    1,
    0,
  ];
}

/// The shared glass filter: blur composed over the
/// colour matrix (the matrix applies to the sampled
/// backdrop before it is blurred, matching the
/// calibrated sample pipeline). Sigma stays small and
/// fixed — translucency comes from having nothing in
/// the way, not from blurring harder (report batch 1);
/// never animate sigma.
ImageFilter glassFilter({
  double sigma = 13,
  double saturation = 1.35,
  double contrast = 1.0,
  double lift = 0.0,
}) {
  return ImageFilter.compose(
    outer: ImageFilter.blur(
      sigmaX: sigma,
      sigmaY: sigma,
      tileMode: TileMode.clamp,
    ),
    inner: ColorFilter.matrix(
      glassColorMatrix(saturation: saturation, contrast: contrast, lift: lift),
    ),
  );
}

/// The calibrated Xihe recipe as one source (c24 optimize):
/// eyebrow/dock capsule, sheet and [XiheGlass] all sample
/// with these exact parameters; only sigma varies by area,
/// so translucency cannot drift between surfaces.
ImageFilter xiheGlassFilter({double sigma = 13}) =>
    glassFilter(sigma: sigma, saturation: 1.5, contrast: 1.06, lift: 0.05);

/// One glass surface: [child] clipped to [borderRadius]
/// over a backdrop sample, with a token-sourced [tint]
/// laid over the sample and an optional token-sourced
/// [borderColor] hairline. The caller supplies every
/// colour from the ambient theme; this widget owns only
/// the material mechanics.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color tint;
  final Color? borderColor;
  final double sigma;

  const GlassSurface({
    super.key,
    required this.child,
    required this.borderRadius,
    required this.tint,
    this.borderColor,
    this.sigma = 13,
  });

  @override
  Widget build(BuildContext context) {
    // RepaintBoundary: glass re-raster (blur) stays in
    // its own layer, so page motion under/over the
    // surface never repaints the whole tree with it.
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: glassFilter(sigma: sigma),
          child: Container(
            decoration: BoxDecoration(
              color: tint,
              borderRadius: borderRadius,
              border: borderColor == null
                  ? null
                  : Border.all(color: borderColor!, width: 1),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Baked-foreground cache key (report batch 3): the
/// constellation reaches the glass only through the
/// tint/rim colours, so (tint, rim, radius bucket) IS
/// the (constellation, brightness, radius) key — a
/// theme switch changes the colours and therefore the
/// key, with no separate theme identity to keep in
/// sync. Surface SIZE is deliberately absent: the bake
/// is one small fixed image stretched nine-slice, so a
/// desktop window resize never re-bakes.
typedef GlassBakeKey = ({int tintArgb, int? rimArgb, int radiusBucket});

GlassBakeKey glassBakeKey({
  required Color tint,
  required Color? borderColor,
  required BorderRadius borderRadius,
}) {
  return (
    tintArgb: tint.toARGB32(),
    rimArgb: borderColor?.toARGB32(),
    // Bucket to whole logical pixels, capped: pill radii
    // beyond the bake's half-size all bake identically.
    radiusBucket: borderRadius.topLeft.x.round().clamp(0, 60),
  );
}

class _GlassBakeEntry {
  final Image image;
  int refs = 0;
  _GlassBakeEntry(this.image);
}

/// Bounded baked-foreground cache: at most [maxEntries]
/// unreferenced bakes are kept (LRU); evicted images are
/// disposed immediately. Cycling all twelve
/// constellations therefore cannot grow memory in
/// steps — each new constellation's bake evicts the
/// oldest unreferenced one. Referenced entries (a live
/// surface is painting them) are never disposed under
/// their painter; they become evictable on release.
class GlassBakeCache {
  GlassBakeCache({this.maxEntries = 4});

  final int maxEntries;
  final Map<GlassBakeKey, _GlassBakeEntry> _entries = {};
  final Map<GlassBakeKey, Future<Image>> _pending = {};

  /// Live entries (referenced + cached). Test/diagnostic.
  int get entryCount => _entries.length;

  /// Bakes performed. Test/diagnostic.
  int bakeCount = 0;

  /// Images disposed on eviction. Test/diagnostic.
  int disposeCount = 0;

  Future<Image> acquire(GlassBakeKey key, Future<Image> Function() bake) async {
    final hit = _entries.remove(key);
    if (hit != null) {
      hit.refs++;
      _entries[key] = hit; // most-recently-used
      return hit.image;
    }
    final pending = _pending[key];
    if (pending != null) {
      final image = await pending;
      final entry = _entries[key];
      if (entry != null) entry.refs++;
      return image;
    }
    bakeCount++;
    final future = bake();
    _pending[key] = future;
    try {
      final image = await future;
      final entry = _GlassBakeEntry(image)..refs = 1;
      _entries[key] = entry;
      _evict();
      return image;
    } finally {
      _pending.remove(key);
    }
  }

  void release(GlassBakeKey key) {
    final entry = _entries[key];
    if (entry == null) return;
    if (entry.refs > 0) entry.refs--;
    _evict();
  }

  void _evict() {
    var unreferenced = _entries.values.where((e) => e.refs == 0).length;
    if (unreferenced <= maxEntries) return;
    for (final key in _entries.keys.toList()) {
      if (unreferenced <= maxEntries) break;
      final entry = _entries[key]!;
      if (entry.refs > 0) continue;
      _entries.remove(key);
      entry.image.dispose();
      disposeCount++;
      unreferenced--;
    }
  }

  /// Drop every unreferenced bake (theme teardown/tests).
  void clearUnreferenced() {
    for (final key in _entries.keys.toList()) {
      final entry = _entries[key]!;
      if (entry.refs > 0) continue;
      _entries.remove(key);
      entry.image.dispose();
      disposeCount++;
    }
  }
}

/// The shared bake cache for every XiheGlass surface.
final glassBakeCache = GlassBakeCache();

/// Bake size: one small square, nine-slice stretched to
/// any surface. Fixed forever — window size never
/// enters the bake.
const double glassBakeSize = 128;

Future<Image> bakeGlassForeground({
  required Color tint,
  required Color? borderColor,
  required int radiusBucket,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, glassBakeSize, glassBakeSize);
  final rrect = RRect.fromRectAndRadius(
    rect,
    Radius.circular(radiusBucket.toDouble()),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          tint,
          tint.withValues(alpha: tint.a * 0.55),
        ],
      ).createShader(rect),
  );
  if (borderColor != null) {
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = borderColor,
    );
  }
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(glassBakeSize.toInt(), glassBakeSize.toInt());
  } finally {
    picture.dispose();
  }
}

/// Paints a baked foreground nine-slice: corners keep
/// their radius, edges/centre stretch — a wide desktop
/// dock and a phone capsule share the one bake.
class _BakedForegroundPainter extends CustomPainter {
  final Image image;
  final int radiusBucket;

  const _BakedForegroundPainter({
    required this.image,
    required this.radiusBucket,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final inset = radiusBucket.toDouble().clamp(1.0, glassBakeSize / 2 - 1);
    canvas.drawImageNine(
      image,
      Rect.fromLTRB(inset, inset, glassBakeSize - inset, glassBakeSize - inset),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(_BakedForegroundPainter old) =>
      old.image != image || old.radiusBucket != radiusBucket;
}

/// The one glass component (report batch 1): a single
/// live backdrop sample at fixed small sigma with the
/// saturation/contrast/lift matrix, a baked foreground
/// (tint gradient + hairline rim, no realtime shadow),
/// and a bypass press highlight. The highlight listens
/// through a translucent [Listener] — it never joins
/// the gesture arena, so scrolling and taps underneath
/// are neither cancelled nor delayed — and paints an
/// [IgnorePointer] radial glow at the touch point with
/// a small lift. Eyebrow, dock and sheets all seat
/// here; per-surface BackdropFilter assembly is retired.
/// A screen carries at most two of these (eyebrow
/// capsules share the bar's seat, the dock is the
/// second); list cards never blur per card.
class XiheGlass extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color tint;
  final Color? borderColor;
  final double sigma;
  final bool pressHighlight;

  const XiheGlass({
    super.key,
    required this.child,
    required this.borderRadius,
    required this.tint,
    this.borderColor,
    this.sigma = 13,
    this.pressHighlight = true,
  });

  @override
  State<XiheGlass> createState() => _XiheGlassState();
}

class _XiheGlassState extends State<XiheGlass> {
  Offset? _pressAt;
  GlassBakeKey? _bakeKey;
  Image? _baked;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _requestBake();
  }

  @override
  void didUpdateWidget(XiheGlass oldWidget) {
    super.didUpdateWidget(oldWidget);
    _requestBake();
  }

  /// Acquire the baked foreground for the current
  /// (tint, rim, radius) key. Size changes never reach
  /// here — the key has no size — so desktop window
  /// stretching reuses the one bake. Until the bake
  /// lands the gradient fallback paints (same colours,
  /// no flash).
  void _requestBake() {
    final key = glassBakeKey(
      tint: widget.tint,
      borderColor: widget.borderColor,
      borderRadius: widget.borderRadius,
    );
    if (key == _bakeKey) return;
    final oldKey = _bakeKey;
    _bakeKey = key;
    _baked = null;
    if (oldKey != null) glassBakeCache.release(oldKey);
    glassBakeCache
        .acquire(
          key,
          () => bakeGlassForeground(
            tint: widget.tint,
            borderColor: widget.borderColor,
            radiusBucket: key.radiusBucket,
          ),
        )
        .then((image) {
          if (!mounted || _bakeKey != key) return;
          setState(() => _baked = image);
        });
  }

  @override
  void dispose() {
    final key = _bakeKey;
    if (key != null) glassBakeCache.release(key);
    super.dispose();
  }

  void _setPress(Offset? at) {
    if (_pressAt == at) return;
    // Move throttle (c24 optimize): pointer-move events
    // arrive far faster than the glow can be read; each one
    // rebuilt the whole glass child. Sub-6px moves keep the
    // current glow seat.
    final current = _pressAt;
    if (at != null && current != null && (at - current).distance < 6) {
      return;
    }
    setState(() => _pressAt = at);
  }

  @override
  Widget build(BuildContext context) {
    final pressAt = _pressAt;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.pressHighlight
          ? (event) => _setPress(event.localPosition)
          : null,
      onPointerMove: widget.pressHighlight
          ? (event) => _setPress(event.localPosition)
          : null,
      onPointerUp: widget.pressHighlight ? (_) => _setPress(null) : null,
      onPointerCancel: widget.pressHighlight ? (_) => _setPress(null) : null,
      child: AnimatedScale(
        scale: pressAt == null ? 1.0 : 1.02,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: ClipRRect(
          borderRadius: widget.borderRadius,
          child: BackdropFilter(
            filter: xiheGlassFilter(sigma: widget.sigma),
            child: DecoratedBox(
              // Once the bake lands it carries gradient +
              // rim; the decoration steps aside so alpha
              // never doubles. Before that, this gradient
              // is the no-flash fallback.
              decoration: _baked != null
                  ? const BoxDecoration()
                  : BoxDecoration(
                      borderRadius: widget.borderRadius,
                      border: widget.borderColor == null
                          ? null
                          : Border.all(color: widget.borderColor!, width: 1),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          widget.tint,
                          widget.tint.withValues(alpha: widget.tint.a * 0.55),
                        ],
                      ),
                    ),
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  if (_baked != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _BakedForegroundPainter(
                            image: _baked!,
                            radiusBucket: _bakeKey!.radiusBucket,
                          ),
                        ),
                      ),
                    ),
                  widget.child,
                  if (pressAt != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _PressGlowPainter(
                            center: pressAt,
                            color: Colors.white.withValues(alpha: 0.16),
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

class _PressGlowPainter extends CustomPainter {
  final Offset center;
  final Color color;

  const _PressGlowPainter({required this.center, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.longestSide * 0.75;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(_PressGlowPainter old) =>
      old.center != center || old.color != color;
}
