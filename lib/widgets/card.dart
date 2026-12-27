import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/widgets/fade_box.dart';
import 'package:material_ui/material_ui.dart';

import 'text.dart';

class Info {
  final String label;
  final IconData? iconData;
  final TextStyle? style;

  const Info({required this.label, this.iconData, this.style});
}

class InfoHeader extends StatelessWidget {
  final Info info;
  final List<Widget> actions;
  final EdgeInsetsGeometry? padding;

  const InfoHeader({
    super.key,
    required this.info,
    this.padding,
    List<Widget>? actions,
  }) : actions = actions ?? const [];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? baseInfoEdgeInsets,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 1,
            child: Row(
              mainAxisSize: MainAxisSize.max,
              children: [
                if (info.iconData != null) ...[
                  Icon(
                    info.iconData,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  flex: 1,
                  child: TooltipText(
                    text: EmojiText(
                      info.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (info.style ?? Theme.of(context).textTheme.titleSmall)
                              ?.copyWith(
                                color:
                                    info.style?.color ??
                                    context.colorScheme.onSurfaceVariant,
                              ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [...actions],
          ),
        ],
      ),
    );
  }
}

// No-shadow ruling (2026-12-19): modules float by
// lightness — face step + sheen, never a drop shadow.

/// The one corner radius for page-level cards (T328, user ruling
/// 2026-11-27: the network-speed card is the reference — every card
/// on the page takes this radius so they read as one family). Cards
/// that used to override it (the merged profile card at 8.mAp) and
/// filled inner panels that used to sit at a squarer 10 now take
/// this token as well; inner panels float inside their card rather
/// than hugging its edge, so the concentric outer-minus-inset value
/// does not apply to them.
const double commonCardRadius = 18.0;

// Dark cards are glass across the whole zodiac family (surface token
// at 7% white): any black shadow stack paints a dark blob directly
// under the fill, which reads straight through the glass, dims the
// panel toward a solid slab and blacks out the light field behind it
// (pixel-verified: the stock 50% stack composited card interiors to
// near-opaque navy and cut the constellation lines at the card edge).
// The approved reference — the scripts page's managed card — is
// elevated:false and shadowless; the 1px token outline is what defines
// the panels (design doc 3.4.2), so dark cards paint no shadow at all.
// T151: the glass discipline was immersive-skeleton-only until the
// user's 2026-11-15 full-family pass (only scorpio/sagittarius/pisces
// were translucent on device; the other nine themes rendered solid).
// All twelve themes now carry glass surface tokens (design doc 3.4
// rule 7) and every fill below keys on "zodiac theme in scope", never
// on the skeleton.

class CommonCard extends StatelessWidget {
  const CommonCard({
    super.key,
    bool? isSelected,
    this.type = CommonCardType.plain,
    this.onPressed,
    this.onLongPress,
    this.selectWidget,
    this.radius,
    required this.child,
    this.padding,
    this.enterAnimated = false,
    this.info,
    this.clipBehavior = Clip.antiAlias,
    this.elevated = true,
    this.subtle = false,
    this.emphasis = false,
  }) : isSelected = isSelected ?? false;

  final bool enterAnimated;
  final bool isSelected;
  final void Function()? onPressed;
  final void Function()? onLongPress;
  final Widget? selectWidget;
  final Widget child;
  final EdgeInsets? padding;
  final Info? info;
  final CommonCardType type;
  final double? radius;
  final Clip clipBehavior;
  final bool elevated;
  final bool subtle;

  /// T543: the emphasis （厚档） tier — see
  /// [PorcelainSurface.emphasisFillFor]. Only the current
  /// profile's chart card passes this; it replaces the content
  /// fill (the selected primary blend still rides on top).
  final bool emphasis;

  // final WidgetStateProperty<Color?>? backgroundColor;
  // final WidgetStateProperty<BorderSide?>? borderSide;

  BorderSide getBorderSide(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    final zodiac = context.zodiac;
    final glass = zodiac != null;
    final hoverColor = isSelected
        ? colorScheme.primary.opacity80
        : colorScheme.primary.opacity60;
    if (states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.pressed)) {
      return BorderSide(
        color: hoverColor,
        width: isSelected ? 2.0 : 1.0,
        strokeAlign: BorderSide.strokeAlignInside,
      );
    }
    // Representative-colour edition (user 2026-12-14): module
    // surfaces are matte and borderless — the same-hue shade
    // step against the background defines the panel. Only the
    // selected state (and hover/focus/press above) draws a
    // border, as a state signal, not as module chrome.
    if (glass && !isSelected) {
      return BorderSide.none;
    }
    if (elevated && !isSelected && !subtle) return BorderSide.none;
    final isLight = colorScheme.brightness == Brightness.light;
    final alpha = isSelected
        ? 1.0
        : (subtle
              ? (isLight ? 0.35 : 0.15)
              : (elevated ? (isLight ? 0.65 : 0.35) : (isLight ? 0.8 : 0.4)));
    return BorderSide(
      color: isSelected
          ? colorScheme.primary
          : colorScheme.outlineVariant.withValues(alpha: alpha),
      width: isSelected ? 2.0 : 1.0,
      strokeAlign: BorderSide.strokeAlignInside,
    );
  }

  Color? getBackgroundColor(BuildContext context, Set<WidgetState> states) {
    final colorScheme = context.colorScheme;
    // T524 (user ruling 2026-12-04: every page translucent): the
    // fill is the single-source PorcelainSurface token — the same
    // porcelain fill and alpha as the home band — so cards on every
    // page read as one material with the homepage. The T514
    // opaqueSurface pre-composite is gone: the guardian watermark no
    // longer sits behind cards (it rides the ZodiacWatermarkOverlay
    // above content), so nothing needs an opaque shield any more.
    // T529: the token is unconditional. The old fallback painted an
    // opaque scheme tone whenever the zodiac extension was absent;
    // the production theme always registers that extension, so the
    // fallback only ever fired in isolated widget tests — and the
    // user's 「所有模块都要半透明」 leaves no solid card anywhere.
    // T266 (user feedback 2026-11-20): the selected card additionally
    // blends the primary colour over the fill, together with the 2px
    // primary border above, so the selected proxy is recognisable at
    // a glance on a real device.
    // T539+T542 独立件②: the blend drops from 0.30 to 0.10 — at 0.30
    // it was the first of three stacked primary washes (blend, the
    // marker's overlay wash, the border) that dyed the current
    // profile's card bright purple and crushed its ink contrast
    // (measured primary 3.52 / secondary 1.76 in dark mode). The
    // border, the marker bar and the badge keep the selected state
    // unmistakable at the lighter blend.
    // T543: the fill resolves by tier — a system high-contrast
    // request thickens every card toward solid (contentFillFor),
    // the one emphasis card takes the thick tier, and everything
    // else keeps the content tier exactly as T539+T542 left it.
    // Representative-colour edition: the module face is the
    // active sign's own surface shade via contentFillFor; the
    // emphasis tier thickens the same shade.
    final zodiac = context.zodiac;
    final fill = emphasis && zodiac != null
        ? zodiac.variant.surface.withValues(alpha: 0.94)
        : contentFillFor(context);
    var base = isSelected
        ? Color.alphaBlend(colorScheme.primary.withValues(alpha: 0.10), fill)
        : fill;
    final tint = states.contains(WidgetState.pressed)
        ? 0.07
        : (states.contains(WidgetState.hovered) ? 0.03 : 0.0);
    if (tint == 0) return base;
    return Color.alphaBlend(colorScheme.primary.withValues(alpha: tint), base);
  }

  @override
  Widget build(BuildContext context) {
    final actualRadius = radius ?? commonCardRadius;
    var childWidget = child;

    if (info != null) {
      childWidget = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InfoHeader(
            padding: baseInfoEdgeInsets.copyWith(bottom: 0),
            info: info!,
          ),
          Flexible(flex: 1, child: child),
        ],
      );
    }

