import 'package:angelamihomo/common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tray icon state rule (2026-12-23)', () {
    final suffix = system.isWindows ? 'ico' : 'png';

    test('not enabled is white', () {
      expect(utils.getTrayIconPath(isStart: false),
          'assets/images/icon_white.$suffix');
    });

    test('enabled is the original four-colour mark', () {
      expect(
          utils.getTrayIconPath(isStart: true), 'assets/images/icon.$suffix');
    });

    test('weak-network flash phase is white while enabled', () {
      expect(utils.getTrayIconPath(isStart: true, flashWhite: true),
          'assets/images/icon_white.$suffix');
    });

    test('flash phase never colours a stopped tray', () {
      expect(utils.getTrayIconPath(isStart: false, flashWhite: true),
          'assets/images/icon_white.$suffix');
      expect(utils.getTrayIconPath(isStart: false, flashWhite: false),
          'assets/images/icon_white.$suffix');
    });
  });
}
