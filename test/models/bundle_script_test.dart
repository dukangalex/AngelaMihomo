import 'dart:convert';

import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T406: merged subscriptions join the custom-script system, and
/// the merge report carries the dropped-node count end to end.
void main() {
  const script = Script(id: 'script-1', label: 'Mine');
  const props = ScriptProps(scripts: [script]);

  Profile profile({
    bool managed = false,
    bool bundle = false,
    String? scriptId,
  }) {
    return Profile(
      id: 'p1',
      autoUpdateDuration: const Duration(hours: 24),
      managed: managed,
      scriptId: scriptId,
      bundle: bundle ? const ProfileBundle() : null,
    );
  }

  group('T406 bundle custom script resolution', () {
    test('a bundle with a chosen script resolves it', () {
      final bundle = profile(bundle: true, scriptId: 'script-1');
      expect(props.scriptOf(bundle)?.id, 'script-1');
    });

    test('a bundle without a script resolves none', () {
      expect(props.scriptOf(profile(bundle: true)), isNull);
    });

    test('a profile run by the managed script stays pinned to it', () {
      final managedProfile = profile(managed: true, scriptId: 'script-1');
      expect(managedProfile.runsManagedScript, isTrue);
      expect(props.scriptOf(managedProfile), isNull);
    });

    test('a normal profile still resolves its script', () {
      expect(props.scriptOf(profile(scriptId: 'script-1'))?.id, 'script-1');
      expect(props.scriptOf(profile()), isNull);
    });

    test('an unknown script id resolves none', () {
      expect(props.scriptOf(profile(bundle: true, scriptId: 'gone')), isNull);
    });
  });

  group('T406 merge report dropped count', () {
    test('parses the dropped count the core reports', () {
      final report = BundleReport.fromJson(
        json.decode('{"proxies": 9, "duplicates": 1, "groups": 3, "dropped": 2}')
            as Map<String, Object?>,
      );
      expect(report.proxies, 9);
      expect(report.dropped, 2);
    });

    test('older reports without the field read as zero', () {
      final report = BundleReport.fromJson(
        json.decode('{"proxies": 9, "duplicates": 1, "groups": 3}')
            as Map<String, Object?>,
      );
      expect(report.dropped, 0);
    });
  });
}
