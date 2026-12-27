import 'dart:math' as math;

import 'package:angelamihomo/common/privacy_mask.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Accessibility primitives for the combined31 sweep.
///
/// The audit cluster was: gesture-only controls with no
/// semantics/selected state, explicit touch targets under
/// 48dp, and `FittedBox(scaleDown)` seats that could shrink
/// text without a floor. These widgets are the one shared
/// mechanism for all three; call sites keep their painted
/// size and gain a real hit area / semantics node / floor.

/// Minimum touch target edge (Material guidance).
const double kMinTouchTarget = 48;

/// Expands the *hit* area of [child] to at least
/// [minWidth] x [minHeight] without changing its layout
/// size or painted size. The expanded rect is centred on
/// the child; a tap in the expanded ring is delivered to
/// the child as if it landed inside it.
///
/// Use where growing the layout seat to 48 would move
/// neighbours (dense bars, star points, pills in a wrap).
/// Where the seat can grow, prefer [MinTouchTarget] so
/// the semantics/focus rect is also 48.
class ExpandedHitArea extends SingleChildRenderObjectWidget {
  final double minWidth;
  final double minHeight;

  const ExpandedHitArea({
    super.key,
    this.minWidth = kMinTouchTarget,
    this.minHeight = kMinTouchTarget,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderExpandedHitArea(minWidth: minWidth, minHeight: minHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderExpandedHitArea)
      ..minWidth = minWidth
      ..minHeight = minHeight;
  }
}

class _RenderExpandedHitArea extends RenderProxyBox {
  _RenderExpandedHitArea({required double minWidth, required double minHeight})
    : _minWidth = minWidth,
      _minHeight = minHeight;

  double _minWidth;
  double get minWidth => _minWidth;
  set minWidth(double value) {
    if (_minWidth == value) return;
    _minWidth = value;
  }

  double _minHeight;
  double get minHeight => _minHeight;
  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
  }

  Rect get _hitRect {
    final width = math.max(size.width, _minWidth);
    final height = math.max(size.height, _minHeight);
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: width,
      height: height,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_hitRect.contains(position)) return false;
    // Deliver ring taps to the child clamped inside its
    // own rect so its gesture recognizers see a normal
    // in-bounds pointer.
    final clamped = Offset(
      position.dx.clamp(0.0, math.max(0.0, size.width - 0.01)),
      position.dy.clamp(0.0, math.max(0.0, size.height - 0.01)),
    );
    return super.hitTest(result, position: clamped);
  }
}

/// Layout seat of at least 48x48 with the child centred at
/// its painted size. The semantics rect grows with the
/// seat; the glyph does not.
class MinTouchTarget extends StatelessWidget {
  final double minWidth;
  final double minHeight;
  final Widget child;

