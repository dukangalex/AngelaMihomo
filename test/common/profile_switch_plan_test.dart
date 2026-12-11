import 'package:angelamihomo/common/profile_switch_plan.dart';
import 'package:flutter_test/flutter_test.dart';

// T647: handleChangeProfile had no driven tests — its routing
// (stale selection / full rebuild / hot apply) and rollback gate
// were only exercised by on-device taps. The decisions now live
// in planProfileSwitch / canRollbackProfileSwitch and are pinned
// here as tables; the controller keeps the side effects.
void main() {
  group('planProfileSwitch', () {
    // (hardRestart, profileChanged, isAndroid, serviceRunning,
    //  currentId, requestedId) -> path
    final cases =
        <(bool, bool, bool, bool, String?, String?, ProfileSwitchPath, String)>[
          // Stale selection wins over everything, even hard restart.
          (
            true,
            true,
            true,
            true,
            'newer',
            'older',
            ProfileSwitchPath.staleSelection,
            'superseded selection does nothing',
          ),
          (
            false,
            true,
            false,
            false,
            null,
            'a',
            ProfileSwitchPath.staleSelection,
            'selection cleared while queued',
          ),
          // No profile change: never stale, ids are not consulted.
          (
            false,
            false,
            true,
            true,
            'a',
            null,
            ProfileSwitchPath.hotApply,
            're-apply of current profile hot-applies',
          ),
          (
            true,
            false,
            false,
            false,
            'a',
            null,
            ProfileSwitchPath.fullRebuild,
            'explicit hard restart rebuilds',
          ),
          // Android switch while the VPN service runs: full rebuild
          // (T33 TUN/DNS/chain handover).
          (
            false,
            true,
            true,
            true,
            'b',
            'b',
            ProfileSwitchPath.fullRebuild,
            'android live switch rebuilds',
          ),
          // Android switch with the service stopped: hot apply,
          // then the controller starts the service (T127).
          (
            false,
            true,
            true,
            false,
            'b',
            'b',
            ProfileSwitchPath.hotApply,
            'android stopped switch hot-applies',
          ),
          // Desktop switch never rebuilds unless asked (T628:
          // hot apply keeps TUN and the system proxy).
          (
            false,
            true,
            false,
            true,
            'b',
            'b',
            ProfileSwitchPath.hotApply,
            'desktop live switch hot-applies',
          ),
          (
            true,
            true,
            false,
            true,
            'b',
            'b',
            ProfileSwitchPath.fullRebuild,
            'desktop fullRestart mode rebuilds',
          ),
        ];
    for (final (
          hard,
          changed,
          android,
          running,
          current,
          requested,
          want,
          label,
        )
        in cases) {
      test(label, () {
        expect(
          planProfileSwitch(
            hardRestart: hard,
            profileChanged: changed,
            isAndroid: android,
            serviceRunning: running,
            currentProfileId: current,
            requestedProfileId: requested,
          ),
          want,
        );
      });
    }
  });

  group('canRollbackProfileSwitch', () {
    bool rollback({
      bool profileChanged = true,
      String? currentId = 'b',
      String? requestedId = 'b',
      bool hasRollbackId = true,
      String? rollbackId = 'a',
      bool rollbackExists = true,
    }) => canRollbackProfileSwitch(
      profileChanged: profileChanged,
      currentProfileId: currentId,
      requestedProfileId: requestedId,
      hasRollbackId: hasRollbackId,
      rollbackProfileId: rollbackId,
      rollbackProfileExists: rollbackExists,
    );

    test('failed switch with a live fallback rolls back', () {
      expect(rollback(), isTrue);
    });
    test('no profile change, no rollback', () {
      expect(rollback(profileChanged: false), isFalse);
    });
    test('newer selection is never overridden', () {
      expect(rollback(currentId: 'c'), isFalse);
    });
    test('no recorded fallback, no rollback', () {
      expect(rollback(hasRollbackId: false), isFalse);
      expect(rollback(rollbackId: null), isFalse);
    });
    test('fallback equal to the failed selection never bounces', () {
      expect(rollback(rollbackId: 'b'), isFalse);
    });
    test('deleted fallback profile cannot be rolled back to', () {
      expect(rollback(rollbackExists: false), isFalse);
    });
  });
}
