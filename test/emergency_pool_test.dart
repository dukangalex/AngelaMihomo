import 'package:angelamihomo/common/emergency_pool.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// T692 emergency entry pool: the spec's hard rules as tests —
// off by default with zero network work, validation before
// admission, grading, failure eviction, pool cap, short TTL,
// chain-entry-only patch shape, and no pre-seeded sources.
Map<String, dynamic> node(String name, String server, {String type = 'ss'}) => {
  'name': name,
  'type': type,
  'server': server,
  'port': 8388,
  'cipher': 'aes-128-gcm',
  'password': 'p-$server',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = EmergencyPoolStore.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store.resetForTesting();
    store.onPoolChanged = null;
    await store.ensureLoaded();
  });

  group('candidates', () {
    test('refuses actions, unknown types and pre-chained nodes', () {
      expect(
        EmergencyPoolCandidates.admit(node('a', 'a.example', type: 'direct')),
        isNull,
      );
      expect(
        EmergencyPoolCandidates.admit(node('a', 'a.example', type: 'reject')),
        isNull,
      );
      expect(
        EmergencyPoolCandidates.admit(node('a', 'a.example', type: 'unknown')),
        isNull,
      );
      expect(
        EmergencyPoolCandidates.admit({
          ...node('a', 'a.example'),
          'dialer-proxy': 'someone-else',
        }),
        isNull,
      );
      expect(
        EmergencyPoolCandidates.admit({...node('a', 'a.example'), 'port': 0}),
        isNull,
      );
      expect(EmergencyPoolCandidates.admit(node('a', 'a.example')), isNotNull);
    });

    test('de-duplicates republication and caps the testing budget', () {
      final prepared = EmergencyPoolCandidates.prepare([
        node('ad-name-1', 'a.example'),
        node('ad-name-2', 'a.example'),
        for (var i = 0; i < 100; i++) node('n$i', 'h$i.example'),
      ]);
      expect(prepared.length, EmergencyPoolLimits.candidateCap);
      expect(prepared.where((p) => p['server'] == 'a.example').length, 1);
    });

    test('source URLs must be https without credentials', () {
      expect(emergencyPoolSourceError('https://example.com/n.yaml'), isNull);
      expect(emergencyPoolSourceError('http://example.com/n.yaml'), isNotNull);
      expect(
        emergencyPoolSourceError('https://user:pass@example.com/n.yaml'),
        isNotNull,
      );
      expect(emergencyPoolSourceError('not a url'), isNotNull);
    });
  });

  group('grading', () {
    test('delay bands and rejection above the budget', () {
      expect(EmergencyPoolGrade.of(120), EmergencyPoolGrade.a);
      expect(EmergencyPoolGrade.of(300), EmergencyPoolGrade.a);
      expect(EmergencyPoolGrade.of(301), EmergencyPoolGrade.b);
      expect(EmergencyPoolGrade.of(800), EmergencyPoolGrade.b);
      expect(EmergencyPoolGrade.of(2000), EmergencyPoolGrade.c);
      expect(EmergencyPoolGrade.of(2001), isNull);
      expect(EmergencyPoolGrade.of(0), isNull);
    });
  });

  group('store', () {
    test('off by default: refresh does no network work', () async {
      var fetches = 0;
      var tests = 0;
      final ran = await store.refresh(
        fetch: (url) async {
          fetches++;
          return '';
        },
        parse: (text) async => [node('a', 'a.example')],
        test: (proxy) async {
          tests++;
          return 100;
        },
        force: true,
      );
      expect(ran, isFalse);
      expect(fetches, 0);
      expect(tests, 0);
      expect(store.state.value.enabled, isFalse);
      expect(store.patchNodes(), isEmpty);
      expect(store.dueWork(now: DateTime.now()), EmergencyPoolWork.none);
    });

    test('no source is pre-seeded', () {
      expect(store.state.value.sources, isEmpty);
    });

    test(
      'refresh admits only validated nodes, graded, capped, renamed',
      () async {
        await store.setSources(['https://src.example/nodes.yaml']);
        await store.setEnabled(true);
        final delays = <String, int?>{
          'fast.example': 90,
          'mid.example': 500,
          'slow.example': 1500,
          'tooslow.example': 9000,
          'dead.example': null,
        };
        final ran = await store.refresh(
          fetch: (url) async => 'yaml',
          parse: (text) async => [
            for (final server in delays.keys) node('ad $server', server),
            node('direct', 'direct.example', type: 'direct'),
          ],
          test: (proxy) async => delays[proxy['server']],
          force: true,
        );
        expect(ran, isTrue);
        final nodes = store.state.value.nodes;
        expect(nodes.map((n) => n.proxy['server']), [
          'fast.example',
          'mid.example',
          'slow.example',
        ]);
        expect(nodes.map((n) => n.grade), [
          EmergencyPoolGrade.a,
          EmergencyPoolGrade.b,
          EmergencyPoolGrade.c,
        ]);
        // Patch shape: chain entry groups only, never a selector
        // that could make a pool node a direct exit.
        final patch = store.patchNodes();
        expect(patch.length, 3);
        for (final entry in patch) {
          expect(entry['groups'], ['链式入口', '链式入口-自动选择']);
          expect(entry['landing'], isFalse);
          expect(entry['dialer'], '');
          expect((entry['proxy'] as Map)['name'], startsWith('应急入口 '));
        }
      },
    );

    test('pool cap keeps the best nodes only', () async {
      await store.setSources(['https://src.example/nodes.yaml']);
      await store.setEnabled(true);
      await store.refresh(
        fetch: (url) async => 'yaml',
        parse: (text) async => [
          for (var i = 0; i < 30; i++) node('n$i', 'h$i.example'),
        ],
        test: (proxy) async =>
            100 +
            int.parse(
                  (proxy['server'] as String).substring(1).split('.').first,
                ) *
                10,
        force: true,
      );
      expect(store.state.value.nodes.length, EmergencyPoolLimits.poolCap);
      expect(store.state.value.nodes.first.delayMs, 100);
    });

    test('revalidation kicks failures at once', () async {
      await store.setSources(['https://src.example/nodes.yaml']);
      await store.setEnabled(true);
      await store.refresh(
        fetch: (url) async => 'yaml',
        parse: (text) async => [node('a', 'a.example'), node('b', 'b.example')],
        test: (proxy) async => 100,
        force: true,
      );
      expect(store.state.value.nodes.length, 2);
      final kicked = await store.revalidate(
        test: (proxy) async => proxy['server'] == 'a.example' ? 120 : null,
      );
      expect(kicked, 1);
      expect(store.state.value.nodes.single.proxy['server'], 'a.example');
    });

    test('disabling purges the pool and stops injection', () async {
      await store.setSources(['https://src.example/nodes.yaml']);
      await store.setEnabled(true);
      await store.refresh(
        fetch: (url) async => 'yaml',
        parse: (text) async => [node('a', 'a.example')],
        test: (proxy) async => 100,
        force: true,
      );
      expect(store.patchNodes(), isNotEmpty);
      await store.setEnabled(false);
      expect(store.state.value.nodes, isEmpty);
      expect(store.patchNodes(), isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('emergency_pool_v1'), contains('"nodes":[]'));
    });

    test('expired nodes are not injected', () async {
      await store.setSources(['https://src.example/nodes.yaml']);
      await store.setEnabled(true);
      final validatedAt = DateTime(2026, 12, 23, 8);
      await store.refresh(
        fetch: (url) async => 'yaml',
        parse: (text) async => [node('a', 'a.example')],
        test: (proxy) async => 100,
        force: true,
        now: validatedAt,
      );
      expect(
        store.patchNodes(now: validatedAt.add(const Duration(hours: 5))),
        isNotEmpty,
      );
      expect(
        store.patchNodes(now: validatedAt.add(const Duration(hours: 7))),
        isEmpty,
      );
    });

    test('empty pool reports an honest error, not fake availability', () async {
      await store.setEnabled(true);
      await store.refresh(
        fetch: (url) async => 'yaml',
        parse: (text) async => const [],
        test: (proxy) async => 100,
        force: true,
      );
      expect(store.state.value.isEmpty, isTrue);
      expect(store.state.value.lastError, 'no-sources');

      await store.setSources(['https://src.example/nodes.yaml']);
      await store.refresh(
        fetch: (url) async => throw Exception('down'),
        parse: (text) async => const [],
        test: (proxy) async => 100,
        force: true,
      );
      expect(store.state.value.lastError, 'sources-unreachable');
    });

    test('source fetch spacing blocks refresh loops', () async {
      await store.setSources(['https://src.example/nodes.yaml']);
      await store.setEnabled(true);
      var fetches = 0;
      Future<bool> run({bool force = false}) => store.refresh(
        fetch: (url) async {
          fetches++;
          return 'yaml';
        },
        parse: (text) async => [node('a', 'a.example')],
        test: (proxy) async => 100,
        force: force,
      );
      expect(await run(force: true), isTrue);
      expect(await run(), isFalse);
      expect(fetches, 1);
    });

    test(
      'due work: disabled none, empty pool refresh, live revalidate',
      () async {
        final now = DateTime.now();
        expect(store.dueWork(now: now), EmergencyPoolWork.none);
        await store.setSources(['https://src.example/nodes.yaml']);
        await store.setEnabled(true);
        expect(store.dueWork(now: now), EmergencyPoolWork.refreshSources);
        await store.refresh(
          fetch: (url) async => 'yaml',
          parse: (text) async => [
            for (var i = 0; i < 6; i++) node('n$i', 'h$i.example'),
          ],
          test: (proxy) async => 100,
          force: true,
        );
        // Just refreshed: nothing due until revalidation spacing.
        expect(
          store.dueWork(now: now.add(const Duration(minutes: 1))),
          EmergencyPoolWork.none,
        );
        expect(
          store.dueWork(now: now.add(const Duration(minutes: 20))),
          EmergencyPoolWork.revalidate,
        );
      },
    );
  });
}
