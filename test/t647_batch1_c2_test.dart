import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T647 batch 1 (止血批) regressions:
/// C2 desktop listener-start refusal rolls reported TUN state back;
/// C7 a core-refused node switch rolls selectedMap back and runs no
/// success side-effects; C8 a bundle refresh with member failures
/// does not repaint its update stamp.
class _FakeHandler extends ClashHandlerInterface {
  Object? channel = Object();
  final List<String> methods = [];
  String changeProxyError = '';
  bool startListenerResult = true;

  int countMethod(String method) => methods.where((m) => m == method).length;

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    methods.add(method);
    void reply(Object? data) {
      Future.microtask(() {
        handleResult(
          ActionResult(
            method: ActionMethod.values.firstWhere((m) => m.name == method),
            data: data,
            id: id,
          ),
        );
      });
    }

    switch (method) {
      case 'changeProxy':
        reply(changeProxyError);
      case 'startListener':
        reply(startListenerResult);
      case 'closeGroupConnections':
        reply(true);
      case 'asyncTestDelay':
        final params = json.decode(decoded['data'] as String) as Map;
        reply(
          json.encode({
            'name': params['proxy-name'],
            'url': params['test-url'],
            'value': 42,
          }),
        );
      default:
        break;
    }
    return channel;
  }

  @override
  Future<bool> preload() async => true;

  @override
  FutureOr<void> reStart() {}

  @override
  FutureOr<bool> destroy() => true;
}

Future<ProviderContainer> _pumpHarness(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.appState = AppState(
    brightness: Brightness.light,
    version: 0,
    viewSize: const Size(400, 800),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: const [
      Group(
        type: GroupType.Selector,
        name: 'GroupA',
        testUrl: 'https://example.com/204',
        now: 'NodeB',
        all: [
          Proxy(name: 'NodeA', type: 'Trojan'),
          Proxy(name: 'NodeB', type: 'Trojan'),
        ],
      ),
    ],
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        selectedMap: {'GroupA': 'NodeB'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              globalState.measure = Measure.of(context, 1);
              ref.watch(groupsProvider);
              ref.watch(selectedMapProvider);
              ref.watch(realTunEnableProvider);
              return const SizedBox();
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return container;
}

Future<void> _flushCoreTimers(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 35));
  await tester.pump();
}

/// C2 lives in its own file: handleStart awaits the app-wide
/// preferences completer, and a future completed inside one widget
/// test's fake-async zone never delivers to a later test's zone
/// (same constraint as the start_auto_delay harness files).
void main() {
  testWidgets('C2: refused listener start rolls reported TUN state '
      'back to off', (tester) async {
    if (!preferences.sharedPreferencesCompleter.isCompleted) {
      preferences.sharedPreferencesCompleter.complete(null);
    }
    final handler = _FakeHandler()..startListenerResult = false;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);
    container.read(realTunEnableProvider.notifier).value = true;
    expect(globalState.appState.realTunEnable, isTrue);

    final pending = expectLater(globalState.handleStart(), throwsStateError);
    await tester.pump();
    await pending;
    await tester.pump();

    expect(globalState.appState.realTunEnable, isFalse);
    expect(container.read(realTunEnableProvider), isFalse);
    expect(globalState.startTime, isNull);
    await _flushCoreTimers(tester);
  });
}
