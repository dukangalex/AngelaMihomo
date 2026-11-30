import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/connectivity_test.dart';
import 'package:angelamihomo/pages/media_unlock_section.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T409: the restored media unlock suite is the connectivity
/// page's lower section, under the privacy terms of the
/// user's 2026-11-29 ruling. The load-bearing assertion is
/// the first one: entering the page fires ZERO unlock probes
/// (the deleted suite auto-probed on start / node change /
/// foreground resume — that was the privacy cut's core
/// reason), while the T388 section above it keeps its own
/// behaviour and does run on entry. Probes may leave only
/// from the user's taps: the section's test-all action, or
/// one row's refresh.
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
    'entering the page fires no unlock probe; test-all and '
    'single refresh probe only on tap',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      ConnectivityTestStore.reset();

      var upperCalls = 0;
      Future<Result<IpInfo?>> fakeChecker(String source) async {
        upperCalls++;
        return Result.success(IpInfo(ip: '1.2.3.4', countryCode: 'US'));
      }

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

      await pumpApp(
        tester,
        ConnectivityTestPage(checker: fakeChecker, unlockProbe: countingProbe),
      );
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);

      // The T388 section ran on entry (checkIp's own target
      // lists: 3 exit + 3 domestic) — its behaviour is
      // unchanged. The unlock section did not fire a single
      // probe.
      expect(
        upperCalls,
        request.exitIpTargets.length + request.domesticIpTargets.length,
      );
      expect(probed, isEmpty, reason: 'zero auto-trigger on entry');
      expect(find.byType(MediaUnlockSection), findsOneWidget);
      expect(find.text(appLocalizations.mediaUnlockTitle), findsOneWidget);

      // Test-all: exactly one probe per platform of the zh
      // set (54, china category included), all landing as
      // unlocked in the summary. The section holds exactly
      // one TextButton — its test-all action.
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
      await tester.tap(runAllButton);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
      expect(probed.length, MediaPlatform.values.length);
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
