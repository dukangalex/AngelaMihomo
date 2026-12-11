import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Config _config(String label) => Config(
  themeProps: defaultThemeProps,
  profiles: [Profile.normal(label: label)],
);

/// Simulates a broken platform secure storage (keychain
/// unavailable): every read/write throws, so utils.encryptSecret
/// cannot obtain its key and fails.
class _ThrowingSecureStoragePlatform extends FlutterSecureStoragePlatform {
  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => throw StateError('secure storage unavailable');

  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) async => throw StateError('secure storage unavailable');

  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) async => throw StateError('secure storage unavailable');

  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) async => throw StateError('secure storage unavailable');

  @override
  Future<void> deleteAll({required Map<String, String> options}) async =>
      throw StateError('secure storage unavailable');

  @override
  Future<Map<String, String>> readAll({
    required Map<String, String> options,
  }) async => throw StateError('secure storage unavailable');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory home;
  late String path;

  Future<SharedPreferences> prefs() async =>
      (await preferences.sharedPreferencesCompleter.future)!;

  Future<String?> savedLabel([String? target]) async {
    final file = File(target ?? path);
    if (!await file.exists()) return null;
    final config = Config.compatibleFromJson(
      json.decode(await file.readAsString()),
    );
    return config.profiles.firstOrNull?.label;
  }

  setUpAll(() async {
    home = await Directory.systemTemp.createTemp('angelamihomo_preferences_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => home.path,
        );
    SharedPreferences.setMockInitialValues({});
    path = await appPath.appConfigPath;
  });

  tearDownAll(() => home.delete(recursive: true));

  setUp(() async {
    for (final name in [path, '$path.bak']) {
      final file = File(name);
      if (await file.exists()) await file.delete();
    }
    await (await prefs()).clear();
    await preferences.getConfig();
  });

  test('并发保存时最后一次写入胜出', () async {
    final results = await Future.wait([
      for (var index = 0; index < 8; index++)
        preferences.saveConfig(_config('profile-$index')),
    ]);
    expect(results, everyElement(isTrue));
    expect(await savedLabel(), 'profile-7');
    expect(
      home.listSync().where((item) => item.path.endsWith('.tmp')),
      isEmpty,
    );
  });

  test('内容没变时不重复写盘，文件丢失时补写', () async {
    final config = _config('same');
    await preferences.saveConfig(config);
    final modified = await File(path).lastModified();
    await Future.delayed(const Duration(milliseconds: 20));
    await preferences.saveConfig(config);
    await preferences.saveConfig(config.copyWith());
    expect(await File(path).lastModified(), modified);
    await File(path).delete();
    await preferences.saveConfig(config.copyWith());
    expect(await savedLabel(), 'same');
    await preferences.saveConfig(_config('changed'));
    expect(await savedLabel(), 'changed');
  });

  test('配置文件损坏时回退到启动时备份', () async {
    await preferences.saveConfig(_config('good'));
    expect((await preferences.getConfig())?.profiles.single.label, 'good');
    expect(await savedLabel('$path.bak'), 'good');
    await File(path).writeAsString('{broken');
    final config = await preferences.getConfig();
    expect(config?.profiles.single.label, 'good');
    expect(await savedLabel(), 'good');
  });

  test('旧版镜像只用于恢复，并在写入后清除', () async {
    final store = await prefs();
    await store.setString(configKey, json.encode(_config('legacy')));
    final config = await preferences.getConfig();
    expect(config?.profiles.single.label, 'legacy');
    expect(await savedLabel(), 'legacy');
    expect(store.containsKey(configKey), isFalse);
  });

  test('不再把配置镜像写入 SharedPreferences', () async {
    await preferences.saveConfig(_config('file-only'));
    final store = await prefs();
    expect(store.containsKey(configKey), isFalse);
    expect(store.getBool('autoLaunch'), isFalse);
  });

  group('敏感字段落盘加密（T249）', () {
    Config secretConfig() => Config(
      themeProps: defaultThemeProps,
      appSetting: defaultAppSettingProps.copyWith(backupPassword: 'backup-pw'),
      dav: const DAV(
        uri: 'https://dav.example.com',
        user: 'dav-user',
        password: 'dav-pw',
      ),
      profiles: [
        Profile(
          id: 'p1',
          label: 'secret-profile',
          url: 'https://sub.example.com/feed?token=sekrit',
          autoUpdateDuration: const Duration(hours: 24),
        ),
      ],
    );

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
    });

    test('落盘是密文，读回还原明文', () async {
      await preferences.saveConfig(secretConfig());
      final raw = await File(path).readAsString();
      expect(raw, isNot(contains('dav-pw')));
      expect(raw, isNot(contains('dav-user')));
      expect(raw, isNot(contains('backup-pw')));
      expect(raw, isNot(contains('sekrit')));
      expect(raw, contains('ENC2~'));
      final loaded = await preferences.getConfig();
      expect(loaded?.dav?.user, 'dav-user');
      expect(loaded?.dav?.password, 'dav-pw');
      expect(loaded?.appSetting.backupPassword, 'backup-pw');
      expect(
        loaded?.profiles.single.url,
        'https://sub.example.com/feed?token=sekrit',
      );
    });

    test('age 私钥/controller secret/节点凭据落盘加密（T647 M7）', () async {
      final config = Config(
        themeProps: defaultThemeProps,
        patchClashConfig: defaultClashConfig.copyWith(
          secret: 'controller-sekrit',
          authentication: ['mixed-user:mixed-sekrit'],
        ),
        profiles: [
          Profile(
            id: 'p1',
            label: 'age-profile',
            url: 'https://sub.example.com/feed',
            ageSecretKey: 'AGE-SECRET-KEY-EXAMPLE',
            autoUpdateDuration: const Duration(hours: 24),
          ),
        ],
        nodes: [
          ProxyNode(
            id: 'n1',
            proxy: {
              'name': 'NodeA',
              'type': 'ss',
              'server': 'node.example.com',
              'port': 8388,
              'password': 'node-sekrit',
              'ws-opts': {
                'headers': {'Authorization': 'Bearer header-sekrit'},
              },
            },
            warpToken: 'warp-sekrit',
          ),
        ],
      );
      await preferences.saveConfig(config);
      final raw = await File(path).readAsString();
      for (final secret in [
        'AGE-SECRET-KEY-EXAMPLE',
        'controller-sekrit',
        'mixed-sekrit',
        'node-sekrit',
        'header-sekrit',
        'warp-sekrit',
      ]) {
        expect(raw, isNot(contains(secret)), reason: secret);
      }
      // Non-credential node fields stay readable.
      expect(raw, contains('node.example.com'));
      final loaded = await preferences.getConfig();
      expect(loaded?.profiles.single.ageSecretKey, 'AGE-SECRET-KEY-EXAMPLE');
      expect(loaded?.patchClashConfig.secret, 'controller-sekrit');
      expect(loaded?.patchClashConfig.authentication, [
        'mixed-user:mixed-sekrit',
      ]);
      expect(loaded?.nodes.single.proxy['password'], 'node-sekrit');
      expect(loaded?.nodes.single.warpToken, 'warp-sekrit');
      final wsOpts = loaded?.nodes.single.proxy['ws-opts'] as Map;
      expect((wsOpts['headers'] as Map)['Authorization'],
          'Bearer header-sekrit');
    });

    test('存量明文配置原样读入', () async {
      await File(path).writeAsString(json.encode(secretConfig()));
      final loaded = await preferences.getConfig();
      expect(loaded?.dav?.password, 'dav-pw');
      expect(loaded?.appSetting.backupPassword, 'backup-pw');
      expect(
        loaded?.profiles.single.url,
        'https://sub.example.com/feed?token=sekrit',
      );
    });

    test('异机密钥解不开的字段置空，配置仍加载', () async {
      await preferences.saveConfig(secretConfig());
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
      final loaded = await preferences.getConfig();
      expect(loaded, isNotNull);
      expect(loaded?.profiles.single.label, 'secret-profile');
      expect(loaded?.dav?.password, '');
      expect(loaded?.appSetting.backupPassword, '');
      expect(loaded?.profiles.single.url, '');
    });
  });

  group('加密失败时不静默明文落盘（T602 F-14）', () {
    Config secretConfig() => Config(
      themeProps: defaultThemeProps,
      dav: const DAV(
        uri: 'https://dav.example.com',
        user: 'dav-user',
        password: 'dav-pw',
      ),
      profiles: [
        Profile(
          id: 'p1',
          label: 'protect-failure-profile',
          url: 'https://sub.example.com/feed?token=sekrit',
          autoUpdateDuration: const Duration(hours: 24),
        ),
      ],
    );

    final notices = <String>[];
    late void Function(String) originalReporter;

    setUpAll(() async {
      // The protection notice is localized text; load the English
      // catalogue the way failure_notice_test loads zh_CN.
      await AppLocalizations.load(const Locale('en'));
    });

    setUp(() {
      notices.clear();
      originalReporter = Preferences.protectionFailureReporter;
      Preferences.protectionFailureReporter = notices.add;
    });

    tearDown(() {
      Preferences.protectionFailureReporter = originalReporter;
      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
    });

    test('加密失败：保存中止、不写明文、通知用户', () async {
      FlutterSecureStoragePlatform.instance = _ThrowingSecureStoragePlatform();
      utils.resetSecretKeyCache();

      final saved = await preferences.saveConfig(secretConfig());

      expect(saved, isFalse);
      // Nothing was persisted at all, so no plaintext secret can be
      // sitting in the config file.
      expect(await File(path).exists(), isFalse);
      expect(notices, hasLength(1));
      expect(notices.single, contains('could not be encrypted'));
    });

    test('加密恢复后同一配置可正常加密保存', () async {
      FlutterSecureStoragePlatform.instance = _ThrowingSecureStoragePlatform();
      utils.resetSecretKeyCache();
      expect(await preferences.saveConfig(secretConfig()), isFalse);

      FlutterSecureStorage.setMockInitialValues({});
      utils.resetSecretKeyCache();
      expect(await preferences.saveConfig(secretConfig()), isTrue);
      final raw = await File(path).readAsString();
      expect(raw, contains('ENC2~'));
      expect(raw, isNot(contains('dav-pw')));
      expect(raw, isNot(contains('sekrit')));
    });
  });

  group('背景水印存量默认值迁移（T400）', () {
    Config watermarkConfig(bool value) => _config('wm').copyWith(
      appSetting: defaultAppSettingProps.copyWith(dashboardWatermark: value),
    );

    Future<bool?> savedWatermark() async {
      final file = File(path);
      if (!await file.exists()) return null;
      final config = Config.compatibleFromJson(
        json.decode(await file.readAsString()),
      );
      return config.appSetting.dashboardWatermark;
    }

    test('旧默认写死的 false 首启翻 true 并落盘，标记置位', () async {
      await preferences.saveConfig(watermarkConfig(false));
      expect(await savedWatermark(), isFalse);
      final store = await prefs();
      // The suite setUp's first getConfig already ran every
      // one-time migration; rewind this one flag to stand in
      // for an install that has never seen the T400 build.
      await store.remove(watermarkDefaultMigratedKey);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.dashboardWatermark, isTrue);
      expect(await savedWatermark(), isTrue);
      expect(store.getBool(watermarkDefaultMigratedKey), isTrue);
    });

    test('迁移后用户亲手关掉的 false 不再被翻', () async {
      await preferences.saveConfig(watermarkConfig(false));
      final store = await prefs();
      expect(store.getBool(watermarkDefaultMigratedKey), isTrue);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.dashboardWatermark, isFalse);
      expect(await savedWatermark(), isFalse);
    });

    test('存量 true 不受影响，标记照常置位', () async {
      await preferences.saveConfig(watermarkConfig(true));
      final store = await prefs();
      await store.remove(watermarkDefaultMigratedKey);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.dashboardWatermark, isTrue);
      expect(store.getBool(watermarkDefaultMigratedKey), isTrue);
    });
  });

  group('测速地址存量默认值迁移（T416）', () {
    const apple = 'https://www.apple.com/library/test/success.html';
    const gstatic = 'https://www.gstatic.com/generate_204';

    Config testUrlConfig(String url) => _config(
      'tu',
    ).copyWith(appSetting: defaultAppSettingProps.copyWith(testUrl: url));

    Future<String?> savedTestUrl() async {
      final file = File(path);
      if (!await file.exists()) return null;
      final config = Config.compatibleFromJson(
        json.decode(await file.readAsString()),
      );
      return config.appSetting.testUrl;
    }

    test('旧出厂默认写死的 gstatic 首启翻苹果并落盘，标记置位', () async {
      await preferences.saveConfig(testUrlConfig(gstatic));
      expect(await savedTestUrl(), gstatic);
      final store = await prefs();
      // Same rewind as the T400 group: stand in for an install
      // that has never seen the T416 build.
      await store.remove(testUrlDefaultMigratedKey);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.testUrl, apple);
      expect(await savedTestUrl(), apple);
      expect(store.getBool(testUrlDefaultMigratedKey), isTrue);
    });

    test('迁移后用户亲手改回 gstatic 不再被翻', () async {
      await preferences.saveConfig(testUrlConfig(gstatic));
      final store = await prefs();
      expect(store.getBool(testUrlDefaultMigratedKey), isTrue);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.testUrl, gstatic);
      expect(await savedTestUrl(), gstatic);
    });

    test('存量自定义地址不受影响，标记照常置位', () async {
      await preferences.saveConfig(testUrlConfig('https://custom.example/204'));
      final store = await prefs();
      await store.remove(testUrlDefaultMigratedKey);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.testUrl, 'https://custom.example/204');
      expect(await savedTestUrl(), 'https://custom.example/204');
      expect(store.getBool(testUrlDefaultMigratedKey), isTrue);
    });

    test('存量已是苹果不受影响', () async {
      await preferences.saveConfig(testUrlConfig(apple));
      final store = await prefs();
      await store.remove(testUrlDefaultMigratedKey);
      final loaded = await preferences.getConfig();
      expect(loaded?.appSetting.testUrl, apple);
      expect(store.getBool(testUrlDefaultMigratedKey), isTrue);
    });
  });
}
