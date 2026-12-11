import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('angelamihomo_scripts_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
  });

  tearDownAll(() => home.delete(recursive: true));

  test('legacy inline content moves to files and leaves the config', () async {
    final large = 'x' * 100000;
    final legacy = ScriptProps.fromJson({
      'currentId': 'a',
      'scripts': [
        {
          'id': 'a',
          'label': 'A',
          'content': '// Compatible_With_Bettbox\nfunction main(c){return c}',
        },
        {'id': 'b', 'label': 'B', 'content': large},
      ],
    });

    final props = await legacy.externalize();

    expect(props.scripts.every((script) => script.content.isEmpty), isTrue);
    expect(json.encode(props).length, lessThan(600));
    expect(props.scripts[0].compatible, isTrue);
    expect(props.scripts[1].compatible, isFalse);
    expect(props.scripts[1].volatile, isFalse);
    expect(props.scripts[1].digest, large.toMd5());
    expect(await props.scripts[1].readContent(), large);
    expect(await props.externalize(), same(props));
  });

  test('recognizes both Bettbox and Mihomo compatibility markers', () async {
    final props = await ScriptProps.fromJson({
      'currentId': 'a',
      'scripts': [
        {
          'id': 'a',
          'label': 'A',
          'content':
              'const Compatible_With_Mihomo = { ruleOptionsEnable: true };\n'
              'function main(c){return c}',
        },
        {
          'id': 'b',
          'label': 'B',
          'content':
              'const Compatible_With_Bettbox = { ruleOptionsEnable: true };\n'
              'function main(c){return c}',
        },
        {'id': 'c', 'label': 'C', 'content': 'function main(c){return c}'},
      ],
    }).externalize();

    expect(props.scripts[0].compatible, isTrue);
    expect(props.scripts[1].compatible, isTrue);
    expect(props.scripts[2].compatible, isFalse);
  });

  test('saved content is read back and tracked by digest', () async {
    final draft = Script.create(label: 'C');
    final first = await draft.writeContent('function main(c){return c}');
    final second = await first.writeContent('function main(c){return {}}');

    final timed = await Script.create(
      label: 'D',
    ).writeContent('const now = new Date()');

    expect(first.content, isEmpty);
    expect(first.volatile, isFalse);
    expect(timed.volatile, isTrue);
    expect(second.digest, isNot(first.digest));
    expect(await second.readContent(), 'function main(c){return {}}');

    await second.deleteContent();

    expect(
      await File(await appPath.getScriptPath(second.id)).exists(),
      isFalse,
    );
    expect(await second.readContent(), isEmpty);
  });

  test('each profile resolves its own script', () {
    const props = ScriptProps(
      scripts: [
        Script(id: 'a', label: 'A'),
        Script(id: 'b', label: 'B'),
      ],
    );
    final profile = Profile.normal();

    expect(props.scriptOf(profile), isNull);
    expect(props.scriptOf(profile.copyWith(scriptId: 'b'))?.id, 'b');
    expect(props.scriptOf(profile.copyWith(scriptId: 'gone')), isNull);
    expect(
      props.scriptOf(profile.copyWith(managed: true, scriptId: 'b')),
      isNull,
    );
  });

  test('legacy global script moves onto each profile', () {
    Map<String, Object?> profile(String id, [Map<String, Object?>? extra]) => {
      'id': id,
      'autoUpdateDuration': 86400000000,
      ...?extra,
    };
    final config = Config.compatibleFromJson({
      'scriptProps': {
        'currentId': 'a',
        'scripts': [
          {'id': 'a', 'label': 'A'},
          {'id': 'b', 'label': 'B'},
        ],
      },
      'profiles': [
        profile('on'),
        profile('explicit', {'useScriptOverride': true}),
        profile('off', {'useScriptOverride': false}),
        profile('managed', {'managed': true}),
        profile('kept', {'scriptId': 'b'}),
        profile('bundle', {
          'useScriptOverride': false,
          'bundle': {'members': <Object?>[]},
        }),
      ],
    });

    expect(
      {for (final p in config.profiles) p.id: p.scriptId},
      {
        'on': 'a',
        'explicit': 'a',
        'off': null,
        'managed': 'a',
        'kept': 'b',
        'bundle': null,
      },
    );
    expect(config.profiles[3].isManaged, isTrue);
    expect(config.scriptProps.scriptOf(config.profiles[3]), isNull);
    expect(json.encode(config.scriptProps), isNot(contains('currentId')));
  });

  test('script ids cannot escape the scripts directory', () async {
    final path = await appPath.getScriptPath('../../outside');

    expect(File(path).parent.path, p.join(home.path, 'scripts'));
  });
}
