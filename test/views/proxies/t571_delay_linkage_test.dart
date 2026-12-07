// T571: the home node line's delay-test chain — the manual tap,
// the refresh-linked test (T552) and the shared delay store.
//
// User report (2026-12-07): the current-node test button sometimes
// does not keep up with the refresh button's linked test, and
// sometimes does not respond at all.
//
// Diagnosis these tests pin down:
//  * A group/global test cancelled mid-flight discards its results
//    through the epoch guard, but the in-flight placeholders
//    (value 0) it wrote into the shared delay store are only
//    dropped on the controller's own cancel path — the global
//    run's cancel (cancelGlobalDelayTest) never drops them, so
//    every affected readout, the home node line included, shows
//    "testing" forever: a busy state that never clears.
//  * The single-node path itself (placeholder -> measured value)
//    is sound and is characterised here so the fix cannot regress
//    it.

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
import 'package:angelamihomo/views/proxies/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fake core transport: answers single and batch delay requests
/// with canned values, or withholds the reply until the test
/// releases it (an in-flight probe).
class _FakeHandler extends ClashHandlerInterface {
  Object? channel = Object();
  final List<String> methods = [];
  final List<({String name, String url})> singleCalls = [];
  final List<({String name, String url})> batchCalls = [];
  final Map<String, int> cannedSingles = {};
  final Map<String, int> cannedBatch = {};
  bool withholdSingles = false;
  bool withholdBatch = false;
  final List<({String id, String name, String url})> _pendingSingles = [];
  final List<({String id, List<({String name, String url})> targets})>
  _pendingBatches = [];

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    methods.add(method);
    if (method == ActionMethod.asyncTestDelay.name) {
      final params = json.decode(decoded['data'] as String) as Map;
      final name = params['proxy-name'] as String;
      final url = params['test-url'] as String;
      singleCalls.add((name: name, url: url));
      if (withholdSingles) {
        _pendingSingles.add((id: id, name: name, url: url));
      } else {
        _replySingle(id, name, url, cannedSingles[name] ?? 100);
      }
    } else if (method == ActionMethod.asyncTestDelays.name) {
      final params = json.decode(decoded['data'] as String) as Map;
      final targets = [
        for (final target in (params['targets'] as List).cast<Map>())
          (name: target['name'] as String, url: target['url'] as String),
      ];
      batchCalls.addAll(targets);
      if (withholdBatch) {
        _pendingBatches.add((id: id, targets: targets));
      } else {
        _replyBatch(id, targets);
      }
    }
    return channel;
  }

  void _replySingle(String id, String name, String url, int value) {
    Future.microtask(() {
      handleResult(
        ActionResult(
          method: ActionMethod.asyncTestDelay,
          data: json.encode({'name': name, 'url': url, 'value': value}),
          id: id,
        ),
      );
    });
  }

  void _replyBatch(
    String id,
    List<({String name, String url})> targets, [
    Map<String, int>? values,
  ]) {
    Future.microtask(() {
      handleResult(
        ActionResult(
          method: ActionMethod.asyncTestDelays,
          data: json.encode([
            for (final target in targets)
              {
                'name': target.name,
                'url': target.url,
                'value':
                    values?[target.name] ?? cannedBatch[target.name] ?? 100,
              },
          ]),
          id: id,
        ),
      );
    });
  }

  void releaseSingle(String name, int value) {
    final index = _pendingSingles.indexWhere((p) => p.name == name);
    final pending = _pendingSingles.removeAt(index);
    _replySingle(pending.id, pending.name, pending.url, value);
  }

  void releaseBatches() {
    final pending = List.of(_pendingBatches);
    _pendingBatches.clear();
    for (final batch in pending) {
      _replyBatch(batch.id, batch.targets);
    }
  }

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
              ref.watch(runTimeProvider);
              ref.watch(patchClashConfigProvider);
              ref.watch(currentMainGroupNameProvider);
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

bool _storeHasTestingPlaceholder(ProviderContainer container) {
  final map = container.read(delayDataSourceProvider);
  return map.values.any((delays) => delays.values.any((value) => value == 0));
}

