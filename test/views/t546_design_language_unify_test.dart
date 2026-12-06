import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/manager/app_manager.dart';
import 'package:angelamihomo/manager/window_manager.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T546 — 全平台设计语言统一 acceptance:
/// 1. The retired literals live in the token layer now:
///    CommonCard's shadow stacks (StarRailShadow, D7), the
///    sidebar/flyout geometry rungs (D1/D4), the mini-control
///    radius (D1/D2) and the modal barrier token (D3) — all
///    pinned to the values the components already shipped.
/// 2. The side sheet route can no longer fall back to the
///    retired black26 barrier: its barrier is the resolved
///    colour it was constructed with.
/// 3. Bench captures: the desktop shell (sidebar expanded and
///    collapsed, window header actions) and the phone capsule
///    bar, in both brightnesses — one language, two forms.
final _outDir = '${Directory.systemTemp.path}/t546_unify';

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

ThemeData _themeFor(Brightness brightness) {
  final def = resolveZodiacTheme('sagittarius');
  final variant = brightness == Brightness.dark ? def.dark : def.light;
  return ThemeData(
    colorScheme: variant.toColorScheme(brightness),
    fontFamily: 'NotoSansSC',
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
  );
}

void _seedGlobalState(Brightness brightness, {required Size size}) {
  globalState.appState = AppState(
    brightness: brightness,
    version: 0,
    viewSize: size,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: const [],
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
      ),
    ],
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting({this.collapsed = false});

  final bool collapsed;

  @override
  AppSettingProps build() => AppSettingProps(sidebarCollapsed: collapsed);
}

