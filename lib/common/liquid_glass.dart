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
/// Performance gate (sample ruling, combined53):
/// backdrop blur stays on the floating bottom capsule
/// bar only. Every module card — the launch card
/// included — gets the specular edge only (one static
/// stroke, no filter), so no card's tone or show-
/// through differs from its peers. All deformation runs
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
    // No refraction bright spot (2026-12-27, user five
    // pages circled, still there after the backdrop glow
    // removal): the top-left oval spot (4%..56% of card
    // width) stacked card over card into a vertical light
    // band down every page at the same x — pixel-verified
    // inside card faces while the background gaps were
    // already uniform. Module tone must be even: the rim
    // stroke above is horizontally uniform and stays;
    // any localised light patch on a card face is banned.
  }

  @override
  bool shouldRepaint(SpecularEdgePainter old) =>
      old.radius != radius || old.strength != strength || old.dark != dark;
}

/// Specular strength tiers (combined51 阴影高光
/// 收敛): one ladder instead of per-widget literals —
/// module faces wear [module], a travelling lens one
/// step up, the floating bottom bar the brightest.
/// The rim is a horizontally uniform stroke only;
/// localised light patches on module faces stay
/// banned (see SpecularEdgePainter).
abstract final class SpecularStrength {
  static const module = 0.7;
  static const lens = 0.8;
  static const bar = 0.9;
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