void main() {
  testWidgets('manual test: the placeholder shows, then the value lands', (
    tester,
  ) async {
    final handler = _FakeHandler();
    handler.withholdSingles = true;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);

    // The exact call the home node line's test button makes for
    // the main group: it resolves to the group's selected leaf.
    final probe = testSwitchedGroupDelay('入口组');
    await tester.pump(const Duration(milliseconds: 1));
    expect(handler.singleCalls, [(name: 'HK-02', url: _entryTestUrl)]);
    expect(
      container.read(delayDataSourceProvider)[_entryTestUrl]?['HK-02'],
      0,
      reason: 'the in-flight placeholder is the line testing signal',
    );

    handler.releaseSingle('HK-02', 42);
    await probe;
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(delayDataSourceProvider)[_entryTestUrl]?['HK-02'], 42);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('cancelling a global run leaves no testing placeholder behind', (
    tester,
  ) async {
    final handler = _FakeHandler();
    handler.withholdBatch = true;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);

    // A global linked run (the proxies page / status light engine)
    // starts and writes its in-flight placeholders.
    final run = globalDelayTest();
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      _storeHasTestingPlaceholder(container),
      isTrue,
      reason: 'the run is in flight: placeholders stand in the store',
    );
    expect(globalDelayTestController.isRunning, isTrue);

    // The user cancels the run, and only then do the core's
    // measurements come back: the epoch guard discards them.
    cancelGlobalDelayTest();
    handler.releaseBatches();
    await run;
    await tester.pump(const Duration(milliseconds: 400));

    expect(globalDelayTestController.phase, GlobalDelayTestPhase.idle);
    expect(
      _storeHasTestingPlaceholder(container),
      isFalse,
      reason:
          'a cancelled run must not leave the shared store in the '
          'testing state forever — the home node line reads the '
          'same store and would show 测速中 with a pulsing button '
          'until the app restarts',
    );
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('dropTesting reports whether a placeholder was dropped', (
    tester,
  ) async {
    ClashCore.setHandlerForTesting(_FakeHandler());
    final container = await _pumpHarness(tester);
    final store = container.read(delayDataSourceProvider.notifier);

    expect(store.dropTesting(), isFalse, reason: 'nothing in flight');
    store.setDelay(
      const Delay(url: _entryTestUrl, name: 'HK-02', value: 0),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(_storeHasTestingPlaceholder(container), isTrue);
    expect(
      store.dropTesting(),
      isTrue,
      reason: 'a dropped placeholder means a measurement died mid-flight',
    );
    expect(_storeHasTestingPlaceholder(container), isFalse);
    expect(store.dropTesting(), isFalse, reason: 'already clean');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a reload that kills an in-flight probe re-measures after '
      'the apply', (tester) async {
    final handler = _FakeHandler();
    handler.withholdSingles = true;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);
    container.read(runTimeProvider.notifier).value = 1;
    final controller = globalState.appController;

    // The user taps the test button: a probe is in flight, its
    // placeholder stands in the store.
    final probe = testSwitchedGroupDelay('入口组');
    await tester.pump(const Duration(milliseconds: 1));
    expect(handler.singleCalls, [(name: 'HK-02', url: _entryTestUrl)]);
    expect(_storeHasTestingPlaceholder(container), isTrue);

    // A config reload lands mid-probe and tears the test down
    // exactly as production does (the controller's complete
    // cancel): the placeholder is dropped and the death is
    // recorded for the post-apply step.
    controller.cancelDelayTestsCompletely();
    expect(_storeHasTestingPlaceholder(container), isFalse);

    // The orphaned measurement finally answers: the epoch guard
    // discards it, so the store must not take its value.
    handler.releaseSingle('HK-02', 999);
    await probe;
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(delayDataSourceProvider)[_entryTestUrl]?['HK-02'], isNot(999));
    expect(handler.singleCalls.length, 1, reason: 'no re-test yet');

    // The apply has landed: the post-apply step re-measures the
    // current node, so the tap the user made is answered after
    // all — a fresh probe, whose value lands.
    controller.testCurrentNodeAfterApply();
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      handler.singleCalls.length,
      2,
      reason: 'the killed measurement is re-taken after the apply',
    );
    expect(_storeHasTestingPlaceholder(container), isTrue);
    handler.releaseSingle('HK-02', 55);
    await tester.pump(const Duration(milliseconds: 400));
    expect(container.read(delayDataSourceProvider)[_entryTestUrl]?['HK-02'], 55);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 30));
  });

  testWidgets('the armed linked test fires after the apply and is '
      'consumed', (tester) async {
    final handler = _FakeHandler();
    handler.cannedSingles['HK-02'] = 66;
    ClashCore.setHandlerForTesting(handler);
    final container = await _pumpHarness(tester);
    container.read(runTimeProvider.notifier).value = 1;
    final controller = globalState.appController;

    // Nothing armed, nothing dropped: the post-apply step is
    // silent — a plain apply must not invent a measurement.
    controller.testCurrentNodeAfterApply();
    await tester.pump(const Duration(milliseconds: 1));
    expect(handler.singleCalls, isEmpty);

    // An update of the current profile armed its linked test
    // (the provider is what updateProfile sets): the post-apply
    // step fires it and consumes the arm.
    container.read(linkedDelayTestArmProvider.notifier).state = 'p';
    controller.testCurrentNodeAfterApply();
    await tester.pump(const Duration(milliseconds: 400));
    expect(handler.singleCalls, [(name: 'HK-02', url: _entryTestUrl)]);
    expect(container.read(delayDataSourceProvider)[_entryTestUrl]?['HK-02'], 66);
    expect(container.read(linkedDelayTestArmProvider), isNull);

    // An arm left by a profile that is no longer current is
    // consumed without firing.
    container.read(linkedDelayTestArmProvider.notifier).state = 'other';
    controller.testCurrentNodeAfterApply();
    await tester.pump(const Duration(milliseconds: 1));
    expect(handler.singleCalls.length, 1, reason: 'no second probe');
    expect(container.read(linkedDelayTestArmProvider), isNull);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(seconds: 30));
  });
}
