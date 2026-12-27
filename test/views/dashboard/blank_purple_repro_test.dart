// Blank-purple repro: HomeLayoutSettingsView inside the real
// AdaptiveSheetScaffold bottom sheet (existing tests only pump it
// in a plain Scaffold). Asserts controls actually render.
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFonts(WidgetTester tester) async {
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader('NotoSansSC')
          ..addFont(Future.value(ByteData.view(sc.buffer))))
        .load();
    final icons =
        await File('test/fixtures/fonts/MaterialIcons-Regular.otf')
            .readAsBytes();
    await (FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(icons.buffer))))
        .load();
  });
}

void main() {
  for (final size in [const Size(411, 914), const Size(360, 640)]) {
    testWidgets('layout settings sheet renders at $size', (tester) async {
      globalState.appState = AppState(
        brightness: Brightness.dark,
        isInit: true,
        version: 0,
        viewSize: size,
        pageLabel: PageLabel.dashboard,
        requests: FixedList(maxLength),
        logs: FixedList(maxLogLength),
        traffics: FixedList<Traffic>(30),
        totalTraffic: Traffic(),
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      globalState.config = Config(
        themeProps: const ThemeProps(themeMode: ThemeMode.dark),
        currentProfileId: null,
        profiles: const [],
        proxiesStyle: defaultProxiesStyle,
      );
      await _loadFonts(tester);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = Size(size.width * 2, size.height * 2);
      addTearDown(tester.view.reset);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      // Extreme stored values, incl. a missing background file.
      container.read(appSettingProvider.notifier).updateState(
            (s) => s.copyWith(
              homeLayoutOpacity: 1.0,
              homeModuleGap: 1.75,
              homeFontScale: 1.25,
              homeBackgroundName: 'missing_bg.png',
            ),
          );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData(
              brightness: Brightness.dark,
              fontFamily: 'NotoSansSC',
              extensions: [
                ZodiacThemeExtension.of(
                  resolveZodiacTheme('sagittarius'),
                  Brightness.dark,
                ),
                StarRailTokens.forBrightness(Brightness.dark),
              ],
            ),
            locale:
                const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
            supportedLocales: const [
              Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              fl.GlobalCupertinoLocalizations.delegate,
              fl.GlobalWidgetsLocalizations.delegate,
            ],
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  globalState.measure = Measure.of(context, 1);
                  globalState.theme = CommonTheme.of(context, 1);
                  return const AdaptiveSheetScaffold(
                    type: SheetType.bottomSheet,
                    title: '版面设置',
                    body: HomeLayoutSettingsView(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      tester.takeException(); // startup locale warning
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.byType(Slider), findsWidgets);
      expect(find.text('版面设置'), findsWidgets);
      final sliderRect = tester.getRect(find.byType(Slider).first);
      expect(sliderRect.height, greaterThan(0));
      expect(sliderRect.top, lessThan(size.height));
    });
  }
}
