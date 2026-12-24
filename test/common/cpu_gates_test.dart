import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/data_update_backoff.dart';
import 'package:angelamihomo/common/foreground_gate.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// CPU scheduling gates: unattended periodic work (the
/// data-channel refresh, proxy auto delay tests, media
/// preheat) must not run while nobody can see it, and the
/// work it owes must land on the return to the foreground.
/// Manual actions never pass through these gates.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('dataAutoUpdateDue', () {
    final now = DateTime(2026, 12, 20, 12);
    const interval = Duration(hours: 24);

    test('no record (first install) is due', () {
      expect(
        dataAutoUpdateDue(lastSuccessAt: null, now: now, interval: interval),
        isTrue,
      );
    });

    test('a success inside the interval is not due', () {
      expect(
        dataAutoUpdateDue(
          lastSuccessAt: now.subtract(const Duration(hours: 23, minutes: 59)),
          now: now,
          interval: interval,
        ),
        isFalse,
      );
      expect(
        dataAutoUpdateDue(lastSuccessAt: now, now: now, interval: interval),
        isFalse,
      );
    });

    test('a success at or past the interval is due', () {
      expect(
        dataAutoUpdateDue(
          lastSuccessAt: now.subtract(interval),
          now: now,
          interval: interval,
        ),
        isTrue,
      );
      expect(
        dataAutoUpdateDue(
          lastSuccessAt: now.subtract(const Duration(days: 3)),
          now: now,
          interval: interval,
        ),
        isTrue,
      );
    });

    test('a stamp in the future (clock moved back) is due', () {
      expect(
        dataAutoUpdateDue(
          lastSuccessAt: now.add(const Duration(days: 2)),
          now: now,
          interval: interval,
        ),
        isTrue,
      );
    });

    test('the stamp persists and reloads', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await loadDataAutoUpdateLastSuccess(), isNull);
      await saveDataAutoUpdateLastSuccess(now);
      expect(await loadDataAutoUpdateLastSuccess(), now);
    });
  });

  group('foregroundWorkAllowed', () {
    test('resumed and not backgrounded allows work', () {
      expect(
        foregroundWorkAllowed(
          lifecycleState: AppLifecycleState.resumed,
          backgroundMode: false,
        ),
        isTrue,
      );
      // Startup, before the first lifecycle report.
      expect(
        foregroundWorkAllowed(lifecycleState: null, backgroundMode: false),
        isTrue,
      );
    });

    test('any non-resumed lifecycle blocks work', () {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
      ]) {
        expect(
          foregroundWorkAllowed(lifecycleState: state, backgroundMode: false),
          isFalse,
          reason: '$state must not run unattended work',
        );
      }
    });

    test('backgroundMode blocks work even while resumed', () {
      // Desktop minimised/hidden to tray: lifecycle stays
      // resumed, the app background flag is the signal.
      expect(
        foregroundWorkAllowed(
          lifecycleState: AppLifecycleState.resumed,
          backgroundMode: true,
        ),
        isFalse,
      );
      expect(
        foregroundWorkAllowed(lifecycleState: null, backgroundMode: true),
        isFalse,
      );
    });
  });

  group('media preheat background gate', () {
    final probed = <MediaPlatform>[];

    void ensureRunning({bool refreshOnNodeChange = true}) {
      globalState.appState = AppState(
        brightness: Brightness.dark,
        version: 0,
        viewSize: const Size(400, 1600),
        requests: FixedList(maxLength),
        logs: FixedList(maxLogLength),
        traffics: FixedList(30),
        totalTraffic: Traffic(),
        runTime: 1,
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      globalState.config = Config(
        themeProps: const ThemeProps(themeMode: ThemeMode.system),
        currentProfileId: null,
        profiles: const [],
        proxiesStyle: defaultProxiesStyle,
        appSetting: AppSettingProps(
          mediaUnlockRefreshOnNodeChange: refreshOnNodeChange,
        ),
      );
    }

    setUp(() {
      probed.clear();
      mediaUnlockState.reset();
      mediaUnlockState.debugProbe = (platform) async {
        probed.add(platform);
        return MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.unlocked,
          region: 'US',
          latency: 42,
        );
      };
      ensureRunning();
      globalState.backgroundMode.value = false;
    });

    tearDown(() {
      globalState.backgroundMode.value = false;
      mediaUnlockState.debugProbe = null;
      mediaUnlockState.reset();
    });

    test('startup try in background probes nothing, resume owes '
        'the round', () async {
      globalState.backgroundMode.value = true;
      mediaUnlockState.tryStartCheck();
      await pumpEventQueue();
      expect(probed, isEmpty);

      // A resume signal while still backgrounded probes
      // nothing either, and keeps the round owed.
      mediaUnlockState.checkOnForegroundResume();
      await pumpEventQueue();
      expect(probed, isEmpty);

      globalState.backgroundMode.value = false;
      mediaUnlockState.checkOnForegroundResume();
      await pumpEventQueue();
      expect(probed, mediaUnlockState.pinnedPlatforms);
      expect(mediaUnlockState.state.value.results, isNotEmpty);
    });

    test('node-change preheat in background is owed to resume', () async {
      globalState.backgroundMode.value = true;
      mediaUnlockState.startCheckOnNodeChange();
      await pumpEventQueue();
      expect(probed, isEmpty);

      globalState.backgroundMode.value = false;
      mediaUnlockState.checkOnForegroundResume();
      await pumpEventQueue();
      expect(probed, mediaUnlockState.pinnedPlatforms);
    });

    test('owed startup round runs even with the node-change '
        'switch off', () async {
      // tryStartCheck is not switch-gated at startup, so its
      // owed round must not become switch-gated on resume.
      ensureRunning(refreshOnNodeChange: false);
      globalState.backgroundMode.value = true;
      mediaUnlockState.tryStartCheck();
      await pumpEventQueue();
      expect(probed, isEmpty);

      globalState.backgroundMode.value = false;
      mediaUnlockState.checkOnForegroundResume();
      await pumpEventQueue();
      expect(probed, mediaUnlockState.pinnedPlatforms);
    });

    test('foreground startup try still probes immediately', () async {
      mediaUnlockState.tryStartCheck();
      await pumpEventQueue();
      expect(probed, mediaUnlockState.pinnedPlatforms);
    });
  });
}
