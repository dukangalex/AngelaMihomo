import 'package:angelamihomo/common/system_explicit.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'direct exceptions reject global/direct without modifying their mode',
    () {
      for (final options in [
        SystemExplicitOptions(chinaDirect: true),
        SystemExplicitOptions(lanDirect: true),
      ]) {
        expect(systemExplicitModeCompatible(options, Mode.rule), isTrue);
        for (final mode in [Mode.global, Mode.direct]) {
          expect(systemExplicitModeCompatible(options, mode), isFalse);
          expect(
            () => requireSystemExplicitMode(options, mode),
            throwsStateError,
          );
        }
      }
    },
  );
  test('interception options are compatible with every mode (T54)', () {
    for (final options in [
      SystemExplicitOptions(privacy: true),
      SystemExplicitOptions(blockCommonWebRtc: true),
      SystemExplicitOptions(blockAds: true),
    ]) {
      for (final mode in Mode.values) {
        expect(systemExplicitModeCompatible(options, mode), isTrue);
        requireSystemExplicitMode(options, mode);
      }
    }
  });
  test('global/direct synthesis: interception rules plus mode MATCH', () {
    final options = SystemExplicitOptions(
      privacy: true,
      blockAds: true,
      chinaDirect: true,
    );
    final global = options.buildRuntimeRulesForMode(Mode.global);
    expect(global.last, 'MATCH,GLOBAL');
    expect(global, contains('GEOSITE,category-ads-all,REJECT'));
    // Direct exceptions are never emitted outside rule mode.
    expect(global, isNot(contains('GEOSITE,geolocation-cn,DIRECT')));
    final direct = options.buildRuntimeRulesForMode(Mode.direct);
    expect(direct.last, 'MATCH,DIRECT');
    expect(
      SystemExplicitOptions(
        chinaDirect: true,
      ).buildRuntimeRulesForMode(Mode.global),
      isEmpty,
    );
    expect(effectiveRuntimeMode(options, Mode.global), Mode.rule);
    expect(effectiveRuntimeMode(options, Mode.direct), Mode.rule);
    expect(
      effectiveRuntimeMode(
        SystemExplicitOptions(chinaDirect: true),
        Mode.global,
      ),
      Mode.global,
    );
    expect(effectiveRuntimeMode(options, Mode.rule), Mode.rule);
  });
  test('T54 defect 2: interception synthesis must not flip the UI mode', () {
    // The core runs rule under the hood when interception is on, so a
    // core report of rule is the expected state — adopting it flipped
    // the UI back to Rule after every group refresh and made
    // "Global + core running + interception on" unreachable.
    for (final userMode in [Mode.global, Mode.direct]) {
      expect(
        shouldAdoptCoreMode(
          userMode: userMode,
          coreMode: Mode.rule,
          options: SystemExplicitOptions(privacy: true),
        ),
        isFalse,
      );
      expect(
        shouldAdoptCoreMode(
          userMode: userMode,
          coreMode: Mode.rule,
          options: SystemExplicitOptions(blockAds: true),
        ),
        isFalse,
      );
    }
    // Steady state with nothing enabled: core matches the selection.
    expect(
      shouldAdoptCoreMode(
        userMode: Mode.global,
        coreMode: Mode.global,
        options: SystemExplicitOptions(),
      ),
      isFalse,
    );
    // A genuine external change is still adopted, as before.
    expect(
      shouldAdoptCoreMode(
        userMode: Mode.global,
        coreMode: Mode.rule,
        options: SystemExplicitOptions(),
      ),
      isTrue,
    );
    expect(
      shouldAdoptCoreMode(
        userMode: Mode.rule,
        coreMode: Mode.global,
        options: SystemExplicitOptions(),
      ),
      isTrue,
    );
    expect(
      shouldAdoptCoreMode(
        userMode: Mode.rule,
        coreMode: Mode.direct,
        options: SystemExplicitOptions(privacy: true),
      ),
      isTrue,
    );
  });
  test('disabled options preserve the selected mode', () {
    for (final mode in Mode.values) {
      expect(
        systemExplicitModeCompatible(SystemExplicitOptions(), mode),
        isTrue,
      );
      requireSystemExplicitMode(SystemExplicitOptions(), mode);
    }
  });

  test(
    'saving explicit changes reloads the full profile after persistence',
    () async {
      final calls = <String>[];
      await saveAndReloadSystemExplicit(
        save: () async => calls.add('save'),
        reload: () async {
          calls.add('full-profile-setup');
          return true;
        },
      );
      expect(calls, ['save', 'full-profile-setup']);
    },
  );

  test('reload errors are surfaced instead of claiming success', () async {
    await expectLater(
      saveAndReloadSystemExplicit(
        save: () async {},
        reload: () async => throw StateError('reload failed'),
      ),
      throwsStateError,
    );
  });

  test('a skipped profile setup is not reported as applied', () async {
    await expectLater(
      saveAndReloadSystemExplicit(save: () async {}, reload: () async => false),
      throwsStateError,
    );
  });

  test('failed persistence never reloads the explicit rules', () async {
    var reloaded = false;
    await expectLater(
      saveAndReloadSystemExplicit(
        save: () async => throw StateError('save failed'),
        reload: () async {
          reloaded = true;
          return true;
        },
      ),
      throwsStateError,
    );
    expect(reloaded, isFalse);
  });

  test('options persist without changing unrelated choices', () {
    final opt = SystemExplicitOptions(privacy: true, chinaDirect: true);
    final restored = SystemExplicitOptions.fromJson(opt.toJson());
    expect(restored.privacy, isTrue);
    expect(restored.chinaDirect, isTrue);
    // T54: in global mode only the interception class (privacy here)
    // is emitted, closed by the mode MATCH; direct exceptions are not.
    final globalRules = restored.buildRuntimeRulesForMode(Mode.global);
    expect(globalRules.last, 'MATCH,GLOBAL');
    expect(globalRules, isNot(contains('GEOSITE,geolocation-cn,DIRECT')));
    expect(restored.buildRuntimeRulesForMode(Mode.rule), isNotEmpty);
  });
  test('all routing exceptions and filters are opt-in', () {
    final options = SystemExplicitOptions();
    expect(options.anyEnabled, isFalse);
    expect(options.buildRuntimeRules(), isEmpty);
    final legacy = SystemExplicitOptions.fromJson({
      'privacy': true,
      'adapt': true,
      // Removed switch: a stored true is ignored, never resurrected,
      // and toJson no longer writes the key back.
      'chinaPublicDnsDirect': true,
    });
    expect(legacy.toJson().containsKey('chinaPublicDnsDirect'), isFalse);
    expect(
      legacy.buildRuntimeRules(),
      isNot(contains('DOMAIN-SUFFIX,doh.pub,DIRECT')),
    );
    expect(legacy.lanDirect, isFalse);
    expect(legacy.blockCommonWebRtc, isFalse);
  });

  test('China direct is the China domain and IP category only', () {
    final rules = SystemExplicitOptions(chinaDirect: true).buildRuntimeRules();
    expect(rules, [
      'GEOSITE,geolocation-cn,DIRECT',
      'GEOIP,CN,DIRECT,no-resolve',
    ]);
  });

  test('LAN routing covers private address and local-domain classes', () {
    final rules = SystemExplicitOptions(lanDirect: true).buildRuntimeRules();
    expect(rules, contains('GEOIP,private,DIRECT,no-resolve'));
    expect(rules, contains('IP-CIDR,192.168.0.0/16,DIRECT,no-resolve'));
    expect(rules, contains('IP-CIDR6,fc00::/7,DIRECT,no-resolve'));
    expect(rules, contains('DOMAIN-SUFFIX,home.arpa,DIRECT'));
    // T633: 内网（tailnet）与局域网同属直连例外。
    expect(rules, contains('DOMAIN-SUFFIX,ts.net,DIRECT'));
    expect(rules, contains('IP-CIDR,100.64.0.0/10,DIRECT,no-resolve'));
    expect(rules, contains('IP-CIDR6,fd7a:115c:a1e0::/48,DIRECT,no-resolve'));
  });

  test('WebRTC blocker covers STUN/TURN domains and UDP port ranges', () {
    final rules = SystemExplicitOptions(
      blockCommonWebRtc: true,
    ).buildRuntimeRules();
    expect(rules, [
      'DOMAIN-KEYWORD,stun,REJECT',
      'DOMAIN-KEYWORD,turn,REJECT',
      'DOMAIN-SUFFIX,stun.l.google.com,REJECT',
      'AND,((NETWORK,UDP),(DST-PORT,3478-3480)),REJECT',
      'AND,((NETWORK,UDP),(DST-PORT,5349-5355)),REJECT',
      'AND,((NETWORK,UDP),(DST-PORT,19302-19305)),REJECT',
    ]);
  });
  test('ad blocker is a single GEOSITE category rule', () {
    final rules = SystemExplicitOptions(blockAds: true).buildRuntimeRules();
    expect(rules, ['GEOSITE,category-ads-all,REJECT']);
    final restored = SystemExplicitOptions.fromJson(
      SystemExplicitOptions(blockAds: true).toJson(),
    );
    expect(restored.blockAds, isTrue);
    expect(SystemExplicitOptions.fromJson({}).blockAds, isFalse);
  });
  test('QUIC China exemption shares the China-direct determination', () {
    // Either switch alone exempts China QUIC: one traffic class, one owner.
    expect(
      quicBlockExemptsChina(
        vpnExcludeChina: true,
        chinaDirect: false,
        isRussian: false,
      ),
      isTrue,
    );
    expect(
      quicBlockExemptsChina(
        vpnExcludeChina: false,
        chinaDirect: true,
        isRussian: false,
      ),
      isTrue,
    );
    expect(
      quicBlockExemptsChina(
        vpnExcludeChina: false,
        chinaDirect: false,
        isRussian: false,
      ),
      isFalse,
    );
    expect(
      quicBlockExemptsChina(
        vpnExcludeChina: true,
        chinaDirect: true,
        isRussian: true,
      ),
      isFalse,
    );
  });
  test('QUIC block exempts direct-class only when allowDirectQuic on', () {
    final on = quicBlockRule(exemptChina: true, allowDirectQuic: true);
    expect(on, contains('(GEOIP,private,no-resolve)'));
    expect(on, contains('(IP-CIDR,192.168.0.0/16,no-resolve)'));
    expect(on, contains('(GEOSITE,geolocation-cn)'));
    expect(on, contains('(DOMAIN-SUFFIX,ts.net)'));
    expect(on, endsWith(',REJECT'));
    final off = quicBlockRule(exemptChina: false, allowDirectQuic: false);
    expect(off, isNot(contains('private')));
    expect(off, isNot(contains('192.168')));
    expect(off, contains('(DOMAIN-SUFFIX,ts.net)'));
    // Exact logic-rule parenthesisation: one extra closing paren here
    // made the core reject the whole prepend rule.
    expect(
      off,
      'AND,((NETWORK,UDP),(DST-PORT,443),(NOT,((OR,((DOMAIN-SUFFIX,ts.net),'
      '(IP-CIDR,100.64.0.0/10,no-resolve)))))),REJECT',
    );
    for (final exemptChina in [true, false]) {
      for (final allowDirectQuic in [true, false]) {
        final rule = quicBlockRule(
          exemptChina: exemptChina,
          allowDirectQuic: allowDirectQuic,
        );
        expect(
          '('.allMatches(rule).length,
          ')'.allMatches(rule).length,
          reason: rule,
        );
      }
    }
  });
  test('port protections precede direct routing exceptions', () {
    final rules = SystemExplicitOptions(
      chinaDirect: true,
      lanDirect: true,
      blockCommonWebRtc: true,
    ).buildRuntimeRules();
    expect(
      rules.indexOf('DOMAIN-KEYWORD,stun,REJECT'),
      lessThan(rules.indexOf('GEOSITE,geolocation-cn,DIRECT')),
    );
    expect(
      rules.indexOf('AND,((NETWORK,UDP),(DST-PORT,3478-3480)),REJECT'),
      lessThan(rules.indexOf('GEOIP,private,DIRECT,no-resolve')),
    );
  });
}
