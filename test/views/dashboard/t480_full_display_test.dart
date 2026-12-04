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

/// T480 (user, real-device acceptance of final4, 2026-12-01):
/// two corrections on the orbit's outer and middle bands.
///
/// 1. The concentric marker still caught stray taps at the
/// head of the node run — it moves to the run's tail, after
/// the delay, keeping a clear gap before it, and grows once
/// more (slot 0.054 → 0.084 of the diameter, tap zone
/// 52 → 56), as large as the outer band holds. The tap
/// division is unchanged: marker tests, the wide run opens
/// the group sheet.
///
/// 2. Every ring readout but the intranet address shows in
/// full: on the real device the memory and traffic values
/// lost their units to an ellipsis ('内存信息 53.37 …',
/// '今日流量 10.94 …'). The runs now fit their spans by
/// shrinking, never by truncating; the intranet face keeps
/// its T470 half-showing.
///
/// The arc runs are painted, not Text widgets, so the
/// full-display assertions read the actual painters out of
/// the tree (their public layout/signature fields, reached
/// dynamically — the painter type itself is private) and
/// rebuild the painted string glyph by glyph: what is
/// asserted is what is on the dial, not a label about it.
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

const _nodeName = '香港-01-高速专线节点';
const _memoryBytes = 55964058; // TrafficValue shows 53.37 MB
const _todayBytes = 11746703564; // TrafficValue shows 10.94 GB
const _connections = 52;

/// Fake core transport: the stats poll's two reads answered
/// with the real-device magnitudes above, and the batch
/// delay request gated like t466's suite so a run stays in
/// flight while the second marker tap cancels it.
class _FakeHandler extends ClashHandlerInterface {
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
    void reply(ActionMethod action, String data) {
      Future.microtask(() {
        handleResult(ActionResult(method: action, data: data, id: id));
      });
    }

