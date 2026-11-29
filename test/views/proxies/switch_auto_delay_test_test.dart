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

/// T370 integration tests: an explicit selection change through
/// [AppController.changeProxy] — the funnel every switch entry point
/// (proxies page, dashboard sheet, tray) ends in — must queue exactly
/// one delay test for the node the group lands on, through the same
/// core call a manual test makes. Rapid consecutive switches measure
/// only the final landing; a failed probe lands as a visible -1
/// (rendered "Timeout"), never as a missing readout.
///
/// Fake core transport: records every invoked method, answers the
/// selection write, the connection close and the single-node delay
/// request with canned values (or an empty reply in failure mode).
class _FakeHandler extends ClashHandlerInterface {
  Object? channel = Object();
  final List<String> methods = [];
  final List<({String name, String url})> delayCalls = [];
  final Map<String, int> cannedDelays;
  bool failDelay = false;

  _FakeHandler(this.cannedDelays);

  int countMethod(String method) => methods.where((m) => m == method).length;

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    methods.add(method);
    void reply(Object? data) {
      Future.microtask(() {
        handleResult(ActionResult(method: _method(method), data: data, id: id));
      });
    }

    switch (method) {
      case 'changeProxy':
        reply('');
      case 'closeGroupConnections':
        reply(true);
      case 'asyncTestDelay':
        final params = json.decode(decoded['data'] as String) as Map;
        final name = params['proxy-name'] as String;
        final url = params['test-url'] as String;
        delayCalls.add((name: name, url: url));
        if (failDelay) {
          // An empty reply is the core-side failure shape that makes
          // ClashCore.getDelay throw.
          reply('');
        } else {
          reply(
            json.encode({
              'name': name,
              'url': url,
              'value': cannedDelays[name] ?? 100,
            }),
          );
        }
      default:
        break;
    }
    return channel;
  }

  ActionMethod _method(String name) =>
      ActionMethod.values.firstWhere((m) => m.name == name);

  @override
  Future<bool> preload() async => true;

  @override
  FutureOr<void> reStart() {}

  @override
  FutureOr<bool> destroy() => true;
}

const _entryTestUrl = 'https://example.com/204';

List<Group> _fixtureGroups() {
  return const [
    Group(
      type: GroupType.Selector,
      name: '入口组',
      testUrl: _entryTestUrl,
      now: 'HK-02',
      all: [
        Proxy(name: 'HK-01', type: 'Trojan'),
        Proxy(name: 'HK-02', type: 'Trojan'),
      ],
    ),
    Group(
      type: GroupType.Selector,
      name: '出口组',
      now: 'US-01',
      all: [
        Proxy(name: 'US-01', type: 'Shadowsocks'),
        Proxy(name: '入口组', type: 'Selector'),
      ],
    ),
  ];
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
    groups: _fixtureGroups(),
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        selectedMap: {'入口组': 'HK-02', '出口组': 'US-01'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              globalState.measure = Measure.of(context, 1);
              ref.watch(groupsProvider);
              ref.watch(selectedMapProvider);
              ref.watch(delayDataSourceProvider);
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

/// Drives one user switch exactly like the real entry points do:
/// selection mirror first, then the controller funnel.
Future<void> _switch(
  WidgetTester tester,
  String groupName,
  String proxyName,
) async {
  final appController = globalState.appController;
  appController.updateCurrentSelectedMap(groupName, proxyName);
  final pending = appController.changeProxy(
    groupName: groupName,
    proxyName: proxyName,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await pending;
}

/// Lets the scheduler's settle window (500 ms) elapse, the delay
/// request round-trip, and the result store's flush timer (300 ms).
Future<void> _drain(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Every core invoke leaves a 30 s watchdog timer behind (safeFuture
/// never cancels it); flush past it so the test binding's
/// no-pending-timers invariant holds, as the other fake-core suites
/// do.
Future<void> _flushCoreTimers(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 35));
  await tester.pump();
}

void main() {
  testWidgets('a switch measures the landed node once, through the '
      'manual-test core call', (tester) async {
    final handler = _FakeHandler({'HK-01': 66, 'HK-02': 42});
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);

    await _switch(tester, '入口组', 'HK-01');
    expect(handler.countMethod('changeProxy'), 1);
    expect(handler.delayCalls, isEmpty);

    await _drain(tester);

    expect(handler.delayCalls, [(name: 'HK-01', url: _entryTestUrl)]);
    expect(container.read(getDelayProvider(proxyName: '入口组')), 66);
    await _flushCoreTimers(tester);
  });

  testWidgets('rapid consecutive switches measure only the final '
      'landing', (tester) async {
    final handler = _FakeHandler({'HK-01': 66, 'HK-02': 42});
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);

    await _switch(tester, '入口组', 'HK-01');
    await _switch(tester, '入口组', 'HK-02');
    expect(handler.countMethod('changeProxy'), 2);

    await _drain(tester);

    expect(handler.delayCalls, [(name: 'HK-02', url: _entryTestUrl)]);
    expect(container.read(getDelayProvider(proxyName: '入口组')), 42);
    await _flushCoreTimers(tester);
  });

  testWidgets('a failed probe lands as a visible failure value', (
    tester,
  ) async {
    final handler = _FakeHandler({'HK-01': 66})..failDelay = true;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);

    await _switch(tester, '入口组', 'HK-01');
    await _drain(tester);

    expect(handler.delayCalls, [(name: 'HK-01', url: _entryTestUrl)]);
    // -1 is what the cards render as "Timeout": a visible failure,
    // not a silently missing readout.
    expect(container.read(getDelayProvider(proxyName: '入口组')), -1);
    await _flushCoreTimers(tester);
  });

  testWidgets('no switch means no delay test', (tester) async {
    final handler = _FakeHandler({'HK-01': 66, 'HK-02': 42});
    ClashCore.setHandlerForTesting(handler);
    await _pumpHarness(tester);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(handler.delayCalls, isEmpty);
    expect(handler.countMethod('asyncTestDelay'), 0);
  });
}
