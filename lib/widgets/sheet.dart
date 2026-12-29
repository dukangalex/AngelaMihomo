import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'pop_scope.dart';
import 'scaffold.dart';
import 'side_sheet.dart';
import 'text.dart';
import 'package:angelamihomo/widgets/a11y.dart';

@immutable
class SheetProps {
  final double? maxWidth;
  final double? maxHeight;
  final bool isScrollControlled;
  final bool useSafeArea;
  final bool blur;
  final Color? barrierColor;
  final bool expandable;
  final double initialFraction;
  final double maxFraction;

  /// Near-full-screen presentation (user directive
  /// 2026-12-12, proxies appearance settings): the
  /// phone sheet opens at [initialFraction] of the
  /// screen height with its bottom edge flush to
  /// the screen (no floating bottom-bar reserve —
  /// at this height the sheet covers the capsule
  /// zone like an Apple large detent), top corners
  /// rounded, bottom corners square, and an
  /// explicit close button beside the drag handle
  /// because the barrier strip left above the
  /// sheet is too thin to be the only way out.
  /// Drag-down dismissal is unchanged. On desktop
  /// the side sheet already runs full height; pair
  /// this with a wider [maxWidth] there.
  final bool nearFullScreen;

  const SheetProps({
    this.maxWidth,
    this.maxHeight,
    this.useSafeArea = true,
    this.isScrollControlled = false,
    this.blur = false,
    this.barrierColor,
    this.expandable = true,
    this.initialFraction = 0.58,
    this.maxFraction = 0.92,
    this.nearFullScreen = false,
  });
}

class _SheetScope extends InheritedWidget {
  final SheetProps props;

  const _SheetScope({required this.props, required super.child});

  static SheetProps? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_SheetScope>()?.props;
  }

  @override
  bool updateShouldNotify(_SheetScope oldWidget) => props != oldWidget.props;
}

@immutable
class ExtendProps {
  final double? maxWidth;
  final bool useSafeArea;
  final bool blur;
  final bool forceFull;

  const ExtendProps({
    this.maxWidth,
    this.useSafeArea = true,
    this.blur = false,
    this.forceFull = false,
  });
}

enum SheetType { page, bottomSheet, sideSheet }

bool isInBottomSheet(BuildContext context) =>
    _SheetScope.maybeOf(context) != null;

ShapeDecoration panelTileDecoration(BuildContext context) {
  final colorScheme = context.colorScheme;
  final borderRadius = BorderRadius.circular(20);
  // T524 浮层组： panel tiles inside and outside sheets take the
  // one PorcelainSurface fill; the in-sheet border side stays.
  final fill = contentFillFor(context);
  if (!isInBottomSheet(context)) {
    return ShapeDecoration(
      color: fill,
      shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
    );
  }
  final isLight = colorScheme.brightness == Brightness.light;
  return ShapeDecoration(
    color: fill,
    shape: RoundedSuperellipseBorder(
      borderRadius: borderRadius,
      side: BorderSide(
        color: colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.8 : 0.4,
        ),
      ),
    ),
  );
}

typedef SheetBuilder = Widget Function(BuildContext context, SheetType type);

Future<T?> showSheet<T>({
  required BuildContext context,
  required SheetBuilder builder,
  SheetProps props = const SheetProps(),
}) {
  final isMobile = globalState.appState.viewMode == ViewMode.mobile;
  // Modal push factor (report batch 2): the eyebrow bar
  // and dock recede in sync while the sheet is up; the
  // sheet never reaches back into the page.
  ModalPushFactor.push();
  final future = switch (isMobile) {
    true => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _SheetScope(
          props: props,
          child: SafeArea(
            bottom: false,
            child: builder(sheetContext, SheetType.bottomSheet),
          ),
        );
      },
      showDragHandle: false,
      useSafeArea: props.useSafeArea,
    ),
    false => showModalSideSheet<T>(
      useSafeArea: props.useSafeArea,
      isScrollControlled: props.isScrollControlled,
      barrierColor: props.barrierColor,
      context: context,
      constraints: BoxConstraints(maxWidth: props.maxWidth ?? 360),
      filter: props.blur ? commonFilter : null,
      builder: (_) {
        return builder(context, SheetType.sideSheet);
      },
    ),
  };
  return future.whenComplete(ModalPushFactor.pop);
}

