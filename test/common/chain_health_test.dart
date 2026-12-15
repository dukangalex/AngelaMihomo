import 'package:angelamihomo/common/chain_health.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:flutter_test/flutter_test.dart';

/// T152: the profile-card chain health projection. Pure matrix over the
/// same existence facts the assembly consumes — profile list membership
/// plus the entry/landing target sets — and total: stale or malformed
/// data must yield a verdict, never a throw.
void main() {
  const currentId = 'p-current';
  const landingId = 'p-landing';

  Map<String, dynamic> configOf({
    List<String> proxies = const [],
    List<String> groups = const [],
  }) => {
    'proxies': [
      for (final name in proxies) {'name': name, 'type': 'ss'},
    ],
    'proxy-groups': [
      for (final name in groups) {'name': name, 'type': 'select'},
    ],
  };

  ProfileChain chain({
    bool enabled = true,
    String entry = 'EntryGroup',
    ChainTargetKind entryKind = ChainTargetKind.group,
    String landing = 'ExitGroup',
    ChainTargetKind landingKind = ChainTargetKind.group,
    String landingProfileId = landingId,
  }) => ProfileChain(
    enabled: enabled,
    entry: entry,
    entryKind: entryKind,
    landing: landing,
    landingKind: landingKind,
    landingProfileId: landingProfileId,
  );

  ChainCardHealth health(
    ProfileChain candidate, {
    bool landingExists = true,
    Map<String, dynamic>? entryConfig,
    Map<String, dynamic>? landingConfig,
  }) => chainCardHealth(
    chain: candidate,
    currentProfileId: currentId,
    existingProfileIds: {currentId, if (landingExists) landingId},
    entryTargets: chainTargetKeysOf(
      entryConfig ?? configOf(groups: ['EntryGroup'], proxies: ['node-a']),
    ),
    landingTargetsByProfile: {
      landingId: chainTargetKeysOf(
        landingConfig ?? configOf(groups: ['ExitGroup'], proxies: ['exit-a']),
      ),
    },
  );

  group('chainTargetsOf', () {
    test('extracts proxies and groups as keyed targets', () {
      final targets = chainTargetsOf(
        configOf(proxies: ['a', 'b'], groups: ['G']),
      );
      expect(targets.map((t) => t.key), {
        chainTargetKey(ChainTargetKind.proxy, 'a'),
        chainTargetKey(ChainTargetKind.proxy, 'b'),
        chainTargetKey(ChainTargetKind.group, 'G'),
      });
    });

    test('skips empty and reserved names and dedupes', () {
      final targets = chainTargetsOf({
        'proxies': [
          {'name': ''},
          {'name': 'DIRECT'},
          {'name': 'a'},
          {'name': 'a'},
          {'type': 'ss'},
          'not-a-map',
        ],
        'proxy-groups': [
          {'name': 'a'},
        ],
      });
      // 'a' survives once per kind: proxy and group are distinct keys.
      expect(targets.map((t) => t.key), {
        chainTargetKey(ChainTargetKind.proxy, 'a'),
        chainTargetKey(ChainTargetKind.group, 'a'),
      });
    });

    test('malformed sections yield no targets instead of throwing', () {
      expect(chainTargetsOf({}), isEmpty);
      expect(chainTargetsOf({'proxies': 'nope', 'proxy-groups': 42}), isEmpty);
      expect(chainTargetKeysOf({'proxies': null}), isEmpty);
    });
  });

  group('chainCardHealth', () {
    test('disabled chain is notEnabled regardless of the facts', () {
      expect(
        health(chain(enabled: false), landingExists: false),
        ChainCardHealth.notEnabled,
      );
    });

    test('both ends resolving is healthy (group entry, group exit)', () {
      expect(health(chain()), ChainCardHealth.healthy);
    });

    test('both ends resolving is healthy (node entry, node exit)', () {
      expect(
        health(
          chain(
            entry: 'node-a',
            entryKind: ChainTargetKind.proxy,
            landing: 'exit-a',
            landingKind: ChainTargetKind.proxy,
          ),
        ),
        ChainCardHealth.healthy,
      );
    });

    test('missing exit profile is stale', () {
      expect(health(chain(), landingExists: false), ChainCardHealth.stale);
    });

    test('missing exit group is stale', () {
      expect(
        health(chain(), landingConfig: configOf(groups: ['RenamedGroup'])),
        ChainCardHealth.stale,
      );
    });

    test('missing exit node is stale', () {
      expect(
        health(
          chain(landing: 'exit-a', landingKind: ChainTargetKind.proxy),
          landingConfig: configOf(proxies: ['other-node']),
        ),
        ChainCardHealth.stale,
      );
    });

    test('exit kind mismatch is stale (name exists only as other kind)', () {
      expect(
        health(
          chain(landing: 'exit-a', landingKind: ChainTargetKind.group),
          landingConfig: configOf(proxies: ['exit-a']),
        ),
        ChainCardHealth.stale,
      );
    });

    test('missing entry group is stale', () {
      expect(
        health(chain(), entryConfig: configOf(groups: ['OtherGroup'])),
        ChainCardHealth.stale,
      );
    });

    test('missing entry node is stale', () {
      expect(
        health(
          chain(entry: 'node-a', entryKind: ChainTargetKind.proxy),
          entryConfig: configOf(proxies: ['other-node']),
        ),
        ChainCardHealth.stale,
      );
    });

    test('exit pointing at the own profile is stale', () {
      // Legacy default: empty landing profile id resolves to the owner.
      expect(health(chain(landingProfileId: '')), ChainCardHealth.stale);
      expect(health(chain(landingProfileId: currentId)), ChainCardHealth.stale);
    });

    test('incomplete selections are stale', () {
      expect(health(chain(entry: '')), ChainCardHealth.stale);
      expect(health(chain(landing: '')), ChainCardHealth.stale);
      expect(health(chain(entry: '  ')), ChainCardHealth.stale);
    });

    test('stale garbage never throws', () {
      expect(
        chainCardHealth(
          chain: ProfileChain(enabled: true),
          currentProfileId: 'gone',
          existingProfileIds: const {},
          entryTargets: const {},
          landingTargetsByProfile: const {},
        ),
        ChainCardHealth.stale,
      );
    });
  });
  chainComboWarningTests();
}

