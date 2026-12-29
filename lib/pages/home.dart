import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/page_chain.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/nav_flyout.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show HorizontalDragGestureRecognizer;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OnSelected = void Function(int index);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final Map<int, FocusNode> _navFocusNodes = {};
  int _currentNavIndex = 0;

  // Desktop dock settings hover panel (2026-12-19):
  // the sidebar flyout's successor on the dock — the
  // same setting, delay and entries, raised above
  // the settings face instead of beside a sidebar
  // item. Hover state is split face/panel so moving
  // from the face up into the panel keeps it open.
  final _dockFlyoutController = OverlayPortalController();
  late final _dockFlyoutAnimationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    reverseDuration: const Duration(milliseconds: 100),
  );
  late final _dockFlyoutAnimation = CurvedAnimation(
    parent: _dockFlyoutAnimationController,
    curve: AppCurves.standard,
  );
  Timer? _dockFlyoutTimer;
  // The dock's own focus: page switches unfocus the
  // primary focus (see _toPageInner), so the dock
  // reclaims it after a tap or the arrow keys die.
  final _dockFocusNode = FocusNode(debugLabel: 'desktop dock');
  bool _dockFaceHovering = false;
  bool _dockPanelHovering = false;

  void _dockFlyoutEnter(Duration delay) {
    _dockFlyoutTimer?.cancel();
    if (_dockFlyoutController.isShowing) {
      _dockFlyoutAnimationController.forward();
      return;
    }
    _dockFlyoutTimer = Timer(delay, () {
      if (!mounted) return;
      _dockFlyoutController.show();
      _dockFlyoutAnimationController.forward();
    });
  }

  void _dockFlyoutExit() {
    _dockFlyoutTimer?.cancel();
    _dockFlyoutTimer = Timer(const Duration(milliseconds: 100), () {
      if (!_dockFaceHovering && !_dockPanelHovering) {
        _hideDockFlyout();
      }
    });
  }

  void _hideDockFlyout() {
    _dockFlyoutTimer?.cancel();
    _dockFlyoutAnimationController.reverse().whenCompleteOrCancel(() {
      if (mounted && _dockFlyoutAnimationController.isDismissed) {
        _dockFlyoutController.hide();
      }
    });
  }

  void _reclaimDockFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _dockFocusNode.requestFocus();
    });
  }

  void _openDockShortcut(ToolsShortcut shortcut) {
    _dockFlyoutTimer?.cancel();
    _dockFlyoutAnimationController.value = 0;
    _dockFlyoutController.hide();
    if (shortcut.builder != null) {
      globalState.appController.toPage(PageLabel.tools);
    }
    final navigatorContext = globalState.navigatorKey.currentContext;
    if (navigatorContext == null) {
      return;
    }
    shortcut.open(navigatorContext);
  }

  FocusNode _getNavFocusNode(int index) {
    return _navFocusNodes.putIfAbsent(index, () => FocusNode());
  }

  void _requestNavFocus(int index) {
    if (!globalState.isAndroidTV) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _getNavFocusNode(index).requestFocus();
      }
    });
  }

  bool get isNavFocused => _navFocusNodes.values.any((node) => node.hasFocus);

  void focusNav() {
    if (!globalState.isAndroidTV || !mounted) return;
    _getNavFocusNode(_currentNavIndex).requestFocus();
  }

  @override
  void initState() {
    super.initState();
    if (globalState.isAndroidTV) {
      _requestNavFocus(0);
    }
    if (system.isDesktop) {
      // Autofocus alone does not claim the dock's
      // focus inside the shell stack; ask for it once
      // the first frame is up so the arrow keys walk
      // the faces from the start.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _dockFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _dockFlyoutTimer?.cancel();
    _dockFocusNode.dispose();
    _dockFlyoutAnimation.dispose();
    _dockFlyoutAnimationController.dispose();
    for (final node in _navFocusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomeBackScope(
      onTvBack: () {
        final currentPage = globalState.appState.pageLabel;
        final isNav = isNavFocused;

        if (isNav) {
          if (currentPage == PageLabel.dashboard) {
            return false;
          }
          globalState.appController.toPage(PageLabel.dashboard);
          return true;
        }

        focusNav();
        return true;
      },
      child: Consumer(
        builder: (context, ref, child) {
          final (navigationItems, currentIndex) = ref.watch(
            navigationStateProvider.select(
              (state) => (state.navigationItems, state.currentIndex),
            ),
          );
          // Combined16: the shell form follows the
          // real window width in this frame, never
          // the post-frame-fed viewSize provider —
          // a stale feed rendered a maximised window
          // in the narrow form (content squeezed to
          // one side, navigation stacked).
          final isMobile = isMobileWidthShell(context);
          // Desktop dock (2026-12-19, user: 把桌面版的
          // 导航部分做成手机那种 / 有 Mac 的感觉）: a
          // desktop window above the mobile width seats
          // the phone's capsule bar as a centred
          // floating dock — same faces, same language,
          // larger faces, fixed generous width — and
          // AppSidebarContainer no longer takes the
          // sidebar's width out of the content. A
          // narrow desktop window is already the
          // mobile view and keeps the phone bar as-is.
          final isDesktopShell =
              !isMobile && system.isDesktop && !globalState.isAndroidTV;
          final (flyoutEnabled, flyoutOutsideTools, flyoutDelay) = ref.watch(
            appSettingProvider.select(
              (state) => (
                state.sidebarFlyout,
                state.sidebarFlyoutOutsideTools,
                state.sidebarFlyoutDelay,
              ),
            ),
          );
          final flyoutShortcuts = getToolsShortcuts(
            ref.watch(
              moreToolsSelectorStateProvider.select(
                (state) => state.navigationItems,
              ),
            ),
            ref.watch(
              appSettingProvider.select((state) => state.sidebarFlyoutEntries),
            ),
          );
          final bottomNavigationBar = globalState.isAndroidTV
              ? _buildTVBottomNavBar(
                  context,
                  navigationItems: navigationItems,
                  currentIndex: currentIndex,
                )
              : CapsuleTabBar(
                  navigationItems: navigationItems,
                  selectedIndex: currentIndex,
                  maxWidth: isDesktopShell ? 780 : null,
                  largeFaces: isDesktopShell,
                  onFaceHover: isDesktopShell
                      ? (index, hovering) {
                          final eligible =
                              flyoutEnabled &&
                              navigationItems[index].label == PageLabel.tools &&
                              !(flyoutOutsideTools && index == currentIndex);
                          if (!eligible) return;
                          _dockFaceHovering = hovering;
                          if (hovering) {
                            _dockFlyoutEnter(flyoutDelay.duration);
                          } else {
                            _dockFlyoutExit();
                          }
                        }
                      : null,
                  onTabChange: (index) {
                    globalState.appController.toPage(
                      navigationItems[index].label,
                    );
                    if (isDesktopShell) _reclaimDockFocus();
                  },
                  onTabReselect: (index) {
                    final label = navigationItems[index].label;
                    if (isDesktopShell) {
                      // The retired sidebar's reselect:
                      // pop the face's own stack back to
                      // its root, else the page reselect.
                      final pageContext = GlobalObjectKey(label).currentContext;
                      final navigator = pageContext != null
                          ? Navigator.of(pageContext)
                          : null;
                      if (navigator != null && navigator.canPop()) {
                        navigator.popUntil((route) => route.isFirst);
                        return;
                      }
                    }
                    globalState.appController.reselectPage(label);
                  },
                );
          if (child == null) {
            return const SizedBox();
          }
          Widget bodyWidget = child;
          if (isMobile && globalState.isAndroidTV) {
            bodyWidget = Column(
              children: [
                Expanded(
                  child: RepaintBoundary(
                    child: MediaQuery.removePadding(
                      removeBottom: true,
                      removeLeft: true,
                      removeRight: true,
                      context: context,
                      child: child,
                    ),
                  ),
                ),
                RepaintBoundary(
                  child: MediaQuery.removePadding(
                    removeTop: true,
                    removeLeft: true,
                    removeRight: true,
                    context: context,
                    child: bottomNavigationBar,
                  ),
                ),
              ],
            );
          } else if (isMobile) {
            final pageContent = MediaQuery.removePadding(
              removeTop: false,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: FloatingBottomBarScope(child: child),
            );
            final navBar = MediaQuery.removePadding(
              removeTop: true,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: bottomNavigationBar,
            );
            // T526: the capsule minimizer wraps the
            // whole mobile shell so page scroll travel
            // can minimise the floating capsule bar and
            // the bar can read that state back.
            bodyWidget = CapsuleBarMinimizer(
              child: Stack(
                children: [
                  Positioned.fill(child: RepaintBoundary(child: pageContent)),
                  // T614 C: the guardian watermark no longer rides
                  // this fixed shell overlay on mobile — a
                  // screen-fixed overlay stayed behind while
                  // the pages slid under it during station
                  // swipes, so the watermark ghosted outside the
                  // moving theme card. Each page of the face
                  // pager now carries its own overlay (see
                  // _HomePageView's itemBuilder), glued to
                  // the page exactly like its content.
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: RepaintBoundary(child: navBar),
                  ),
                ],
              ),
            );
          } else if (isDesktopShell) {
            // The desktop dock shell: content full-width
            // above a centred floating capsule, without
            // the minimizer (a dock does not shrink away
            // under the pointer). The dock's reserve
            // height sits in the layout flow — content
            // takes the window minus the reserve band,
            // the capsule floats in that band — so no
            // face, pushed page, list tail, bottom
            // button or filter bar can ever slide under
            // the dock. The overlay arrangement it
            // replaces relied on every page remembering
            // its own bottom padding, and the pages that
            // forgot (secondary lists, bottom-pinned
            // actions) were occluded. There is therefore
            // no FloatingBottomBarScope on desktop: pages
            // keep their plain bottom padding and the
            // band below them is the reserve. The phone
            // capsule stays a floating overlay with the
            // scope, unchanged.
            final dockReserve = getFloatingBottomBarReserveHeight(context);
            final pageContent = MediaQuery.removePadding(
              removeTop: false,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: child,
            );
            final navBar = MediaQuery.removePadding(
              removeTop: true,
              removeBottom: false,
              removeLeft: true,
              removeRight: true,
              context: context,
              child: bottomNavigationBar,
            );
            bodyWidget = Column(
              // Full-width by construction: the content
              // and the dock band stretch to the window
              // width instead of hugging whichever
              // child happens to be widest.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: RepaintBoundary(child: pageContent)),
                SizedBox(
                  height: dockReserve,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: RepaintBoundary(
                      child: OverlayPortal(
                        controller: _dockFlyoutController,
                        overlayChildBuilder: (overlayContext) {
                          final size = MediaQuery.sizeOf(overlayContext);
                          final dockWidth = (size.width - 36).clamp(0.0, 780.0);
                          return Positioned(
                            right: (size.width - dockWidth) / 2,
                            bottom:
                                getFloatingBottomBarReserveHeight(
                                  overlayContext,
                                ) +
                                StarRailSpace.sm,
                            child: MouseRegion(
                              onEnter: (_) {
                                _dockPanelHovering = true;
                                _dockFlyoutEnter(Duration.zero);
                              },
                              onExit: (_) {
                                _dockPanelHovering = false;
                                _dockFlyoutExit();
                              },
                              child: FadeTransition(
                                opacity: _dockFlyoutAnimation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.04),
                                    end: Offset.zero,
                                  ).animate(_dockFlyoutAnimation),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          size.height -
                                          getFloatingBottomBarReserveHeight(
                                            overlayContext,
                                          ) -
                                          kHeaderHeight -
                                          32,
                                    ),
                                    child: NavFlyoutPanel(
                                      title: appLocalizations.settings,
                                      shortcuts: flyoutShortcuts,
                                      onOpen: _openDockShortcut,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                        // The retired sidebar's arrow-key
                        // travel, turned sideways for the
                        // dock: left/right walk the faces
                        // while the dock holds focus.
                        child: CallbackShortcuts(
                          bindings: <ShortcutActivator, VoidCallback>{
                            const SingleActivator(
                              LogicalKeyboardKey.arrowLeft,
                            ): () {
                              if (currentIndex > 0) {
                                globalState.appController.toPage(
                                  navigationItems[currentIndex - 1].label,
                                );
                                _reclaimDockFocus();
                              }
                            },
                            const SingleActivator(
                              LogicalKeyboardKey.arrowRight,
                            ): () {
                              if (currentIndex < navigationItems.length - 1) {
                                globalState.appController.toPage(
                                  navigationItems[currentIndex + 1].label,
                                );
                                _reclaimDockFocus();
                              }
                            },
                          },
                          child: Focus(
                            focusNode: _dockFocusNode,
                            autofocus: true,
                            child: Listener(
                              onPointerDown: (_) => _hideDockFlyout(),
                              child: navBar,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          if (!(isMobile && !globalState.isAndroidTV)) {
            // TV and desktop shells: the same overlay over the
            // composed body (T524).
            bodyWidget = Stack(
              fit: StackFit.expand,
              children: [const ZodiacWatermarkOverlay(), bodyWidget],
            );
          }
          // The zodiac backdrop is painted once at the app root (see
          // the MaterialApp builder in application.dart) so that pages
          // pushed over the shell share it; the shell stays transparent.
          return Material(
            color: Colors.transparent,
            child: SizedBox.expand(child: bodyWidget),
          );
        },
        child: Consumer(
          builder: (context, ref, _) {
            final navigationItems = ref
                .watch(currentNavigationItemsStateProvider)
                .value;
            final isMobile = isMobileWidthShell(context);
            final keepAll =
                isMobile &&
                ref.watch(
                  appSettingProvider.select(
                    (state) => state.enableNavBarHapticFeedback,
                  ),
                );
            return _HomePageView(
              navigationItems: navigationItems,
              pageBuilder: (_, index) {
                final navigationItem = navigationItems[index];
                return _NavigationPage(
                  key: ValueKey(navigationItem.label),
                  item: navigationItem,
                  isMobile: isMobile,
                  keep: navigationItem.keep || keepAll,
                  view: navigationItem.builder(context),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTVBottomNavBar(
    BuildContext context, {
    required List<NavigationItem> navigationItems,
    required int currentIndex,
  }) {
    if (_currentNavIndex != currentIndex) {
      _currentNavIndex = currentIndex;
      _requestNavFocus(currentIndex);
    }

    return Container(
      decoration: BoxDecoration(
        // T529: the TV bottom bar's ground is the one
        // PorcelainSurface token, not a solid scheme tone (the
        // phone/desktop capsule bar is untouched).
        color: contentFillFor(context),
        // Combined51 TV 底栏: no drop shadow (the
        // module no-shadow ruling — float by lightness);
        // a hairline top edge separates the bar from
        // the page, like every other module seam.
        border: Border(
          top: BorderSide(
            color: context.colorScheme.outlineVariant.withValues(alpha: 0.35),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is! KeyDownEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
              return KeyEventResult.handled;
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
              final focusedIndex = navigationItems.indexWhere(
                (item) =>
                    _navFocusNodes[navigationItems.indexOf(item)]?.hasFocus ==
                    true,
              );
              if (focusedIndex > 0) {
                _getNavFocusNode(focusedIndex - 1).requestFocus();
                return KeyEventResult.handled;
              } else if (focusedIndex == 0) {
                return KeyEventResult.handled;
              }
            }
            if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
              final focusedIndex = navigationItems.indexWhere(
                (item) =>
                    _navFocusNodes[navigationItems.indexOf(item)]?.hasFocus ==
                    true,
              );
              if (focusedIndex >= 0 &&
                  focusedIndex < navigationItems.length - 1) {
                _getNavFocusNode(focusedIndex + 1).requestFocus();
                return KeyEventResult.handled;
              } else if (focusedIndex == navigationItems.length - 1) {
                return KeyEventResult.handled;
              }
            }
            return KeyEventResult.ignored;
          },
          child: Row(
            // Equal seats (等大统一): every destination
            // takes the same width whatever its label
            // length, instead of spaceAround hugging
            // intrinsic widths.
            children: navigationItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;
              final focusNode = _getNavFocusNode(index);
              return Expanded(
                child: FocusTraversalOrder(
                  order: NumericFocusOrder(index.toDouble()),
                  child: AnimatedBuilder(
                    animation: focusNode,
                    builder: (context, child) {
                      final isFocused = focusNode.hasFocus;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        label: item.label.localizedName,
                        onTap: () =>
                            globalState.appController.toPage(item.label),
                        child: InkWell(
                          focusNode: focusNode,
                          // T549 C4: this is the TV shell's
                          // bottom-navigation item — the same
                          // navigation form as the phone's
                          // capsule bar, whose items are full
                          // pills; it takes the pill rung like
                          // the capsule does, not a literal.
                          borderRadius: BorderRadius.circular(
                            StarRailRadius.pill,
                          ),
                          onTap: () {
                            globalState.appController.toPage(item.label);
                          },
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 48),
                            margin: const EdgeInsets.symmetric(
                              horizontal: StarRailSpace.xs,
                              vertical: StarRailSpace.xs,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: StarRailSpace.md,
                              vertical: StarRailSpace.sm,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.colorScheme.primary.withValues(
                                      alpha:
                                          context.colorScheme.brightness ==
                                              Brightness.light
                                          ? 0.20
                                          : 0.26,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                StarRailRadius.pill,
                              ),
                              border: isFocused
                                  ? Border.all(
                                      color: context.colorScheme.primary,
                                      width: 2,
                                    )
                                  : Border.all(
                                      color: Colors.transparent,
                                      width: 2,
                                    ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconTheme(
                                  data: IconThemeData(
                                    color: isSelected
                                        ? context.colorScheme.primary
                                        : context.colorScheme.onSurfaceVariant,
                                    size: 24,
                                  ),
                                  child: item.icon,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.label.localizedName,
                                  style: TextStyle(
                                    // Selected label wears the
                                    // same ink as its icon
                                    // (primary), not a second
                                    // container tone.
                                    color: isSelected
                                        ? context.colorScheme.primary
                                        : context.colorScheme.onSurfaceVariant,
                                    fontSize: StarRailType.microLabelSize,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _ActivePageLabelsScope
    extends InheritedNotifier<ValueNotifier<Set<PageLabel>>> {
  const _ActivePageLabelsScope({
    required ValueNotifier<Set<PageLabel>> activeLabels,
    required super.child,
  }) : super(notifier: activeLabels);

  static bool isActive(BuildContext context, PageLabel label) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_ActivePageLabelsScope>();
    return scope?.notifier?.value.contains(label) ?? true;
  }
}

class _NavigationPage extends StatelessWidget {
  const _NavigationPage({
    super.key,
    required this.item,
    required this.isMobile,
    required this.keep,
    required this.view,
  });

  final NavigationItem item;
  final bool isMobile;
  final bool keep;
  final Widget view;

  @override
  Widget build(BuildContext context) {
    final keptView = KeepScope(
      key: ValueKey(item.label),
      keep: keep,
      child: isMobile
          ? view
          : Navigator(
              key: ValueKey('${item.label.name}_navigator'),
              pages: [MaterialPage(child: view)],
              onDidRemovePage: (_) {},
            ),
    );
    final isActive = _ActivePageLabelsScope.isActive(context, item.label);
    return PageActivityScope(
      isActive: isActive,
      child: TickerMode(
        enabled: isActive,
        child: ExcludeFocus(excluding: !isActive, child: keptView),
      ),
    );
  }
}

/// T590: what one face-layer chain drag ended up driving.
enum _ChainFaceDragMode { pager, face, routePush, bounce }

class _HomePageView extends ConsumerStatefulWidget {
  final IndexedWidgetBuilder pageBuilder;
  final List<NavigationItem> navigationItems;

  const _HomePageView({
    required this.pageBuilder,
    required this.navigationItems,
  });

  @override
  ConsumerState createState() => _HomePageViewState();
}

class _HomePageViewState extends ConsumerState<_HomePageView>
    implements ChainFaceDriver {
  late PageController _pageController;
  late final ProviderSubscription<PageLabel> _pageLabelSubscription;
  int _currentPageIndex = 0;
  List<int>? _order;
  int _slide = 0;

  /// T393: counts programmatic page moves (_toPage) currently
  /// in flight. onPageChanged also fires for those — including
  /// the order-remap's starting slot, which still names the
  /// OLD face — and the swipe handler must not mistake such
  /// echoes for a user swipe and bounce the navigation back.
  /// A user grab interrupts the animation, which completes its
  /// future and drains the counter before the swipe settles.
  int _programmaticMoves = 0;
  final ValueNotifier<Set<PageLabel>> _activeLabels = ValueNotifier(const {});

  // T590: the face layer of the page chain. A horizontal drag
  // that no deeper gesture claims walks one chain station —
  // within the face's own pager, across faces, or into the
  // neighbouring station page — driven by this state's own
  // recognizer while the face PageView itself stays non-scrollable
  // (the arrangement T537 proved: deeper horizontal gestures
  // register first and keep their drags).
  late final HorizontalDragGestureRecognizer _chainRecognizer;
  bool _chainSwipeActive = false;
  double _chainCum = 0;
  bool _chainDecided = false;
  _ChainFaceDragMode? _chainDragMode;
  ChainStation? _chainStartStation;
  ChainStation? _chainTargetStation;
  double _chainStartFacePixels = 0;
  int _chainStartFaceSlot = 0;
  double _chainStartPagerPage = 0;
  ChainPagerAdapter? _chainPager;
  PageLabel? _chainStagedSection;
  int? _chainStagedFrom;
  ChainRouteHandle? _chainGuest;
  bool _chainGuestBackward = false;

  // T592: gesture discipline state. The shell listener records
  // the pointer's total travel from its down position — the
  // direction lock's evidence. (The recognizer's own update
  // deltas cannot serve: a horizontal drag recognizer zeroes
  // the cross-axis component of every delta it reports.)
  bool _chainVetoed = false;
  int? _chainPointer;
  Offset? _chainDownPos;
  Offset? _chainLastPos;

  // T592: a chain move whose target is a station page does not
  // push at decide time (Navigator.push cancels the active
  // pointer — see kChainPushCommitProgress). The intent waits in
  // _chainRoutePending until the travel commits, and
  // _chainPushCommitted records that a push, once made, was
  // earned by travel rather than by the decide nudge.
  bool _chainRoutePending = false;
  bool _chainPendingForward = false;
  bool _chainPushCommitted = false;

  @override
  initState() {
    super.initState();
    _chainRecognizer = HorizontalDragGestureRecognizer(debugOwner: this)
      ..onStart = _handleChainDragStart
      ..onUpdate = _handleChainDragUpdate
      ..onEnd = _handleChainDragEnd
      ..onCancel = _handleChainDragCancel;
    pageChain.faceDriver = this;
    _currentPageIndex = _pageIndex;
    final currentLabel =
        _currentPageIndex >= 0 &&
            _currentPageIndex < widget.navigationItems.length
        ? widget.navigationItems[_currentPageIndex].label
        : ref.read(currentPageLabelProvider);
    _activeLabels.value = {currentLabel};
    _pageController = PageController(
      initialPage: _currentPageIndex,
      keepPage: false,
    );
    _pageLabelSubscription = ref.listenManual(currentPageLabelProvider, (
      prev,
      next,
    ) {
      if (prev != next) {
        final transition = _toPage(next);
        if (next == PageLabel.dashboard && !system.isDesktop) {
          transition.whenComplete(() {
            if (!mounted ||
                ref.read(currentPageLabelProvider) != PageLabel.dashboard) {
              return;
            }
            dashboardRefreshManager.triggerImmediateTick();
            globalState.appController.updateTraffic();
          });
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant _HomePageView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(
      [for (final item in oldWidget.navigationItems) item.label],
      [for (final item in widget.navigationItems) item.label],
    )) {
      _order = null;
      final currentLabel = ref.read(currentPageLabelProvider);
      _activeLabels.value = {currentLabel};
      _updatePageController();
    }
  }

  int get _pageIndex {
    return widget.navigationItems.indexWhere(
      (item) => item.label == globalState.appState.pageLabel,
    );
  }

  Future<void> _toPage(
    PageLabel pageLabel, [
    bool ignoreAnimateTo = false,
  ]) async {
    if (!mounted) {
      return;
    }
    _programmaticMoves++;
    try {
      await _toPageInner(pageLabel, ignoreAnimateTo);
    } finally {
      _programmaticMoves--;
    }
  }

  Future<void> _toPageInner(PageLabel pageLabel, bool ignoreAnimateTo) async {
    final index = widget.navigationItems.indexWhere(
      (item) => item.label == pageLabel,
    );
    if (index == -1) {
      return;
    }

    if (!globalState.isAndroidTV) {
      FocusManager.instance.primaryFocus?.unfocus();
    }

    final isMobile = isMobileWidthShell(context);
    final animate =
        isMobile &&
        !ignoreAnimateTo &&
        ref.read(appSettingProvider).enableNavBarHapticFeedback;

    if (!_pageController.hasClients) {
      _order = null;
      _activeLabels.value = {pageLabel};
      if (mounted) setState(() {});
      return;
    }

    final slide = ++_slide;
    final page = _pageController.page?.round() ?? index;
    final current = _order?[page] ?? page;
    final currentLabel = current >= 0 && current < widget.navigationItems.length
        ? widget.navigationItems[current].label
        : pageLabel;

    if (_order != null) {
      setState(() => _order = null);
      _pageController.jumpToPage(current);
    }
    if (!animate) {
      _pageController.jumpToPage(index);
      _activeLabels.value = {pageLabel};
      return;
    }

    _activeLabels.value = {currentLabel, pageLabel};

    if ((index - current).abs() > 1) {
      final adjacent = index > current ? index - 1 : index + 1;
      setState(() {
        _order = List.generate(widget.navigationItems.length, (item) => item)
          ..[adjacent] = current
          ..[current] = adjacent;
      });
      _pageController.jumpToPage(adjacent);
    }
    await _pageController.animateToPage(
      index,
      duration: kTabScrollDuration,
      curve: AppCurves.easeOut,
    );
    if (mounted && slide == _slide) {
      _activeLabels.value = {pageLabel};
      if (_order != null) setState(() => _order = null);
    }
  }

  void _updatePageController() {
    final pageLabel = ref.read(currentPageLabelProvider);
    _toPage(pageLabel, true);
  }

  @override
  void dispose() {
    if (pageChain.faceDriver == this) {
      pageChain.faceDriver = null;
    }
    _chainRecognizer.dispose();
    _pageLabelSubscription.close();
    _pageController.dispose();
    _activeLabels.dispose();
    super.dispose();
  }

  // -- T590 chain face layer -------------------------------------

  @override
  PageLabel? get currentSection => _currentChainStation()?.section;

  @override
  void jumpToSection(PageLabel section) {
    if (!_pageController.hasClients) return;
    final slot = _slotForLabel(section);
    if (slot >= 0) {
      _pageController.jumpToPage(slot);
    }
  }

  int _slotForLabel(PageLabel label) {
    final index = widget.navigationItems.indexWhere(
      (item) => item.label == label,
    );
    if (index == -1) return -1;
    return _order?.indexOf(index) ?? index;
  }

  List<ChainStation> get _chainStations => pageChain.stationsFor([
    for (final item in widget.navigationItems) item.label,
  ]);

  ChainStation? _currentChainStation() {
    if (!_pageController.hasClients) return null;
    final page = _pageController.page ?? _currentPageIndex.toDouble();
    final slot = page.round();
    final index = _order?[slot] ?? slot;
    if (index < 0 || index >= widget.navigationItems.length) return null;
    final label = widget.navigationItems[index].label;
    final stations = pageChain.sectionStations(label);
    final adapter = pageChain.pagerFor(label);
    if (adapter != null) {
      final pagerPage = adapter.page.round();
      if (pagerPage > 0) {
        for (final station in stations) {
          if (station.kind == ChainStationKind.pager &&
              station.pagerIndex == pagerPage) {
            return station;
          }
        }
      }
    }
    return stations.first;
  }

  double _chainLogical(double value) {
    return switch (Directionality.of(context)) {
      TextDirection.rtl => -value,
      TextDirection.ltr => value,
    };
  }

  void _handleChainPointerDown(PointerDownEvent event) {
    if (_chainSwipeActive && _pageController.hasClients) {
      _chainPointer = event.pointer;
      _chainDownPos = event.position;
      _chainLastPos = event.position;
      _chainRecognizer.addPointer(event);
    }
  }

  void _handleChainPointerMove(PointerMoveEvent event) {
    if (event.pointer == _chainPointer) {
      _chainLastPos = event.position;
    }
  }

  void _handleChainPointerUp(PointerUpEvent event) {
    if (event.pointer == _chainPointer) {
      _chainLastPos = event.position;
    }
  }

  void _handleChainPointerCancel(PointerCancelEvent event) {
    if (event.pointer == _chainPointer) {
      _chainLastPos = event.position;
    }
  }

  /// T592 direction lock, decision-time evidence: has the
  /// pointer travelled at least as far vertically as
  /// horizontally since it went down? Such a drag is a scroll
  /// (possibly with sideways drift), never a page turn.
  bool _chainVerticalDominant() {
    final down = _chainDownPos;
    final last = _chainLastPos;
    if (down == null || last == null) return false;
    final dx = (last.dx - down.dx).abs();
    final dy = (last.dy - down.dy).abs();
    return dy >= dx && dy > 0;
  }

  double _chainDrivenProgress() {
    if (!_pageController.hasClients) return 0;
    return _chainCum.abs() / _pageController.position.viewportDimension;
  }

  void _handleChainDragStart(DragStartDetails details) {
    _chainCum = 0;
    _chainDecided = false;
    _chainVetoed = false;
    _chainDragMode = null;
    _chainStartStation = _currentChainStation();
    _chainTargetStation = null;
    _chainPager = null;
    _chainStagedSection = null;
    _chainStagedFrom = null;
    _chainGuest = null;
    _chainRoutePending = false;
    _chainPushCommitted = false;
  }

  void _handleChainDragUpdate(DragUpdateDetails details) {
    if (_chainVetoed) return;
    _chainCum += _chainLogical(details.primaryDelta!);
    if (!_chainDecided) {
      if (_chainCum.abs() < 6) return;
      // T592 direction lock: veto before anything moves when
      // the pointer's total travel is vertical-dominant.
      if (_chainVerticalDominant()) {
        _chainVetoed = true;
        return;
      }
      _decideChainDrag();
      _chainDecided = true;
      if (_chainDragMode == null && !_chainRoutePending) return;
    }
    if (_chainRoutePending) {
      final reversed = _chainPendingForward ? _chainCum > 0 : _chainCum < 0;
      if (reversed) {
        // The drag changed its mind before any push: re-target
        // from the current travel, exactly as a fresh decide.
        _chainRoutePending = false;
        _decideChainDrag();
        if (_chainDragMode == null) return;
      } else if (_chainVerticalDominant()) {
        // Turned vertical while waiting for the push gate.
        _chainVetoed = true;
        _chainRoutePending = false;
        return;
      } else if (_chainDrivenProgress() >= kChainPushCommitProgress) {
        _pushPendingRouteStation();
      } else {
        return;
      }
    } else if (_chainDragMode != null && _chainVerticalDominant()) {
      // T592 direction lock, mid-move: the drag's total travel
      // turned vertical-dominant — settle back to the start
      // station and swallow the rest of the gesture. (The
      // listener totals lag the recognizer by one event; the
      // drag-end check in _endChainDrag re-reads them with every
      // move in, so a late turn is still caught.)
      _abortChainDragToStart();
      _chainVetoed = true;
      return;
    }
    _driveChainDrag();
  }

  void _handleChainDragEnd(DragEndDetails details) {
    _endChainDrag(_chainLogical(details.velocity.pixelsPerSecond.dx));
  }

  void _handleChainDragCancel() {
    _endChainDrag(0);
  }

  void _decideChainDrag() {
    final start = _chainStartStation;
    if (start == null || !_pageController.hasClients) return;
    final forward = _chainCum < 0;
    final chain = _chainStations;
    final target = forward
        ? pageChain.nextOf(start, chain)
        : pageChain.previousOf(start, chain);
    _chainTargetStation = target;
    _chainStartFacePixels = _pageController.position.pixels;
    _chainStartFaceSlot = (_pageController.page ?? 0).round();
    if (target == null) {
      _chainDragMode = _ChainFaceDragMode.bounce;
      return;
    }
    switch (target.kind) {
      case ChainStationKind.face:
        if (start.kind == ChainStationKind.pager &&
            target.section == start.section) {
          // Back to the pager's own first page (the face station
          // is the pager's page 0): still a pager move.
          _chainDragMode = _ChainFaceDragMode.pager;
          _chainPager = pageChain.pagerFor(target.section);
          _chainStartPagerPage =
              _chainPager?.page ?? start.pagerIndex.toDouble();
        } else {
          _chainDragMode = _ChainFaceDragMode.face;
        }
      case ChainStationKind.pager:
        if (target.section == start.section) {
          _chainDragMode = _ChainFaceDragMode.pager;
          _chainPager = pageChain.pagerFor(target.section);
          _chainStartPagerPage =
              _chainPager?.page ?? target.pagerIndex.toDouble();
        } else {
          // The previous section's last pager page: drive the
          // face across and stage the pager landing before the
          // face slides into view.
          _chainDragMode = _ChainFaceDragMode.face;
          final adapter = pageChain.pagerFor(target.section);
          _chainStagedSection = target.section;
          _chainStagedFrom = adapter?.page.round();
          pageChain.stagePagerJump(target.section, target.pagerIndex);
        }
      case ChainStationKind.route:
        // T592: do not push yet. Navigator.push cancels the
        // active pointer, so pushing at the 6px decide would end
        // the drag here and settle it on a nudge (see
        // kChainPushCommitProgress). The intent waits in
        // _chainRoutePending until the travel commits, or for a
        // floored fling at drag end.
        _chainDragMode = null;
        _chainRoutePending = true;
        _chainPendingForward = forward;
        _chainGuestBackward = !forward;
    }
  }

  /// T592: the pending station-page push, fired once the drag's
  /// travel has committed it. The push cancels the pointer, so
  /// the drag ends right after this — _endChainDrag completes a
  /// committed push unconditionally.
  void _pushPendingRouteStation() {
    final target = _chainTargetStation;
    _chainRoutePending = false;
    if (target == null) return;
    _chainPushCommitted = true;
    _chainDragMode = _ChainFaceDragMode.routePush;
    _chainGuest = BaseNavigator.pushChainStation(
      Navigator.of(context),
      target,
      enterFromLeft: _chainGuestBackward,
    );
    _driveChainDrag();
  }

  /// T592: the direction lock caught a drag turning vertical
  /// mid-move — settle whatever was being driven back to the
  /// station the drag started from.
  void _abortChainDragToStart() {
    final target = _chainTargetStation;
    switch (_chainDragMode) {
      case _ChainFaceDragMode.pager:
        final adapter = _chainPager;
        if (adapter != null) {
          adapter.settleTo(_chainStartPagerPage.round());
        }
      case _ChainFaceDragMode.face || _ChainFaceDragMode.bounce:
        final settle = _pageController.animateToPage(
          _chainStartFaceSlot,
          duration: kTabScrollDuration,
          curve: AppCurves.easeOut,
        );
        if (_chainStagedSection != null) {
          final stagedSection = _chainStagedSection!;
          final stagedFrom = _chainStagedFrom;
          settle.whenComplete(() {
            if (stagedFrom != null) {
              pageChain.stagePagerJump(stagedSection, stagedFrom);
            } else if (target != null) {
              pageChain.clearStagedPagerJump(stagedSection, target.pagerIndex);
            }
          });
          _chainStagedSection = null;
          _chainStagedFrom = null;
        }
      case _ChainFaceDragMode.routePush || null:
        break;
    }
    _chainDragMode = null;
    _chainRoutePending = false;
  }

  void _driveChainDrag() {
    if (!_pageController.hasClients) return;
    final position = _pageController.position;
    final width = position.viewportDimension;
    switch (_chainDragMode) {
      case _ChainFaceDragMode.pager:
        _chainPager?.dragTo(_chainStartPagerPage - _chainCum / width);
      case _ChainFaceDragMode.face || _ChainFaceDragMode.bounce:
        var pixels = _chainStartFacePixels - _chainCum;
        if (pixels < position.minScrollExtent) {
          pixels =
              position.minScrollExtent +
              (pixels - position.minScrollExtent) * 0.35;
        }
        if (pixels > position.maxScrollExtent) {
          pixels =
              position.maxScrollExtent +
              (pixels - position.maxScrollExtent) * 0.35;
        }
        position.jumpTo(pixels);
      case _ChainFaceDragMode.routePush:
        _chainGuest?.controller?.value = (_chainCum.abs() / width).clamp(
          0.0,
          1.0,
        );
      case null:
        break;
    }
  }

  void _endChainDrag(double velocityPx) {
    if (!_chainDecided || !_pageController.hasClients) return;
    _chainDecided = false;
    final width = _pageController.position.viewportDimension;
    final velocity = velocityPx / width;
    final target = _chainTargetStation;
    if (_chainRoutePending) {
      // T592: the drag ended before the push gate. A floored
      // fling toward the station page still earns the push (the
      // drag is over — the guest simply lands); anything weaker
      // leaves the chain untouched, exactly as if the drag had
      // never started.
      _chainRoutePending = false;
      final progress = _chainCum.abs() / width;
      final flung = _chainPendingForward
          ? velocity <= -kChainFlingVelocity
          : velocity >= kChainFlingVelocity;
      if (target != null && progress >= kChainFlingMinProgress && flung) {
        _chainPushCommitted = true;
        _chainDragMode = _ChainFaceDragMode.routePush;
        _chainGuest = BaseNavigator.pushChainStation(
          Navigator.of(context),
          target,
          enterFromLeft: _chainGuestBackward,
        );
        _driveChainDrag();
      }
    }
    if (_chainDragMode != _ChainFaceDragMode.routePush &&
        _chainVerticalDominant()) {
      // T592 direction lock, final read: with every move in,
      // the gesture's total travel is vertical-dominant — it
      // was a scroll, so settle back instead of completing.
      // (A pushed guest is exempt: its travel was already
      // vetted horizontal-dominant at the push gate.)
      _abortChainDragToStart();
      _chainDragMode = null;
      _chainGuest = null;
      _chainRoutePending = false;
      _chainPushCommitted = false;
      return;
    }
    switch (_chainDragMode) {
      case _ChainFaceDragMode.pager:
        final adapter = _chainPager;
        if (adapter == null || target == null) return;
        final startPage = _chainStartPagerPage.round();
        final progress = (adapter.page - startPage).abs();
        final complete = (target.pagerIndex > startPage
            ? (velocity <= -kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity < kChainFlingVelocity)
            : (velocity >= kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity > -kChainFlingVelocity));
        adapter.settleTo(complete ? target.pagerIndex : startPage);
      case _ChainFaceDragMode.face:
        if (target == null) return;
        final startSlot = _chainStartFaceSlot;
        final targetSlot = _slotForLabel(target.section);
        final current = _pageController.page ?? startSlot.toDouble();
        final progress = (current - startSlot).abs();
        final complete = (targetSlot > startSlot
            ? (velocity <= -kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity < kChainFlingVelocity)
            : (velocity >= kChainFlingVelocity &&
                      progress >= kChainFlingMinProgress) ||
                  (progress > 0.5 && velocity > -kChainFlingVelocity));
        final settle = _pageController.animateToPage(
          complete ? targetSlot : startSlot,
          duration: kTabScrollDuration,
          curve: AppCurves.easeOut,
        );
        if (!complete && _chainStagedSection != null) {
          final stagedSection = _chainStagedSection!;
          final stagedFrom = _chainStagedFrom;
          settle.whenComplete(() {
            if (stagedFrom != null) {
              pageChain.stagePagerJump(stagedSection, stagedFrom);
            } else {
              pageChain.clearStagedPagerJump(stagedSection, target.pagerIndex);
            }
          });
        }
      case _ChainFaceDragMode.bounce:
        _pageController.animateToPage(
          _chainStartFaceSlot,
          duration: kTabScrollDuration,
          curve: AppCurves.easeOut,
        );
      case _ChainFaceDragMode.routePush:
        final guest = _chainGuest;
        if (guest == null || guest.controller == null || target == null) {
          return;
        }
        final guestController = guest.controller!;
        final progress = guestController.value;
        // T592: a committed push (travel past the gate, or the
        // floored fling that earned the push at drag end)
        // completes unconditionally — the pointer is already
        // gone, cancelled by the push itself. An uncommitted
        // guest can only be settled by the floored rules.
        final complete =
            _chainPushCommitted ||
            (_chainGuestBackward
                ? (velocity >= kChainFlingVelocity &&
                          progress >= kChainFlingMinProgress) ||
                      (progress > 0.5 && velocity > -kChainFlingVelocity)
                : (velocity <= -kChainFlingVelocity &&
                          progress >= kChainFlingMinProgress) ||
                      (progress > 0.5 && velocity < kChainFlingVelocity));
        if (complete) {
          final settled = guestController.animateTo(
            1.0,
            duration: kChainRouteSettleDuration,
            curve: AppCurves.pageRoute,
          );
          if (_chainGuestBackward) {
            // Once the guest covers the shell, land the face on
            // the guest's section so popping it later reveals its
            // own face, not the one the drag started from.
            settled.whenComplete(() => jumpToSection(target.section));
          }
        } else {
          final navigator = Navigator.of(context);
          guestController
              .animateBack(
                0.0,
                duration: kChainRouteSettleDuration,
                curve: AppCurves.pageRoute,
              )
              .whenComplete(() {
                if (guest.isActive) {
                  navigator.removeRoute(guest.route);
                }
              });
        }
      case null:
        break;
    }
    _chainDragMode = null;
    _chainGuest = null;
    _chainRoutePending = false;
    _chainPushCommitted = false;
    _chainVetoed = false;
  }

  /// T393 (user: 「能否设计成左右滑动进入/返回下一页/上一页」):
  /// a horizontal swipe on the face layer settles here. The
  /// PageView already sits at the target page — all that is
  /// left is syncing the navigation state to it (which also
  /// moves the orbit rail's selection), through the same
  /// toPage path rail taps and the back handler use. The
  /// provider subscription's own _toPage then finds the
  /// controller already in place and only refreshes the
  /// active-label set. Slot indices map through the tap
  /// animation's order remap exactly as the item builder
  /// reads them, so a swipe that grabs a tap animation
  /// mid-flight still names the face actually showing.
  void _handlePageChanged(int page) {
    if (_programmaticMoves > 0) return;
    final index = _order?[page] ?? page;
    if (index < 0 || index >= widget.navigationItems.length) return;
    final label = widget.navigationItems[index].label;
    if (label == ref.read(currentPageLabelProvider)) return;
    globalState.appController.toPage(label);
  }

  @override
  Widget build(BuildContext context) {
    final index = _pageIndex < 0 ? 0 : _pageIndex;
    if (!_pageController.hasClients && _pageController.initialPage != index) {
      _order = null;
      _pageController.dispose();
      _pageController = PageController(initialPage: index, keepPage: false);
    }
    // T393: swiping is a touch-face behavior — the mobile
    // (non-TV) face layer scrolls; desktop and TV keep the
    // locked controller (tap navigation + back keys there,
    // and a desktop drag would fight the faces' own drag
    // targets). Sub-pages are routes above this shell, so a
    // swipe can never fire inside one.
    final swipeable = isMobileWidthShell(context) && !globalState.isAndroidTV;
    _chainSwipeActive = swipeable;
    final pageView = PageView.builder(
      controller: _pageController,
      // T590: the chain recognizer owns horizontal drags on the
      // mobile shell (it walks pagers and station pages too,
      // which a plain PageView scroll cannot), so the PageView
      // itself no longer scrolls — its position is driven by the
      // chain layer and by the existing programmatic moves.
      physics: const NeverScrollableScrollPhysics(),
      onPageChanged: swipeable ? _handlePageChanged : null,
      scrollBehavior: ScrollConfiguration.of(
        context,
      ).copyWith(scrollbars: false),
      itemCount: widget.navigationItems.length,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<PageLabel>) {
          return null;
        }
        final index = widget.navigationItems.indexWhere(
          (item) => item.label == key.value,
        );
        if (index == -1) {
          return null;
        }
        return _order?.indexOf(index) ?? index;
      },
      itemBuilder: (context, index) {
        final page = widget.pageBuilder(context, _order?[index] ?? index);
        // Frame-cache each face as its own layer: without a
        // boundary per page, the shell's single boundary
        // re-rasters both faces (every card's emboss shadow,
        // the backdrop gradients, the watermark blur) on
        // every frame of a tab slide — the navigation jank.
        // With it, a slide is layer-translation compositing;
        // a face re-rasters only when its own content does.
        if (!swipeable) return RepaintBoundary(child: page);
        // T614 C: one watermark overlay per page, inside
        // the page's own stack — it translates with the
        // page during station swipes instead of hanging
        // screen-fixed over the moving cards (the old
        // shell overlay's ghost). At rest exactly one
        // page is on screen, so exactly one trio paints,
        // at the same unified anchor as before.
        return RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [const ZodiacWatermarkOverlay(), page],
          ),
        );
      },
    );
    return _ActivePageLabelsScope(
      activeLabels: _activeLabels,
      child: swipeable
          ? Listener(
              onPointerDown: _handleChainPointerDown,
              onPointerMove: _handleChainPointerMove,
              onPointerUp: _handleChainPointerUp,
              onPointerCancel: _handleChainPointerCancel,
              behavior: HitTestBehavior.translucent,
              child: pageView,
            )
          : pageView,
    );
  }
}

class HomeBackScope extends ConsumerWidget {
  final Widget child;
  final bool Function()? onTvBack;

  const HomeBackScope({super.key, required this.child, this.onTvBack});

  /// Widget tests cannot change the host OS that
  /// [system.isAndroid] reads; setting this forces the Android
  /// branch on (or off) so its back order can be pump-tested.
  /// Production code never sets it.
  @visibleForTesting
  static bool? debugAndroidPlatformOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (debugAndroidPlatformOverride ?? system.isAndroid) {
      final backBlock = ref.watch(backBlockProvider);
      final currentPage = ref.watch(currentPageLabelProvider);
      final morePageLabels = ref.watch(
        moreToolsSelectorStateProvider.select(
          (state) => state.navigationItems.map((item) => item.label).toSet(),
        ),
      );
      // T383 (real-device regression of T378): the faces are
      // siblings in a PageView, not a stack — the dashboard is
      // the only root face for back purposes. The previous
      // build treated EVERY navigation face as a root page
      // (the full currentNavigationItemsState set), so on
      // mobile this was always true, the face-switch level
      // below never fired, and back fell straight through to
      // exit handling from any non-dashboard face.
      final isCurrentRootPage = currentPage == PageLabel.dashboard;

      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || backBlock) return;
          if (!routeIdleObserver.isSettled) {
            commonPrint.log('Back ignored: route transition not settled');
            return;
          }
          final navigatorState = globalState.navigatorKey.currentState;

          if (globalState.isAndroidTV) {
            final tvBack = onTvBack;
            if (tvBack != null && tvBack()) return;
          }

          // T378 (user: every subpage returns to the page that
          // opened it, never straight out): back pops the
          // innermost open subpage stack FIRST — the current
          // face's own navigator where the face hosts one
          // (desktop view), then the root navigator (mobile
          // view's pushed pages) — whichever face is current.
          // The old order consulted the face first: for a
          // non-root current page it face-switched via
          // toPage(), whose popUntil(isFirst) threw the whole
          // subpage stack away, and for a root face it went
          // straight to exit handling even with a subpage open
          // inside the face's nested navigator. Only with
          // nothing pushed anywhere does back fall through to
          // the face rule and then to exit handling.
          final faceContext = GlobalObjectKey(currentPage).currentContext;
          if (faceContext != null && faceContext.mounted) {
            final faceNavigator = Navigator.of(faceContext);
            if (!identical(faceNavigator, navigatorState) &&
                faceNavigator.canPop()) {
              faceNavigator.pop();
              return;
            }
          }
          if (navigatorState != null && navigatorState.canPop()) {
            navigatorState.pop();
            return;
          }
          if (!isCurrentRootPage) {
            globalState.appController.toPage(
              morePageLabels.contains(currentPage)
                  ? PageLabel.tools
                  : PageLabel.dashboard,
            );
            return;
          }
          await globalState.appController.handleBackOrExit();
        },
        child: child,
      );
    }
    return child;
  }
}
