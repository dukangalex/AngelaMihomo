import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock_page.dart';
import 'package:angelamihomo/pages/media_unlock_section.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/media_unlock_card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T418: the connectivity page is gone in everything but
/// its catalog slot — the page holds the unlock suite alone
/// (no exit/domestic check rows, no group headers, no
/// persisted last-run), and the dashboard card wears
/// upstream's small unlock card form: header + refresh,
/// three pinned platform rows with status text, tap opens
/// the page.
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

  testWidgets('page holds the unlock suite alone — no check '
      'rows, no group headers, renamed title', (tester) async {
    SharedPreferences.setMockInitialValues({});
    mediaUnlockState.reset();
    addTearDown(mediaUnlockState.reset);

    await pumpApp(tester, MediaUnlockPage(unlockProbe: unlockedProbe));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(MediaUnlockSection), findsOneWidget);
    // The old section's targets (checkIp's own hosts) are
    // nowhere on the page.
    for (final host in [
      'www.qualcomm.cn',
      'www.teamviewer.cn',
      'www.cloudflare.com',
      'cp.cloudflare.com',
    ]) {
      expect(find.text(host), findsNothing, reason: '$host row absent');
    }
    // Page title and section header both carry the new name.
    expect(find.text(appLocalizations.mediaUnlockTitle), findsWidgets);
  });

  testWidgets('card wears the upstream form: pinned rows, '
      'refresh probes only the displayed three, tap opens '
      'the page', (tester) async {
    SharedPreferences.setMockInitialValues({});
    mediaUnlockState.reset();
    addTearDown(mediaUnlockState.reset);
    final probed = <MediaPlatform>[];
    mediaUnlockState.debugProbe = (platform) async {
      probed.add(platform);
      return unlockedProbe(platform);
    };
    addTearDown(() => mediaUnlockState.debugProbe = null);

    await pumpApp(tester, const Scaffold(body: MediaUnlockCard()));
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Header + the default pinned three, all untested ('-').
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
    // The card starts no run on its own (upstream's
    // app-level population triggers stay unrestored).
    expect(probed, isEmpty);

    // Refresh: exactly the displayed platforms, then the
    // latency lands as the status text.
    await tester.tap(find.byIcon(Icons.sync));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(probed.toSet(), defaultPinnedMediaPlatforms.toSet());
    expect(find.text('42ms'), findsNWidgets(3));

    // Tap the card: the unlock page is pushed (its entry
    // auto-run uses the same injected probe — no network).
    probed.clear();
    await tester.tap(find.text(appLocalizations.mediaUnlockTitle));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);
    expect(find.byType(MediaUnlockPage), findsOneWidget);
    expect(probed.toSet(), MediaPlatform.values.toSet());
  });
}
