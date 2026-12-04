import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';

/// How a [LayeredIcon] stacks its layers (the SF
/// Symbols hierarchical / palette idea, research
/// item 27).
enum LayeredIconStyle {
  /// A larger, faint silhouette of the same glyph
  /// behind the solid main glyph.
  hierarchical,

  /// The same glyph twice: a faint full silhouette
  /// with the solid glyph clipped to its lower half
  /// over it (the sample's traffic treatment).
  palette,
}

/// T526 (Apple-design batch 2): a layered glyph — two
/// or three stacked layers (secondary silhouette +
/// primary glyph, sometimes an accent badge) instead
/// of one flat single-colour icon. Pure static
/// stacking: no filters, no new assets, zero frame
/// cost. Colours come from the caller (the surface's
/// own accent) and the ambient tokens, so a theme
/// switch propagates like everywhere else (audit D9).
class LayeredIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final LayeredIconStyle style;

  const LayeredIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 24,
    this.style = LayeredIconStyle.hierarchical,
  });

  @override
  Widget build(BuildContext context) {
    final box = size * 1.18;
    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: box, color: color.withValues(alpha: 0.30)),
          if (style == LayeredIconStyle.palette)
            ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 0.52,
                child: Icon(icon, size: size, color: color),
              ),
            )
          else
            Icon(icon, size: size, color: color),
        ],
      ),
    );
  }
}

/// The sample's connection glyph: a translucent globe
/// with a solid status-dot badge at its lower right,
/// the badge ringed by the surface colour so it reads
/// as a separate layer. The badge takes the ambient
/// success token; the globe takes [color].
class LayeredConnectionIcon extends StatelessWidget {
  final Color color;
  final double size;

  const LayeredConnectionIcon({super.key, required this.color, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final box = size * 1.18;
    final success = context.starRail?.success ?? const Color(0xFF2FA37C);
    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        children: [
          Icon(
            Icons.public_rounded,
            size: box,
            color: color.withValues(alpha: 0.45),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.42,
              height: size * 0.42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: success,
                border: Border.all(
                  color: context.colorScheme.surface,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sample's unlock glyph: a translucent shield
/// with a solid open lock riding it — the shield in
/// the ambient secondary tone, the lock in the
/// ambient warning token. Kept in the library for the
/// unlock surfaces; the toolbox has no same-meaning
/// entry to wear it (its lock entry is the age
/// *encryption* tool), so it is not force-fitted
/// there.
class LayeredUnlockIcon extends StatelessWidget {
  final double size;
  const LayeredUnlockIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final box = size * 1.18;
    final base = context.colorScheme.onSurfaceVariant;
    final accent = context.starRail?.warning ?? const Color(0xFFFFB03A);
    return SizedBox(
      width: box,
      height: box,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.shield_rounded,
            size: box,
            color: base.withValues(alpha: 0.35),
          ),
          Icon(Icons.lock_open_rounded, size: size * 0.58, color: accent),
        ],
      ),
    );
  }
}
