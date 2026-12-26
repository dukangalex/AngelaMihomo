import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Liquid-glass deformation vocabulary (combined31,
/// sample-liquid-glass-morph): borrow the FORM and
/// the morph semantics — press, merge, travel, drag —
/// never the colour. Every surface keeps its zodiac /
/// semantic tokens; this file owns only how shapes
/// deform while they move and the specular rim they
/// wear at rest.
///
/// Performance gate (sample ruling): backdrop blur
/// stays on exactly two surfaces — the bottom capsule
/// bar and the start card. The six home tiles and
/// every other card get the specular edge only (one
/// static stroke, no filter). All deformation runs
/// through Transform / opacity so a morph repaints
/// nothing but the moving piece's own layer.

/// Travel stretch for a sliding lens: the lens
/// elongates along its direction of travel in
/// proportion to its spring velocity and compresses
/// across it, settling back to (1, 1) at rest. The
/// cap keeps a two-segment jump from smearing the
/// lens past its neighbours.
({double scaleX, double scaleY}) liquidTravelStretch(double velocity) {
  final stretch = 1.0 + math.min(0.22, velocity.abs() * 0.07);
  return (scaleX: stretch, scaleY: 1 - (stretch - 1) * 0.55);
}

/// Press squash for the start key: [t] 0 = at rest,
/// 1 = fully pressed. The droplet flattens (wider,
/// shorter) under the finger and springs back on
/// release; area is roughly preserved so it reads
/// as liquid, not as a shrinking icon.
({double scaleX, double scaleY}) liquidPressSquash(double t) {
  // Negative t is the release overshoot: taller
  // and narrower for a beat, then rest.
  final clamped = t.clamp(-0.4, 1.0);
  return (scaleX: 1 + 0.07 * clamped, scaleY: 1 - 0.10 * clamped);
}

/// Morph squash for the bottom bar collapsing /
/// expanding: driven by the morph spring's velocity
/// so the capsule bulges across the axis it is
/// shrinking along, then settles. [velocity] is the
/// morph controller's velocity (sign = direction);
/// magnitude alone shapes the bulge.
({double scaleX, double scaleY}) liquidMorphSquash(double velocity) {
  final bulge = math.min(0.06, velocity.abs() * 0.02);
  return (scaleX: 1 + bulge, scaleY: 1 - bulge * 0.7);
}

/// Elongated switch thumb width for a track of
/// [trackWidth] x [trackHeight]: the thumb is a
/// capsule longer than it is tall (the sample's
/// 34-wide thumb in a 30-tall track), never wider
/// than the track minus its end padding, so the
/// travel distance stays honest.
double liquidThumbWidth(double trackWidth, double trackHeight) {
  final knob = trackHeight - 6;
  return math.min(knob * 1.38, trackWidth - 6);
}

/// The specular rim: a mirror highlight along the
/// top edge, a faint side light, and a dimmer foot —
/// the sample card's inset highlights as one static
/// stroke. Painted over the surface's own fill,
/// under its content; no blur, no animation, so a
/// grid of tiles can all wear it for free.
class SpecularEdgePainter extends CustomPainter {
  final double radius;

  /// 1 = the two large cards' full rim; the six
  /// tiles wear a quieter 0.55 so the hierarchy
  /// reads before the shine does.
  final double strength;
  final bool dark;

  const SpecularEdgePainter({
    required this.radius,
    this.strength = 1,
    this.dark = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(radius),
    );
    final topAlpha = (dark ? 0.42 : 0.55) * strength;
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.35, 1],
          colors: [
            Colors.white.withValues(alpha: topAlpha),
            Colors.white.withValues(alpha: topAlpha * 0.22),
            Colors.white.withValues(alpha: topAlpha * 0.10),
          ],
        ).createShader(rect),
    );
    // Refraction bright spot on the top-left shoulder,
    // clipped to the rim's own outline.
    canvas.save();
    canvas.clipRRect(rrect);
    final spot = Rect.fromLTWH(
      size.width * 0.04,
      -size.height * 0.28,
      size.width * 0.52,
      size.height * 0.55,
    );
    canvas.drawOval(
      spot,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.16 * strength),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(spot),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(SpecularEdgePainter old) =>
      old.radius != radius || old.strength != strength || old.dark != dark;
}

/// [SpecularEdgePainter] as a fill-the-seat overlay.
class LiquidSpecularEdge extends StatelessWidget {
  final double radius;
  final double strength;

  const LiquidSpecularEdge({
    super.key,
    required this.radius,
    this.strength = 1,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: SpecularEdgePainter(
          radius: radius,
          strength: strength,
          dark: Theme.of(context).brightness == Brightness.dark,
        ),
        size: Size.infinite,
      ),
    );
  }
}
