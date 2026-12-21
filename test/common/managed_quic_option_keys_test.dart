import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:code_forge/script.dart';
import 'package:flutter_test/flutter_test.dart';

import '../plugins/code_forge/support.dart';

/// Chain.36 audit P1-2 (+P2 managed allow-direct): the settings
/// page wrote QUIC option keys the managed script never
/// declared (`禁用内核QUIC流量` / `放行直连QUIC流量` vs the
/// script's `屏蔽国外QUIC` / `放行直连QUIC`), so both switches
/// were dead in managed mode — and because the script rejects
/// unknown custom-option keys, the stored legacy keys could
/// fail generation outright. These tests pin the Dart constants
/// against the script's declared keys, the legacy migration,
/// and the generated rules for every switch combination.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Dart QUIC constants are keys the script declares', () {
    final managed = File('assets/scripts/managed.js').readAsStringSync();
    final block = RegExp(
      r'const ruleOptionsEnable = \{([\s\S]*?)\n\};',
    ).firstMatch(managed);
    expect(block, isNotNull);
    final declared = {
      for (final m in RegExp(
        r'^\s+([^\s:/]+):',
        multiLine: true,
      ).allMatches(block!.group(1)!))
        m.group(1)!,
    };
    expect(declared, contains(managedQuicBlockOption));
    expect(declared, contains(managedQuicAllowDirectOption));
    for (final legacy in [
      ...legacyManagedQuicBlockOptions,
      ...legacyManagedQuicAllowDirectOptions,
    ]) {
      expect(declared, isNot(contains(legacy)), reason: legacy);
    }
  });

  test('no Dart surface writes a legacy QUIC spelling', () {
    // The migration table in managed_script.dart is the only
    // place legacy spellings may appear; every other surface
    // must go through the constants.
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      // Windows lists paths with backslashes; normalise before
      // matching so the migration-table exemption holds there too.
      final path = entity.path.replaceAll('\\', '/');
      if (path.contains('/generated/')) continue;
      if (path.endsWith('lib/common/managed_script.dart')) continue;
      final text = entity.readAsStringSync();
      for (final legacy in [
        ...legacyManagedQuicBlockOptions,
        ...legacyManagedQuicAllowDirectOptions,
      ]) {
        if (text.contains(legacy)) offenders.add('$path: $legacy');
      }
    }
    expect(offenders, isEmpty);
  });

  test('legacy stored options migrate, current key wins', () {
    expect(migrateManagedOptions({'禁用内核QUIC流量': false}), {
      managedQuicBlockOption: false,
    });
    expect(migrateManagedOptions({'屏蔽内核QUIC流量': false, '放行直连QUIC流量': false}), {
      managedQuicBlockOption: false,
      managedQuicAllowDirectOption: false,
    });
    // Newest legacy spelling wins over the older one.
    expect(migrateManagedOptions({'禁用内核QUIC流量': false, '屏蔽内核QUIC流量': true}), {
      managedQuicBlockOption: false,
    });
    // A value already under the current key is authoritative.
    expect(
      migrateManagedOptions({
        managedQuicBlockOption: true,
        '禁用内核QUIC流量': false,
      }),
      {managedQuicBlockOption: true},
    );
    // Unrelated options pass through; input is not mutated.
    final input = {'AI': false, '放行直连QUIC流量': false};
    expect(migrateManagedOptions(input), {
      'AI': false,
      managedQuicAllowDirectOption: false,
    });
    expect(input, {'AI': false, '放行直连QUIC流量': false});
    expect(
      managedQuicOptionValue({
        '放行直连QUIC流量': false,
      }, managedQuicAllowDirectOption),
      isFalse,
    );
    expect(managedQuicOptionValue({}, managedQuicBlockOption), isNull);
  });

  test('ManagedScript.script hands the script migrated options', () async {
    final script = await ManagedScript.script(
      const ManagedProps(options: {'禁用内核QUIC流量': false, '放行直连QUIC流量': false}),
      raw: 'function main(config) { return config; }',
    );
    expect(script.customOptions, {
      managedQuicBlockOption: false,
      managedQuicAllowDirectOption: false,
    });
  });

  // The script-engine native library is built by CI / release
  // builds; without it these end-to-end cases skip (the key,
  // migration and constants cases above still run everywhere).
  final nativeLib = File(
    'plugins/code_forge/rust/target/release/'
    '${Platform.isWindows
        ? 'code_forge.dll'
        : Platform.isMacOS
        ? 'libcode_forge.dylib'
        : 'libcode_forge.so'}',
  );
  group(
    'managed generation honours both QUIC switches',
    () {
      Future<List<String>> rulesFor(Map<String, bool> stored) async {
        await initEditorNative();
        final dir = await Directory.systemTemp.createTemp('quic_keys_');
        addTearDown(() => dir.delete(recursive: true));
        final input = File('${dir.path}/input.json')
          ..writeAsStringSync(
            json.encode({
              'port': 7890,
              'mode': 'rule',
              'proxies': [
                {
                  'name': 'HK-1',
                  'type': 'ss',
                  'server': '127.0.0.1',
                  'port': 8388,
                  'cipher': 'aes-128-gcm',
                  'password': 'x',
                },
              ],
              'proxy-groups': <Object?>[],
              'rules': ['MATCH,DIRECT'],
            }),
          );
        final output = File('${dir.path}/output.json');
        final script = await ManagedScript.script(
          ManagedProps(options: stored),
          bundled: true,
        );
        await evaluateScriptFile(
          script: script.content,
          inputPath: input.path,
          outputPath: output.path,
          customOptions: json.encode(script.customOptions),
          token: 7,
        );
        final result =
            json.decode(output.readAsStringSync()) as Map<String, dynamic>;
        return (result['rules'] as List).cast<String>();
      }

      bool isQuicBlock(String r) =>
          r.contains('(NETWORK,UDP)') && r.contains('(DST-PORT,443)');

      test('defaults: foreign QUIC blocked, direct-class exempt', () async {
        final rules = await rulesFor({});
        final quic = rules.where(isQuicBlock).toList();
        expect(quic, hasLength(1));
        expect(quic.single, contains('(RULE-SET,private_ip,no-resolve)'));
      });

      test('allow-direct off: private exemption removed', () async {
        final rules = await rulesFor({managedQuicAllowDirectOption: false});
        final quic = rules.where(isQuicBlock).toList();
        expect(quic, hasLength(1));
        expect(quic.single, isNot(contains('private_ip')));
      });

      test('block off: no QUIC rule at all', () async {
        final rules = await rulesFor({managedQuicBlockOption: false});
        expect(rules.where(isQuicBlock), isEmpty);
      });

      test('legacy stored keys generate instead of throwing', () async {
        // Before the migration these keys reached the script,
        // which rejects unknown custom options.
        final rules = await rulesFor({
          '禁用内核QUIC流量': false,
          '放行直连QUIC流量': false,
        });
        expect(rules.where(isQuicBlock), isEmpty);
        final rules2 = await rulesFor({'放行直连QUIC流量': false});
        final quic = rules2.where(isQuicBlock).toList();
        expect(quic, hasLength(1));
        expect(quic.single, isNot(contains('private_ip')));
      });
    },
    skip: nativeLib.existsSync()
        ? false
        : 'script engine native library not built',
  );
}
