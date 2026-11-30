import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/manager/broadcast_control.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AndroidManager extends ConsumerStatefulWidget {
  final Widget child;

  const AndroidManager({super.key, required this.child});

  @override
  ConsumerState<AndroidManager> createState() => _AndroidContainerState();
}

class _AndroidContainerState extends ConsumerState<AndroidManager>
    with WidgetsBindingObserver {
  ProviderSubscription<HomeWidgetSnapshot>? _homeWidget;
  String? _lastHomeWidget;
  BroadcastControlRouter? _broadcastRouter;

  @override
  void initState() {
    super.initState();
    ref.listenManual(appSettingProvider.select((state) => state.hidden), (
      prev,
      next,
    ) {
      app.updateExcludeFromRecents(next);
    }, fireImmediately: true);
    // T438: keep the broadcast receiver's persisted gate in
    // step with the setting (fireImmediately also covers the
    // app-start sync, so a reinstalled/updated gate can never
    // drift from what the settings page shows).
    ref.listenManual(
      appSettingProvider.select((state) => state.broadcastControl),
      (prev, next) {
        app.setBroadcastControlEnabled(next);
      },
      fireImmediately: true,
    );
    WidgetsBinding.instance.addObserver(this);
    app.onHomeWidgetAction = _handleHomeWidgetAction;
    app.onHomeWidgetsChanged = _setHomeWidgetsActive;
    app.onBroadcastControlAction = _handleBroadcastControlAction;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncHomeWidgets();
      _consumeBroadcastControlAction();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    app.onHomeWidgetAction = null;
    app.onHomeWidgetsChanged = null;
    app.onBroadcastControlAction = null;
    _homeWidget?.close();
    super.dispose();
  }

  BroadcastControlRouter get _router => _broadcastRouter ??=
      BroadcastControlRouter(
        isEnabled: () => ref.read(appSettingProvider).broadcastControl,
        startProxy: () => globalState.appController.updateStatus(true),
        stopProxy: () => globalState.appController.updateStatus(false),
        toggleProxy: () async {
          // The hero start button's own state computation —
          // the broadcast toggle means exactly what a tap on
          // it means.
          final newState =
              ref.read(isSmartStoppedProvider) ||
              ref.read(runTimeProvider) == null;
          await globalState.appController.updateStatus(newState);
        },
        updateSubscriptions: () =>
            globalState.appController.updateAllUrlProfiles(),
        log: (message) => appEventLog.record('broadcast-control', message),
      );

  Future<void> _consumeBroadcastControlAction() async {
    final action = await app.consumeBroadcastControlAction();
    if (action == null || !mounted) return;
    _handleBroadcastControlAction(action);
  }

  void _handleBroadcastControlAction(String action) {
    if (!ref.read(initProvider)) {
      late final ProviderSubscription<bool> subscription;
      subscription = ref.listenManual(initProvider, (_, isInit) {
        if (!isInit) return;
        subscription.close();
        _handleBroadcastControlAction(action);
      });
      return;
    }
    unawaited(_router.handle(action));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncHomeWidgets();
  }

  Future<void> _syncHomeWidgets() async {
    final active = await app.hasHomeWidgets();
    if (!mounted) return;
    _setHomeWidgetsActive(active);
    final action = await app.consumeHomeWidgetAction();
    if (action == null || !mounted) return;
    _handleHomeWidgetAction(action);
  }

  void _setHomeWidgetsActive(bool active) {
    if (!active) {
      _homeWidget?.close();
      _homeWidget = null;
      _lastHomeWidget = null;
      return;
    }
    if (_homeWidget case final subscription?) {
      _lastHomeWidget = null;
      _pushHomeWidget(subscription.read());
      return;
    }
    _homeWidget = ref.listenManual(
      homeWidgetSnapshotProvider,
      (_, next) => _pushHomeWidget(next),
      fireImmediately: true,
    );
  }

  void _pushHomeWidget(HomeWidgetSnapshot snapshot) {
    debouncer.call(FunctionTag.homeWidget, () {
      final data = json.encode(snapshot);
      if (data == _lastHomeWidget) return;
      _lastHomeWidget = data;
      app.updateHomeWidget(data);
    }, duration: const Duration(milliseconds: 800));
  }

  void _handleHomeWidgetAction(String action) {
    if (!ref.read(initProvider)) {
      late final ProviderSubscription<bool> subscription;
      subscription = ref.listenManual(initProvider, (_, isInit) {
        if (!isInit) return;
        subscription.close();
        _handleHomeWidgetAction(action);
      });
      return;
    }
    if (action != 'refresh') return;
    final context = globalState.navigatorKey.currentState?.context;
    final profile = ref.read(currentProfileProvider);
    if (context == null || !context.mounted || profile == null) return;
    refreshProfileSubscription(context, ref, profile);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
