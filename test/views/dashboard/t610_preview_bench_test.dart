// T610 item 5 bench frames: the three settings
// preview surfaces captured as the user meets them
// — the home layout sheet with its pinned live
// miniature (dark aquarius / light gemini), the
// proxies style page with its schematic thumb
// (same pair), and the theme page's text-scale
// sample card at the slider's two extremes (dark).
// Frames land in hidden_files/t610-bench/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:angelamihomo/views/proxies/setting.dart';
import 'package:angelamihomo/views/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as fl;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _outDir = '${Directory.systemTemp.path}/t610_preview_bench';
const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t610-bench';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final sym = await File(
      'test/fixtures/fonts/NotoSansSymbols-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

void _seedState({required Brightness brightness, required String themeId}) {
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    pageLabel: PageLabel.dashboard,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: ThemeProps(
      themeMode: brightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      zodiacTheme: themeId,
    ),
    currentProfileId: null,
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

Future<ProviderContainer> _pumpSurface(
  WidgetTester tester, {
  required Widget child,
  required Brightness brightness,
  required String themeId,
  required GlobalKey key,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(
          brightness: brightness,
          fontFamily: 'NotoSansSC',
          fontFamilyFallback: const ['NotoSansSymbols'],
          extensions: [
            ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
            StarRailTokens.forBrightness(brightness),
          ],
        ),
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        supportedLocales: const [
          Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          fl.GlobalMaterialLocalizations.delegate,
          fl.GlobalCupertinoLocalizations.delegate,
          fl.GlobalWidgetsLocalizations.delegate,
        ],
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: Builder(
              builder: (context) {
                globalState.measure = Measure.of(context, 1);
                globalState.theme = CommonTheme.of(context, 1);
                return child;
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  tester.takeException();
  return container;
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = data!.buffer.asUint8List();
    File('$_outDir/$name.png').writeAsBytesSync(bytes);
    Directory(_goalDir).createSync(recursive: true);
    File('$_goalDir/$name.png').writeAsBytesSync(bytes);
  });
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
    Directory(_goalDir).createSync(recursive: true);
  });

  for (final (brightness, themeId, tag) in [
    (Brightness.dark, 'aquarius', 'dark'),
    (Brightness.light, 'gemini', 'light'),
  ]) {
    testWidgets('item5 P0 home settings frame ($tag)', (tester) async {
      _seedState(brightness: brightness, themeId: themeId);
      final key = GlobalKey();
      await _pumpSurface(
        tester,
        child: const HomeLayoutSettingsView(),
        brightness: brightness,
        themeId: themeId,
        key: key,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'item5-p0-$tag');
    });

    testWidgets('item5 P1 proxies settings frame ($tag)', (tester) async {
      _seedState(brightness: brightness, themeId: themeId);
      final key = GlobalKey();
      await _pumpSurface(
        tester,
        child: const ProxiesSetting(),
        brightness: brightness,
        themeId: themeId,
        key: key,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'item5-p1-$tag');
    });
  }

  for (final (scale, tag) in [(1.4, 'max'), (0.8, 'min')]) {
    testWidgets('item5 P2 text-scale sample frame ($tag)', (tester) async {
      _seedState(brightness: Brightness.dark, themeId: 'aquarius');
      final key = GlobalKey();
      final container = await _pumpSurface(
        tester,
        child: const ThemeView(),
        brightness: Brightness.dark,
        themeId: 'aquarius',
        key: key,
      );
      container
          .read(themeSettingProvider.notifier)
          .updateState((s) => s.copyWith.textScale(enable: true, scale: scale));
      await tester.pump();
      final card = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_TextScaleSampleCard',
      );
      await tester.scrollUntilVisible(
        card,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(card, findsWidgets);
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'item5-p2-$tag');
    });
  }
}