  const MinTouchTarget({
    super.key,
    this.minWidth = kMinTouchTarget,
    this.minHeight = kMinTouchTarget,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, minHeight: minHeight),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// A gesture-only control with a complete semantics node:
/// button role, [label], [selected]/[toggled] state and an
/// accessibility activation action, plus a hit area of at
/// least 48dp that does not change the painted size.
///
/// [expandHitArea] keeps the layout seat and expands only
/// the hit rect (dense clusters); otherwise the seat
/// itself grows to 48 (semantics rect included).
class A11yTapTarget extends StatelessWidget {
  final String label;
  final bool? selected;
  final bool? toggled;
  final bool enabled;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool expandHitArea;
  final double minWidth;
  final double minHeight;
  final HitTestBehavior behavior;
  final Widget child;

  const A11yTapTarget({
    super.key,
    required this.label,
    this.selected,
    this.toggled,
    this.enabled = true,
    required this.onTap,
    this.onLongPress,
    this.expandHitArea = false,
    this.minWidth = kMinTouchTarget,
    this.minHeight = kMinTouchTarget,
    this.behavior = HitTestBehavior.opaque,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final active = enabled && onTap != null;
    Widget result = GestureDetector(
      behavior: behavior,
      onTap: active ? onTap : null,
      onLongPress: active ? onLongPress : null,
      child: child,
    );
    result = expandHitArea
        ? ExpandedHitArea(
            minWidth: minWidth,
            minHeight: minHeight,
            child: result,
          )
        : MinTouchTarget(
            minWidth: minWidth,
            minHeight: minHeight,
            child: result,
          );
    return Semantics(
      container: true,
      button: true,
      enabled: active,
      selected: selected,
      toggled: toggled,
      label: label,
      onTap: active ? onTap : null,
      onLongPress: active ? onLongPress : null,
      child: ExcludeSemantics(child: result),
    );
  }
}

/// Text that shrinks to fit its seat down to a floor, then
/// toward a hard floor, instead of shrinking without bound
/// or clipping. The default seat is one line (the fixed
/// seats this replaces FittedBox in); a caller whose seat
/// can grow opts into wrapping with [maxLines] > 1, and
/// then the text wraps whole at the floor before stepping
/// down toward the hard floor.
///
/// This replaces unbounded `FittedBox(scaleDown)` text
/// seats: the painted size never drops below
/// [minFontSize] (default: the 12.5 micro-label floor, and
/// never above the style's own size), and text that still
/// does not fit at the floor wraps whole — no ellipsis, no
/// silent clip. [emojiAware] measurement is left to the
/// caller's [builder] so EmojiText/MaskedText seats keep
/// their rendering; the builder receives the resolved
/// style and whether wrapping engaged.
class ShrinkWrapText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? minFontSize;

  /// Fixed-seat cap: when wrapping at the floor would
  /// exceed [maxLines], size steps down toward
  /// [hardMinFontSize] (never below it) so the whole
  /// text fits the seat instead of clipping.
  final int? maxLines;
  final double? hardMinFontSize;
  final TextAlign? textAlign;
  final Widget Function(TextStyle style, bool wrapped)? builder;

  const ShrinkWrapText(
    this.text, {
    super.key,
    this.style,
    this.minFontSize,
    this.maxLines,
    this.hardMinFontSize,
    this.textAlign,
    this.builder,
  });

  @override
  Widget build(BuildContext context) {
    // Privacy mode: the default rendering masks like MaskedText
    // (combined36 regression: connection/trajectory rows moved
    // to this seat and leaked host/IP). Builder seats render
    // through EmojiText/MaskedText, which mask themselves.
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => _buildMasked(context),
    );
  }

  Widget _buildMasked(BuildContext context) {
    final displayText = builder != null ? text : PrivacyMask.mask(text);
    return LayoutBuilder(
      builder: (context, constraints) {
        final effective = DefaultTextStyle.of(context).style.merge(style);
        final baseSize = effective.fontSize ?? 14;
        final floor = math.min(
          baseSize,
          minFontSize ?? math.max(12.5, baseSize * 0.72),
        );
        var size = baseSize;
        var wrapped = false;
        if (constraints.maxWidth.isFinite && displayText.isNotEmpty) {
          final painter = TextPainter(
            text: TextSpan(
              text: displayText,
              style: effective.copyWith(fontSize: baseSize),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          if (width > constraints.maxWidth && width > 0) {
            final fitted = baseSize * constraints.maxWidth / width * 0.99;
            if (fitted >= floor) {
              size = fitted;
            } else {
              // At the floor the line still does not fit:
              // step down toward the hard floor until it
              // fits the seat's line cap (one line unless
              // the caller opted into wrapping).
              size = floor;
              final cap = maxLines ?? 1;
              wrapped = cap > 1;
              {
                final hardFloor = math.min(
                  floor,
                  hardMinFontSize ?? floor * 0.8,
                );
                bool fits(double candidate) {
                  final p = TextPainter(
                    text: TextSpan(
                      text: displayText,
                      style: effective.copyWith(fontSize: candidate),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                    maxLines: cap,
                  )..layout(maxWidth: constraints.maxWidth);
                  final ok = !p.didExceedMaxLines;
                  p.dispose();
                  return ok;
                }

                var guard = 0;
                while (!fits(size) && size > hardFloor && guard < 16) {
                  size = math.max(hardFloor, size * 0.94);
                  guard++;
                }
              }
            }
          }
        }
        final resolved = effective.copyWith(fontSize: size);
        if (builder != null) return builder!(resolved, wrapped);
        return Text(
          displayText,
          style: resolved,
          textAlign: textAlign,
          softWrap: true,
          maxLines: maxLines ?? 1,
        );
      },
    );
  }
}
