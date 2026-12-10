import 'package:material_ui/material_ui.dart';

/// T610 item 5: the shared miniature-screen shell for
/// settings previews (the delay-animation picker's
/// live-preview precedent, generalised). The [child]
/// is composed at a fixed [designWidth] — the design
/// width of the real surface it mirrors — and scaled
/// down whole to fit the width on offer, so the
/// miniature is the real surface at the user's real
/// tier, never a re-drawn sketch of it.
///
/// The preview is a stand-in for the surface the
/// settings act on: pointer input is swallowed and
/// semantics are excluded, so the miniature can
/// neither be operated nor read out as a duplicate
/// of the live surface.
class MiniScreenThumb extends StatelessWidget {
  /// The width the child composes at, in logical
  /// pixels — the mirrored surface's own design width.
  final double designWidth;

  final Widget child;

  /// The ground painted behind the child inside the
  /// frame. Null falls back to the scheme's low
  /// container tone; surfaces whose real ground is a
  /// theme field (the home panel) pass it explicitly.
  final Color? backgroundColor;

  const MiniScreenThumb({
    super.key,
    required this.designWidth,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(16);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: backgroundColor ?? scheme.surfaceContainerLow,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: radius,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topCenter,
              child: SizedBox(width: designWidth, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
