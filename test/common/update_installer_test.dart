import 'dart:io';

import 'package:angelamihomo/common/update_installer.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('UpdateInstaller.localAssetFileName (T284)', () {
    test('plain asset names pass through unchanged', () {
      expect(
        UpdateInstaller.localAssetFileName(
          'AngelaMihomo-1.19.8-chain.29-android-universal.apk',
        ),
        'AngelaMihomo-1.19.8-chain.29-android-universal.apk',
      );
    });

    test('forward-slash traversal is stripped to the file name', () {
      expect(UpdateInstaller.localAssetFileName('../../evil.apk'), 'evil.apk');
      expect(UpdateInstaller.localAssetFileName('/tmp/x/y.zip'), 'y.zip');
      expect(UpdateInstaller.localAssetFileName('a/b/c/pkg.dmg'), 'pkg.dmg');
    });

    test('backslash traversal is stripped to the file name', () {
      expect(
        UpdateInstaller.localAssetFileName(r'..\..\evil.exe'),
        'evil.exe',
      );
    });

    test('degenerate names fall back to a fixed file name', () {
      expect(UpdateInstaller.localAssetFileName(''), 'update-package');
      expect(UpdateInstaller.localAssetFileName('.'), 'update-package');
      expect(UpdateInstaller.localAssetFileName('..'), 'update-package');
      expect(UpdateInstaller.localAssetFileName('a/b/'), 'update-package');
    });

    test('the joined save path always stays inside the target directory', () {
      const dir = '/tmp/downloads';
      for (final name in [
        '../../evil.apk',
        r'..\..\evil.exe',
        '/etc/passwd',
        'normal.apk',
      ]) {
        final file = File('$dir/${UpdateInstaller.localAssetFileName(name)}');
        expect(file.parent.path, dir, reason: name);
      }
    });
  });

  // T598 / T603: the Android update hand-off must depend ONLY on the
  // app's own engine-scoped "app" channel — never on an
  // Activity-scoped third-party channel. open_filex cleared its
  // open_file handler on Activity detach and never restored it, so
  // in an aged process (engine cached, Activity rebuilt) the update
  // died at the last step with a MissingPluginException. Mocking the
  // "app" channel here IS the automated representation of that
  // aged-process scenario: the contract pinned by these tests is
  // that launchInstaller's Android branch talks to the own plugin
  // and to nothing else. A cold start exercises the identical code
  // path, so this also covers the cold-start regression.
  group('UpdateInstaller.launchInstaller branching (T598)', () {
    const appChannel = MethodChannel('app');
    const openFileChannel = MethodChannel('open_file');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    final appCalls = <MethodCall>[];
    var openFileCalls = 0;

    void mockAppChannel(Future<Object?> Function(MethodCall) handler) {
      messenger.setMockMethodCallHandler(appChannel, (call) async {
        appCalls.add(call);
        return handler(call);
      });
    }

    setUp(() {
      appCalls.clear();
      openFileCalls = 0;
      messenger.setMockMethodCallHandler(openFileChannel, (call) async {
        openFileCalls++;
        return null;
      });
    });

    tearDown(() {
      messenger.setMockMethodCallHandler(appChannel, null);
      messenger.setMockMethodCallHandler(openFileChannel, null);
    });

    test(
      'T598 aged-process regression: Android branch invokes the own '
      'app channel with the file path and returns null on success',
      () async {
        mockAppChannel((_) async => null);
        final error = await UpdateInstaller().launchInstallerOn(
          File('/data/cache/AngelaMihomo-1.19.9-android-universal.apk'),
          isWindows: false,
          isMacOS: false,
          isLinux: false,
          isAndroid: true,
        );
        expect(error, isNull);
        expect(appCalls, hasLength(1));
        expect(appCalls.single.method, 'launchInstaller');
        expect(appCalls.single.arguments, {
          'path': '/data/cache/AngelaMihomo-1.19.9-android-universal.apk',
        });
        // The dead-in-aged-processes third-party channel must never
        // be touched by the update path again.
        expect(openFileCalls, 0);
      },
    );

    test(
      'Android branch surfaces the native error string on failure',
      () async {
        mockAppChannel(
          (_) async => throw PlatformException(
            code: 'INSTALLER_LAUNCH_FAILED',
            message: 'installer unavailable',
          ),
        );
        final error = await UpdateInstaller().launchInstallerOn(
          File('/data/cache/update.apk'),
          isWindows: false,
          isMacOS: false,
          isLinux: false,
          isAndroid: true,
        );
        expect(error, contains('installer unavailable'));
        expect(openFileCalls, 0);
      },
    );

    test(
      'App.launchInstaller wrapper: null on success, error string on '
      'PlatformException',
      () async {
        mockAppChannel((_) async => null);
        expect(await app.launchInstaller('/data/cache/update.apk'), isNull);

        mockAppChannel(
          (_) async => throw PlatformException(
            code: 'FILE_NOT_FOUND',
            message: 'Update package not found',
          ),
        );
        expect(
          await app.launchInstaller('/data/cache/update.apk'),
          contains('Update package not found'),
        );
      },
    );

    test(
      'Windows portable .zip branch uses rundll32, not any plugin '
      'channel',
      () async {
        mockAppChannel((_) async => null);
        final error = await UpdateInstaller().launchInstallerOn(
          File(r'C:\Users\test\AppData\Local\Temp\AngelaMihomo-win.zip'),
          isWindows: true,
          isMacOS: false,
          isLinux: false,
          isAndroid: false,
        );
        // On a non-Windows test host rundll32.exe does not exist,
        // so the branch surfaces the ProcessException naming it;
        // on Windows the real rundll32 launches and reports
        // success. Either way the .zip fell through to the
        // rundll32 default-handler mechanism, not a plugin
        // channel (asserted below).
        if (Platform.isWindows) {
          expect(error, isNull);
        } else {
          expect(error, isNotNull);
          expect(error, contains('rundll32'));
        }
        expect(appCalls, isEmpty);
        expect(openFileCalls, 0);
      },
    );

    test('unsupported platform returns an error description', () async {
      mockAppChannel((_) async => null);
      final error = await UpdateInstaller().launchInstallerOn(
        File('/tmp/update.pkg'),
        isWindows: false,
        isMacOS: false,
        isLinux: false,
        isAndroid: false,
      );
      expect(error, 'no installer launcher for this platform');
      expect(appCalls, isEmpty);
      expect(openFileCalls, 0);
    });
  });
}
