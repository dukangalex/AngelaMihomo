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

void main() {
  test('C8+m7: bundle stamps split checked vs updated ages', () {
    final previous = DateTime(2026, 1, 1);
    final checked = DateTime(2026, 1, 1, 12);
    final now = DateTime(2026, 1, 2);
    // Member failure: neither age moves.
    var stamps = bundleStamps(
      previousUpdate: previous,
      previousChecked: checked,
      refresh: true,
      failures: const {'m1': 'boom'},
      changed: true,
      now: now,
    );
    expect(stamps.lastUpdateDate, previous);
    expect(stamps.lastCheckedDate, checked);
    // Failure-free refresh, content unchanged: checked moves only.
    stamps = bundleStamps(
      previousUpdate: previous,
      previousChecked: checked,
      refresh: true,
      failures: const {},
      changed: false,
      now: now,
    );
    expect(stamps.lastUpdateDate, previous);
    expect(stamps.lastCheckedDate, now);
    // Failure-free refresh, content changed: both move.
    stamps = bundleStamps(
      previousUpdate: previous,
      previousChecked: checked,
      refresh: true,
      failures: const {},
      changed: true,
      now: now,
    );
    expect(stamps.lastUpdateDate, now);
    expect(stamps.lastCheckedDate, now);
    // Plain regeneration claims no check.
    stamps = bundleStamps(
      previousUpdate: previous,
      previousChecked: checked,
      refresh: false,
      failures: const {},
      changed: false,
      now: now,
    );
    expect(stamps.lastUpdateDate, previous);
    expect(stamps.lastCheckedDate, checked);
  });

  test('m6: cleared settings keep user data, reset the rest', () {
    const profile = Profile(id: 'p1', autoUpdateDuration: Duration(hours: 1));
    final previous = Config(
      themeProps: defaultThemeProps,
      networkProps: defaultNetworkProps,
      profiles: const [profile],
      currentProfileId: 'p1',
      overrideDns: true,
      healthCheckTimeout: 1234,
      nodeExcludeFilter: 'x',
    );
    final cleared = clearedAppSettingsConfig(previous);
    expect(cleared.profiles, [profile]);
    expect(cleared.currentProfileId, 'p1');
    expect(cleared.scriptProps, previous.scriptProps);
    expect(cleared.nodes, previous.nodes);
    expect(cleared.overrideDns, isFalse);
    expect(cleared.healthCheckTimeout, 5000);
    expect(cleared.nodeExcludeFilter, '');
    expect(cleared.appSetting.developerMode, isFalse);
  });

  testWidgets('C7: core-refused switch rolls selectedMap back and runs '
      'no success side-effects', (tester) async {
    final handler = _FakeHandler()..changeProxyError = 'Not found group';
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);
    final appController = globalState.appController;
    final checkIpBefore = container.read(checkIpNumProvider);

    appController.updateCurrentSelectedMap('GroupA', 'NodeA');
    expect(container.read(selectedMapProvider)['GroupA'], 'NodeA');
    final ok = await appController.changeProxy(
      groupName: 'GroupA',
      proxyName: 'NodeA',
    );
    await tester.pump();

    expect(ok, isFalse);
    expect(container.read(selectedMapProvider)['GroupA'], 'NodeB');
    expect(handler.countMethod('closeGroupConnections'), 0);
    expect(container.read(checkIpNumProvider), checkIpBefore);
    // No switch delay test was queued either.
    await tester.pump(const Duration(seconds: 2));
    expect(handler.countMethod('asyncTestDelay'), 0);
    await _flushCoreTimers(tester);
  });
}
