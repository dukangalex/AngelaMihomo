import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OnSelected = void Function(int index);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<int, FocusNode> _navFocusNodes = {};
  int _currentNavIndex = 0;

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
  }

  @override
  void dispose() {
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
          final (isMobile, navigationItems, currentIndex) = ref.watch(
            navigationStateProvider.select(
              (state) => (
                state.viewMode == ViewMode.mobile,
                state.navigationItems,
                state.currentIndex,
              ),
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
                  onTabChange: (index) {
                    globalState.appController.toPage(
                      navigationItems[index].label,
                    );
                  },
                  onTabReselect: (index) {
                    globalState.appController.reselectPage(
                      navigationItems[index].label,
                    );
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
                  // T524: the watermark trio overlay — above the page
                  // content, below the bottom bar, at its unified
                  // anchor (see ZodiacWatermarkOverlay).
                  const Positioned.fill(child: ZodiacWatermarkOverlay()),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: RepaintBoundary(child: navBar),
                  ),
                ],
              ),
            );
          }
          if (!(isMobile && !globalState.isAndroidTV)) {
            // TV and desktop shells: the same overlay over the
            // composed body (T524).
            bodyWidget = Stack(
              fit: StackFit.expand,
              children: [bodyWidget, const ZodiacWatermarkOverlay()],
            );
          }
          // The zodiac backdrop is painted once at the app root (see
          // the MaterialApp builder in application.dart) so that pages
          // pushed over the shell share it; the shell stays transparent.
          return Material(color: Colors.transparent, child: bodyWidget);
        },
        child: Consumer(
          builder: (_, ref, _) {
            final navigationItems = ref
                .watch(currentNavigationItemsStateProvider)
                .value;
            final isMobile = ref.watch(isMobileViewProvider);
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
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            color: Colors.black.withValues(alpha: 0.15),
          ),
        ],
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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: navigationItems.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;
              final focusNode = _getNavFocusNode(index);
              return FocusTraversalOrder(
                order: NumericFocusOrder(index.toDouble()),
                child: AnimatedBuilder(
                  animation: focusNode,
                  builder: (context, child) {
                    final isFocused = focusNode.hasFocus;
                    return InkWell(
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
                        constraints: const BoxConstraints(minWidth: 120),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 8,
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
                              : Border.all(color: Colors.transparent, width: 2),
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
                                color: isSelected
                                    ? context.colorScheme.onSecondaryContainer
                                    : context.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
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

class _HomePageViewState extends ConsumerState<_HomePageView> {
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

  @override
  initState() {
    super.initState();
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

    final isMobile = ref.read(isMobileViewProvider);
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
    _pageLabelSubscription.close();
    _pageController.dispose();
    _activeLabels.dispose();
    super.dispose();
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
    final swipeable =
        ref.watch(isMobileViewProvider) && !globalState.isAndroidTV;
    return _ActivePageLabelsScope(
      activeLabels: _activeLabels,
      child: PageView.builder(
        controller: _pageController,
        physics: swipeable
            ? const PageScrollPhysics()
            : const NeverScrollableScrollPhysics(),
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
          return widget.pageBuilder(context, _order?[index] ?? index);
        },
      ),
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