    if (selectWidget != null && isSelected) {
      final List<Widget> children = [];
      children.add(childWidget);
      children.add(Positioned.fill(child: selectWidget!));
      childWidget = Stack(children: children);
    }

    // The declared content inset. (T341: this parameter used to
    // be accepted and silently dropped, so the tiles that rely
    // on it — the T337 readout and subscription cards — rendered
    // their content flush against the card borders. Every other
    // caller either insets its own child or passes zero.)
    final contentPadding = padding;
    if (contentPadding != null) {
      childWidget = Padding(padding: contentPadding, child: childWidget);
    }

    final isInteractive = onPressed != null || onLongPress != null;
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(actualRadius),
    );
    Widget buildCard(WidgetStatesController? controller) {
      Widget card = OutlinedButton(
        statesController: controller,
        onLongPress: onLongPress,
        clipBehavior: clipBehavior,
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          shape: WidgetStatePropertyAll(shape),
          iconColor: WidgetStatePropertyAll(context.colorScheme.primary),
          iconSize: WidgetStateProperty.all(19),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => getBackgroundColor(context, states),
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => getBorderSide(context, states),
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          minimumSize: WidgetStatePropertyAll(isInteractive ? null : Size.zero),
          // Non-interactive cards are not touch targets;
          // interactive cards keep the padded 48dp seat.
          tapTargetSize: isInteractive
              ? null
              : MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed == null
            ? null
            : () {
                AppHaptics.press();
                onPressed!();
              },
        child: childWidget,
      );

      // Warm sheen + foot shade (2026-12-19 sample;
      // strengthened 2026-12-27 模块饱满厚实去漏光、
      // 加强悬浮感）: cream light falling from the
      // top-left over the now-thick face, and a soft
      // shade gathering at the foot — the crown/foot
      // lightness split is what makes the module read
      // as a raised, full body instead of a flat film,
      // still with no drop shadow and no border.
      // Painted over the button fill, under nothing
      // interactive; content and ink sit in the button
      // child and are only warmed, never dimmed at
      // their anchors (the shade lives in the bottom
      // fifth).
      card = Stack(
        fit: StackFit.passthrough,
        children: [
          card,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(actualRadius),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0x26FFF0E1), Color(0x00FFF0E1)],
                    stops: [0.0, 0.45],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(actualRadius),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0x1A000000)],
                    stops: [0.72, 1.0],
                  ),
                ),
              ),
            ),
          ),
          // Liquid-glass specular rim (combined31,
          // strengthened 2026-12-27 for the floating
          // read): mirror top edge + shoulder bright
          // spot, static stroke only — cards never blur
          // (the blur budget is the bottom bar and
          // the start card).
          Positioned.fill(
            child: LiquidSpecularEdge(radius: actualRadius, strength: 0.55),
          ),
        ],
      );
      return card;
    }

    final card = isInteractive
        ? _CardPressScale(builder: buildCard)
        : buildCard(null);

    // Selected state for assistive tech; merges with
    // the button node the OutlinedButton creates.
    final semanticCard = isInteractive
        ? Semantics(selected: isSelected, child: card)
        : card;
    return switch (enterAnimated) {
      true => FadeScaleEnterBox(child: semanticCard),
      false => semanticCard,
    };
  }
}

