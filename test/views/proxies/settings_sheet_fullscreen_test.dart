// Proxies appearance settings sheet, near
// full-screen (user directive 2026-12-12:
// "这个弹窗干脆做成近乎全屏").
//
// Regression tests (run in CI): the phone sheet
// opens at 94% of the screen height, bottom flush,
// with drag handle, close button and drag-down
// dismissal; the desktop drawer is 480 wide and
// full height with its close button; the live
// appearance preview and every option section are
// present and the preview still live-updates.
//
// Bench tests (tag: bench, excluded from CI):
// light/dark frames at phone and desktop sizes
// into hidden_files/settings-sheet-bench/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/setting.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/'
    'settings-sheet-bench';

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

void _seedState({
  required Brightness brightness,
  required String themeId,
  required Size viewSize,
}) {
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: viewSize,
    pageLabel: PageLabel.proxies,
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

Future<GlobalKey> _openSheet(
  WidgetTester tester, {
  required Brightness brightness,
  required String themeId,
  required Size viewSize,
}) async {
  await _loadFonts(tester);
  _seedState(brightness: brightness, themeId: themeId, viewSize: viewSize);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(viewSize.width * 2, viewSize.height * 2);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: brightness,
            fontFamily: 'NotoSansSC',
            fontFamilyFallback: const ['NotoSansSymbols'],
            extensions: [
              ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
              StarRailTokens.forBrightness(brightness),
            ],
          ),
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          supportedLocales: const [
            Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
            Locale('en'),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.measure = Measure.of(context, 1);
                globalState.theme = CommonTheme.of(context, 1);
                return Center(
                  child: TextButton(
                    onPressed: () => showSheet(
                      context: context,
                      props: proxiesSettingSheetProps,
                      builder: (_, type) => AdaptiveSheetScaffold(
                        type: type,
                        body: const ProxiesSetting(),
                        title: appLocalizations.settings,
                      ),
                    ),
                    child: const Text('open'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(find.text('设置'), findsOneWidget);
  expect(tester.takeException(), isNull);
  return key;
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(_goalDir).createSync(recursive: true);
    File('$_goalDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// Slow manual drag so release velocity stays low and
/// the distance branch decides dismissal.
Future<void> _slowDrag(WidgetTester tester, Offset start, double dy) async {
  final gesture = await tester.startGesture(start);
  final steps = (dy.abs() / 30).ceil();
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(0, dy / steps));
    await tester.pump(const Duration(milliseconds: 40));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

const _phone = Size(411, 914);
const _desktop = Size(1280, 800);

void main() {
  testWidgets('phone: sheet opens at 94% height, bottom flush, '
      'preview and sections present', (tester) async {
    await _openSheet(
      tester,
      brightness: Brightness.light,
      themeId: 'gemini',
      viewSize: _phone,
    );
    final sheet = find.byType(AdaptiveSheetScaffold);
    final size = tester.getSize(sheet);
    final topLeft = tester.getTopLeft(sheet);
    // Near full-screen: 92-96% of screen height,
    // bottom edge flush with the screen bottom.
    expect(size.height / _phone.height, inInclusiveRange(0.92, 0.96));
    expect(topLeft.dy + size.height, closeTo(_phone.height, 1));
    expect(topLeft.dy, lessThan(_phone.height * 0.08));
    // Close affordance beside the drag handle.
    expect(find.byType(CloseButton), findsOneWidget);
    // Live preview plus the option sections.
    expect(find.text('外观预览'), findsOneWidget);
    for (final section in ['排序', '布局', '尺寸']) {
      expect(find.text(section), findsOneWidget, reason: section);
    }
    // List-only: no style-type section and no
    // tab/list choices anywhere in the sheet.
    for (final gone in ['风格', '标签页', '列表']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
    // Icon style is the last section; reachable by
    // scrolling the sheet body.
    await tester.scrollUntilVisible(
      find.text('图标样式'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('图标样式'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone: close button dismisses', (tester) async {
    await _openSheet(
      tester,
      brightness: Brightness.dark,
      themeId: 'aquarius',
      viewSize: _phone,
    );
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsNothing);
  });

  testWidgets('phone: drag-down from header dismisses', (tester) async {
    await _openSheet(
      tester,
      brightness: Brightness.light,
      themeId: 'gemini',
      viewSize: _phone,
    );
    await _slowDrag(tester, tester.getCenter(find.text('设置')), 180);
    expect(find.text('设置'), findsNothing);
  });

  testWidgets('phone: preview live-updates when sort changes', (tester) async {
    await _openSheet(
      tester,
      brightness: Brightness.light,
      themeId: 'gemini',
      viewSize: _phone,
    );
    String firstCellName() {
      final cell = find.byKey(const ValueKey('proxiesThumbCell-0-0'));
      final texts = tester
          .widgetList<Text>(
            find.descendant(of: cell, matching: find.byType(Text)),
          )
          .map((t) => t.data)
          .toList();
      return texts.first!;
    }

    expect(firstCellName(), 'JP 02');
    await tester.tap(find.text('延迟'));
    await tester.pumpAndSettle();
    // Delay sort: the 64ms sample node leads.
    expect(firstCellName(), 'HK 05');
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop: drawer is 480 wide, full height, '
      'close button dismisses', (tester) async {
    await _openSheet(
      tester,
      brightness: Brightness.light,
      themeId: 'gemini',
      viewSize: _desktop,
    );
    final sheet = find.byType(AdaptiveSheetScaffold);
    final size = tester.getSize(sheet);
    expect(size.width, closeTo(480, 1));
    expect(size.height, closeTo(_desktop.height, 1));
    expect(find.text('外观预览'), findsOneWidget);
    expect(find.byType(CloseButton), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsNothing);
  });

  for (final (brightness, themeId, tag) in [
    (Brightness.light, 'gemini', 'light'),
    (Brightness.dark, 'aquarius', 'dark'),
  ]) {
    testWidgets('bench phone frame ($tag)', tags: ['bench'], (tester) async {
      final key = await _openSheet(
        tester,
        brightness: brightness,
        themeId: themeId,
        viewSize: _phone,
      );
      final sheet = find.byType(AdaptiveSheetScaffold);
      // ignore: avoid_print
      print(
        'phone-$tag sheet=${tester.getSize(sheet)} '
        'top=${tester.getTopLeft(sheet).dy} '
        'iconStyleVisible=${find.text('图标样式').evaluate().isNotEmpty}',
      );
      await _capture(tester, key, 'phone-$tag');
    });

    testWidgets('bench desktop frame ($tag)', tags: ['bench'], (tester) async {
      final key = await _openSheet(
        tester,
        brightness: brightness,
        themeId: themeId,
        viewSize: _desktop,
      );
      final sheet = find.byType(AdaptiveSheetScaffold);
      // ignore: avoid_print
      print(
        'desktop-$tag sheet=${tester.getSize(sheet)} '
        'topLeft=${tester.getTopLeft(sheet)}',
      );
      await _capture(tester, key, 'desktop-$tag');
    });
  }
}
