import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock.dart' as unlock;
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T418/T437: the unlock suite after the upstream alignment.
/// T511/T512 (user, 2026-12-02): the dashboard card retires
/// into the hero's left side entry — the page below is the
/// results surface now, and the entry opens it directly.
/// The trigger discipline changed by the user's 2026-11-30
/// ruling: the app-level preheat is upstream's again
/// (startup try, node-change refresh gated by its setting,
/// foreground resume), and the page itself starts nothing
/// on entry — population arrives via the preheat, exactly
/// like upstream.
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

  Future<void> pumpApp(
    WidgetTester tester,
    Widget home, {
    double height = 1600,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(400, height);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: Size(400, height),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      runTime: 1,
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = testConfig();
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
    'page: pinned rows present, refresh probes the displayed '
    'tab, page itself starts nothing',
    (tester) async {
      final probed = <MediaPlatform>[];
      mediaUnlockState.debugProbe = (platform) async {
        probed.add(platform);
        return unlockedProbe(platform);
      };

      // The results list is virtualized: at a phone height
      // only the first ~22 of the tab's 50 rows are built,
      // and in the zh locale the china-category platforms
      // interleave ahead of reddit, so the pinned loop
      // below would miss it. Pump tall so every row of the
      // tab builds at once — the counts below are then over
      // the whole tab, not the visible window.
      await pumpApp(
        tester,
        const Scaffold(body: unlock.MediaUnlockPage()),
        height: 4200,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      expect(find.text(appLocalizations.mediaUnlock), findsOneWidget);
      // The displayed tab is 全部: every platform row is
      // present, the pinned three among them. (The TabBarView
      // preloads the adjacent AI tab too, so a platform in
      // that category has two rows in the tree — presence,
      // not uniqueness, is asserted here.)
      final displayed = <MediaPlatform>[
        for (final platform in MediaPlatform.values)
          if (find.byKey(ValueKey(platform)).evaluate().isNotEmpty) platform,
      ];
      expect(displayed, isNotEmpty);
      for (final platform in defaultPinnedMediaPlatforms) {
        expect(
          find.byKey(ValueKey(platform)),
          findsWidgets,
          reason: '${platform.name} row',
        );
        expect(find.text(platform.defaultName), findsWidgets);
      }
      final dashCount = find.text('-').evaluate().length;
      expect(dashCount, displayed.length);
      expect(probed, isEmpty);

      await tester.tap(find.byIcon(Icons.sync));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(probed.toSet(), displayed.toSet());
      expect(find.text('42ms').evaluate().length, dashCount);
    },
  );

  group('preheat triggers (T437, upstream-aligned)', () {
    // T511/T512: the unlock entry (the hero's left side
    // entry) is always placed now, so the startup try always
    // runs — the "no widget, no run" case is gone with the
    // card that used to gate it.
    test('tryStartCheck: startup run happens', () async {
      globalState.config = testConfig();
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

        globalState.config = testConfig();
        mediaUnlockState.startCheckOnNodeChange();
        // 800ms debounce + up to ~6s waiting for the network
        // detection signal (absent in tests) before the run.
        await Future<void>.delayed(const Duration(seconds: 9));
        expect(probed, greaterThan(0));
      },
    );
  });
}
