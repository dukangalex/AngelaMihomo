import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/views/proxies/common.dart' as proxies_common;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T466 (the user's call, on the final package): the current
/// node's plain dot on the orbit's bottom arc "does not turn"
/// — make it concentric circles, and let it turn while the
/// delay test runs. The marker keeps the status light's whole
/// contract: centre dot in the resolved status colour, ring
/// around it in the same colour, ring gapped and rotating
/// only while a test is in flight (global test running, or
/// the anchor group's delay entry at the in-flight 0), dead
/// still otherwise — no perpetual animation anywhere.
///
/// The harness mirrors t458's page composition for the hero
/// alone, with two deliberate differences: the visible groups
/// are seeded with the GLOBAL anchor group (t458 leaves the
/// anchor unresolved, so its dot sits at unknown), and the
/// anchor delay lives in a mutable cell behind the
/// getDelayProvider override so a test can move it between
/// the in-flight 0 and a measured value mid-pump. Like t458
/// it stubs todayTrafficProvider to null: since T470 the
/// middle band carries the stats runs, and the traffic leg
/// must settle to its placeholder deterministically instead
/// of riding the live provider's completion timing.
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

class _DelayCell {
  int? value;
  _DelayCell(this.value);
}

/// Fake core transport for the T479 tap test, same shape as
/// the status light's suite: records every invoked method and
/// answers the batch delay request with canned values, held
/// behind [delaysGate] so a run stays in flight while the
/// second tap cancels it. A selection write would show up in
/// [methods] as a `changeProxy` invocation. The stats poll's
/// two reads are answered with empty payloads (both decode
/// to zero values): left unanswered they would hang to
/// their 30-second invoke timeouts and stretch the poll's
/// sequential awaits past any drain.
class _GatedFakeHandler extends ClashHandlerInterface {
  Object? channel = Object();
  final List<String> methods = [];
  Completer<void>? delaysGate;

