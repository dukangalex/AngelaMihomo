import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/media_unlock_state.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// T409/T437: the unlock catalog and the full-check gating
/// after the upstream alignment. The catalog keeps this fork's
/// two additions (missav/ehentai) and the T101 privacy
/// deletion (alibaba never returns); the four Hong Kong /
/// Taiwan platforms sit behind the moreStreamingPlatforms
/// switch, exactly like upstream's gate — off means a full
/// check probes 50 of the 54, on means all 54.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void setConfig({bool moreStreaming = false}) {
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
      appSetting: AppSettingProps(
        mediaUnlockMoreStreamingPlatforms: moreStreaming,
      ),
    );
  }

  setUp(() {
    mediaUnlockState.reset();
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    setConfig();
  });
  tearDown(() {
    mediaUnlockState.debugProbe = null;
    mediaUnlockState.reset();
  });

  test('catalog: 54 platforms, ChatGPT name, alibaba absent', () {
    expect(MediaPlatform.values.length, 54);
    expect(MediaPlatform.openai.defaultName, 'ChatGPT');
    expect(
      MediaPlatform.values.map((p) => p.name),
      isNot(contains('alibaba')),
    );
    expect(
      MediaPlatform.values.map((p) => p.name),
      containsAll(['missav', 'ehentai']),
    );
    expect(
      moreStreamingPlatforms,
      {
        MediaPlatform.mytvsuper,
        MediaPlatform.viutv,
        MediaPlatform.hoytv,
        MediaPlatform.rthk,
      },
    );
  });

  // checkAll/checkPlatforms are fire-and-forget (upstream
  // shape); completion is observed through the state.
  Future<void> waitResults(int count) async {
    final sw = Stopwatch()..start();
    while (mediaUnlockState.state.value.results.length < count) {
      if (sw.elapsed > const Duration(seconds: 20)) {
        fail('timed out waiting for $count results, got '
            '${mediaUnlockState.state.value.results.length}');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  test('checkAll with the gate off probes 50, results stored', () async {
    final probed = <MediaPlatform>{};
    mediaUnlockState.debugProbe = (platform) async {
      probed.add(platform);
      return MediaUnlockResult(
        platform: platform,
        status: MediaUnlockStatus.unlocked,
        region: 'US',
        latency: 10,
      );
    };
    mediaUnlockState.checkAll(force: true);
    await waitResults(50);
    expect(probed.length, 50);
    expect(probed.intersection(moreStreamingPlatforms), isEmpty);
    expect(mediaUnlockState.state.value.results.length, 50);
    expect(
      mediaUnlockState.state.value.results.values.every(
        (r) => r.status == MediaUnlockStatus.unlocked,
      ),
      isTrue,
    );
  });

  test('checkAll with the gate on probes all 54', () async {
    setConfig(moreStreaming: true);
    final probed = <MediaPlatform>{};
    mediaUnlockState.debugProbe = (platform) async {
      probed.add(platform);
      return MediaUnlockResult(
        platform: platform,
        status: MediaUnlockStatus.unlocked,
        region: 'HK',
        latency: 10,
      );
    };
    mediaUnlockState.checkAll(force: true);
    await waitResults(54);
    expect(probed.length, 54);
    expect(probed.intersection(moreStreamingPlatforms).length, 4);
  });

  test('probe outcomes pass through: limited and failed', () async {
    mediaUnlockState.debugProbe = (platform) async {
      if (platform == MediaPlatform.gemini) {
        return MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.limited,
          region: 'CN',
          latency: 10,
        );
      }
      throw StateError('boom');
    };
    mediaUnlockState.checkPlatforms([
      MediaPlatform.gemini,
      MediaPlatform.netflix,
    ], force: true);
    await waitResults(2);
    final results = mediaUnlockState.state.value.results;
    expect(results[MediaPlatform.gemini]!.status, MediaUnlockStatus.limited);
    expect(results[MediaPlatform.netflix]!.status, MediaUnlockStatus.failed);
  });
}