class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
    // The window header probes the window_manager plugin for
    // its initial maximised/pinned state; answer it like a
    // plain restored window.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('window_manager'), (
          call,
        ) async {
          return false;
        });
  });

  setUp(() async {
    await AppLocalizations.load(const Locale('zh'));
    SharedPreferences.setMockInitialValues({});
  });

  group('token layer carries the retired literals (D1/D2/D3/D4/D7)', () {
    test('shadow ladder values are the shipped card stacks', () {
      expect(StarRailShadow.light, const [
        BoxShadow(color: Color(0x0D000000), offset: Offset(0, 0.5)),
        BoxShadow(color: Color(0x0A000000), offset: Offset(0, 2), blurRadius: 4),
        BoxShadow(
          color: Color(0x14000000),
          offset: Offset(0, 10),
          blurRadius: 26,
          spreadRadius: -6,
        ),
      ]);
      expect(StarRailShadow.dark, const [
        BoxShadow(color: Color(0x80000000), offset: Offset(0, 1)),
        BoxShadow(
          color: Color(0x80000000),
          offset: Offset(0, 8),
          blurRadius: 22,
          spreadRadius: -6,
        ),
      ]);
      expect(StarRailShadow.lightSubtle, const [
        BoxShadow(color: Color(0x0E000000), offset: Offset(0, 1.5), blurRadius: 3),
      ]);
      expect(StarRailShadow.darkSubtle, const [
        BoxShadow(color: Color(0x30000000), offset: Offset(0, 1.5), blurRadius: 3.5),
      ]);
    });

    test('sidebar and flyout geometry rungs pin the shipped values', () {
      expect(StarRailRadius.navItem, 10.0);
      expect(StarRailRadius.miniControl, 6.0);
      expect(StarRailSpace.navInset, 9.0);
      expect(StarRailSpace.navItemGap, 3.5);
      expect(StarRailSpace.panelInset, 10.0);
      expect(StarRailSpace.panelInsetEnd, 14.0);
      expect(StarRailSpace.panelOffset, 13.0);
      expect(StarRailSpace.panelItemPadV, 9.0);
      // The sidebar item height is the ladder's touch floor.
      expect(StarRailSpace.minRowHeight, 44.0);
    });

    test('modal barrier token matches the theme values', () {
      expect(
        PorcelainSurface.modalBarrierFor(Brightness.light),
        const Color(0x99000000),
      );
      expect(
        PorcelainSurface.modalBarrierFor(Brightness.dark),
        const Color(0xCC000000),
      );
    });

    test('side sheet route barrier is its resolved colour (no black26)', () {
      final route = ModalSideSheetRoute<void>(
        builder: (_) => const SizedBox(),
        modalBarrierColor: PorcelainSurface.modalBarrierFor(Brightness.dark),
      );
      expect(route.barrierColor, const Color(0xCC000000));
      expect(route.barrierColor, isNot(Colors.black26));
    });
  });

  group('bench captures', () {
    for (final brightness in Brightness.values) {
      final tag = brightness.name;

      testWidgets('desktop shell — sidebar expanded ($tag)', (tester) async {
        await _loadFonts(tester);
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        _seedGlobalState(brightness, size: const Size(1280, 800));
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSettingProvider.overrideWith(() => _FakeAppSetting()),
              currentPageLabelProvider.overrideWith(
                () => _FixedPageLabel(PageLabel.proxies),
              ),
            ],
            child: MaterialApp(
              theme: _themeFor(brightness),
              home: RepaintBoundary(
                key: key,
                child: Scaffold(
                  backgroundColor: brightness == Brightness.dark
                      ? StarRailColors.deepVoid
                      : StarRailColors.lightBackground,
                  body: AppSidebarContainer(
                    child: Center(
                      child: Text(
                        '页面内容',
                        style: TextStyle(
                          color: brightness == Brightness.dark
                              ? StarRailColors.textPrimary
                              : StarRailColors.lightTextPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        // The sidebar items ride the 44 token floor now: at
        // least the four main entries size their rows to it.
        final floorRows = find.byWidgetPredicate(
          (w) => w is SizedBox && w.height == StarRailSpace.minRowHeight,
        );
        expect(floorRows, findsAtLeast(4));
        await _capture(tester, key, 'shell-sidebar-expanded-$tag');
      });

      testWidgets('desktop shell — sidebar collapsed ($tag)', (tester) async {
        await _loadFonts(tester);
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        _seedGlobalState(brightness, size: const Size(1280, 800));
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSettingProvider.overrideWith(
                () => _FakeAppSetting(collapsed: true),
              ),
              currentPageLabelProvider.overrideWith(
                () => _FixedPageLabel(PageLabel.proxies),
              ),
            ],
            child: MaterialApp(
              theme: _themeFor(brightness),
              home: RepaintBoundary(
                key: key,
                child: Scaffold(
                  backgroundColor: brightness == Brightness.dark
                      ? StarRailColors.deepVoid
                      : StarRailColors.lightBackground,
                  body: const AppSidebarContainer(child: SizedBox.expand()),
                ),
              ),
            ),
          ),
        );
        await _capture(tester, key, 'shell-sidebar-collapsed-$tag');
      });

      testWidgets('desktop shell — window header actions ($tag)', (
        tester,
      ) async {
        await _loadFonts(tester);
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        _seedGlobalState(brightness, size: const Size(1280, 800));
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSettingProvider.overrideWith(() => _FakeAppSetting()),
            ],
            child: MaterialApp(
              theme: _themeFor(brightness),
              home: RepaintBoundary(
                key: key,
                child: Scaffold(
                  backgroundColor: brightness == Brightness.dark
                      ? StarRailColors.deepVoid
                      : StarRailColors.lightBackground,
                  body: const Align(
                    alignment: Alignment.topCenter,
                    child: WindowHeader(),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        await _capture(tester, key, 'shell-window-header-$tag');
      });

      testWidgets('phone capsule bar — the reference language ($tag)', (
        tester,
      ) async {
        await _loadFonts(tester);
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        _seedGlobalState(brightness, size: const Size(400, 900));
        final key = GlobalKey();
        final items = navigation.getItems(openLogs: true, hasProxies: true);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appSettingProvider.overrideWith(() => _FakeAppSetting()),
            ],
            child: MaterialApp(
              theme: _themeFor(brightness),
              home: RepaintBoundary(
                key: key,
                child: Scaffold(
                  backgroundColor: brightness == Brightness.dark
                      ? StarRailColors.deepVoid
                      : StarRailColors.lightBackground,
                  body: Align(
                    alignment: Alignment.bottomCenter,
                    child: CapsuleTabBar(
                      navigationItems: items,
                      selectedIndex: 1,
                      onTabChange: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await _capture(tester, key, 'phone-capsule-$tag');
      });
    }
  });
}