class _CardPressScale extends StatefulWidget {
  const _CardPressScale({required this.builder});

  final Widget Function(WidgetStatesController controller) builder;

  @override
  State<_CardPressScale> createState() => _CardPressScaleState();
}

class _CardPressScaleState extends State<_CardPressScale> {
  final _controller = WidgetStatesController();
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleStates);
  }

  void _handleStates() {
    final pressed = _controller.value.contains(WidgetState.pressed);
    if (pressed == _pressed) return;
    setState(() => _pressed = pressed);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleStates);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Liquid press (combined31): the card flattens
    // under the finger and springs back with a
    // slight overshoot, instead of shrinking evenly.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _pressed ? 1 : 0),
      duration: _pressed
          ? const Duration(milliseconds: 100)
          : const Duration(milliseconds: 300),
      curve: _pressed ? AppCurves.easeOut : AppCurves.easeOutBack,
      builder: (context, t, child) {
        final squash = liquidPressSquash(t * 0.55);
        return Transform.scale(
          scaleX: squash.scaleX,
          scaleY: squash.scaleY,
          child: child,
        );
      },
      child: widget.builder(_controller),
    );
  }
}

class SelectIcon extends StatelessWidget {
  const SelectIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.inversePrimary,
      shape: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(4),
        child: const Icon(Icons.check, size: 16),
      ),
    );
  }
}

class SettingsBlock extends StatelessWidget {
  final String title;
  final List<Widget> settings;

  const SettingsBlock({super.key, required this.title, required this.settings});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          InfoHeader(info: Info(label: title)),
          Card(
            elevation: 0,
            // Same glass rule as CommonCard (T524): the
            // single-source PorcelainSurface token over the light
            // field, never the opaque composited tone. T529: the
            // token is unconditional — no solid fallback remains.
            // T543: resolved through contentFillFor — identical
            // outside a system high-contrast request, thickened
            // toward solid while one is active.
            color: contentFillFor(context),
            clipBehavior: Clip.antiAlias,
            child: Column(children: settings),
          ),
        ],
      ),
    );
  }
}
