import 'dart:io';

import 'package:angelamihomo/common/path.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'missing Downloads support falls back to the app data directory',
    () async {
      final home = await Directory.systemTemp.createTemp('angelamihomo_paths_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => home.path);
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await home.delete(recursive: true);
      });

      final paths = AppPath();
      final data = await paths.dataDir.future;
      final downloads = await paths.downloadDir.future.timeout(
        const Duration(seconds: 5),
      );
      expect(downloads.path, data.path);
      expect(downloads.existsSync(), isTrue);
    },
    skip: !Platform.isLinux,
  );

  test('T712: profile id cannot traverse out of the profiles dir', () {
    expect(profileFileName('abc'), 'abc.yaml');
    expect(profileFileName('../../evil'), 'evil.yaml');
    expect(profileFileName(r'..\..\evil'), 'evil.yaml');
    expect(profileFileName('/etc/passwd'), 'passwd.yaml');
    expect(profileFileName(''), '_.yaml');
  });
}
