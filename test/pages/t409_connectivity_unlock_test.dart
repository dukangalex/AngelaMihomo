import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/pages/media_unlock_section.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T409's suite, under T418's revised discipline (user
/// rulings 2026-11-30). T409 originally asserted ZERO probes
/// on page entry; the user reversed that for this page —
/// upstream behaviour: entering the page runs the full test
/// at once. What did NOT change: no app-level trigger exists
/// (nothing probes on core start, node change or foreground
/// resume — the store is wired to no app event), and results
/// live in the shared store's memory only, never persisted.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          // zh_CN with an explicit supported list: without it
          // the framework resolves the locale back to en_US
          // and the section hides its china category (the
          // T399 harness lesson) — the probe counts below are
          // zh-set counts.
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

  testWidgets(
    'entering the page auto-runs the full suite; test-all '
    're-runs, single refresh probes one, nothing persists',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      mediaUnlockState.reset();
      addTearDown(mediaUnlockState.reset);

      final probed = <MediaPlatform>[];
      Future<MediaUnlockResult> countingProbe(MediaPlatform platform) async {
        probed.add(platform);
        return MediaUnlockResult(
          platform: platform,
          status: MediaUnlockStatus.unlocked,
          region: 'US',
          latency: 42,
        );
      }

      await pumpApp(tester, MediaUnlockPage(unlockProbe: countingProbe));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);

      // Page entry alone fired the whole zh set (54, china
      // category included) — the T418 auto-run.
      expect(probed.toSet(), MediaPlatform.values.toSet());
      expect(probed.length, MediaPlatform.values.length);
      expect(find.byType(MediaUnlockSection), findsOneWidget);
      expect(find.text(appLocalizations.mediaUnlockTitle), findsWidgets);
      // Results are in the shared store's memory…
      expect(
        mediaUnlockState.state.value.results.length,
        MediaPlatform.values.length,
      );
      // …and nowhere else: the deleted last-run store's key
      // is never written again.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('connectivityTestLastRun'), isNull);

      // Test-all re-runs the full set. The section holds
      // exactly one TextButton — its test-all action.
      final runAllButton = find.descendant(
        of: find.byType(MediaUnlockSection),
        matching: find.byType(TextButton),
      );
      expect(runAllButton, findsOneWidget);
      await tester.scrollUntilVisible(
        runAllButton,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      probed.clear();
      await tester.tap(runAllButton);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(probed.toSet(), MediaPlatform.values.toSet());
      expect(find.text('${MediaPlatform.values.length}'), findsWidgets);

      // Single-row refresh: one more probe, for that platform
      // only.
      final netflixRow = find.byKey(const ValueKey(MediaPlatform.netflix));
      await tester.scrollUntilVisible(
        netflixRow,
        120,
        scrollable: find.byType(Scrollable).first,
      );
      probed.clear();
      await tester.tap(
        find.descendant(of: netflixRow, matching: find.byType(IconButton)),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(probed, [MediaPlatform.netflix]);
    },
  );
}
