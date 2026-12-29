import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/scene_routing.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/nav_flyout.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'package:angelamihomo/widgets/a11y.dart';

class AppStateManager extends ConsumerStatefulWidget {
  final Widget child;

  const AppStateManager({super.key, required this.child});

  @override
  ConsumerState<AppStateManager> createState() => _AppStateManagerState();
}

class _AppStateManagerState extends ConsumerState<AppStateManager>
    with WidgetsBindingObserver {
  bool _isRefreshActive = false;
  Timer? _dashboardRefreshDebounceTimer;
  Timer? _missedUpdateCheckTimer;
  DateTime? _lastMissedUpdateCheck;
  AppLifecycleState? _lifecycleState;
  late final VoidCallback _dashboardTickListener;

  static const _missedUpdateCheckDelay = Duration(seconds: 5);
  static const _missedUpdateCheckThrottle = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycleState = WidgetsBinding.instance.lifecycleState;
    _dashboardTickListener = () {
      if (!globalState.isStart) {
        return;
      }
      unawaited(globalState.appController.updateRunTime());
    };
    dashboardRefreshManager.tick1s.addListener(_dashboardTickListener);
    ref.listenManual(layoutChangeProvider, (prev, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (prev != next) {
          globalState.computeHeightMapCache = {};
        }
      });
    });
    ref.listenManual(checkIpProvider, (prev, next) {
      if (next.b && (prev?.a != next.a)) {
        detectionState.startCheck();
      }
    });
    ref.listenManual(checkMediaUnlockProvider, (prev, next) {
      if (next.b && (prev?.a != next.a)) {
        mediaUnlockState.startCheckOnNodeChange();
      }
    });
    ref.listenManual(nodesProvider, (prev, next) {
      if (prev == null || prev == next) return;
      globalState.appController.autoBackupDebounce();
    });
    // The autonomous-routing global layer lives outside the
    // profiles list, so the profiles listener below never
    // sees it change; without this a global-only rule edit
    // never reached the WebDAV auto-backup. (Per-profile
    // layers ride the profiles listener via backupView.)
    ref.listenManual(autonomousRoutingSettingProvider, (prev, next) {
      if (prev == null || prev == next) return;
      globalState.appController.autoBackupDebounce();
    });
    ref.listenManual(initProvider, (prev, next) {
      if (next) {
        detectionState.flushPendingCheck();
      }
    });
    ref.listenManual(configStateProvider, (prev, next) {
      if (prev != next) {
        globalState.appController.savePreferencesDebounce();
      }
    });
    ref.listenManual(profilesProvider, (prev, next) {
      if (prev == null) return;
      globalState.appController.syncBundles(prev, next);
      if (!next.hasAddedOrChanged(prev)) return;
      globalState.appController.autoBackupDebounce();
    });
    // SSID scenes: judge the current profile's enabled
    // scenes (profile layer first, then global) against
    // the live network and act on changes. Default off —
    // the service exits immediately while no scene is
    // enabled.
    SceneRoutingService.instance.start(
      rulesProvider: () {
        final profile = globalState.config.currentProfile;
        if (profile == null) {
          return [
            for (final scene in globalState.config.autonomousRouting.sceneRules)
              if (scene.enabled) scene,
          ];
        }
        return profile
            .effectiveRouting(globalState.config.autonomousRouting)
            .sceneRules;
      },
      executor: (decision) async {
        final controller = globalState.appController;
        switch (decision.action) {
          case SceneAction.switchGroup:
            if (decision.targetGroup.isNotEmpty &&
                decision.targetMember.isNotEmpty) {
              controller.changeProxyDebounce(
                decision.targetGroup,
                decision.targetMember,
              );
            }
          case SceneAction.connect:
            await controller.updateStatus(true);
          case SceneAction.disconnect:
            await controller.updateStatus(false);
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateDashboardRefreshState();
      detectionState.tryStartCheck();
      mediaUnlockState.tryStartCheck();
      globalState.appController.updateGroupsDebounce();
    });
    if (window == null) {
      return;
    }
    ref.listenManual(systemDnsTakeoverProvider, (prev, next) async {
      if (prev == next) {
        return;
      }
      await system.updateDns(!next);
    });
    ref.listenManual(currentBrightnessProvider, (prev, next) {
      if (prev == next) {
        return;
      }
      window?.updateMacOSBrightness(next);
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    SceneRoutingService.instance.stop();
    _dashboardRefreshDebounceTimer?.cancel();
    _missedUpdateCheckTimer?.cancel();
    dashboardRefreshManager.tick1s.removeListener(_dashboardTickListener);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _updateDashboardRefreshState() async {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    final isForeground =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    var isVisible = true;
    var isMinimized = false;
    if (system.isDesktop) {
      final visible = await window?.isVisible;
      if (visible == false) {
        isVisible = false;
      }
      isMinimized = await window?.isMinimized ?? false;
    }
    final isPinned =
        system.isDesktop &&
        ref.read(windowSettingProvider.select((s) => s.isPinned));
    final shouldRun = system.isDesktop
        ? (isPinned || (isVisible && !isMinimized))
        : isForeground;

    if (!shouldRun) {
      _dashboardRefreshDebounceTimer?.cancel();
      _dashboardRefreshDebounceTimer = null;
      if (_isRefreshActive) {
        dashboardRefreshManager.stop();
        _isRefreshActive = false;
      }
      return;
    }

    if (_isRefreshActive) {
      return;
    }

    _dashboardRefreshDebounceTimer?.cancel();
    _dashboardRefreshDebounceTimer = Timer(
      const Duration(milliseconds: 1000),
      () {
        if (!mounted) return;
        if (_isRefreshActive) return;
        dashboardRefreshManager.start();
        _isRefreshActive = true;
      },
    );
  }

  bool get _shouldCheckMissedUpdates {
    if (_lastMissedUpdateCheck == null) return true;
    return DateTime.now().difference(_lastMissedUpdateCheck!) >
        _missedUpdateCheckThrottle;
  }

  void _scheduleMissedUpdateCheck() {
    if (!_shouldCheckMissedUpdates) return;
    _missedUpdateCheckTimer?.cancel();
    _missedUpdateCheckTimer = Timer(_missedUpdateCheckDelay, () {
      _lastMissedUpdateCheck = DateTime.now();
      globalState.appController.checkAndUpdateMissedProfiles();
    });
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    final previousState = _lifecycleState;
    _lifecycleState = state;
    final isLeaving =
        previousState == null || state.index > previousState.index;
    final isBackgroundState =
        isLeaving &&
        (state == AppLifecycleState.paused ||
            state == AppLifecycleState.hidden ||
            (state == AppLifecycleState.inactive && !system.isDesktop));

    final onProfiles = ref.read(currentPageLabelProvider) == PageLabel.profiles;
    if (isBackgroundState) {
      if (onProfiles) ref.read(profilesSlideProvider.notifier).leave();
      _missedUpdateCheckTimer?.cancel();
      globalState.appController.savePreferences();
      await globalState.handleBackground();
    } else if (state == AppLifecycleState.resumed) {
      if (onProfiles) ref.read(profilesSlideProvider.notifier).enter();
      globalState.handleForeground();
      render?.resume();
      await globalState.resumeForegroundUpdates();
      await globalState.appController.syncWakelockIfNeeded();
      _scheduleMissedUpdateCheck();
      unawaited(globalState.appController.flushAutoBackup());
      try {
        final isInit = await clashCore.isInit;
        if (isInit) {
          await globalState.appController.updateGroups();
        }
      } catch (e) {
        commonPrint.debug('foreground core refresh skipped: $e');
      }

      detectionState.checkOnForegroundResume();
      mediaUnlockState.checkOnForegroundResume();
    }
    if (state == AppLifecycleState.resumed && system.isAndroid) {
      final hidden = ref.read(appSettingProvider.select((s) => s.hidden));
      app.updateExcludeFromRecents(hidden);
      SystemChrome.setSystemUIOverlayStyle(
        globalState.appState.systemUiOverlayStyle,
      );
    }
    _updateDashboardRefreshState();
  }

  @override
  void didChangePlatformBrightness() {
    globalState.appController.updateBrightness();
    globalState.appController.updateTray();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}

// State-colour fades only (the loading spacer, an item's
// hover/selected tint). The expand/collapse TRAVEL no longer
// rides these: it is spring-driven by _SidebarExpandScope
// (T546 D1), like every other travelling surface in the app.
const _sidebarAnimDuration = Duration(milliseconds: 200);
const _sidebarAnimCurve = AppCurves.standard;
const double _sidebarExpandedWidth = 264.0;
// Below this window width the sidebar auto-collapses to the
// icon rail (desktop sample 2026-12-19: narrow window, rail;
// wide window, expanded with labels). The stored preference
// governs at and above it.
const double _sidebarAutoCollapseWidth = 1150.0;
const double _sidebarCollapsedWidth = 76.0;
const double _sidebarHeaderHeight = 46.0;
// Desktop large-screen ruling (2026-12-19): the expanded
// sidebar stands generous like the approved sample —
// 264 wide, 54 rows, 24 icons, 17 labels — not the old
// 208/44/21/15 that read as unchanged beside it. The
// collapsed rail keeps the same row height.
const double _sidebarItemHeight = 54.0;
const double _sidebarIconSize = 24.0;
const double _sidebarItemRadius = StarRailRadius.navItem;
const double _sidebarToggleTouchSlack = 12.0;

class _SidebarToggleButton extends StatefulWidget {
  final VoidCallback onTap;

  /// Collapse progress (0 = expanded glyph, 1 = collapsed
  /// glyph), driven by the sidebar's spring scope (T546 D1) —
  /// the glyph morphs with the same motion as the travel it
  /// controls instead of running its own tween.
  final double progress;

  const _SidebarToggleButton({required this.onTap, required this.progress});

  @override
  State<_SidebarToggleButton> createState() => _SidebarToggleButtonState();
}

class _SidebarToggleButtonState extends State<_SidebarToggleButton> {
  bool _isHovering = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final iconColor = (_isHovering || _isPressed)
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;
    final bgColor = _isPressed
        ? colorScheme.onSurface.withValues(alpha: isLight ? 0.16 : 0.22)
        : (_isHovering
              ? colorScheme.onSurface.withValues(alpha: isLight ? 0.08 : 0.12)
              : Colors.transparent);

    return Semantics(
      button: true,
      label: appLocalizations.sidebarToggle,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _isHovering = true),
            onExit: (_) => setState(() {
              _isHovering = false;
              _isPressed = false;
            }),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              onTap: widget.onTap,
              child: Padding(
                padding: system.isDesktop
                    ? EdgeInsets.zero
                    : const EdgeInsets.fromLTRB(
                        0,
                        6,
                        _sidebarToggleTouchSlack,
                        6,
                      ),
                child: AnimatedScale(
                  scale: _isPressed ? 0.92 : 1.0,
                  duration: const Duration(milliseconds: 100),
                  curve: AppCurves.standard,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    curve: AppCurves.standard,
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(
                        StarRailRadius.miniControl,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: _SidebarIcon(
                      color: iconColor,
                      width: 15,
                      height: 13,
                      progress: widget.progress,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarIcon extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  final double progress;

  const _SidebarIcon({
    required this.color,
    this.width = 15,
    this.height = 13,
    this.progress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SidebarIconPainter(color: color, progress: progress),
      ),
    );
  }
}

class _SidebarIconPainter extends CustomPainter {
  final Color color;
  final double progress;

  const _SidebarIconPainter({required this.color, this.progress = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * (1.35 / 16.5);
    final halfStroke = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      halfStroke,
      halfStroke,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final radius = Radius.circular(size.width * (2.8 / 16.5));
    final rrect = RRect.fromRectAndRadius(rect, radius);

    final outerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round;

    canvas.drawRRect(rrect, outerPaint);

    final topInset = rect.height * 0.23 * progress;
    final bottomInset = rect.height * 0.23 * progress;
    final lineTop = rect.top + topInset;
    final lineBottom = rect.bottom - bottomInset;
    final dividerX = rect.left + rect.width * (0.30 - 0.05 * progress);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = progress > 0.04 ? StrokeCap.round : StrokeCap.butt;

    canvas.drawLine(
      Offset(dividerX, lineTop),
      Offset(dividerX, lineBottom),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SidebarIconPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.progress != progress;
  }
}

class _SidebarOverlay extends StatefulWidget {
  final Widget child;

  const _SidebarOverlay({required this.child});

  @override
  State<_SidebarOverlay> createState() => _SidebarOverlayState();
}

class _SidebarOverlayState extends State<_SidebarOverlay> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (context) => widget.child,
  );

  @override
  void didUpdateWidget(_SidebarOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _entry.markNeedsBuild();
  }

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(initialEntries: [_entry]);
  }
}

/// Drives the sidebar's expand/collapse travel with the
/// house spring (T546 D1). The sidebar was the last surface
/// still travelling on a 200ms ease curve while the rest of
/// the app — the capsule bar above all — moves on the
/// AppSprings table (fusion spec: motion has one vocabulary).
/// [t] is 1 expanded, 0 collapsed; the drawer spring is the
/// table's drawer/sheet pair, and reduced motion snaps, the
/// same degradation the capsule bar applies.
class _SidebarExpandScope extends StatefulWidget {
  final bool collapsed;
  final Widget Function(BuildContext context, double t) builder;

  const _SidebarExpandScope({required this.collapsed, required this.builder});

  @override
  State<_SidebarExpandScope> createState() => _SidebarExpandScopeState();
}

class _SidebarExpandScopeState extends State<_SidebarExpandScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController.unbounded(
    vsync: this,
    value: widget.collapsed ? 0.0 : 1.0,
  );

  @override
  void didUpdateWidget(covariant _SidebarExpandScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.collapsed == oldWidget.collapsed) return;
    final target = widget.collapsed ? 0.0 : 1.0;
    if (context.reducedMotion) {
      _controller.value = target;
    } else {
      _controller.animateWith(
        SpringSimulation(
          AppSprings.resolve(context, AppSprings.springDrawer),
          _controller.value,
          target,
          0,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) =>
          widget.builder(context, _controller.value.clamp(0.0, 1.0)),
    );
  }
}

class AppSidebarContainer extends ConsumerWidget {
  final Widget child;

  const AppSidebarContainer({super.key, required this.child});

  double get _headerHeight => _sidebarHeaderHeight;

  Widget _buildLoading({
    required bool isCollapsed,
    required bool needSafeArea,
  }) {
    return Consumer(
      builder: (_, ref, _) {
        final loading = ref.watch(loadingProvider);
        final isMobileView = ref.watch(isMobileViewProvider);
        if (!loading || isMobileView) {
          return const SizedBox.shrink();
        }
        return SafeArea(
          left: false,
          top: needSafeArea,
          right: false,
          bottom: needSafeArea,
          child: Column(
            children: [
              AnimatedContainer(
                duration: _sidebarAnimDuration,
                curve: _sidebarAnimCurve,
                height: isCollapsed ? _headerHeight : 0,
              ),
              const Expanded(
                child: RepaintBoundary(
                  child: RotatedBox(
                    quarterTurns: 1,
                    child: LinearProgressIndicator(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static (String, TextScaler, String?, double)? _expandedWidthCache;

  double _calculateExpandedWidth(
    BuildContext context,
    List<NavigationItem> items,
  ) {
    if (items.isEmpty) return _sidebarExpandedWidth;
    final labels = items.map((item) => _sidebarLabelOf(item.label)).join('\n');
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final fontFamily = context.textTheme.labelLarge?.fontFamily;
    final cache = _expandedWidthCache;
    if (cache != null &&
        cache.$1 == labels &&
        cache.$2 == scaler &&
        cache.$3 == fontFamily) {
      return cache.$4;
    }
    final width = _measureExpandedWidth(context, items, scaler);
    _expandedWidthCache = (labels, scaler, fontFamily, width);
    return width;
  }

  double _measureExpandedWidth(
    BuildContext context,
    List<NavigationItem> items,
    TextScaler textScaler,
  ) {
    final textStyle = (context.textTheme.labelLarge ?? const TextStyle())
        .copyWith(
          fontSize: 17,
          letterSpacing: 0.2,
          fontWeight: FontWeight.w600,
        );
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;

    double maxTextWidth = 0.0;
    for (final item in items) {
      final painter = TextPainter(
        text: TextSpan(text: _sidebarLabelOf(item.label), style: textStyle),
        textDirection: direction,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      if (painter.width > maxTextWidth) {
        maxTextWidth = painter.width;
      }
      painter.dispose();
    }

    final requiredWidth =
        StarRailSpace.navInset * 2 +
        _sidebarItemHeight +
        maxTextWidth +
        StarRailSpace.panelInset;
    // Desktop sample (2026-12-19): the expanded sidebar is
    // generous — a 208 floor, wider only when a long locale
    // label truly needs it.
    final itemsWidth = math.max(
      _sidebarExpandedWidth,
      (requiredWidth + 24.0).ceilToDouble(),
    );
    if (system.isMacOS) return itemsWidth;
    final brandPainter = TextPainter(
      text: TextSpan(
        text: AppIdentity.productName,
        style: _brandTextStyle(context),
      ),
      textDirection: direction,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final headerWidth =
        14.0 +
        brandPainter.width +
        8.0 +
        28.0 +
        (system.isDesktop ? 10.0 : _sidebarToggleTouchSlack);
    brandPainter.dispose();
    return math.max(itemsWidth, headerWidth.ceilToDouble());
  }

  TextStyle? _brandTextStyle(BuildContext context) {
    return context.textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w600,
      fontSize: 17,
      letterSpacing: 0.3,
    );
  }

  Widget _buildBackground({
    required BuildContext context,
    required double expandT,
    required double expandedWidth,
    required double leftInset,
    required Widget child,
  }) {
    // T546 D1: the width is the spring scope's value, lerped
    // between the collapsed and expanded stops — no curve
    // container of its own any more.
    return SizedBox(
      width:
          lerpDouble(_sidebarCollapsedWidth, expandedWidth, expandT)! +
          leftInset,
      child: ClipRect(
        child: Material(color: Colors.transparent, child: child),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required VoidCallback onToggle,
    required double expandT,
  }) {
    final dragArea = Positioned.fill(
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onPanStart: (_) {
          windowManager.startDragging();
        },
        onDoubleTap: () async {
          final isMax = await windowManager.isMaximized();
          if (isMax) {
            await windowManager.unmaximize();
          } else {
            await windowManager.maximize();
          }
        },
      ),
    );

    if (system.isMacOS) {
      return SizedBox(
        height: _headerHeight,
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            dragArea,
            Padding(
              padding: const EdgeInsets.only(
                left: 80,
                right: 10,
                top: 6,
                bottom: 12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SidebarToggleButton(onTap: onToggle, progress: 1 - expandT),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return SizedBox(
      height: _headerHeight,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (system.isDesktop) dragArea,
          Padding(
            padding: EdgeInsets.only(
              left: 14,
              right: system.isDesktop ? 10 : 0,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Desktop keeps the brand at full width (the
                // header spans the expanded width regardless of
                // collapse); other shells clip it with the
                // spring travel (T546 D1, replacing AnimatedSize
                // on the retired curve).
                if (system.isDesktop)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(
                      AppIdentity.productName,
                      maxLines: 1,
                      softWrap: false,
                      style: _brandTextStyle(context),
                    ),
                  )
                else
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: expandT,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Text(
                          AppIdentity.productName,
                          maxLines: 1,
                          softWrap: false,
                          style: _brandTextStyle(context),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: _SidebarToggleButton(
                    onTap: onToggle,
                    progress: 1 - expandT,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(appSettingProvider.select((s) => s.locale));
    final (navigationItems, currentIndex) = ref.watch(
      navigationStateProvider.select(
        (state) => (state.navigationItems, state.currentIndex),
      ),
    );
    // Combined16: judge the shell by the real
    // window width, not the post-frame-fed
    // viewSize provider (see isMobileWidthShell).
    // SizedBox.expand pins the content to the
    // full window even under loose ancestors, so
    // no blank column can open beside it.
    if (isMobileWidthShell(context)) {
      return SizedBox.expand(child: child);
    }
    // Desktop dock (2026-12-19, user: 把桌面版的导航
    // 部分做成手机那种 / 很好，有 Mac 的感觉）: the
    // desktop shell carries no sidebar — HomePage
    // seats the phone's capsule bar as a centred
    // floating dock and the content takes the full
    // window width. The sidebar remains the
    // wide-tablet shell (non-desktop, above the
    // mobile width), where it still earns its keep.
    if (system.isDesktop) {
      return SizedBox.expand(child: child);
    }
    final expandedWidth = _calculateExpandedWidth(context, navigationItems);
    final needSafeArea = !system.isDesktop;
    final leftInset = needSafeArea ? MediaQuery.paddingOf(context).left : 0.0;
    final storedCollapsed = ref.watch(
      appSettingProvider.select((s) => s.sidebarCollapsed),
    );
    final isCollapsed =
        MediaQuery.sizeOf(context).width < _sidebarAutoCollapseWidth ||
        storedCollapsed;
    final (sidebarFlyout, sidebarFlyoutOutsideTools) = ref.watch(
      appSettingProvider.select(
        (s) => (s.sidebarFlyout, s.sidebarFlyoutOutsideTools),
      ),
    );
    void onToggle() => ref
        .read(appSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith(sidebarCollapsed: !state.sidebarCollapsed),
        );
    final hasBottomItem =
        navigationItems.isNotEmpty &&
        navigationItems.last.label == PageLabel.tools;
    Widget buildItem(int index) {
      final item = navigationItems[index];
      final isTools = item.label == PageLabel.tools;
      final isSelected = currentIndex == index;
      final hasFlyout =
          sidebarFlyout &&
          isTools &&
          !(sidebarFlyoutOutsideTools && isSelected);
      final sidebarItem = _SidebarItem(
        // T546 D1: the tools item takes the shared navigation
        // icon like every other item (it shipped a hardcoded
        // Icons.settings the capsule bar does not use).
        icon: item.icon,
        label: _sidebarLabelOf(item.label),
        isSelected: isSelected,
        isCollapsed: isCollapsed,
        hasTooltip: !hasFlyout && !isSelected,
        expandedWidth: expandedWidth,
        onTap: () {
          if (currentIndex == index) {
            final pageContext = GlobalObjectKey(item.label).currentContext;
            final navigator = pageContext != null
                ? Navigator.of(pageContext)
                : null;
            if (navigator != null && navigator.canPop()) {
              navigator.popUntil((route) => route.isFirst);
            } else {
              globalState.appController.reselectPage(item.label);
            }
          }
          globalState.appController.toPage(item.label);
        },
      );
      if (!hasFlyout) {
        return sidebarItem;
      }
      return _SidebarFlyout(
        title: _sidebarLabelOf(item.label),
        child: sidebarItem,
      );
    }

    return _SidebarOverlay(
      // 2026-12-27: no radial shell wash — its left-edge light
      // fell off as a vertical band on every page (user circled
      // it on five pages). The zodiac backdrop gradient alone
      // is the window background, horizontally uniform.
      child: Material(
        color: Colors.transparent,
        child: _SidebarExpandScope(
          collapsed: isCollapsed,
          builder: (context, expandT) => Stack(
            children: [
              Row(
                children: [
                  RepaintBoundary(
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        _buildBackground(
                          context: context,
                          expandT: expandT,
                          expandedWidth: expandedWidth,
                          leftInset: leftInset,
                          child: SafeArea(
                            left: true,
                            top: needSafeArea,
                            right: false,
                            bottom: needSafeArea,
                            child: Column(
                              children: [
                                SizedBox(height: _headerHeight),
                                Expanded(
                                  child: ScrollConfiguration(
                                    behavior: HiddenBarScrollBehavior(),
                                    child: CallbackShortcuts(
                                      bindings: <ShortcutActivator, VoidCallback>{
                                        const SingleActivator(
                                          LogicalKeyboardKey.arrowUp,
                                        ): () {
                                          if (currentIndex > 0) {
                                            globalState.appController.toPage(
                                              navigationItems[currentIndex - 1]
                                                  .label,
                                            );
                                          }
                                        },
                                        const SingleActivator(
                                          LogicalKeyboardKey.arrowDown,
                                        ): () {
                                          if (currentIndex <
                                              navigationItems.length - 1) {
                                            globalState.appController.toPage(
                                              navigationItems[currentIndex + 1]
                                                  .label,
                                            );
                                          }
                                        },
                                        const SingleActivator(
                                          LogicalKeyboardKey.select,
                                        ): () {},
                                        const SingleActivator(
                                          LogicalKeyboardKey.enter,
                                        ): () {},
                                      },
                                      child: Focus(
                                        autofocus: true,
                                        child: ListView.separated(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: StarRailSpace.navInset,
                                            vertical: StarRailSpace.xs,
                                          ),
                                          itemCount: hasBottomItem
                                              ? navigationItems.length - 1
                                              : navigationItems.length,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(
                                                height:
                                                    StarRailSpace.navItemGap,
                                              ),
                                          itemBuilder: (_, index) =>
                                              buildItem(index),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (hasBottomItem)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: StarRailSpace.navInset,
                                      vertical: StarRailSpace.xs,
                                    ),
                                    child: buildItem(
                                      navigationItems.length - 1,
                                    ),
                                  ),
                                const SizedBox(height: StarRailSpace.sm),
                              ],
                            ),
                          ),
                        ),
                        _buildLoading(
                          isCollapsed: isCollapsed,
                          needSafeArea: needSafeArea,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: RepaintBoundary(
                      child: ClipRect(
                        child: MediaQuery.removePadding(
                          context: context,
                          removeLeft: true,
                          removeTop: system.isMacOS,
                          child: child,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                width: expandedWidth + leftInset,
                height:
                    _headerHeight +
                    (needSafeArea ? MediaQuery.paddingOf(context).top : 0),
                child: RepaintBoundary(
                  child: SafeArea(
                    left: true,
                    top: needSafeArea,
                    right: false,
                    bottom: false,
                    child: _buildHeader(
                      context,
                      onToggle: onToggle,
                      expandT: expandT,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _sidebarLabelOf(PageLabel label) =>
    label == PageLabel.tools ? appLocalizations.settings : label.localizedName;

class _SidebarItem extends StatefulWidget {
  final Widget icon;
  final String label;
  final bool isSelected;
  final bool isCollapsed;
  final bool hasTooltip;
  final double expandedWidth;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.isCollapsed = false,
    this.hasTooltip = true,
    required this.expandedWidth,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final isSelected = widget.isSelected;
    final isCollapsed = widget.isCollapsed;

    // T546 D1: the selected state speaks the capsule bar's
    // language — the constellation navSelected token lays the
    // wash (the capsule face's own 0.32 dark / 0.16 light),
    // the glow-line hairline rings it, the icon takes the
    // token colour and the label the primary ink. The retired
    // recipe dyed icon and label with colorScheme.primary over
    // a primary wash, a dialect no other surface speaks.
    final selectedColor = context.zodiac?.navSelected ?? colorScheme.primary;
    final backgroundColor = isSelected
        ? selectedColor.withValues(alpha: isLight ? 0.16 : 0.32)
        : (_isHovering
              ? colorScheme.onSurface.withValues(alpha: isLight ? 0.05 : 0.08)
              : Colors.transparent);

    final foregroundColor = isSelected
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;

    final iconWidget = IconTheme(
      data: IconThemeData(
        color: isSelected ? selectedColor : colorScheme.onSurfaceVariant,
        size: _sidebarIconSize,
      ),
      child: widget.icon,
    );

    final expandedItemWidth = widget.expandedWidth - 18.0;

    final content = AnimatedContainer(
      // Colour fade only — the item's geometry is fixed and
      // the sidebar's travel is the spring scope's business.
      duration: _sidebarAnimDuration,
      curve: _sidebarAnimCurve,
      height: _sidebarItemHeight,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(_sidebarItemRadius),
        border: isSelected
            ? Border.all(
                color: (context.starRail?.glowLine ?? Colors.white).withValues(
                  alpha: isLight ? 0.6 : 0.25,
                ),
              )
            : null,
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: expandedItemWidth,
          maxWidth: expandedItemWidth,
          child: Row(
            children: [
              SizedBox(
                width: _sidebarItemHeight,
                height: _sidebarItemHeight,
                child: Center(child: iconWidget),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: StarRailSpace.panelInset,
                  ),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 150),
                    opacity: isCollapsed ? 0.0 : 1.0,
                    curve: _sidebarAnimCurve,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: foregroundColor,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 17,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final itemWidget = Semantics(
      button: true,
      selected: widget.isSelected,
      label: widget.label,
      onTap: widget.onTap,
      child: ExcludeSemantics(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovering = true),
          onExit: (_) => setState(() => _isHovering = false),
          child: GestureDetector(
            onTap: widget.onTap,
            behavior: HitTestBehavior.opaque,
            child: content,
          ),
        ),
      ),
    );

    if (isCollapsed && widget.hasTooltip) {
      return Tooltip(
        message: widget.label,
        waitDuration: const Duration(milliseconds: 150),
        positionDelegate: (context) {
          final x = context.target.dx + context.targetSize.width / 2 + 12;
          final y = (context.target.dy - context.tooltipSize.height / 2).clamp(
            8.0,
            context.overlaySize.height - context.tooltipSize.height - 8.0,
          );
          return Offset(x, y);
        },
        child: itemWidget,
      );
    }

    return itemWidget;
  }
}

class _SidebarFlyout extends ConsumerStatefulWidget {
  final String title;
  final Widget child;

  const _SidebarFlyout({required this.title, required this.child});

  @override
  ConsumerState<_SidebarFlyout> createState() => _SidebarFlyoutState();
}

class _SidebarFlyoutState extends ConsumerState<_SidebarFlyout>
    with SingleTickerProviderStateMixin {
  final _portalController = OverlayPortalController();
  late final _animationController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
    reverseDuration: const Duration(milliseconds: 100),
  );
  late final _animation = CurvedAnimation(
    parent: _animationController,
    curve: AppCurves.standard,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _handleEnter() {
    _timer?.cancel();
    if (_portalController.isShowing) {
      _animationController.forward();
      return;
    }
    final delay = ref.read(appSettingProvider).sidebarFlyoutDelay.duration;
    _timer = Timer(delay, () {
      _portalController.show();
      _animationController.forward();
    });
  }

  void _handleExit() {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 100), _hide);
  }

  void _hide() {
    _timer?.cancel();
    _animationController.reverse().whenCompleteOrCancel(() {
      if (mounted && _animationController.isDismissed) {
        _portalController.hide();
      }
    });
  }

  void _handleOpen(ToolsShortcut shortcut) {
    _timer?.cancel();
    _animationController.value = 0;
    _portalController.hide();
    if (shortcut.builder != null) {
      globalState.appController.toPage(PageLabel.tools);
    }
    final navigatorContext = globalState.navigatorKey.currentContext;
    if (navigatorContext == null) {
      return;
    }
    shortcut.open(navigatorContext);
  }

  Widget _buildPanel(BuildContext context, List<ToolsShortcut> shortcuts) {
    final itemBox = this.context.findRenderObject();
    final overlayBox = Overlay.of(this.context).context.findRenderObject();
    if (itemBox is! RenderBox || overlayBox is! RenderBox) {
      return const SizedBox.shrink();
    }
    final left = itemBox
        .localToGlobal(Offset(itemBox.size.width, 0), ancestor: overlayBox)
        .dx;
    final viewPadding = system.isDesktop
        ? EdgeInsets.zero
        : MediaQuery.paddingOf(context);
    return Positioned(
      left: left,
      top: viewPadding.top + _sidebarHeaderHeight,
      bottom: 0,
      child: MouseRegion(
        onEnter: (_) => _handleEnter(),
        onExit: (_) => _handleExit(),
        child: Padding(
          padding: EdgeInsets.only(
            left: StarRailSpace.panelOffset,
            bottom: viewPadding.bottom + StarRailSpace.sm,
          ),
          child: FadeTransition(
            opacity: _animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(-0.04, 0),
                end: Offset.zero,
              ).animate(_animation),
              child: NavFlyoutPanel(
                title: widget.title,
                shortcuts: shortcuts,
                onOpen: _handleOpen,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final moreItems = ref.watch(
      moreToolsSelectorStateProvider.select((state) => state.navigationItems),
    );
    final entries = ref.watch(
      appSettingProvider.select((state) => state.sidebarFlyoutEntries),
    );
    final shortcuts = getToolsShortcuts(moreItems, entries);
    return OverlayPortal(
      controller: _portalController,
      overlayChildBuilder: (context) => _buildPanel(context, shortcuts),
      child: MouseRegion(
        onEnter: (_) => _handleEnter(),
        onExit: (_) => _handleExit(),
        child: Listener(onPointerDown: (_) => _hide(), child: widget.child),
      ),
    );
  }
}