void chainComboWarningTests() {
  Map<String, dynamic> cfg(
    List<Map<String, dynamic>> proxies, [
    List<Map<String, dynamic>> groups = const [],
  ]) => {'proxies': proxies, 'proxy-groups': groups};
  final wgV6 = cfg([
    {'name': 'wg', 'type': 'wireguard', 'ipv6': 'fd00::2/128'},
  ]);
  List<ChainComboWarning> warn(
    Map<String, dynamic> entry, {
    bool ipv6 = true,
    Map<String, dynamic>? exit,
  }) => chainComboWarnings(
    entryConfig: entry,
    entryKind: ChainTargetKind.proxy,
    entry: 'e',
    exitConfig: exit ?? wgV6,
    exitKind: ChainTargetKind.proxy,
    exit: 'wg',
    globalIpv6Enabled: ipv6,
  );
  group('chainComboWarnings', () {
    test('reality entry + WG exit warns no-UDP', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'vless', 'reality-opts': {}},
          ]),
        ),
        [ChainComboWarning.wgEntryNoUdp],
      );
    });
    test('anytls/ws entries warn no-UDP', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'anytls'},
          ]),
        ),
        [ChainComboWarning.wgEntryNoUdp],
      );
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'vless', 'network': 'ws'},
          ]),
        ),
        [ChainComboWarning.wgEntryNoUdp],
      );
    });
    test('hysteria2 entry + ipv6 on: no warning', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'hysteria2'},
          ]),
        ),
        isEmpty,
      );
    });
    test('ss without udp flag: unknown warning', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'ss'},
          ]),
        ),
        [ChainComboWarning.wgEntryUdpUnknown],
      );
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'ss', 'udp': true},
          ]),
        ),
        isEmpty,
      );
    });
    test('ipv6-only exit + global ipv6 off warns', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'tuic'},
          ]),
          ipv6: false,
        ),
        [ChainComboWarning.ipv6OnlyExitIpv6Off],
      );
    });
    test('non-WG exit: no warnings', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'anytls'},
          ]),
          ipv6: false,
          exit: cfg([
            {'name': 'wg', 'type': 'masque', 'network': 'h2'},
          ]),
        ),
        isEmpty,
      );
    });
    test('select group mixing UDP and TCP-only members warns', () {
      final entry = cfg(
        [
          {'name': 'a', 'type': 'anytls'},
          {'name': 'b', 'type': 'hysteria2'},
        ],
        [
          {
            'name': 'e',
            'type': 'select',
            'proxies': ['a', 'b'],
          },
        ],
      );
      expect(
        chainComboWarnings(
          entryConfig: entry,
          entryKind: ChainTargetKind.group,
          entry: 'e',
          exitConfig: wgV6,
          exitKind: ChainTargetKind.proxy,
          exit: 'wg',
          globalIpv6Enabled: true,
        ),
        [ChainComboWarning.wgEntryMixedGroup],
      );
    });
    test('url-test entry group of hysteria2 warns auto-group', () {
      final entry = cfg(
        [
          {'name': 'a', 'type': 'hysteria2'},
          {'name': 'b', 'type': 'hysteria2'},
        ],
        [
          {
            'name': 'e',
            'type': 'url-test',
            'proxies': ['a', 'b'],
          },
        ],
      );
      expect(
        chainComboWarnings(
          entryConfig: entry,
          entryKind: ChainTargetKind.group,
          entry: 'e',
          exitConfig: wgV6,
          exitKind: ChainTargetKind.proxy,
          exit: 'wg',
          globalIpv6Enabled: true,
        ),
        [ChainComboWarning.wgEntryAutoGroup],
      );
      final summary = chainEntryUdpSummary(entry, ChainTargetKind.group, 'e');
      expect(summary.badge, 'UDP 2/2');
      expect(summary.isAutoGroup, isTrue);
    });
    test('WG exit on UDP 443 endpoint warns QUIC-port ACL', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'hysteria2'},
          ]),
          exit: cfg([
            {
              'name': 'wg',
              'type': 'wireguard',
              'ipv6': 'fd00::2/128',
              'port': 443,
            },
          ]),
        ),
        [ChainComboWarning.wgExitQuicPortEndpoint],
      );
    });
    test('entry UDP summary badges and rank', () {
      final c = cfg([
        {'name': 'hy', 'type': 'hysteria2'},
        {'name': 'ss', 'type': 'ss'},
        {'name': 'at', 'type': 'anytls'},
      ]);
      expect(chainEntryUdpSummary(c, ChainTargetKind.proxy, 'hy').badge, 'UDP');
      expect(
        chainEntryUdpSummary(c, ChainTargetKind.proxy, 'ss').badge,
        'UDP?',
      );
      expect(
        chainEntryUdpSummary(c, ChainTargetKind.proxy, 'at').badge,
        'no UDP',
      );
      expect(
        chainEntryUdpSummary(c, ChainTargetKind.proxy, 'hy').rank <
            chainEntryUdpSummary(c, ChainTargetKind.proxy, 'at').rank,
        isTrue,
      );
    });
  });
}