Future<T?> showExtend<T>(
  BuildContext context, {
  required SheetBuilder builder,
  ExtendProps props = const ExtendProps(),
}) {
  final isMobile = globalState.appState.viewMode == ViewMode.mobile;
  if (!isMobile && !props.forceFull) ModalPushFactor.push();
  final future = switch (isMobile || props.forceFull) {
    true => BaseNavigator.push<T>(context, builder(context, SheetType.page)),
    false => showModalSideSheet<T>(
      useSafeArea: props.useSafeArea,
      context: context,
      constraints: BoxConstraints(maxWidth: props.maxWidth ?? 360),
      filter: props.blur ? commonFilter : null,
      builder: (context) {
        return builder(context, SheetType.sideSheet);
      },
    ),
  };
  return (isMobile || props.forceFull)
      ? future
      : future.whenComplete(ModalPushFactor.pop);
}

class AdaptiveSheetScaffold extends StatelessWidget {
  final SheetType type;
  final Widget body;
  final String title;
  final String? badge;
  final List<Widget> actions;
  final bool? expandable;
  final double? initialFraction;
  final double? maxFraction;

  const AdaptiveSheetScaffold({
    super.key,
    required this.type,
    required this.body,
    required this.title,
    this.badge,
    this.actions = const [],
    this.expandable,
    this.initialFraction,
    this.maxFraction,
  });

  @override
  Widget build(BuildContext context) {
    if (type == SheetType.bottomSheet) {
      return _ExpandableBottomSheet(
        title: title,
        badge: badge,
        body: body,
        actions: actions,
        expandable: expandable,
        initialFraction: initialFraction,
        maxFraction: maxFraction,
      );
    }

    final sideSheet = type == SheetType.sideSheet;
    // T529: the side sheet's ground is the one PorcelainSurface
    // token, not a solid scheme tone. T530 item 8: floating
    // layers take the sheet tier of that token (higher alpha),
    // so page content no longer bleeds through.
    // T539+T542: the scaffold no longer paints that ground a
    // second time. The ModalSideSheetRoute's own Material
    // already paints sheetFillFor under this scaffold; the two
    // stacked layers composed to ≈0.70 white in dark mode and
    // washed the sheet's ink out entirely (measured primary
    // 1.65). CommonScaffold falls back to transparent when the
    // color is null, so the route's single layer is the one
    // and only sheet ground now.
    final backgroundColor = null;
    // T651: the implied BackButton on action-bearing side sheets /
    // pushed pages was unresponsive to clicks on desktop while every
    // explicit IconButton beside it worked. Supply an explicit
    // leading button (same maybePop semantics, so PopScope discard
    // guards still run) instead of relying on the implied one.
    final showBack =
        type == SheetType.page || (sideSheet && actions.isNotEmpty);
    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: showBack
          ? BackButton(onPressed: () => Navigator.of(context).maybePop())
          : null,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      title: _SheetTitle(title: title, badge: badge),
      actions: genActions([
        if (actions.isEmpty && sideSheet) const CloseButton(),
        ...actions,
      ]),
    );

