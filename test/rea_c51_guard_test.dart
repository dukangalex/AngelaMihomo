import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// REA combined51 item guards. Each assertion pins a decision made
/// with measured evidence (see docs/rea-c51-decisions.md) so a later
/// refactor cannot silently undo it: v2+v3 signing, datatransport
/// upload schedulers disabled, bundled MLKit model kept, geo seed
/// assets kept, legacy native-lib packaging kept, cargo-auditable
/// and clean-tree release gates wired.
void main() {
  String read(String path) => File(path).readAsStringSync();

  test('release signing is v2+v3, same certificate config', () {
    final gradle = read('android/app/build.gradle.kts');
    expect(gradle, contains('enableV2Signing = true'));
    expect(gradle, contains('enableV3Signing = true'));
    expect(gradle, contains('enableV1Signing = false'));
  });

  test('datatransport upload schedulers are disabled in manifest', () {
    final manifest = read('android/app/src/main/AndroidManifest.xml');
    for (final component in [
      'JobInfoSchedulerService',
      'AlarmManagerSchedulerBroadcastReceiver',
    ]) {
      final start = manifest.indexOf(component);
      expect(start, greaterThanOrEqualTo(0), reason: component);
      final end = start + 400 > manifest.length
          ? manifest.length
          : start + 400;
      final block = manifest.substring(start, end);
      expect(block, contains('android:enabled="false"'),
          reason: component);
    }
  });

  test('MLKit stays bundled (no Play-Services unbundled model)', () {
    final props = read('android/gradle.properties');
    expect(props, isNot(contains('useUnbundled')));
    expect(read('pubspec.yaml'), contains('mobile_scanner:'));
  });

  test('geo seed assets remain required runtime assets', () {
    final gradle = read('android/app/build.gradle.kts');
    for (final name in [
      'GeoSite.dat',
      'geoip.metadb',
      'ASN.mmdb',
      'BundleMRS.7z',
      'zash.zip',
    ]) {
      expect(gradle, contains('"$name"'), reason: name);
    }
    final core = read('lib/clash/core.dart');
    expect(core, contains('mmdbFileName, geoSiteFileName, asnFileName'));
  });

  test('legacy native-lib packaging decision is pinned', () {
    final gradle = read('android/app/build.gradle.kts');
    expect(gradle, contains('useLegacyPackaging = true'));
  });

  test('cargo-auditable and clean-tree gates are wired', () {
    final builder = read(
        'plugins/code_forge/cargokit/build_tool/lib/src/builder.dart');
    expect(builder, contains('CARGOKIT_CARGO_AUDITABLE'));
    expect(builder, contains("'auditable'"));
    final setup = read('setup.dart');
    expect(setup, contains('ANGELA_REQUIRE_CLEAN_TREE'));
    expect(setup, contains('assertCleanCoreTreeIfRequired'));
    for (final workflow in [
      '.github/workflows/build.yaml',
      '.github/workflows/android-apk.yml',
    ]) {
      final text = read(workflow);
      expect(text, contains('cargo-auditable'), reason: workflow);
      expect(text, contains('ANGELA_REQUIRE_CLEAN_TREE'),
          reason: workflow);
    }
  });
}