  int countMethod(String method) => methods.where((m) => m == method).length;

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    methods.add(method);
    if (method == ActionMethod.getConnectionsSummary.name ||
        method == ActionMethod.getMemory.name) {
      Future.microtask(() {
        handleResult(
          ActionResult(
            method: ActionMethod.values.firstWhere((m) => m.name == method),
            data: '',
            id: id,
          ),
        );
      });
    }
    if (method == ActionMethod.asyncTestDelays.name) {
      final params = json.decode(decoded['data'] as String) as Map;
      final targets = (params['targets'] as List).cast<Map>();
      final reply = <Map<String, Object?>>[
        for (final target in targets)
          {
            'name': target['name'] as String,
            'url': target['url'] as String,
            'value': 100,
          },
      ];
      final gate = delaysGate;
      Future.microtask(() async {
        if (gate != null) await gate.future;
        handleResult(
          ActionResult(
            method: ActionMethod.asyncTestDelays,
            data: json.encode(reply),
            id: id,
          ),
        );
      });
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

Future<ProviderContainer> _pumpHero(
  WidgetTester tester, {
  required _DelayCell delay,
}) async {
  await _loadRealFont(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, 914);
  addTearDown(tester.view.reset);
  globalState.appState = AppState(
    brightness: Brightness.light,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    runTime: DateTime.now().millisecondsSinceEpoch - 220000,
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [
      Profile(
        id: 'p1',
        label: 'Kitty Network(1)',
        url: 'https://example.com/sub',
        lastUpdateDate: DateTime.now().subtract(
          const Duration(days: 3, hours: 1),
        ),
        autoUpdateDuration: defaultUpdateDuration,
        currentGroupName: 'GLOBAL',
        subscriptionInfo: SubscriptionInfo(
          upload: 977 * 1024,
          download: 2410 * 1024,
          total: 1024 * 1024 * 1024 * 1024,
          // T493: golden fixtures must not pin a wall-clock date —
          // the expiry line renders BOTH the absolute date and the
          // days-left count, so a relative expire would only fix
          // the days digit while the date string still moves one
          // day per day (now + 353d is 2027-11-22 today,
          // 2027-11-23 tomorrow). Golden fixtures use the model's
          // no-expiry sentinel instead; the dated expiry line
          // stays covered by t455's regex text assertions.
          expire: 0,
        ),
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
  detectionState.state.value = NetworkDetectionState(
    isLoading: false,
    ipInfo: IpInfo(
      ip: '1.2.3.4',
      countryCode: 'US',
      country: 'United States',
      city: 'Boulder',
      asn: 'AS12345',
      asName: 'Example Net',
      isp: 'Example ISP',
    ),
    errorMessage: null,
  );
  final container = ProviderContainer(
    overrides: [
      todayTrafficProvider.overrideWith((ref) async => null),
      currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
      currentGroupsStateProvider.overrideWith(
        (ref) => const GroupsState(
          value: [
            Group(
              type: GroupType.Selector,
              name: 'GLOBAL',
              now: 'node-1',
              all: [Proxy(name: 'node-1', type: 'Trojan')],
            ),
          ],
        ),
      ),
      getProxyCardStateProvider(
        'GLOBAL',
      ).overrideWithValue(const ProxyCardState(proxyName: 'node-1')),
      getDelayProvider(
        proxyName: 'GLOBAL',
      ).overrideWith((ref) => delay.value),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          globalState.appController = AppController(context, ref);
          return MaterialApp(
            locale: const Locale('zh', 'CN'),
            localizationsDelegates: const [AppLocalizations.delegate],
            theme: ThemeData(
              fontFamily: 'NotoSansSC',
              brightness: Brightness.light,
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  Brightness.light,
                ),
              ],
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  globalState.theme = CommonTheme.of(context, 1);
                  globalState.measure = Measure.of(context, 1);
                  return const SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: OrbitHomeHero(),
                  );
                },
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  // Flush the page's one-shot init timers so the frame
  // assertions below measure the marker alone.
  await tester.pump(const Duration(seconds: 6));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  group('T466 当前节点同心圆标记', () {
    testWidgets('可用态: 同心圆在位、无帧推进', (tester) async {
      await _pumpHero(tester, delay: _DelayCell(236));

      expect(find.byKey(const ValueKey('heroArcNode')), findsOneWidget);
      expect(find.byKey(const ValueKey('heroArcNodeLight')), findsOneWidget);
      // At rest the spin controller is stopped: no frame is
      // scheduled once the tree has settled.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(OrbitHomeHero),
        matchesGoldenFile('goldens/t466_node_marker_available_light.png'),
      );
    });

    testWidgets('测速态: 环旋转、帧持续推进', (tester) async {
      await _pumpHero(tester, delay: _DelayCell(0));

      expect(find.byKey(const ValueKey('heroArcNodeLight')), findsOneWidget);
      // The anchor delay sits at the in-flight 0: the ring is
      // spinning, so frames keep being scheduled.
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(OrbitHomeHero),
        matchesGoldenFile('goldens/t466_node_marker_testing_light.png'),
      );
    });

    testWidgets('测速结束: 回静止、无空转', (tester) async {
      final delay = _DelayCell(0);
      final container = await _pumpHero(tester, delay: delay);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isTrue);

      // The measurement lands: status flips testing ->
      // available and the ring must stop dead.
      delay.value = 236;
      container.invalidate(getDelayProvider(proxyName: 'GLOBAL'));
      await tester.pump();
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('T479 点按分工: 标记测速启停、宽区开当前组面板', (tester) async {
      final gate = Completer<void>();
      final handler = _GatedFakeHandler()..delaysGate = gate;
      ClashCore.setHandlerForTesting(handler);
      await _pumpHero(tester, delay: _DelayCell(236));

      // T479 grew the marker's tap zone 46 -> 52 so the two
      // zones read as separate targets; T480 grows it again
      // to 56 with the marker's move to the run's tail.
      expect(
        tester.getSize(find.byKey(const ValueKey('heroArcNodeLight'))),
        const Size(56, 56),
      );

      // The marker starts the global delay test (T479's
      // division, the user's word: tap the concentric marker
      // to test). The tap below is dispatched at the marker
      // zone's centre through the real hit-test stack — the
      // same overlap probe the T476/T478 rounds used: if the
      // middle band's stats targets covered that point, the
      // measurement would never be issued.
      await tester.tap(find.byKey(const ValueKey('heroArcNodeLight')));
      await tester.pump();
      expect(proxies_common.globalDelayTestController.isRunning, isTrue);
      expect(handler.countMethod(ActionMethod.asyncTestDelays.name), 1);
      // Measuring never writes a selection.
      expect(handler.countMethod(ActionMethod.changeProxy.name), 0);

      // A second tap on the marker cancels the in-flight run.
      await tester.tap(find.byKey(const ValueKey('heroArcNodeLight')));
      await tester.pump();
      expect(proxies_common.globalDelayTestController.isRunning, isFalse);
      gate.complete();
      await tester.pump();

      // The wide run (name + delay) opens the group sheet
      // instead: no new measurement is issued and the sheet
      // names the group.
      await tester.tap(find.byKey(const ValueKey('heroArcNode')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('GLOBAL'), findsOneWidget);
      expect(handler.countMethod(ActionMethod.asyncTestDelays.name), 1);
      expect(proxies_common.globalDelayTestController.isRunning, isFalse);
      expect(tester.takeException(), isNull);

      // Close the sheet and run the clock out: every core
      // invoke (the stats poll, this run) leaves a 30-second
      // timeout timer behind that outlives the tree, so it
      // is drained here like the sibling suites drain theirs.
      Navigator.of(
        tester.element(find.byType(OrbitHomeHero)),
      ).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 35));
    });
  });
}