    final isTv = globalState.isAndroidTV;
    return PopScope(
      canPop: !isTv,
      onPopInvokedWithResult: !isTv
          ? null
          : (didPop, result) {
              if (didPop) return;
              if (dismissTvInputFocus()) return;
              safePop(context);
            },
      // Combined48 (每页包括子页孙页都要水印): side-sheet
      // sub-pages carry the watermark under their content;
      // page-type sheets already get it from the route.
      child: sideSheet
          ? Stack(
              fit: StackFit.expand,
              children: [
                const ZodiacWatermarkOverlay(),
                CommonScaffold(
                  appBar: appBar,
                  backgroundColor: backgroundColor,
                  body: body,
                ),
              ],
            )
          : CommonScaffold(
              appBar: appBar,
              backgroundColor: backgroundColor,
              body: body,
            ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  final String title;
  final String? badge;

  const _SheetTitle({required this.title, this.badge});

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    if (badge == null) return EmojiText(title);
    final colorScheme = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Flexible(
          child: EmojiText(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            badge,
            style: context.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _ExpandableBottomSheet extends StatefulWidget {
  final String title;
  final String? badge;
  final Widget body;
  final List<Widget> actions;
  final bool? expandable;
  final double? initialFraction;
  final double? maxFraction;

  const _ExpandableBottomSheet({
    required this.title,
    this.badge,
    required this.body,
    required this.actions,
    this.expandable,
    this.initialFraction,
    this.maxFraction,
  });

  @override
  State<_ExpandableBottomSheet> createState() => _ExpandableBottomSheetState();
}

class _ExpandableBottomSheetState extends State<_ExpandableBottomSheet>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _curve;
  late final AnimationController _dismissController;
  // One dismissal pop per sheet: settle can be re-entered
  // (scroll-end after drag-end, fling after threshold) and
  // the second pop would take the page beneath.
  final _popGuard = PopOnceGuard();
  double _dragStartY = 0.0;
  double _dragStartValue = 0.0;
  double _dragStartDismiss = 0.0;

  // Body-pull dismissal (T143): overscroll accumulated past a dead zone
  // before the sheet starts following the finger, so a hard fling that
  // merely lands at the top of the list cannot throw the sheet away.
  double _overscrollFeed = 0.0;
  static const _overscrollDeadZone = 24.0;
  static const _dismissThresholdPx = 84.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _curve = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.standard,
      reverseCurve: AppCurves.reverse,
    );
    _dismissController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    _dismissController.dispose();
    super.dispose();
  }

  bool get _isExpanded => _controller.value >= 0.5;

  void _expand() {
    if (!mounted) return;
    AppHaptics.selection();
    _springTo(1);
  }

  void _collapse() {
    if (!mounted) return;
    AppHaptics.selection();
    _springTo(0);
  }

  /// T523 (research items 34/35): the expand/collapse settle is
  /// spring-driven from the shared table instead of a fixed
  /// 260ms timed run — it starts from the controller's current
  /// value and velocity, so a settle can be caught and reversed
  /// mid-flight exactly like the drag that preceded it. The
  /// critically damped move spring is used (no overshoot): the
  /// bouncier sheet spring (ratio 0.8) would push the curved
  /// value past 1 and fight the height mapping below. Reduced
  /// motion resolves to the damped [AppSprings.springReduced].
  void _springTo(double target) {
    _controller.animateWith(
      SpringSimulation(
        AppSprings.resolve(context, AppSprings.springMove),
        _controller.value,
        target,
        _controller.velocity,
      ),
    );
  }

  void _toggle() {
    _isExpanded ? _collapse() : _expand();
  }

  /// The sheet's one dismissal pop, identity-checked by
  /// [safePop] (own route still current) and claimed once:
  /// a settle that arrives after another path already
  /// dismissed the sheet must not pop the page beneath.
  void _popSheet() {
    if (!_popGuard.claim()) return;
    if (!safePop(context)) _popGuard.release();
  }

  /// Settles a pull-down that is in progress: past the threshold (or a
  /// fast downward fling) the sheet is dismissed; otherwise it springs
  /// back to rest.
  void _settleDismiss(double travelPx, {double velocityY = 0}) {
    if (!mounted) return;
    final offset = _dismissController.value * travelPx;
    if (velocityY > 250 || offset > _dismissThresholdPx) {
      _popSheet();
    } else if (_dismissController.value > 0) {
      _dismissController.animateTo(
        0,
        duration: context.motionDuration(const Duration(milliseconds: 220)),
        curve: AppCurves.standard,
      );
    }
  }

  /// Feeds a body pull-down (list dragged past its top) into the dismiss
  /// offset. The first [_overscrollDeadZone] pixels are swallowed so
  /// ordinary scroll momentum landing on the top edge cannot move the
  /// sheet; beyond that the sheet follows the finger one-to-one.
  void _feedDismiss(double amountPx, double travelPx) {
    if (amountPx <= 0 || travelPx <= 0) return;
    _dismissController.stop();
    _overscrollFeed += amountPx;
    final effective = _overscrollFeed - _overscrollDeadZone;
    if (effective <= 0) return;
    _dismissController.value = (effective / travelPx).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scopeProps = _SheetScope.maybeOf(context) ?? const SheetProps();
    final expandable = widget.expandable ?? scopeProps.expandable;
    final initialFraction =
        widget.initialFraction ?? scopeProps.initialFraction;
    final maxFraction = widget.maxFraction ?? scopeProps.maxFraction;

    final screenHeight = MediaQuery.sizeOf(context).height;
    final insets = MediaQuery.viewInsetsOf(context).bottom;
    final initialHeight = screenHeight * initialFraction;
    final maxHeight = scopeProps.maxHeight ?? (screenHeight * maxFraction);
    final travel = maxHeight - initialHeight;

    final appBar = AppBar(
      forceMaterialTransparency: true,
      automaticallyImplyLeading: false,
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      title: _SheetTitle(title: widget.title, badge: widget.badge),
      actions: genActions([
        ...widget.actions,
        if (scopeProps.nearFullScreen) const CloseButton(),
      ]),
    );

    // One vertical position model for the header drag (T143): the
    // sheet's displacement from rest is expandTravel up (expanded) or
    // dismissTravel down (being pulled away). The drag moves a single
    // virtual offset across both regimes, so every sheet — expandable
    // or not — can be pulled down from its handle to dismiss, which
    // the expandable gate previously made impossible.
    final expandTravel = expandable && travel > 0 ? travel : 0.0;
    final dismissTravel = initialHeight > 0
        ? initialHeight + insets
        : screenHeight * 0.58;
    final header = Semantics(
      button: true,
      label: widget.title,
      onTap: expandable && travel > 0 ? _toggle : null,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: expandable && travel > 0 ? _toggle : null,
            onVerticalDragStart: (details) {
              _dismissController.stop();
              _dragStartY = details.globalPosition.dy;
              _dragStartValue = _controller.value;
              _dragStartDismiss = _dismissController.value;
            },
            onVerticalDragUpdate: (details) {
              final dy = details.globalPosition.dy - _dragStartY;
              final rest =
                  _dragStartValue * expandTravel -
                  _dragStartDismiss * dismissTravel;
              final position = rest - dy;
              if (position >= 0) {
                _dismissController.value = 0;
                if (expandTravel > 0) {
                  _controller.value = (position / expandTravel).clamp(0.0, 1.0);
                }
              } else {
                if (expandTravel > 0) _controller.value = 0;
                _dismissController.value = (-position / dismissTravel).clamp(
                  0.0,
                  1.0,
                );
              }
            },
            onVerticalDragCancel: () {
              // c34: a cancelled drag must not leave the sheet
              // translated off-screen behind its barrier.
              if (_dismissController.value > 0) {
                _settleDismiss(dismissTravel);
              } else if (expandTravel > 0) {
                _controller.value >= 0.4 ? _expand() : _collapse();
              }
            },
            onVerticalDragEnd: (details) {
              final vy = details.velocity.pixelsPerSecond.dy;
              if (_dismissController.value > 0) {
                _settleDismiss(dismissTravel, velocityY: vy);
              } else if (vy < -250) {
                if (expandTravel > 0) _expand();
              } else if (vy > 250) {
                if (_dragStartValue > 0.5) {
                  _collapse();
                } else {
                  _popSheet();
                }
              } else if (expandTravel > 0) {
                _controller.value >= 0.4 ? _expand() : _collapse();
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Container(
                    alignment: Alignment.center,
                    height: 4,
                    width: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                appBar,
              ],
            ),
          ),
        ),
      ),
    );

    // The body participates in the same gesture family (T143): while
    // expanded, a pull at the top of the list collapses the sheet (the
    // long-standing behavior); while collapsed, dragging the list past
    // its top pulls the sheet itself down toward dismissal, and
    // scrolling back into the content cancels the pull.
    Widget bodyContent = NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification) {
          final delta = notification.scrollDelta ?? 0;
          if (notification.metrics.pixels <= 0 &&
              delta < -12 &&
              _controller.value > 0.5) {
            _collapse();
          } else if (notification.dragDetails != null &&
              notification.metrics.pixels <= 0 &&
              delta < 0 &&
              _controller.value < 0.5) {
            _feedDismiss(-delta, dismissTravel);
          } else if (delta > 0 && _dismissController.value > 0) {
            // Direction reversal: the user is scrolling back into the
            // content, so the pull is abandoned, never settled into a
            // dismissal.
            _overscrollFeed = 0;
            _dismissController.animateTo(
              0,
              duration: context.motionDuration(
                const Duration(milliseconds: 180),
              ),
              curve: AppCurves.standard,
            );
          }
        } else if (notification is OverscrollNotification) {
          if (notification.overscroll < -10 && _controller.value > 0.5) {
            _collapse();
          } else if (notification.overscroll < 0 && _controller.value < 0.5) {
            _feedDismiss(-notification.overscroll, dismissTravel);
          }
        } else if (notification is ScrollEndNotification) {
          _overscrollFeed = 0;
          if (_dismissController.value > 0) {
            _settleDismiss(dismissTravel);
          }
        }
        return false;
      },
      child: widget.body,
    );

    // T529: the expandable sheet's ground takes the one
    // PorcelainSurface token (the modal route's bottomSheetTheme
    // already does; this in-page sheet painted its own solid tone).
    // T530 item 8: the ground takes the token's sheet tier
    // (higher alpha) over a light backdrop blur — the floating
    // layer treatment the design spec reserves for sheets — so
    // the page's blocks and words behind the sheet stop mixing
    // into the sheet's own text.
    final backgroundColor = floatingFillFor(context);
    final isTv = globalState.isAndroidTV;

    // T530 item 8: the sheet's bottom edge stops on the
    // floating bottom bar's reserve line instead of running
    // under the capsule zone; with a floating bottom edge the
    // sheet rounds all four corners. Desktop keeps its
    // full-bleed bottom edge (no floating capsule there).
    final bottomReserve =
        !scopeProps.nearFullScreen &&
            !isTv &&
            globalState.appState.viewMode == ViewMode.mobile
        ? getFloatingBottomBarReserveHeight(context)
        : 0.0;
    // Near-full-screen sheets sit flush on the
    // screen's bottom edge, so only the top corners
    // round; the floating form rounds all four.
    final sheetShape = RoundedSuperellipseBorder(
      borderRadius: scopeProps.nearFullScreen
          ? const BorderRadius.vertical(top: Radius.circular(28.0))
          : const BorderRadius.all(Radius.circular(28.0)),
    );

    final sheetContent = Container(
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(shape: sheetShape),
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              // T549 D1: the glass recipe (blur composed
              // over the saturation lift) comes from the
              // one source like every other glass face;
              // this sheet keeps its own sigma for its
              // area, as glass.dart's contract allows.
              filter: xiheGlassFilter(sigma: 13),
              child: Container(color: backgroundColor),
            ),
          ),
          // Combined48: bottom-sheet sub-pages carry the
          // watermark above the sheet fill, under content.
          const Positioned.fill(child: ZodiacWatermarkOverlay()),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              header,
              Flexible(flex: 1, child: bodyContent),
              SizedBox(height: insets),
            ],
          ),
        ],
      ),
    );

    return PopScope(
      canPop: !isTv && !_isExpanded,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isExpanded) {
          _collapse();
          return;
        }
        if (isTv) {
          if (dismissTvInputFocus()) return;
          _popSheet();
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomReserve),
        child: AnimatedBuilder(
          animation: Listenable.merge([_curve, _dismissController]),
          child: sheetContent,
          builder: (context, child) {
            final currentMaxHeight = (expandable && travel > 0)
                ? initialHeight + travel * _curve.value
                : math.max(initialHeight, maxHeight);

            return Transform.translate(
              offset: Offset(0, _dismissController.value * dismissTravel),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: initialHeight + insets,
                  maxHeight: currentMaxHeight + insets,
                  minWidth: double.infinity,
                ),
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}
