import 'package:angelamihomo/common/release_updates.dart';
import 'package:flutter_test/flutter_test.dart';

/// T651: the startup update dialog gate. With autoCheckUpdate on,
/// a new version shows the dialog once; the dismissed version
/// stays quiet; a newer version shows again; with the setting
/// off nothing shows at startup.
void main() {
  group('shouldShowAutoUpdateDialog (T651)', () {
    test('setting on, new version, nothing dismissed: shows', () {
      expect(
        shouldShowAutoUpdateDialog(
          enabled: true,
          tag: 'v1.19.8-chain.36',
          dismissedTag: null,
        ),
        isTrue,
      );
    });

    test('setting on, same version already dismissed: quiet', () {
      expect(
        shouldShowAutoUpdateDialog(
          enabled: true,
          tag: 'v1.19.8-chain.36',
          dismissedTag: 'v1.19.8-chain.36',
        ),
        isFalse,
      );
    });

    test('setting on, newer version after a dismissal: shows', () {
      expect(
        shouldShowAutoUpdateDialog(
          enabled: true,
          tag: 'v1.19.8-chain.37',
          dismissedTag: 'v1.19.8-chain.36',
        ),
        isTrue,
      );
    });

    test('setting off: never shows at startup', () {
      expect(
        shouldShowAutoUpdateDialog(
          enabled: false,
          tag: 'v1.19.8-chain.36',
          dismissedTag: null,
        ),
        isFalse,
      );
    });

    test('missing or empty tag: never shows', () {
      expect(
        shouldShowAutoUpdateDialog(
          enabled: true,
          tag: null,
          dismissedTag: null,
        ),
        isFalse,
      );
      expect(
        shouldShowAutoUpdateDialog(enabled: true, tag: '', dismissedTag: null),
        isFalse,
      );
    });
  });
}
