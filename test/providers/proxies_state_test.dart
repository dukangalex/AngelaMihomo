import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/explicit_policy.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';

Proxy _proxy(String name, {String? now}) =>
    Proxy(name: name, type: 'Shadowsocks', now: now);

void main() {
  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.light,
      version: 0,
      viewSize: Size.zero,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  group('sortProxies', () {
    final proxies = [
      _proxy('c'),
      _proxy('a'),
      _proxy('b'),
      _proxy('d'),
      _proxy('e'),
    ];

    test('none 原样返回', () {
      expect(sortProxies(proxies, ProxiesSortType.none), same(proxies));
    });

    test('按延迟排序，超时和未测速排在最后且保持原有顺序', () {
      final delays = {'c': 300, 'a': -1, 'b': 100, 'd': null, 'e': 100};
      final sorted = sortProxies(
        proxies,
        ProxiesSortType.delay,
        delayOf: (name) => delays[name],
      );
      expect(sorted.map((proxy) => proxy.name), ['b', 'e', 'c', 'a', 'd']);
    });

    test('按名称排序', () {
      final sorted = sortProxies(proxies, ProxiesSortType.name);
      expect(sorted.map((proxy) => proxy.name), ['a', 'b', 'c', 'd', 'e']);
    });

    test('按健康度排序，健康分高在前，无历史靠后保持原序', () {
      final health = {'c': 300, 'a': 0, 'b': 900, 'd': 0, 'e': 500};
      final sorted = sortProxies(
        proxies,
        ProxiesSortType.health,
        healthOf: (name) => health[name],
      );
      expect(sorted.map((proxy) => proxy.name), ['b', 'e', 'c', 'a', 'd']);
    });

    test('健康度排序键：有分 > 样本不足 > 无历史', () {
      DelayHealthStats stats(List<int> delays) => delayHealthStatsOf('x', [
        for (var i = 0; i < delays.length; i++) DelaySample(i, delays[i]),
      ]);
      final scored = healthSortValueOf(stats([100, 110, 120]));
      final unscored = healthSortValueOf(stats([100]));
      expect(scored, greaterThan(unscored));
      expect(unscored, greaterThan(0));
      expect(healthSortValueOf(null), 0);
      expect(
        healthSortValueOf(stats([100, 110, 120])),
        greaterThan(healthSortValueOf(stats([900, 950, 1000]))),
      );
    });

    group('链式落地置顶（T34）', () {
      final withChain = [
        _proxy('c'),
        _proxy('a'),
        _proxy(explicitChainGroup),
        _proxy('b'),
      ];

      test('pinChainLandingFirst 把链式落地移到首位，其余相对顺序不变', () {
        final pinned = pinChainLandingFirst(withChain);
        expect(pinned.map((proxy) => proxy.name), [
          explicitChainGroup,
          'c',
          'a',
          'b',
        ]);
      });

      test('pinChainLandingFirst 无链式落地或已在首位时原样返回', () {
        expect(pinChainLandingFirst(proxies), same(proxies));
        final alreadyFirst = [_proxy(explicitChainGroup), _proxy('a')];
        expect(pinChainLandingFirst(alreadyFirst), same(alreadyFirst));
      });

      test('默认顺序置顶：链式落地第一，其余保持原序', () {
        final sorted = sortProxies(
          withChain,
          ProxiesSortType.none,
          pinChainLanding: true,
        );
        expect(sorted.map((proxy) => proxy.name), [
          explicitChainGroup,
          'c',
          'a',
          'b',
        ]);
      });

      test('按名称排序置顶：链式落地第一，其余按名称排', () {
        final sorted = sortProxies(
          withChain,
          ProxiesSortType.name,
          pinChainLanding: true,
        );
        expect(sorted.map((proxy) => proxy.name), [
          explicitChainGroup,
          'a',
          'b',
          'c',
        ]);
      });

      test('按延迟排序置顶：链式落地延迟最高也第一，其余按延迟升序', () {
        final delays = {explicitChainGroup: 224, 'c': 300, 'a': 50, 'b': 100};
        final sorted = sortProxies(
          withChain,
          ProxiesSortType.delay,
          delayOf: (name) => delays[name],
          pinChainLanding: true,
        );
        expect(sorted.map((proxy) => proxy.name), [
          explicitChainGroup,
          'a',
          'b',
          'c',
        ]);
      });

      test('不置顶时行为不变：链式落地按延迟排到末尾', () {
        final delays = {explicitChainGroup: 224, 'c': 300, 'a': 50, 'b': 100};
        final sorted = sortProxies(
          withChain,
          ProxiesSortType.delay,
          delayOf: (name) => delays[name],
        );
        expect(sorted.map((proxy) => proxy.name), [
          'a',
          'b',
          explicitChainGroup,
          'c',
        ]);
      });
    });

    group('自动优选固定第一（combined14 批A）', () {
      Proxy auto(String name) => Proxy(name: name, type: 'URLTest');
      final withAuto = [_proxy('c'), _proxy('a'), auto('自动选择'), _proxy('b')];

      List<String> names(List<Proxy> list) => [
        for (final proxy in list) proxy.name,
      ];

      test('延迟排序：自动优选延迟最高/未测速也第一，其余按延迟升序', () {
        for (final autoDelay in <int?>[999, -1, null]) {
          final delays = {'自动选择': autoDelay, 'c': 300, 'a': 50, 'b': 100};
          final sorted = sortProxies(
            withAuto,
            ProxiesSortType.delay,
            delayOf: (name) => delays[name],
          );
          expect(names(sorted), ['自动选择', 'a', 'b', 'c']);
        }
      });

      test('延迟排名变化：节点延迟互换后自动优选仍第一', () {
        final first = sortProxies(
          withAuto,
          ProxiesSortType.delay,
          delayOf: (name) => {'自动选择': 80, 'c': 300, 'a': 50, 'b': 100}[name],
        );
        final second = sortProxies(
          withAuto,
          ProxiesSortType.delay,
          delayOf: (name) => {'自动选择': 400, 'c': 60, 'a': 500, 'b': 70}[name],
        );
        expect(names(first), ['自动选择', 'a', 'b', 'c']);
        expect(names(second), ['自动选择', 'c', 'b', 'a']);
      });

      test('名称排序：自动优选第一，其余按名称排', () {
        final sorted = sortProxies(withAuto, ProxiesSortType.name);
        expect(names(sorted), ['自动选择', 'a', 'b', 'c']);
      });

      test('健康排序：自动优选无健康分也第一，其余按健康分排', () {
        final health = {'自动选择': 0, 'c': 300, 'a': 900, 'b': 500};
        final sorted = sortProxies(
          withAuto,
          ProxiesSortType.health,
          healthOf: (name) => health[name],
        );
        expect(names(sorted), ['自动选择', 'a', 'b', 'c']);
      });

      test('默认顺序：自动优选移到第一，其余保持原序；已在第一原样返回', () {
        expect(names(sortProxies(withAuto, ProxiesSortType.none)), [
          '自动选择',
          'c',
          'a',
          'b',
        ]);
        final alreadyFirst = [auto('自动选择'), _proxy('a')];
        expect(
          sortProxies(alreadyFirst, ProxiesSortType.none),
          same(alreadyFirst),
        );
      });

      test('地区自动与链式自动按类型识别，不靠名字', () {
        final region = [_proxy('hk-2'), auto('香港-自动选择'), _proxy('hk-1')];
        expect(
          names(
            sortProxies(
              region,
              ProxiesSortType.delay,
              delayOf: (name) => {'香港-自动选择': 900, 'hk-2': 90, 'hk-1': 40}[name],
            ),
          ),
          ['香港-自动选择', 'hk-1', 'hk-2'],
        );
        final renamed = [
          _proxy('a'),
          const Proxy(name: 'Fastest', type: 'URLTest'),
        ];
        expect(names(sortProxies(renamed, ProxiesSortType.name)), [
          'Fastest',
          'a',
        ]);
        // A leaf node merely named like an auto group is not pinned.
        final leaf = [_proxy('b'), _proxy('自动选择'), _proxy('a')];
        expect(names(sortProxies(leaf, ProxiesSortType.name)), [
          'a',
          'b',
          '自动选择',
        ]);
      });

      test('多个自动优选保持配置相对顺序，不随延迟互换', () {
        final multi = [_proxy('a'), auto('自动选择'), _proxy('b'), auto('香港-自动选择')];
        final sorted = sortProxies(
          multi,
          ProxiesSortType.delay,
          delayOf: (name) =>
              {'自动选择': 900, '香港-自动选择': 10, 'a': 50, 'b': 60}[name],
        );
        expect(names(sorted), ['自动选择', '香港-自动选择', 'a', 'b']);
      });

      test('与链式落地共存：自动优选第一，链式落地紧随，其余排序', () {
        final both = [
          _proxy('c'),
          _proxy(explicitChainGroup),
          auto('自动选择'),
          _proxy('a'),
        ];
        for (final sortType in ProxiesSortType.values) {
          final sorted = sortProxies(
            both,
            sortType,
            delayOf: (name) =>
                {'自动选择': 999, explicitChainGroup: 888, 'c': 300, 'a': 50}[name],
            healthOf: (name) =>
                {'自动选择': 0, explicitChainGroup: 0, 'c': 300, 'a': 900}[name],
            pinChainLanding: true,
          );
          expect(names(sorted).take(2), ['自动选择', explicitChainGroup]);
          expect(
            names(sorted).last,
            sortType == ProxiesSortType.none ? 'a' : 'c',
          );
        }
        // Without the chain pin the landing entry ranks normally,
        // the auto-select entry still leads.
        final unpinned = sortProxies(
          both,
          ProxiesSortType.delay,
          delayOf: (name) =>
              {'自动选择': 999, explicitChainGroup: 888, 'c': 300, 'a': 50}[name],
        );
        expect(names(unpinned), ['自动选择', 'a', 'c', explicitChainGroup]);
      });
    });
  });

  test('sortByChar 逐字符比较，较短的前缀排在前面', () {
    expect(utils.sortByChar('', ''), 0);
    expect(utils.sortByChar('', 'a'), -1);
    expect(utils.sortByChar('a', ''), 1);
    expect(utils.sortByChar('a', 'ab'), -1);
    expect(utils.sortByChar('ab', 'a'), 1);
    expect(utils.sortByChar('abc', 'abd'), lessThan(0));
    expect(utils.sortByChar('B', 'a'), greaterThan(0));
  });

  group('DelayDataSource 批量合并', () {
    test('多条结果合并为一次通知，且不改动旧状态', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var notifyCount = 0;
      container.listen(
        delayDataSourceProvider,
        (_, _) => notifyCount++,
        fireImmediately: false,
      );
      final notifier = container.read(delayDataSourceProvider.notifier);
      notifier.setDelay(const Delay(url: 'u', name: 'a', value: 0));
      notifier.flush();
      final before = container.read(delayDataSourceProvider);
      expect(notifyCount, 1);

      notifier.setDelay(const Delay(url: 'u', name: 'a', value: 120));
      notifier.setDelay(const Delay(url: 'u', name: 'b', value: 80));
      notifier.setDelay(const Delay(url: 'v', name: 'a', value: -1));
      expect(notifyCount, 1);

      notifier.flush();
      expect(notifyCount, 2);
      expect(container.read(delayDataSourceProvider), {
        'u': {'a': 120, 'b': 80},
        'v': {'a': -1},
      });
      expect(before, {
        'u': {'a': 0},
      });
    });

    test('无变化的结果不触发通知', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var notifyCount = 0;
      container.listen(delayDataSourceProvider, (_, _) => notifyCount++);
      final notifier = container.read(delayDataSourceProvider.notifier);
      notifier.setDelay(const Delay(url: 'u', name: 'a', value: 50));
      notifier.flush();
      notifier.setDelay(const Delay(url: 'u', name: 'a', value: 50));
      notifier.flush();
      expect(notifyCount, 1);
    });

    test('到时自动写入', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(delayDataSourceProvider, (_, _) {});
      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(const Delay(url: 'u', name: 'a', value: 42));
      expect(container.read(delayDataSourceProvider)['u']?['a'], isNull);
      await Future<void>.delayed(const Duration(milliseconds: 350));
      expect(container.read(delayDataSourceProvider)['u']?['a'], 42);
    });

    test('测试中标记立即生效，同一批只通知一次，结果仍按批写入', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var notifyCount = 0;
      container.listen(delayDataSourceProvider, (_, _) => notifyCount++);
      final notifier = container.read(delayDataSourceProvider.notifier);

      notifier
        ..setDelay(const Delay(url: 'u', name: 'a', value: 0))
        ..setDelay(const Delay(url: 'u', name: 'b', value: 0));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(delayDataSourceProvider)['u'], {'a': 0, 'b': 0});
      expect(notifyCount, 1);

      notifier.setDelay(const Delay(url: 'u', name: 'a', value: 42));
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(container.read(delayDataSourceProvider)['u']?['a'], 0);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(container.read(delayDataSourceProvider)['u']?['a'], 42);
      expect(notifyCount, 2);
    });

    test('provider 释放时未写入的结果不会丢失', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final subscription = container.listen(delayDataSourceProvider, (_, _) {});
      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(const Delay(url: 'u', name: 'a', value: 7));
      subscription.close();
      await container.pump();
      expect(globalState.appState.delayMap['u']?['a'], 7);
    });
  });

  group('节点解析与索引', () {
    ProxyCardState legacyResolve(
      List<Group> groups,
      SelectedMap selectedMap,
      ProxyCardState state,
    ) {
      if (state.proxyName.isEmpty) return state;
      final index = groups.indexWhere(
        (element) => element.name == state.proxyName,
      );
      if (index == -1) {
        Proxy? proxy;
        for (final group in groups) {
          for (final p in group.all) {
            if (p.name == state.proxyName) {
              proxy = p;
              break;
            }
          }
          if (proxy != null) break;
        }
        final now = proxy?.now;
        if (proxy != null &&
            proxy.type.toUpperCase() == 'REMATCH' &&
            now != null &&
            now.isNotEmpty &&
            now != state.proxyName) {
          return legacyResolve(
            groups,
            selectedMap,
            state.copyWith(proxyName: now),
          );
        }
        return state;
      }
      final group = groups[index];
      final currentSelectedName = group.getCurrentSelectedName(
        selectedMap[state.proxyName] ?? '',
      );
      if (currentSelectedName.isEmpty) return state;
      return legacyResolve(
        groups,
        selectedMap,
        state.copyWith(proxyName: currentSelectedName, testUrl: group.testUrl),
      );
    }

    test('与旧实现结果一致：嵌套分组、自动选择、REMATCH、未知节点', () {
      final groups = [
        Group(
          type: GroupType.Selector,
          name: 'PROXY',
          now: 'a',
          testUrl: 'http://proxy',
          all: [
            _proxy('AUTO'),
            _proxy('a'),
            const Proxy(name: 'r', type: 'Rematch', now: 'b'),
            const Proxy(name: 'self', type: 'REMATCH', now: 'self'),
            const Proxy(name: 'idle', type: 'rematch'),
          ],
        ),
        Group(
          type: GroupType.URLTest,
          name: 'AUTO',
          now: 'b',
          testUrl: 'http://auto',
          all: [_proxy('a'), _proxy('b')],
        ),
        Group(type: GroupType.Selector, name: 'EMPTY', all: [_proxy('a')]),
        Group(type: GroupType.Selector, name: 'PROXY', now: 'b', all: const []),
      ];
      for (final selectedMap in <SelectedMap>[
        {},
        {'PROXY': 'AUTO'},
        {'PROXY': 'r', 'AUTO': 'a'},
        {'PROXY': 'missing'},
      ]) {
        for (final name in [
          'PROXY',
          'AUTO',
          'EMPTY',
          'a',
          'b',
          'r',
          'self',
          'idle',
          'missing',
          '',
        ]) {
          expect(
            resolveProxyCardState(
              groups,
              selectedMap,
              ProxyCardState(proxyName: name),
            ),
            legacyResolve(groups, selectedMap, ProxyCardState(proxyName: name)),
            reason: '$name @ $selectedMap',
          );
        }
      }
      expect(groups.getGroup('PROXY')?.now, 'a');
      expect(groups.getRematchProxy('r')?.now, 'b');
      expect(groups.getRematchProxy('a'), isNull);
    });

    test('9000 节点下逐个解析不再随节点数平方增长', () {
      final nodes = [for (var i = 0; i < 9000; i++) _proxy('node-$i')];
      final groups = [
        for (var i = 0; i < 12; i++)
          Group(type: GroupType.Selector, name: 'G$i', all: nodes),
      ];
      final stopwatch = Stopwatch()..start();
      for (final node in nodes) {
        resolveProxyCardState(groups, {}, ProxyCardState(proxyName: node.name));
      }
      final delayOf = createDelayLookup(
        groups: groups,
        selectedMap: {},
        delayMap: {
          'u': {for (var i = 0; i < 9000; i++) 'node-$i': 9000 - i},
        },
        defaultTestUrl: 'u',
      );
      final sorted = sortProxies(
        nodes,
        ProxiesSortType.delay,
        delayOf: (name) => delayOf(name, null),
      );
      stopwatch.stop();
      expect(sorted.first.name, 'node-8999');
      expect(stopwatch.elapsedMilliseconds, lessThan(300));
    });
  });

  group('按需排序', () {
    test('链式落地只在首个选择组置顶，其他选择组排序不变（T34）', () {
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: 'p',
        profiles: [
          Profile(
            id: 'p',
            autoUpdateDuration: Duration.zero,
            unfoldSet: {'A', 'B'},
          ),
        ],
        proxiesStyle: const ProxiesStyle(sortType: ProxiesSortType.name),
      );
      final container = ProviderContainer(
        overrides: [
          currentGroupsStateProvider.overrideWith(
            (ref) => GroupsState(
              value: [
                Group(
                  type: GroupType.Selector,
                  name: 'A',
                  all: [_proxy('b'), _proxy(explicitChainGroup), _proxy('a')],
                ),
                Group(
                  type: GroupType.Selector,
                  name: 'B',
                  all: [_proxy('b'), _proxy(explicitChainGroup), _proxy('a')],
                ),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(sortedGroupsStateProvider(''), (_, _) {});

      List<String> names(String group) => [
        for (final proxy
            in container
                    .read(sortedGroupsStateProvider(''))
                    .value
                    .getGroup(group)
                    ?.all ??
                const <Proxy>[])
          proxy.name,
      ];

      expect(names('A'), [explicitChainGroup, 'a', 'b']);
      expect(names('B'), ['a', 'b', explicitChainGroup]);
    });

    test('自动优选在每个组固定第一：默认顺序与名称排序、列表布局同口径', () {
      for (final sortType in [ProxiesSortType.none, ProxiesSortType.name]) {
        globalState.config = Config(
          themeProps: defaultThemeProps,
          currentProfileId: 'p',
          profiles: [
            Profile(
              id: 'p',
              autoUpdateDuration: Duration.zero,
              unfoldSet: {'默认代理', '香港', '策略'},
            ),
          ],
          proxiesStyle: ProxiesStyle(sortType: sortType),
        );
        final container = ProviderContainer(
          overrides: [
            currentGroupsStateProvider.overrideWith(
              (ref) => GroupsState(
                value: [
                  Group(
                    type: GroupType.Selector,
                    name: '默认代理',
                    all: [
                      _proxy('b'),
                      _proxy(explicitChainGroup),
                      const Proxy(name: '自动选择', type: 'URLTest'),
                      _proxy('a'),
                    ],
                  ),
                  Group(
                    type: GroupType.Selector,
                    name: '香港',
                    all: [
                      _proxy('hk-2'),
                      const Proxy(name: '香港-自动选择', type: 'URLTest'),
                      _proxy('hk-1'),
                    ],
                  ),
                  Group(
                    type: GroupType.Selector,
                    name: '策略',
                    all: [
                      _proxy('香港'),
                      const Proxy(name: '自动选择', type: 'URLTest'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        container.listen(sortedGroupsStateProvider(''), (_, _) {});

        List<String> names(String group) => [
          for (final proxy
              in container
                      .read(sortedGroupsStateProvider(''))
                      .value
                      .getGroup(group)
                      ?.all ??
                  const <Proxy>[])
            proxy.name,
        ];

        // First selector: auto-select first, chain landing right
        // behind it; other groups: their auto-select first.
        expect(names('默认代理').take(2), ['自动选择', explicitChainGroup]);
        expect(names('香港').first, '香港-自动选择');
        expect(names('策略').first, '自动选择');
        if (sortType == ProxiesSortType.name) {
          expect(names('默认代理'), ['自动选择', explicitChainGroup, 'a', 'b']);
          // Name keys are first-letter pinyin, so hk-1/hk-2 tie
          // and keep their config order behind the pinned entry.
          expect(names('香港'), ['香港-自动选择', 'hk-2', 'hk-1']);
        } else {
          expect(names('默认代理'), ['自动选择', explicitChainGroup, 'b', 'a']);
          expect(names('香港'), ['香港-自动选择', 'hk-2', 'hk-1']);
        }
      }
    });

    test('只排序展开的分组，展开其他分组不重排已排好的', () {
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: 'p',
        profiles: [
          Profile(id: 'p', autoUpdateDuration: Duration.zero, unfoldSet: {'A'}),
        ],
        proxiesStyle: const ProxiesStyle(sortType: ProxiesSortType.name),
      );
      final container = ProviderContainer(
        overrides: [
          currentGroupsStateProvider.overrideWith(
            (ref) => GroupsState(
              value: [
                Group(
                  type: GroupType.Selector,
                  name: 'A',
                  all: [_proxy('c'), _proxy('a'), _proxy('b')],
                ),
                Group(
                  type: GroupType.Selector,
                  name: 'B',
                  all: [_proxy('z'), _proxy('y')],
                ),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.listen(sortedGroupsStateProvider(''), (_, _) {});

      List<String> names(String group) => [
        for (final proxy
            in container
                    .read(sortedGroupsStateProvider(''))
                    .value
                    .getGroup(group)
                    ?.all ??
                const <Proxy>[])
          proxy.name,
      ];

      expect(names('A'), ['a', 'b', 'c']);
      expect(names('B'), ['z', 'y']);
      final sortedA = container.read(sortedGroupProxiesProvider('', 'A'));

      container
          .read(profilesProvider.notifier)
          .setProfile(
            globalState.config.profiles.single.copyWith(unfoldSet: {'A', 'B'}),
          );
      expect(names('B'), ['y', 'z']);
      expect(
        identical(container.read(sortedGroupProxiesProvider('', 'A')), sortedA),
        isTrue,
      );
    });
  });

  group('后台排序', () {
    List<Proxy> nodes(int count) => [
      for (var i = count - 1; i >= 0; i--)
        _proxy('${String.fromCharCode(97 + i % 26)}$i'),
    ];

    ProviderContainer createContainer(StateProvider<List<Group>> source) {
      globalState.config = Config(
        themeProps: defaultThemeProps,
        proxiesStyle: const ProxiesStyle(sortType: ProxiesSortType.name),
      );
      final container = ProviderContainer(
        overrides: [
          currentGroupsStateProvider.overrideWith(
            (ref) => GroupsState(value: ref.watch(source)),
          ),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    Future<List<Proxy>> settled(
      ProviderContainer container,
      String query,
      String group,
    ) async {
      final provider = sortedGroupProxiesProvider(query, group);
      for (var i = 0; i < 200; i++) {
        final value = container.read(provider);
        if (value != null &&
            value.isNotEmpty &&
            value.first.name.startsWith('a') &&
            value.last.name.startsWith('z')) {
          return value;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      fail('sort did not settle');
    }

    test('大分组首次排序在后台完成，结果与同步排序一致', () async {
      final all = nodes(backgroundSortThreshold + 200);
      final source = StateProvider<List<Group>>(
        (_) => [Group(type: GroupType.Selector, name: 'BG1', all: all)],
      );
      final container = createContainer(source);
      final provider = sortedGroupProxiesProvider('', 'BG1');
      container.listen(provider, (_, _) {});

      expect(container.read(provider), isNull);
      final sorted = await settled(container, '', 'BG1');
      expect(sorted, sortProxies(all, ProxiesSortType.name));
    });

    test('大分组后台排序后自动优选仍固定第一', () async {
      final all = [
        ...nodes(backgroundSortThreshold + 200),
        const Proxy(name: '自动选择', type: 'URLTest'),
      ];
      final source = StateProvider<List<Group>>(
        (_) => [Group(type: GroupType.Selector, name: 'BG-AUTO', all: all)],
      );
      final container = createContainer(source);
      final provider = sortedGroupProxiesProvider('', 'BG-AUTO');
      container.listen(provider, (_, _) {});

      List<Proxy>? sorted;
      for (var i = 0; i < 200; i++) {
        final value = container.read(provider);
        if (value != null && value.length == all.length) {
          sorted = value;
          break;
        }
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(sorted, isNotNull);
      expect(sorted!.first.name, '自动选择');
      expect(sorted, sortProxies(all, ProxiesSortType.name));
    });

    test('分组刷新后先沿用上次顺序，不出现空白', () async {
      final source = StateProvider<List<Group>>(
        (_) => [
          Group(
            type: GroupType.Selector,
            name: 'BG2',
            all: nodes(backgroundSortThreshold + 200),
          ),
        ],
      );
      final container = createContainer(source);
      final provider = sortedGroupProxiesProvider('', 'BG2');
      container.listen(provider, (_, _) {});
      container.read(provider);
      final first = await settled(container, '', 'BG2');

      final refreshed = [
        for (final proxy in nodes(backgroundSortThreshold + 200))
          proxy.copyWith(type: 'Vmess'),
      ];
      container.read(source.notifier).state = [
        Group(type: GroupType.Selector, name: 'BG2', all: refreshed),
      ];
      final pending = container.read(provider);
      expect(pending, isNotNull);
      expect(
        [for (final proxy in pending!) proxy.name],
        [for (final proxy in first) proxy.name],
      );
      expect(pending.first.type, 'Vmess');

      final other = createContainer(source);
      expect(other.read(sortedGroupProxiesProvider('', 'BG2')), isNotNull);
    });

    test('搜索结果同步排序，小分组同步排序', () {
      final source = StateProvider<List<Group>>(
        (_) => [
          Group(
            type: GroupType.Selector,
            name: 'BG3',
            all: nodes(backgroundSortThreshold * 3),
          ),
          Group(type: GroupType.Selector, name: 'SMALL', all: nodes(50)),
        ],
      );
      final container = createContainer(source);
      final searched = container.read(sortedGroupProxiesProvider('1', 'BG3'));
      expect(searched, isNotNull);
      expect(searched!.length, greaterThanOrEqualTo(backgroundSortThreshold));
      expect(searched.first.name, startsWith('a'));
      expect(searched.last.name, startsWith('z'));
      final small = container.read(sortedGroupProxiesProvider('', 'SMALL'));
      expect(small!.first.name, startsWith('a'));
      expect(small.last.name, startsWith('z'));
    });
  });

  group('hideTimeoutProxies', () {
    const url = 'https://test';
    final groups = [
      Group(
        type: GroupType.Selector,
        name: 'G',
        now: 'a',
        all: [
          _proxy('a'),
          _proxy('b'),
          _proxy('c'),
          _proxy('d'),
          const Proxy(name: 'REJECT', type: 'Reject'),
        ],
      ),
      Group(
        type: GroupType.Selector,
        name: 'H',
        all: [_proxy('a'), _proxy('b')],
      ),
    ];

    List<String> visible(DelayMap delayMap, {String group = 'G'}) =>
        hideTimeoutProxies(
          groups: groups,
          allGroups: groups,
          selectedMap: const {},
          delayMap: delayMap,
          defaultTestUrl: url,
        ).getGroup(group)!.all.map((proxy) => proxy.name).toList();

    test('隐藏超时节点，保留当前选中、未测速与不可测速类型', () {
      expect(
        visible({
          url: {'a': -1, 'b': -1, 'c': 120, 'REJECT': -1},
        }),
        ['a', 'c', 'd', 'REJECT'],
      );
    });

    test('整组都超时时保持原样', () {
      expect(
        visible({
          url: {'a': -1, 'b': -1},
        }, group: 'H'),
        ['a', 'b'],
      );
      expect(
        hideTimeoutProxies(
          groups: groups,
          allGroups: groups,
          selectedMap: const {'H': 'a'},
          delayMap: {
            url: {'a': -1, 'b': -1},
          },
          defaultTestUrl: url,
        ).getGroup('H')!.all.map((proxy) => proxy.name).toList(),
        ['a', 'b'],
      );
    });
  });

  group('直连测速回落（T415 撤 T329 尺）', () {
    // T329 曾给 DIRECT 叶子钉一把专用尺（directTestUrl，T408 换苹果
    // 端点）；T412 全链审计定实它是与上游唯一的行为差异且实测更差，
    // 用户裁决撤尺：DIRECT 与所有叶子同路——组/入口解析值优先，
    // 解析不出回落全局尺子（用户 testUrl 设置）。
    test('delayTestUrlFor：解析值优先，解析不出回落全局尺子', () {
      expect(
        delayTestUrlFor(
          resolvedTestUrl: 'https://group',
          fallbackTestUrl: 'https://global',
        ),
        'https://group',
      );
      expect(
        delayTestUrlFor(resolvedTestUrl: '', fallbackTestUrl: 'https://global'),
        'https://global',
      );
    });

    final directGroups = [
      Group(
        type: GroupType.Selector,
        name: 'G',
        now: 'DIRECT',
        all: [
          const Proxy(name: 'DIRECT', type: 'Direct'),
          _proxy('a'),
          _proxy('b'),
        ],
      ),
    ];

    test('createDelayLookup：DIRECT 叶子与普通节点同读全局尺子', () {
      final delayOf = createDelayLookup(
        groups: directGroups,
        selectedMap: const {},
        delayMap: {
          // 旧直连尺下的存量读数（T329/T408 的苹果端点）：撤尺后
          // 不再被任何读路径消费。
          'https://www.apple.com/library/test/success.html': {'DIRECT': 12},
          'https://global': {'DIRECT': 300, 'a': 88},
        },
        defaultTestUrl: 'https://global',
      );
      // 组名解析到其选中叶子 DIRECT，读到的是全局尺子的 300，
      // 不是旧直连尺下的 12。
      expect(delayOf('G', null), 300);
      expect(delayOf('DIRECT', null), 300);
      expect(delayOf('a', null), 88);
    });

    test('hideTimeoutProxies：DIRECT 的超时判定与普通节点同尺', () {
      List<String> visible(DelayMap delayMap) => hideTimeoutProxies(
        groups: directGroups,
        allGroups: directGroups,
        selectedMap: const {'G': 'a'},
        delayMap: delayMap,
        defaultTestUrl: 'https://global',
      ).getGroup('G')!.all.map((proxy) => proxy.name).toList();

      // 全局尺子下超时 → 隐藏（与普通节点同一把尺）。
      expect(
        visible({
          'https://global': {'DIRECT': -1, 'a': 50, 'b': 60},
        }),
        ['a', 'b'],
      );
      // 旧直连尺下的 -1 不再决定 DIRECT 的去留。
      expect(
        visible({
          'https://www.apple.com/library/test/success.html': {'DIRECT': -1},
          'https://global': {'a': 50, 'b': 60},
        }),
        ['DIRECT', 'a', 'b'],
      );
    });
  });

  group('应用层默认回落（T416 苹果端点）', () {
    // T415 撤尺后回落落点是 app 设置 testUrl，其出厂默认当时还是
    // gstatic——国内直连不通，真机 306 ms＋全 Timeout。T416 把
    // 出厂默认换成与上游 Bettbox v1.19.7 defaultTestUrl 逐字全等
    // 的苹果端点；组 url 优先序不变（T415 组已锁）。这里用字面量
    // 钉死默认值本身：常量回退 gstatic 即变红。
    const apple = 'https://www.apple.com/library/test/success.html';

    test('defaultTestUrl 常量与设置出厂默认均为苹果端点', () {
      expect(defaultTestUrl, apple);
      expect(const AppSettingProps().testUrl, apple);
      expect(defaultAppSettingProps.testUrl, apple);
    });

    test('createDelayLookup：无组 url 时 DIRECT 与普通叶子同读苹果回落', () {
      final groups = [
        Group(
          type: GroupType.Selector,
          name: 'G',
          now: 'DIRECT',
          all: [
            const Proxy(name: 'DIRECT', type: 'Direct'),
            _proxy('a'),
            _proxy('b'),
          ],
        ),
      ];
      final delayOf = createDelayLookup(
        groups: groups,
        selectedMap: const {},
        delayMap: {
          apple: {'DIRECT': 42, 'a': 43},
          // 旧出厂默认（gstatic）下的存量读数：T416 后不再被
          // 默认回落消费。
          'https://www.gstatic.com/generate_204': {'DIRECT': 999, 'a': 999},
        },
        defaultTestUrl: defaultTestUrl,
      );
      expect(delayOf('DIRECT', null), 42);
      expect(delayOf('a', null), 43);
    });
  });

  group('filterGroupsState 剥离 now', () {
    test('只有 now 变化时不通知，节点变化时通知', () {
      final source = StateProvider<List<Group>>(
        (_) => [
          Group(
            type: GroupType.Selector,
            name: 'g',
            now: 'a',
            all: [
              _proxy('a'),
              _proxy('b', now: 'x'),
            ],
          ),
        ],
      );
      final container = ProviderContainer(
        overrides: [
          currentGroupsStateProvider.overrideWith(
            (ref) => GroupsState(value: ref.watch(source)),
          ),
        ],
      );
      addTearDown(container.dispose);
      var notifyCount = 0;
      container.listen(filterGroupsStateProvider(''), (_, _) => notifyCount++);
      expect(
        container.read(filterGroupsStateProvider('')).value.single.now,
        isNull,
      );

      container.read(source.notifier).state = [
        Group(
          type: GroupType.Selector,
          name: 'g',
          now: 'b',
          all: [
            _proxy('a'),
            _proxy('b', now: 'y'),
          ],
        ),
      ];
      container.read(filterGroupsStateProvider(''));
      expect(notifyCount, 0);

      container.read(source.notifier).state = [
        Group(
          type: GroupType.Selector,
          name: 'g',
          now: 'b',
          all: [_proxy('a'), _proxy('b'), _proxy('c')],
        ),
      ];
      container.read(filterGroupsStateProvider(''));
      expect(notifyCount, 1);
    });
  });

  group('DelayDataSource', () {
    test('clear 丢弃已有和待合并的延迟', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(delayDataSourceProvider.notifier);
      notifier.value = {
        'u': {'A': 10},
      };
      notifier.setDelay(const Delay(name: 'B', url: 'u', value: 20));
      notifier.clear();
      notifier.flush();
      expect(container.read(delayDataSourceProvider), isEmpty);
    });

    test('dropTesting 只移除测速中的节点', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(delayDataSourceProvider.notifier);
      notifier.value = {
        'u': {'A': 10, 'B': 0},
        'v': {'C': 0},
      };
      notifier.setDelay(const Delay(name: 'D', url: 'u', value: 0));
      notifier.dropTesting();
      expect(container.read(delayDataSourceProvider), {
        'u': {'A': 10},
      });
    });
  });
}
