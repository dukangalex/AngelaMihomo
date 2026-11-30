import 'dart:convert';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T405: a stored config with one unparseable section must lose
/// only that section — every other section keeps its stored values
/// verbatim, the broken section returns to its defaults, and the
/// reset is reported with the section name and the reason.
void main() {
  Map<String, Object?> healthyJson() {
    final config = Config(
      themeProps: const ThemeProps(),
      appSetting: const AppSettingProps(
        testUrl: 'https://example.com/custom-test',
        locale: 'zh_CN',
      ),
      profiles: [
        Profile.normal(label: 'Alpha', url: 'https://example.com/a'),
        Profile.normal(label: 'Beta', url: 'https://example.com/b'),
      ],
      currentProfileId: 'alpha-id',
      healthCheckTimeout: 9000,
      nodeExcludeFilter: 'keep-me',
    );
    // Round-trip through real JSON so the fixture matches what is
    // actually stored on disk.
    return json.decode(json.encode(config.toJson()))
        as Map<String, Object?>;
  }

  group('T405 config section tolerance', () {
    test('healthy config parses identically through the tolerant path', () {
      final failures = <String>[];
      final parsed = Config.compatibleFromJson(
        healthyJson(),
        onSectionFailure: (section, _) => failures.add(section),
      );
      expect(failures, isEmpty);
      expect(parsed.appSetting.testUrl, 'https://example.com/custom-test');
      expect(parsed.profiles, hasLength(2));
      expect(parsed.healthCheckTimeout, 9000);
      expect(parsed.nodeExcludeFilter, 'keep-me');
    });

    test('unknown keys at every level are ignored, nothing is lost', () {
      final json = healthyJson();
      json['futureTopLevel'] = {'anything': true};
      (json['appSetting'] as Map)['futureSetting'] = 42;
      (json['vpnProps'] as Map)['futureVpnField'] = 'x';
      final failures = <String>[];
      final parsed = Config.compatibleFromJson(
        json,
        onSectionFailure: (section, _) => failures.add(section),
      );
      expect(failures, isEmpty);
      expect(parsed.appSetting.testUrl, 'https://example.com/custom-test');
      expect(parsed.profiles, hasLength(2));
    });

    test('one broken section resets alone, siblings survive verbatim', () {
      final json = healthyJson();
      (json['vpnProps'] as Map)['trayLeftClickBehavior'] = 'fromTheFuture';
      final failures = <String, Object>{};
      final parsed = Config.compatibleFromJson(
        json,
        onSectionFailure: (section, error) => failures[section] = error,
      );
      expect(parsed.vpnProps, defaultVpnProps);
      expect(failures.keys, contains('vpnProps'));
      // Everything else is untouched.
      expect(parsed.appSetting.testUrl, 'https://example.com/custom-test');
      expect(parsed.appSetting.locale, 'zh_CN');
      expect(parsed.profiles.map((p) => p.label), ['Alpha', 'Beta']);
      expect(parsed.healthCheckTimeout, 9000);
      expect(parsed.nodeExcludeFilter, 'keep-me');
    });

    test('unknown enum value inside appSetting costs only that field', () {
      final json = healthyJson();
      (json['appSetting'] as Map)['recoveryStrategy'] = 'fromTheFuture';
      final parsed = Config.compatibleFromJson(json);
      expect(
        parsed.appSetting.recoveryStrategy,
        RecoveryStrategy.compatible,
      );
      expect(parsed.appSetting.testUrl, 'https://example.com/custom-test');
      expect(parsed.appSetting.locale, 'zh_CN');
      expect(parsed.profiles, hasLength(2));
    });

    test('one broken profile drops alone, the rest are kept', () {
      final json = healthyJson();
      final profiles = json['profiles'] as List;
      (profiles[1] as Map)['autoUpdateDuration'] = 'not-a-duration';
      final failures = <String>[];
      final parsed = Config.compatibleFromJson(
        json,
        onSectionFailure: (section, _) => failures.add(section),
      );
      expect(parsed.profiles, hasLength(1));
      expect(parsed.profiles.single.label, 'Alpha');
      expect(failures, contains('profiles'));
      expect(parsed.appSetting.testUrl, 'https://example.com/custom-test');
    });

    test('broken theme section resets alone', () {
      final json = healthyJson();
      (json['themeProps'] as Map)['primaryColors'] = 'not-a-list';
      final failures = <String, Object>{};
      final parsed = Config.compatibleFromJson(
        json,
        onSectionFailure: (section, error) => failures[section] = error,
      );
      expect(parsed.themeProps, defaultThemeProps);
      expect(failures.keys, contains('themeProps'));
      expect(parsed.profiles, hasLength(2));
    });

    test('mistyped scalar falls back to its default with a report', () {
      final json = healthyJson();
      json['healthCheckTimeout'] = 'soon';
      (json['vpnProps'] as Map)['trayLeftClickBehavior'] = 'fromTheFuture';
      final failures = <String>[];
      final parsed = Config.compatibleFromJson(
        json,
        onSectionFailure: (section, _) => failures.add(section),
      );
      expect(parsed.healthCheckTimeout, 5000);
      expect(failures, contains('healthCheckTimeout'));
    });
  });
}