    if (method == ActionMethod.getConnectionsSummary.name) {
      reply(
        ActionMethod.getConnectionsSummary,
        json.encode({'total': _connections, 'tcp': 30, 'udp': 22}),
      );
    } else if (method == ActionMethod.getMemory.name) {
      reply(ActionMethod.getMemory, '$_memoryBytes');
    } else if (method == ActionMethod.asyncTestDelays.name) {
      final params = json.decode(decoded['data'] as String) as Map;
      final targets = (params['targets'] as List).cast<Map>();
      final payload = json.encode([
        for (final target in targets)
          {
            'name': target['name'] as String,
            'url': target['url'] as String,
            'value': 100,
          },
      ]);
      final gate = delaysGate;
      Future.microtask(() async {
        if (gate != null) await gate.future;
        handleResult(
          ActionResult(
            method: ActionMethod.asyncTestDelays,
            data: payload,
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

Future<void> _pumpHero(
  WidgetTester tester, {
  required Brightness brightness,
}) async {
  await _loadRealFont(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, 914);
  addTearDown(tester.view.reset);
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    runTime: DateTime.now().millisecondsSinceEpoch - 220000,
    localNetwork: const NetworkInfo(
      type: 'WLAN',
      ip: '192.168.31.100',
      gateway: '192.168.31.1',
      dns: ['192.168.31.1'],
    ),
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
      todayTrafficProvider.overrideWith((ref) async => _todayBytes),
      currentMainGroupNameProvider.overrideWith((ref) => 'GLOBAL'),
      currentGroupsStateProvider.overrideWith(
        (ref) => const GroupsState(
          value: [
            Group(
              type: GroupType.Selector,
              name: 'GLOBAL',
              now: _nodeName,
              all: [Proxy(name: _nodeName, type: 'Trojan')],
            ),
          ],
        ),
      ),
      getProxyCardStateProvider(
        'GLOBAL',
      ).overrideWithValue(const ProxyCardState(proxyName: _nodeName)),
      getDelayProvider(proxyName: 'GLOBAL').overrideWith((ref) => 236),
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
              brightness: brightness,
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  brightness,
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
  // Let the stats item's 1 s init timer land its first poll
  // (memory + connections) against the fake core.
  for (var i = 0; i < 80; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump();
}

/// The arc painters in the tree, reached dynamically (the
/// painter class is private to its library; its layout and
/// signature fields are public).
List<dynamic> _arcPainters(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .where(
        (p) => p != null && p.runtimeType.toString() == '_ArcTextPainter',
      )
      .cast<dynamic>()
      .toList();
}

dynamic _painterBySignature(WidgetTester tester, String prefix) {
  return _arcPainters(
    tester,
  ).firstWhere((p) => (p.signature as String).startsWith(prefix));
}

/// The painted run rebuilt from the layout's items, glyph
/// by glyph; the marker item (no painter) is skipped here
/// and located by [_dotIndex].
String _runText(dynamic painter) {
  final buf = StringBuffer();
  for (final item in painter.layout.items as List) {
    final glyphPainter = (item as dynamic).painter;
    if (glyphPainter != null) {
      buf.write(glyphPainter.text!.toPlainText());
    }
  }
  return buf.toString();
}

int _dotIndex(dynamic painter) {
  final items = painter.layout.items as List;
  return items.indexWhere((item) => (item as dynamic).painter == null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  group('T480 全显示与标记尾置', () {
    testWidgets('真机量级长值: 各读数全文入带、标记在延迟之后', (tester) async {
      final gate = Completer<void>();
      final handler = _FakeHandler()..delaysGate = gate;
      ClashCore.setHandlerForTesting(handler);
      await _pumpHero(tester, brightness: Brightness.light);

      final memoryShow = TrafficValue(value: _memoryBytes).show;
      final todayShow = TrafficValue(value: _todayBytes).show;
      // The magnitudes are the user's own readings.
      expect(memoryShow, '53.37 MB');
      expect(todayShow, '10.94 GB');

      String labelOf(Key key) => tester.getSemantics(find.byKey(key)).label;
      expect(
        labelOf(const ValueKey('heroArcStatMemory')),
        '${appLocalizations.memoryInfo} $memoryShow',
      );
      expect(
        labelOf(const ValueKey('heroArcStatTraffic')),
        '${appLocalizations.todayTraffic} $todayShow',
      );
      expect(
        labelOf(const ValueKey('heroArcStatConnections')),
        '${appLocalizations.connection} $_connections',
      );
      expect(
        labelOf(const ValueKey('heroArcStatIntranet')),
        '${appLocalizations.intranetIP} 192.16…',
      );

      // What is painted is what is asserted: every run in
      // full, no truncation ellipsis anywhere but the
      // intranet mask itself.
      final memoryRun = _runText(_painterBySignature(tester, 'statMem|'));
      expect(memoryRun, '${appLocalizations.memoryInfo} $memoryShow');
      final bottomRun = _runText(_painterBySignature(tester, 'statBottom|'));
      expect(
        bottomRun,
        '${appLocalizations.todayTraffic} $todayShow · '
        '${appLocalizations.connection} $_connections',
      );
      final intranetRun = _runText(_painterBySignature(tester, 'statIp|'));
      expect(intranetRun, '${appLocalizations.intranetIP} 192.16…');
      final groupRun = _runText(_painterBySignature(tester, 'group|'));
      expect(groupRun, 'GLOBAL · United States · Boulder');
      for (final painter in _arcPainters(tester)) {
        final signature = painter.signature as String;
        if (signature.startsWith('statIp|')) continue;
        expect(
          _runText(painter),
          isNot(contains('…')),
          reason: 'run $signature must show in full',
        );
      }

      // The marker is the node run's last item, standing
      // clear of the delay's last glyph: the pre-dot item's
      // advance carries the gap on top of its width and the
      // letter spacing (16 * scale at fit 1, so well over
      // the bare spacing at any fit above the floor).
      final nodePainter = _painterBySignature(tester, 'node|');
      expect(_runText(nodePainter), '$_nodeName 236 ms');
      final items = nodePainter.layout.items as List;
      expect(_dotIndex(nodePainter), items.length - 1);
      final beforeDot = items[items.length - 2] as dynamic;
      expect(beforeDot.advance - beforeDot.width, greaterThan(12));

      // The marker's tap zone grew with it (T480: 52 -> 56).
      expect(
        tester.getSize(find.byKey(const ValueKey('heroArcNodeLight'))),
        const Size(56, 56),
      );

      await expectLater(
        find.byType(OrbitHomeHero),
        matchesGoldenFile('goldens/t480_full_display_light.png'),
      );

      // Probe at the new position: the tap below lands on
      // the marker zone's centre through the real hit-test
      // stack — if the middle band's connections target
      // covered that point, no measurement would be issued.
      await tester.tap(find.byKey(const ValueKey('heroArcNodeLight')));
      await tester.pump();
      expect(proxies_common.globalDelayTestController.isRunning, isTrue);
      expect(handler.countMethod(ActionMethod.asyncTestDelays.name), 1);
      expect(handler.countMethod(ActionMethod.changeProxy.name), 0);

      await tester.tap(find.byKey(const ValueKey('heroArcNodeLight')));
      await tester.pump();
      expect(proxies_common.globalDelayTestController.isRunning, isFalse);
      gate.complete();
      await tester.pump();

      // The wide run still opens the group sheet, and issues
      // no measurement of its own.
      await tester.tap(find.byKey(const ValueKey('heroArcNode')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(handler.countMethod(ActionMethod.asyncTestDelays.name), 1);
      expect(tester.takeException(), isNull);

      Navigator.of(tester.element(find.byType(OrbitHomeHero))).pop();
      await tester.pump();
      // Drain the core invokes' 30-second timeout timers,
      // like the sibling suites.
      await tester.pump(const Duration(seconds: 35));
    });

    testWidgets('深色: 同值全显黄金图', (tester) async {
      ClashCore.setHandlerForTesting(_FakeHandler());
      await _pumpHero(tester, brightness: Brightness.dark);

      final bottomRun = _runText(_painterBySignature(tester, 'statBottom|'));
      expect(bottomRun, isNot(contains('…')));
      final nodePainter = _painterBySignature(tester, 'node|');
      expect(_runText(nodePainter), '$_nodeName 236 ms');
      expect(
        _dotIndex(nodePainter),
        (nodePainter.layout.items as List).length - 1,
      );
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(OrbitHomeHero),
        matchesGoldenFile('goldens/t480_full_display_dark.png'),
      );
      await tester.pump(const Duration(seconds: 35));
    });
  });
}
