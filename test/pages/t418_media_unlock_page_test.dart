import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/media_unlock_state.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock.dart' as unlock;
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/media_unlock_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T418/T437: the unlock suite after the upstream alignment.
/// The dashboard card keeps upstream's small form (header +
/// refresh, three pinned rows, tap opens the page). The
/// trigger discipline changed by the user's 2026-11-30 ruling:
/// the app-level preheat is upstream's again (startup try,
/// node-change refresh gated by its setting, foreground
/// resume), and the page itself starts nothing on entry —
/// population arrives via the preheat, exactly like upstream.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Config testConfig({
    List<DashboardWidget> mobileWidgets = const [],
    AppSettingProps appSetting = const AppSettingProps(),
  }) {
    return Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
      appSetting: appSetting.copyWith(
        mobileDashboardWidgets: mobileWidgets,
        desktopDashboardWidgets: mobileWidgets,
      ),
    );
  }

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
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
    globalState.config = testConfig(
      mobileWidgets: const [DashboardWidget.connectivityTest],
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<MediaUnlockResult> unlockedProbe(MediaPlatform platform) async {
    return MediaUnlockResult(
      platform: platform,
      status: MediaUnlockStatus.unlocked,
      region: 'US',
      latency: 42,
    );
  }

  void ensureAppState() {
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
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mediaUnlockState.reset();
    ensureAppState();
  });
  tearDown(() {
    mediaUnlockState.debugProbe = null;
    mediaUnlockState.reset();
  });

  testWidgets(
    'card: pinned rows, refresh probes only the displayed '
    'three, card itself starts nothing',
    (tester) async {
      final probed = <MediaPlatform>[];
      mediaUnlockState.debugProbe = (platform) async {
        probed.add(platform);
        return unlockedProbe(platform);
      };

      await pumpApp(tester, const Scaffold(body: MediaUnlockCard()));
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text(appLocalizations.mediaUnlockTitle), findsOneWidget);
      for (final platform in defaultPinnedMediaPlatforms) {
        expect(
          find.byKey(ValueKey(platform)),
          findsOneWidget,
          reason: '${platform.name} row',
        );
        expect(find.text(platform.defaultName), findsOneWidget);
      }
      expect(find.text('-'), findsNWidgets(3));
      expect(probed, isEmpty);

      await tester.tap(find.byIcon(Icons.sync));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(probed.toSet(), defaultPinnedMediaPlatforms.toSet());
      expect(find.text('42ms'), findsNWidgets(3));
    },
  );

  testWidgets('tapping the card opens the unlock page', (tester) async {
    mediaUnlockState.debugProbe = unlockedProbe;
    await pumpApp(tester, const Scaffold(body: MediaUnlockCard()));
    await tester.pump();
    await tester.tap(find.text(appLocalizations.mediaUnlockTitle));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(unlock.MediaUnlockPage), findsOneWidget);
  });

  group('preheat triggers (T437, upstream-aligned)', () {
    test('tryStartCheck: no unlock widget on the dashboard, no run', () async {
      globalState.config = testConfig();
      var probed = 0;
      mediaUnlockState.debugProbe = (platform) async {
        probed++;
        return unlockedProbe(platform);
      };
      mediaUnlockState.tryStartCheck();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(probed, 0);
    });

    test('tryStartCheck: widget placed, startup run happens', () async {
      globalState.config = testConfig(
        mobileWidgets: const [DashboardWidget.connectivityTest],
      );
      final probed = <MediaPlatform>{};
      mediaUnlockState.debugProbe = (platform) async {
        probed.add(platform);
        return unlockedProbe(platform);
      };
      mediaUnlockState.tryStartCheck();
      await Future<void>.delayed(const Duration(seconds: 2));
      expect(probed, isNotEmpty);
      expect(mediaUnlockState.state.value.results.length, probed.length);
    });

    test(
      'node-change refresh honors the mediaUnlockRefreshOnNodeChange gate',
      () async {
        globalState.config = testConfig(
          mobileWidgets: const [DashboardWidget.connectivityTest],
          appSetting: const AppSettingProps(
            mediaUnlockRefreshOnNodeChange: false,
          ),
        );
        var probed = 0;
        mediaUnlockState.debugProbe = (platform) async {
          probed++;
          return unlockedProbe(platform);
        };
        mediaUnlockState.startCheckOnNodeChange();
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        expect(probed, 0);

        globalState.config = testConfig(
          mobileWidgets: const [DashboardWidget.connectivityTest],
        );
        mediaUnlockState.startCheckOnNodeChange();
        // 800ms debounce + up to ~6s waiting for the network
        // detection signal (absent in tests) before the run.
        await Future<void>.delayed(const Duration(seconds: 9));
        expect(probed, greaterThan(0));
      },
    );
  });
}
