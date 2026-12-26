import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_ext/window_ext.dart';
import 'package:window_manager/window_manager.dart';
import 'package:angelamihomo/widgets/a11y.dart';

/// One window title-bar action (T546 D2). The upstream
/// shell shipped bare Material IconButtons here — no house
/// geometry, no house state colours. This is the house mini
/// control instead: the sidebar toggle's own recipe (28px
/// box, StarRailRadius.miniControl corners, onSurface
/// hover/pressed washes), so the window chrome speaks the
/// same language as the shell it sits in. The close action
/// takes the semantic error colour while hovered/pressed —
/// the platform danger convention in the app's own token.
class _WindowActionButton extends StatefulWidget {
  final VoidCallback onPressed;
  final Widget icon;
  final bool isDanger;
  final String label;
  final bool? selected;

  const _WindowActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.isDanger = false,
    this.selected,
  });

  @override
  State<_WindowActionButton> createState() => _WindowActionButtonState();
}

class _WindowActionButtonState extends State<_WindowActionButton> {
  bool _isHovering = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final active = _isHovering || _isPressed;
    final Color bgColor;
    final Color iconColor;
    if (widget.isDanger && active) {
      bgColor = _isPressed
          ? colorScheme.error.withValues(alpha: 0.85)
          : colorScheme.error;
      iconColor = colorScheme.onError;
    } else {
      bgColor = _isPressed
          ? colorScheme.onSurface.withValues(alpha: isLight ? 0.16 : 0.22)
          : (_isHovering
                ? colorScheme.onSurface.withValues(alpha: isLight ? 0.08 : 0.12)
                : Colors.transparent);
      iconColor = active ? colorScheme.onSurface : colorScheme.onSurfaceVariant;
    }
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      onTap: widget.onPressed,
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
              onTap: widget.onPressed,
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
                child: IconTheme(
                  data: IconThemeData(color: iconColor, size: 18),
                  child: widget.icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WindowManager extends ConsumerStatefulWidget {
  final Widget child;

  const WindowManager({super.key, required this.child});

  @override
  ConsumerState<WindowManager> createState() => _WindowContainerState();
}

class _WindowContainerState extends ConsumerState<WindowManager>
    with WindowListener, WindowExtListener {
  Timer? _renderToggleTimer;
  bool? _pendingRenderResume;
  Timer? _windowGeometryTimer;
  int _windowGeometryRevision = 0;

  void _scheduleRenderToggle(bool resume) {
    _pendingRenderResume = resume;
    _renderToggleTimer?.cancel();
    _renderToggleTimer = Timer(const Duration(milliseconds: 500), () {
      if (_pendingRenderResume == true) {
        render?.resume();
      } else {
        render?.pause();
      }
    });
  }

  void _scheduleWindowGeometryCapture() {
    final revision = ++_windowGeometryRevision;
    _windowGeometryTimer?.cancel();
    _windowGeometryTimer = Timer(const Duration(milliseconds: 125), () async {
      if (!mounted || revision != _windowGeometryRevision) return;
      final isAbnormal =
          (await windowManager.isMaximized()) ||
          (await windowManager.isFullScreen()) ||
          (await windowManager.isMinimized());
      if (isAbnormal) return;

      final bounds = await windowManager.getBounds();
      if (!bounds.width.isFinite ||
          !bounds.height.isFinite ||
          bounds.width <= 0 ||
          bounds.height <= 0) {
        return;
      }
      if (!bounds.left.isFinite || !bounds.top.isFinite) return;

      ref
          .read(windowSettingProvider.notifier)
          .updateState(
            (state) => state.copyWith(
              width: bounds.width,
              height: bounds.height,
              left: bounds.left,
              top: bounds.top,
              scaleFactor: windowManager.getDevicePixelRatio(),
            ),
          );
    });
  }

  void _invalidateWindowGeometryCapture() {
    _windowGeometryRevision++;
    _windowGeometryTimer?.cancel();
    _windowGeometryTimer = null;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  ProviderSubscription? _autoLaunchSub;
  ProviderSubscription? _dockVisibleSub;

  @override
  void initState() {
    super.initState();
    _autoLaunchSub = ref.listenManual(
      appSettingProvider.select((state) => state.autoLaunch),
      (prev, next) {
        if (prev != next) {
          debouncer.call(FunctionTag.autoLaunch, () async {
            final ok = await autoLaunch?.updateStatus(next) ?? true;
            if (!ok && ref.read(appSettingProvider).autoLaunch == next) {
              // T647 M9: roll back to the actual OS state and
              // say so; the rollback re-enters this listener
              // with the actual value, which reconciles clean.
              ref
                  .read(appSettingProvider.notifier)
                  .updateState((state) => state.copyWith(autoLaunch: !next));
              globalState.showNotifier(
                appLocalizations.autoLaunchFailed,
                kind: ToastKind.error,
              );
            }
          });
        }
      },
    );
    windowExtManager.addListener(this);
    windowManager.addListener(this);
    if (system.isMacOS) {
      _dockVisibleSub = ref.listenManual(
        appSettingProvider.select((state) => state.keepDockIcon),
        (prev, next) {
          if (prev == next || !next) return;
          unawaited(_updateDockIcon(next));
        },
      );
    }
  }

  @override
  void onWindowClose() async {
    globalState.appController.unBackBlock();
    await globalState.appController.handleBackOrExit();
  }

  @override
  Future<void> onShouldTerminate() async {
    await globalState.appController.handleExit();
    super.onShouldTerminate();
  }

  @override
  void onWindowMove() {
    super.onWindowMove();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowMoved() {
    super.onWindowMoved();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowResize() {
    super.onWindowResize();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowResized() {
    super.onWindowResized();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowMaximize() {
    _invalidateWindowGeometryCapture();
    super.onWindowMaximize();
  }

  @override
  void onWindowUnmaximize() {
    super.onWindowUnmaximize();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowEnterFullScreen() {
    _invalidateWindowGeometryCapture();
    super.onWindowEnterFullScreen();
  }

  @override
  void onWindowLeaveFullScreen() {
    super.onWindowLeaveFullScreen();
    _scheduleWindowGeometryCapture();
  }

  @override
  void onWindowMinimize() async {
    globalState.appController.savePreferencesDebounce();
    _renderToggleTimer?.cancel();
    await globalState.handleBackground();
    super.onWindowMinimize();
  }

  @override
  void onWindowFocus() {
    if (globalState.backgroundMode.value) {
      globalState.handleForeground();
      _scheduleRenderToggle(true);
      unawaited(globalState.resumeForegroundUpdates());
      unawaited(globalState.appController.syncWakelockIfNeeded());
    }
    super.onWindowFocus();
  }

  @override
  void onWindowRestore() {
    globalState.handleForeground();
    _scheduleRenderToggle(true);
    unawaited(globalState.resumeForegroundUpdates());
    unawaited(globalState.appController.syncWakelockIfNeeded());
    super.onWindowRestore();
  }

  @override
  void onTaskbarCreated() {
    globalState.appController.updateTray(true);
    super.onTaskbarCreated();
  }

  Future<void> _updateDockIcon(bool visible) async {
    try {
      await windowExtManager.setDockIconVisible(visible);
    } catch (e) {
      commonPrint.warn('Update dock icon visibility failed: $e');
    }
  }

  @override
  void dispose() {
    _autoLaunchSub?.close();
    _dockVisibleSub?.close();
    windowManager.removeListener(this);
    windowExtManager.removeListener(this);
    _renderToggleTimer?.cancel();
    _windowGeometryTimer?.cancel();
    super.dispose();
  }
}

class WindowHeaderContainer extends StatelessWidget {
  final Widget child;

  const WindowHeaderContainer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (_, ref, child) {
        return Material(
          // Transparent in every view mode: the root zodiac backdrop
          // is the single window background (T123/T173); an opaque
          // pageColor here painted over it on narrow desktop windows.
          color: Colors.transparent,
          child: Stack(
            children: [
              Column(
                children: [
                  SizedBox(height: kHeaderHeight),
                  Expanded(flex: 1, child: child!),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: kHeaderHeight,
                child: const WindowHeader(),
              ),
            ],
          ),
        );
      },
      child: child,
    );
  }
}

class WindowHeader extends ConsumerStatefulWidget {
  const WindowHeader({super.key});

  @override
  ConsumerState<WindowHeader> createState() => _WindowHeaderState();
}

class _WindowHeaderState extends ConsumerState<WindowHeader> {
  final isMaximizedNotifier = ValueNotifier<bool>(false);
  final isPinNotifier = ValueNotifier<bool>(false);
  final isHoveringNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initNotifier();
  }

  Future<void> _initNotifier() async {
    final isMaximized = await windowManager.isMaximized();
    if (!mounted) return;
    isMaximizedNotifier.value = isMaximized;

    final isAlwaysOnTop = await windowManager.isAlwaysOnTop();
    if (!mounted) return;
    isPinNotifier.value = isAlwaysOnTop;
  }

  @override
  void dispose() {
    isMaximizedNotifier.dispose();
    isPinNotifier.dispose();
    isHoveringNotifier.dispose();
    super.dispose();
  }

  Future<void> _updateMaximized() async {
    final isMaximized = await windowManager.isMaximized();
    switch (isMaximized) {
      case true:
        await windowManager.unmaximize();
        break;
      case false:
        await windowManager.maximize();
        break;
    }
    isMaximizedNotifier.value = await windowManager.isMaximized();
  }

  Future<void> _updatePin() async {
    final isAlwaysOnTop = await windowManager.isAlwaysOnTop();
    final newIsPinned = !isAlwaysOnTop;
    await windowManager.setAlwaysOnTop(newIsPinned);
    isPinNotifier.value = newIsPinned;
    ref
        .read(windowSettingProvider.notifier)
        .updateState((state) => state.copyWith(isPinned: newIsPinned));
  }

  Widget _buildActions() {
    if (system.isMacOS) {
      return const SizedBox.shrink();
    }
    final shouldUseHoverEffect = system.isWindows || system.isLinux;
    final alwaysShowTitleBar = ref.watch(
      vpnSettingProvider.select((state) => state.alwaysShowTitleBar),
    );

    return MouseRegion(
      onEnter: shouldUseHoverEffect
          ? (_) => isHoveringNotifier.value = true
          : null,
      onExit: shouldUseHoverEffect
          ? (_) {
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted) {
                  isHoveringNotifier.value = false;
                }
              });
            }
          : null,
      child: ValueListenableBuilder<bool>(
        valueListenable: isHoveringNotifier,
        builder: (_, isHovering, _) {
          final showButtons =
              !shouldUseHoverEffect || alwaysShowTitleBar || isHovering;
          return Opacity(
            opacity: showButtons ? 1.0 : 0.0,
            child: IgnorePointer(
              ignoring: !showButtons,
              child: Row(
                children: [
                  ValueListenableBuilder(
                    valueListenable: isPinNotifier,
                    builder: (_, value, _) {
                      return _WindowActionButton(
                        label: appLocalizations.windowPin,
                        selected: value,
                        onPressed: _updatePin,
                        icon: value
                            ? const Icon(Icons.push_pin)
                            : const Icon(Icons.push_pin_outlined),
                      );
                    },
                  ),
                  if (!system.isMacOS) ...[
                    const SizedBox(width: 4),
                    _WindowActionButton(
                      label: appLocalizations.windowMinimize,
                      onPressed: () {
                        windowManager.minimize();
                      },
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 4),
                    ValueListenableBuilder(
                      valueListenable: isMaximizedNotifier,
                      builder: (_, value, _) {
                        return _WindowActionButton(
                          label: value
                              ? appLocalizations.windowRestore
                              : appLocalizations.windowMaximize,
                          onPressed: () async {
                            _updateMaximized();
                          },
                          icon: value
                              ? const Icon(Icons.filter_none)
                              : const Icon(Icons.crop_square),
                        );
                      },
                    ),
                    const SizedBox(width: 4),
                    _WindowActionButton(
                      label: appLocalizations.close,
                      isDanger: true,
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        globalState.appController.unBackBlock();
                        globalState.appController.handleBackOrExit();
                      },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kHeaderHeight,
      child: Material(
        color: Colors.transparent,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanStart: (_) {
                  windowManager.startDragging();
                },
                onDoubleTap: () {
                  _updateMaximized();
                },
              ),
            ),
            Positioned(
              top: 0,
              bottom: 0,
              right: 0,
              child: RepaintBoundary(child: _buildActions()),
            ),
          ],
        ),
      ),
    );
  }
}
