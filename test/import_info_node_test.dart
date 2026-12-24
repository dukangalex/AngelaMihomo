import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Chain.36 release-gate fixes 2-4: profile import failures speak
/// one localised sentence with the original folded away, and
/// subscription info nodes （剩余流量/套餐到期 notices) never present
/// as the current node nor take part in delay tests.

class _FakeHandler extends ClashHandlerInterface {
  Object? channel = Object();
  final List<String> testedNames = [];

  @override
  Future<Object?> sendMessage(String message) async {
    final decoded = json.decode(message) as Map<String, dynamic>;
    final id = decoded['id'] as String;
    final method = decoded['method']?.toString() ?? '';
    if (method == ActionMethod.asyncTestDelays.name) {
      final params = json.decode(decoded['data'] as String) as Map;
      final targets = (params['targets'] as List).cast<Map>();
      final reply = <Map<String, Object?>>[];
      for (final target in targets) {
        final name = target['name'] as String;
        testedNames.add(name);
        reply.add({'name': name, 'url': target['url'], 'value': 42});
      }
      Future.microtask(() {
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

const _infoTraffic = '剩余流量：100 GB';
const _infoExpire = '套餐到期：2027-01-01';

List<Group> _fixtureGroups() {
  return const [
    Group(
      type: GroupType.URLTest,
      name: '自动选择',
      // The core's post-restart landing: the first member, an info
      // node, before any health check moves the group.
      now: _infoTraffic,
      all: [
        Proxy(name: _infoTraffic, type: 'Shadowsocks'),
        Proxy(name: _infoExpire, type: 'Shadowsocks'),
        Proxy(name: 'HK-01', type: 'Trojan'),
        Proxy(name: 'HK-02', type: 'Trojan'),
      ],
    ),
    Group(
      type: GroupType.Selector,
      name: '默认代理',
      now: '自动选择',
      all: [
        Proxy(name: '自动选择', type: 'URLTest'),
        Proxy(name: _infoTraffic, type: 'Shadowsocks'),
        Proxy(name: 'US-01', type: 'Vless'),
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
        selectedMap: {'默认代理': '自动选择'},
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

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  group('isInfoNodeName', () {
    test('recognises account notices', () {
      expect(isInfoNodeName(_infoTraffic), isTrue);
      expect(isInfoNodeName(_infoExpire), isTrue);
      expect(isInfoNodeName('官网：example.com'), isTrue);
      expect(isInfoNodeName('已用流量：10 GB'), isTrue);
    });

    test('recognises domain-announcement notices', () {
      // The combined2 spare-device failure: a 域名发布页-class entry
      // sat first in its groups, became the landing after a
      // restart, and showed as the current node — the converter
      // strong tier alone never matched it.
      expect(isInfoNodeName('域名发布页'), isTrue);
      expect(isInfoNodeName('🇭🇰 香港域名发布页'), isTrue);
      expect(isInfoNodeName('最新域名：example.com'), isTrue);
      expect(isInfoNodeName('永久域名 example.com'), isTrue);
      expect(isInfoNodeName('备用域名：example.com'), isTrue);
      expect(isInfoNodeName('防失联地址：example.com'), isTrue);
      expect(isInfoNodeName('防失聯：example.com'), isTrue);
      expect(isInfoNodeName('导航页 example.com'), isTrue);
      expect(isInfoNodeName('本站地址 example.com'), isTrue);
      expect(isInfoNodeName('域名：example.com'), isTrue);
      expect(isInfoNodeName('域名發布頁'), isTrue);
    });

    test('real nodes stay real, broad-filter words included', () {
      expect(isInfoNodeName('HK-01'), isFalse);
      expect(isInfoNodeName('🇭🇰 香港-备用'), isFalse);
      expect(isInfoNodeName('日本-更新线'), isFalse);
      // The announcement extension is compound-only: each of its
      // words alone is a word real nodes carry.
      expect(isInfoNodeName('香港-发布线'), isFalse);
      expect(isInfoNodeName('台湾-最新线路'), isFalse);
      expect(isInfoNodeName('美国-永久免费'), isFalse);
      expect(isInfoNodeName('香港-导航'), isFalse);
      expect(isInfoNodeName('本站-香港01'), isFalse);
      expect(isInfoNodeName('香港域名优化-01'), isFalse);
      expect(isInfoNodeName(''), isFalse);
    });

    test('group entries are exempt whatever they are named', () {
      expect(isInfoNode('订阅组', 'Selector'), isFalse);
      expect(isInfoNode(_infoTraffic, 'Shadowsocks'), isTrue);
    });
  });

  group('getCurrentSelectedName never presents an info node', () {
    test('computed group landed on info shows first real member', () {
      final group = _fixtureGroups().first;
      expect(group.getCurrentSelectedName(''), 'HK-01');
    });

    test('selector landed on info shows the stored real selection', () {
      const group = Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: _infoTraffic,
        all: [
          Proxy(name: _infoTraffic, type: 'Shadowsocks'),
          Proxy(name: 'HK-01', type: 'Trojan'),
          Proxy(name: 'HK-02', type: 'Trojan'),
        ],
      );
      expect(group.getCurrentSelectedName('HK-02'), 'HK-02');
      expect(group.getCurrentSelectedName(''), 'HK-01');
    });

    test('a group of only info nodes keeps its landing', () {
      const group = Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: _infoTraffic,
        all: [Proxy(name: _infoTraffic, type: 'Shadowsocks')],
      );
      expect(group.getCurrentSelectedName(''), _infoTraffic);
    });

    test('fallback landed on a domain-announcement shows a real node', () {
      const group = Group(
        type: GroupType.Fallback,
        name: '故障转移',
        now: '域名发布页',
        all: [
          Proxy(name: '域名发布页', type: 'Shadowsocks'),
          Proxy(name: '🇭🇰 香港-备用', type: 'Trojan'),
        ],
      );
      expect(group.getCurrentSelectedName(''), '🇭🇰 香港-备用');
    });

    test('ordinary landings are untouched', () {
      const group = Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: 'HK-02',
        all: [
          Proxy(name: _infoTraffic, type: 'Shadowsocks'),
          Proxy(name: 'HK-02', type: 'Trojan'),
        ],
      );
      expect(group.getCurrentSelectedName('HK-02'), 'HK-02');
    });
  });

  group('profileImportFailurePartsOf', () {
    test('DioException becomes one sentence plus folded, masked detail', () {
      final error = DioException(
        requestOptions: RequestOptions(
          path: 'https://example.com/sub?token=secret-token-value',
        ),
        type: DioExceptionType.connectionTimeout,
        message: 'The connection took longer than expected.',
      );
      final parts = profileImportFailurePartsOf(error);
      expect(parts.summary, appLocalizations.importFailed);
      expect(parts.summary, isNot(contains('DioException')));
      expect(parts.detail, contains('DioException'));
      expect(parts.detail, isNot(contains('secret-token-value')));
    });

    test('HTTP status keeps its dedicated one-sentence wording', () {
      final error = DioException(
        requestOptions: RequestOptions(path: 'https://example.com/sub'),
        response: Response(
          requestOptions: RequestOptions(path: 'https://example.com/sub'),
          statusCode: 403,
        ),
        type: DioExceptionType.badResponse,
        message:
            'This exception was thrown because the response has a status '
            'code of 403 and RequestOptions.validateStatus was configured '
            'to throw for this status code.',
      );
      final parts = profileImportFailurePartsOf(error);
      expect(parts.summary, appLocalizations.profileImportFailed('403'));
      expect(parts.detail, contains('status code of 403'));
    });
  });

  group('delay tests skip info nodes', () {
    test('delayTestHasTargets ignores info-only members', () {
      expect(
        delayTestHasTargets(const [
          (name: _infoTraffic, type: 'Shadowsocks'),
          (name: _infoExpire, type: 'Shadowsocks'),
        ]),
        isFalse,
      );
      expect(
        delayTestHasTargets(const [
          (name: _infoTraffic, type: 'Shadowsocks'),
          (name: 'HK-01', type: 'Trojan'),
        ]),
        isTrue,
      );
    });

    testWidgets('global run neither measures nor counts info nodes', (
      tester,
    ) async {
      final handler = _FakeHandler();
      ClashCore.setHandlerForTesting(handler);
      await _pumpHarness(tester);

      final controller = GlobalDelayTestController();
      await globalDelayTest(controller: controller);
      await tester.pump();

      expect(handler.testedNames.toSet(), {'HK-01', 'HK-02', 'US-01'});
      expect(controller.total, 3);
      expect(controller.completed, 3);
      expect(controller.failed, 0);

      // The home node line resolves through the info landing to a
      // real node.
      final state = globalState.appController.getProxyCardState('默认代理');
      expect(state.proxyName, 'HK-01');

      await tester.pump(const Duration(seconds: 30));
    });
  });

  group('recordedFailureSummaryOf (managed.js status line)', () {
    test('recorded DioException reads as one connectivity sentence', () {
      // The core-not-running shape recorded in the channel meta.
      const recorded =
          'DioException [connection error]: The connection errored: '
          'Connection refused. This indicates an error which most '
          'likely cannot be solved by the library.';
      final summary = recordedFailureSummaryOf(
        recorded,
        fallback: appLocalizations.geoDataUpdateFailed,
      );
      expect(summary, appLocalizations.connectivityFailedRemedy);
      expect(summary, isNot(contains('DioException')));
    });

    test('internal recorded reasons fall back to the caller sentence', () {
      expect(
        recordedFailureSummaryOf(
          'manifest signature verification failed',
          fallback: appLocalizations.geoDataUpdateFailed,
        ),
        appLocalizations.geoDataUpdateFailed,
      );
    });

    test('interrupted and dedicated classes keep their summary', () {
      expect(
        recordedFailureSummaryOf(
          'download failed: unexpected EOF',
          fallback: appLocalizations.geoDataUpdateFailed,
        ),
        appLocalizations.coreNodeConnectFailed,
      );
      expect(
        recordedFailureSummaryOf(
          'tun start failed: boom',
          fallback: appLocalizations.geoDataUpdateFailed,
        ),
        appLocalizations.tunStartFailed,
      );
    });
  });

  test('no dialog pastes failureNoticeOf raw text into its body', () {
    // Regression guard for the combined2 device finding: the URL
    // import dialog used failureNoticeOf (summary + raw original in
    // one string) as its message, so the DioException text showed
    // unfolded, while the node-file import folded it via detail.
    // Every showMessage call must pass summary + detail instead.
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path.contains('l10n')) continue;
      final source = entity.readAsStringSync();
      var index = 0;
      while (true) {
        index = source.indexOf('showMessage(', index);
        if (index < 0) break;
        final end = index + 500 > source.length ? source.length : index + 500;
        if (source.substring(index, end).contains('failureNoticeOf(')) {
          offenders.add(entity.path);
        }
        index += 'showMessage('.length;
      }
    }
    expect(offenders, isEmpty);
  });

  testWidgets('import dialog shows one sentence, original folded', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(body: SizedBox()),
        ),
      ),
    );
    final parts = profileImportFailurePartsOf(
      DioException(
        requestOptions: RequestOptions(path: 'https://example.com/sub'),
        type: DioExceptionType.connectionTimeout,
        message: 'The connection took longer than expected.',
      ),
    );
    unawaited(
      globalState.showMessage(
        title: appLocalizations.add,
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(parts.summary), findsOneWidget);
    expect(find.textContaining('DioException'), findsNothing);
    expect(find.text(appLocalizations.toastViewDetail), findsOneWidget);

    await tester.tap(find.text(appLocalizations.toastViewDetail));
    await tester.pumpAndSettle();
    expect(find.textContaining('DioException'), findsOneWidget);
  });
}
