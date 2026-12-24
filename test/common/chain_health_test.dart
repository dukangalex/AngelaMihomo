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
  chainFormTests();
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
    test('reality entry + WG exit no UDP warning (Bettbox parity)', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'vless', 'reality-opts': {}},
          ]),
        ),
        isEmpty,
      );
    });
    test('anytls no warning; ws/xhttp entries advise TCP-only', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'anytls'},
          ]),
        ),
        isEmpty,
      );
      // 2026-12-22 real-device定性: CF-style ws/xhttp entries
      // cannot carry the WG handshake (DNS-only UDP), so the
      // page advises instead of failing silently.
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'vless', 'network': 'ws'},
          ]),
        ),
        [ChainComboWarning.entryTcpOnlyTransport],
      );
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'vless', 'network': 'xhttp'},
          ]),
        ),
        [ChainComboWarning.entryTcpOnlyTransport],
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
    test('ss without udp flag: no UDP warning', () {
      expect(
        warn(
          cfg([
            {'name': 'e', 'type': 'ss'},
          ]),
        ),
        isEmpty,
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
    test('select group mixing UDP and TCP-only members: no warning', () {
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
        isEmpty,
      );
    });
    test('url-test entry group of hysteria2 no warning', () {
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
        isEmpty,
      );
    });
    test('CF self-built front + WG exit warns unsupported', () {
      // workers.dev server host: recognisably a Cloudflare
      // self-built front (user定版 2026-12-23).
      expect(
        warn(
          cfg([
            {
              'name': 'e',
              'type': 'vless',
              'network': 'ws',
              'server': 'my-front.example.workers.dev',
              'port': 443,
            },
          ]),
        ),
        [ChainComboWarning.cfSelfBuiltEntryWgExitUnsupported],
      );
      // pages.dev riding in the ws Host header behind a
      // preferred-IP server is the same front.
      expect(
        warn(
          cfg([
            {
              'name': 'e',
              'type': 'trojan',
              'network': 'xhttp',
              'server': '203.0.113.7',
              'xhttp-opts': {'host': 'front.pages.dev'},
            },
          ]),
        ),
        [ChainComboWarning.cfSelfBuiltEntryWgExitUnsupported],
      );
      // Airport ws entry (custom domain) is never declared
      // unsupported: the relay path through it is verified.
      expect(
        warn(
          cfg([
            {
              'name': 'e',
              'type': 'vless',
              'network': 'ws',
              'server': 'node.airport.example.com',
              'ws-opts': {
                'headers': {'Host': 'node.airport.example.com'},
              },
            },
          ]),
        ),
        [ChainComboWarning.entryTcpOnlyTransport],
      );
      // Lookalike hosts do not match the suffix rule.
      expect(isCloudflareSelfBuiltLeaf({'server': 'evilworkers.dev'}), isFalse);
      expect(
        isCloudflareSelfBuiltLeaf({'server': 'workers.dev.evil.example'}),
        isFalse,
      );
      expect(
        isCloudflareSelfBuiltLeaf({'server': 'A.Workers.DEV:443'}),
        isTrue,
      );
    });
    test('WG exit on UDP 443 endpoint: no warning', () {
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
        isEmpty,
      );
    });
  });
}

void chainFormTests() {
  Map<String, dynamic> cfg(
    List<Map<String, dynamic>> proxies, [
    List<Map<String, dynamic>> groups = const [],
  ]) => {'proxies': proxies, 'proxy-groups': groups};
  final wgExit = cfg([
    {'name': 'wg', 'type': 'wireguard', 'ipv6': 'fd00::2/128'},
  ]);
  ChainForm form(
    Map<String, dynamic>? entry, {
    Map<String, dynamic>? exit,
    ChainTargetKind entryKind = ChainTargetKind.proxy,
    String entryName = 'e',
  }) => chainFormOf(
    entryConfig: entry,
    entryKind: entryKind,
    entry: entryName,
    exitConfig: exit ?? wgExit,
    exitKind: ChainTargetKind.proxy,
    exit: 'wg',
  );
  group('chainFormOf', () {
    test('TCP-stream entry + WG exit needs the WARP relay', () {
      for (final network in ['ws', 'xhttp', 'grpc', 'httpupgrade']) {
        expect(
          form(
            cfg([
              {'name': 'e', 'type': 'vless', 'network': network},
            ]),
          ),
          ChainForm.warpRelay,
          reason: network,
        );
      }
    });
    test('native-UDP entry + WG exit stays direct', () {
      for (final type in ['hysteria2', 'tuic', 'wireguard']) {
        expect(
          form(
            cfg([
              {'name': 'e', 'type': type},
            ]),
          ),
          ChainForm.direct,
          reason: type,
        );
      }
      // Reality/raw TCP entry: XUDP-capable shape, no relay.
      expect(
        form(
          cfg([
            {'name': 'e', 'type': 'vless', 'reality-opts': {}},
          ]),
        ),
        ChainForm.direct,
      );
    });
    test('TCP-stream entry + non-WG exit stays direct', () {
      expect(
        form(
          cfg([
            {'name': 'e', 'type': 'vless', 'network': 'ws'},
          ]),
          exit: cfg([
            {'name': 'wg', 'type': 'ss'},
          ]),
        ),
        ChainForm.direct,
      );
    });
    test('entry group judges by all leaves', () {
      final allTcp = cfg(
        [
          {'name': 'a', 'type': 'vless', 'network': 'ws'},
          {'name': 'b', 'type': 'trojan', 'network': 'grpc'},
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
        form(allTcp, entryKind: ChainTargetKind.group),
        ChainForm.warpRelay,
      );
      final mixed = cfg(
        [
          {'name': 'a', 'type': 'vless', 'network': 'ws'},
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
      expect(form(mixed, entryKind: ChainTargetKind.group), ChainForm.direct);
    });
    test('CF self-built front + WG exit judges unsupported', () {
      expect(
        form(
          cfg([
            {
              'name': 'e',
              'type': 'vless',
              'network': 'ws',
              'server': 'front.example.workers.dev',
            },
          ]),
        ),
        ChainForm.unsupportedCfWg,
      );
      // Airport ws entry keeps the verified relay form.
      expect(
        form(
          cfg([
            {
              'name': 'e',
              'type': 'vless',
              'network': 'ws',
              'server': 'node.airport.example.com',
            },
          ]),
        ),
        ChainForm.warpRelay,
      );
      // CF front + TCP exit stays direct: only the
      // WireGuard/IPv6 landing combination is unsupported.
      expect(
        form(
          cfg([
            {
              'name': 'e',
              'type': 'vless',
              'network': 'ws',
              'server': 'front.example.workers.dev',
            },
          ]),
          exit: cfg([
            {'name': 'wg', 'type': 'vless', 'network': 'tcp'},
          ]),
        ),
        ChainForm.direct,
      );
      // Mixed group (CF member + airport member) is not
      // declared unsupported: the relay can ride the airport
      // member.
      final mixed = cfg(
        [
          {
            'name': 'a',
            'type': 'vless',
            'network': 'ws',
            'server': 'front.example.workers.dev',
          },
          {
            'name': 'b',
            'type': 'vless',
            'network': 'ws',
            'server': 'node.airport.example.com',
          },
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
        form(mixed, entryKind: ChainTargetKind.group),
        ChainForm.warpRelay,
      );
    });
    test('unknown leaves and missing configs judge direct', () {
      expect(form(null), ChainForm.direct);
      expect(
        form(
          cfg([
            {'name': 'other', 'type': 'vless', 'network': 'ws'},
          ]),
        ),
        ChainForm.direct,
      );
    });
  });
}
