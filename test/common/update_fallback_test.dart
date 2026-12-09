import 'package:angelamihomo/common/update_fallback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('unverifiedDownloadGateAction (T603 F4-1)', () {
    test('with a dialog context the warning must be shown first', () {
      expect(
        unverifiedDownloadGateAction(hasDialogContext: true),
        UnverifiedDownloadGateAction.showWarning,
      );
    });

    test('without a dialog context it refuses with a notice instead '
        'of opening the download page silently', () {
      expect(
        unverifiedDownloadGateAction(hasDialogContext: false),
        UnverifiedDownloadGateAction.refuseWithNotice,
      );
    });
  });

  group('second call site: _downloadAndInstallUpdate escape hatch '
      '(T603 F4-1)', () {
    // The in-app (verified) path reaches its browser escape hatch
    // exactly when the progress-dialog context is missing — the
    // navigator context is null or unmounted — so the gate input
    // there is hasDialogContext: false and the raw package URL
    // must not open; it fails closed with a notice instead.
    test('missing progress-dialog context refuses with a notice, '
        'never opens the raw package URL', () {
      expect(
        unverifiedDownloadGateAction(hasDialogContext: false),
        UnverifiedDownloadGateAction.refuseWithNotice,
      );
      // And without a shown warning there is no confirmation that
      // could open the URL either.
      expect(
        shouldOpenUnverifiedDownload(warningShown: false, accepted: null),
        isFalse,
      );
    });

    test('if a dialog context exists, the same warning-then-confirm '
        'rule applies as at the release-page fallback', () {
      expect(
        unverifiedDownloadGateAction(hasDialogContext: true),
        UnverifiedDownloadGateAction.showWarning,
      );
      expect(
        shouldOpenUnverifiedDownload(warningShown: true, accepted: true),
        isTrue,
      );
      expect(
        shouldOpenUnverifiedDownload(warningShown: true, accepted: false),
        isFalse,
      );
    });
  });

  group('shouldOpenUnverifiedDownload (T603 F4-1)', () {
    test('opens only when the warning was shown and confirmed', () {
      expect(
        shouldOpenUnverifiedDownload(warningShown: true, accepted: true),
        isTrue,
      );
    });

    test('cancel, dismiss and never-shown warnings never open', () {
      expect(
        shouldOpenUnverifiedDownload(warningShown: true, accepted: false),
        isFalse,
      );
      expect(
        shouldOpenUnverifiedDownload(warningShown: true, accepted: null),
        isFalse,
      );
      expect(
        shouldOpenUnverifiedDownload(warningShown: false, accepted: true),
        isFalse,
      );
      expect(
        shouldOpenUnverifiedDownload(warningShown: false, accepted: null),
        isFalse,
      );
    });
  });
}
