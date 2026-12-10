import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/media_unlock.dart' as unlock;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/trajectory_page.dart';
import 'package:angelamihomo/views/profiles/profiles.dart';
import 'package:angelamihomo/views/proxies/list.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// T529 — 全 App 半透明扫尾 acceptance:
/// 1. The PorcelainSurface token is UNCONDITIONAL: CommonCard,
///    SettingsBlock and ContinuousListItem paint it even when the
///    zodiac theme extension is absent (the old opaque scheme-tone
///    fallbacks are retired — 「所有模块都要半透明」, no solid module
///    remains anywhere).
/// 2. Bench captures per page （星群 proxies, 星图 profiles,
///    轨迹 trajectory, 天枢/设置 surfaces, sheets, unlock) in both
///    brightnesses evidence the unified translucent material.
final _outDir = '${Directory.systemTemp.path}/t529_sweep';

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

ThemeData _themeFor(Brightness brightness, {bool withZodiac = true}) {
  final def = resolveZodiacTheme('sagittarius');
  final variant = brightness == Brightness.dark ? def.dark : def.light;
  return ThemeData(
    colorScheme: variant.toColorScheme(brightness),
    fontFamily: 'NotoSansSC',
    // Production design: page scaffolds are transparent and sit on the
    // app-root ZodiacBackdrop (see the application.dart builder comment).
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [
      if (withZodiac) ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
  );
}

void _seedGlobalState(Brightness brightness, {Size size = const Size(400, 900)}) {
  globalState.appState = AppState(
    brightness: brightness,
    version: 0,
    viewSize: size,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: [
      Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: 'node0-0',
        all: [
          for (var i = 0; i < 4; i++)
            Proxy(name: 'node0-$i', type: 'Shadowsocks'),
        ],
      ),
    ],
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        unfoldSet: {'默认代理'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle.copyWith(type: ProxiesType.list),
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Widget _framed(GlobalKey key, Widget child) {
  return RepaintBoundary(key: key, child: child);
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  setUp(() async {
    await AppLocalizations.load(const Locale('zh'));
    SharedPreferences.setMockInitialValues({});
  });

  group('token is unconditional (no zodiac extension in theme)', () {
    for (final brightness in Brightness.values) {
      testWidgets('CommonCard paints the token fill (${brightness.name})', (
        tester,
      ) async {
        const card = CommonCard(child: SizedBox(width: 10, height: 10));
        await tester.pumpWidget(
          MaterialApp(
            theme: _themeFor(brightness, withZodiac: false),
            home: const Scaffold(body: card),
          ),
        );
        final context = tester.element(find.byType(CommonCard));
        expect(
          card.getBackgroundColor(context, const {}),
          PorcelainSurface.fillFor(brightness),
        );
      });

      testWidgets('SettingsBlock card paints the token (${brightness.name})', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: _themeFor(brightness, withZodiac: false),
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  // InfoHeader and TooltipText read the app theme metrics.
                  globalState.theme = CommonTheme.of(context, MediaQuery.textScalerOf(context).scale(1));
                  globalState.measure = Measure.of(context, MediaQuery.textScalerOf(context).scale(1));
                  return const SettingsBlock(
                    title: '分组',
                    settings: [ListTile(title: Text('行'))],
                  );
                },
              ),
            ),
          ),
        );
        final card = tester.widget<Card>(find.byType(Card));
        expect(card.color, PorcelainSurface.fillFor(brightness));
      });

      testWidgets(
        'ContinuousListItem frame paints the token (${brightness.name})',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: _themeFor(brightness, withZodiac: false),
              home: const Scaffold(
                body: ContinuousListItem(
                  index: 0,
                  count: 1,
                  child: SizedBox(width: 10, height: 10),
                ),
              ),
            ),
          );
          final frame = tester.widget(
            find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_ContinuousItemFrame',
            ),
          );
          expect(
            (frame as dynamic).color as Color,
            PorcelainSurface.fillFor(brightness),
          );
        },
      );
    }
  });

  group('bench captures', () {
    for (final brightness in Brightness.values) {
      final tag = brightness.name;

      testWidgets('proxies page ($tag)', (tester) async {
        await _loadFonts(tester);
        _seedGlobalState(brightness);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 900);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              locale: const Locale('zh', 'CN'),
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: _themeFor(brightness),
              home: _framed(
                key,
                Scaffold(
                  body: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ZodiacBackdrop(),
                      Consumer(
                        builder: (context, ref, _) {
                          globalState.appController = AppController(
                            context,
                            ref,
                          );
                          globalState.measure = Measure.of(context, MediaQuery.textScalerOf(context).scale(1));
                          return const ProxiesListView();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, key, 'proxies-$tag');
      });

      testWidgets('profiles item ($tag)', (tester) async {
        await _loadFonts(tester);
        _seedGlobalState(brightness);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 900);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: _themeFor(brightness),
            home: _framed(
              key,
              const Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    ZodiacBackdrop(),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: _ProfileBench(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, key, 'profiles-$tag');
      });

      testWidgets('trajectory page ($tag)', (tester) async {
        await _loadFonts(tester);
        _seedGlobalState(brightness, size: const Size(400, 900));
        final traffics = FixedList<Traffic>(30)
          ..add(Traffic(up: 12 * 1024 * 1024, down: 34 * 1024 * 1024));
        globalState.appState = globalState.appState.copyWith(
          traffics: traffics,
          totalTraffic: Traffic(
            up: 987 * 1024 * 1024 * 1024,
            down: 654 * 1024 * 1024 * 1024,
          ),
        );
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 900);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        final container = ProviderContainer(
          overrides: [
            filteredConnectionsProvider.overrideWith(
              (ref) => [
                for (var i = 0; i < 3; i++)
                  TrackerInfo(
                    id: 'c$i',
                    start: DateTime(2026, 11, 29, 9, 0),
                    metadata: Metadata(
                      host: 'example.com',
                      destinationPort: '443',
                      process: 'Chrome',
                    ),
                    chains: const ['🇺🇸 US grpc-reality'],
                    rule: '',
                    rulePayload: '',
                  ),
              ],
            ),
          ],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('zh'),
              localizationsDelegates: const [AppLocalizations.delegate],
              theme: _themeFor(brightness),
              home: _framed(
                key,
                Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, MediaQuery.textScalerOf(context).scale(1));
                    globalState.measure = Measure.of(context, MediaQuery.textScalerOf(context).scale(1));
                    return const Stack(
                      fit: StackFit.expand,
                      children: [ZodiacBackdrop(), TrajectoryPage()],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        await _capture(tester, key, 'trajectory-$tag');
      });

      testWidgets('settings surfaces ($tag)', (tester) async {
        await _loadFonts(tester);
        _seedGlobalState(brightness);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 900);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: _themeFor(brightness),
            home: _framed(
              key,
              Scaffold(
                body: Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, MediaQuery.textScalerOf(context).scale(1));
                    globalState.measure = Measure.of(context, MediaQuery.textScalerOf(context).scale(1));
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        const ZodiacBackdrop(),
                        ListView(
                          children: const [
                        SettingsBlock(
                          title: '设置分组',
                          settings: [
                            ListTile(title: Text('通用设置')),
                            ListTile(title: Text('网络设置')),
                          ],
                        ),
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: CommonCard(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('工具卡片'),
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              ContinuousListItem(
                                index: 0,
                                count: 2,
                                child: ListTile(title: Text('列表行一')),
                              ),
                              ContinuousListItem(
                                index: 1,
                                count: 2,
                                child: ListTile(title: Text('列表行二')),
                              ),
                            ],
                          ),
                        ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, key, 'settings-$tag');
      });

      testWidgets('sheets ($tag)', (tester) async {
        await _loadFonts(tester);
        _seedGlobalState(brightness);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 900);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: _themeFor(brightness),
            home: _framed(
              key,
              const Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    ZodiacBackdrop(),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: 0.55,
                        child: AdaptiveSheetScaffold(
                          type: SheetType.bottomSheet,
                          title: '出站模式',
                          body: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('面板砖内容'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, key, 'sheets-$tag');
      });

      testWidgets('unlock page ($tag)', (tester) async {
        await _loadFonts(tester);
        mediaUnlockState.reset();
        addTearDown(mediaUnlockState.reset);
        _seedGlobalState(brightness, size: const Size(400, 1600));
        globalState.config = Config(
          themeProps: const ThemeProps(themeMode: ThemeMode.system),
          currentProfileId: null,
          profiles: const [],
          proxiesStyle: defaultProxiesStyle,
        );
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(400, 1600);
        addTearDown(tester.view.reset);
        final key = GlobalKey();
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('zh', 'CN'),
              supportedLocales: const [
                Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
              ],
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              theme: _themeFor(brightness),
              home: _framed(
                key,
                Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, MediaQuery.textScalerOf(context).scale(1));
                    globalState.measure = Measure.of(context, MediaQuery.textScalerOf(context).scale(1));
                    return const Stack(
                      fit: StackFit.expand,
                      children: [
                        ZodiacBackdrop(),
                        Scaffold(body: unlock.MediaUnlockPage()),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        await _capture(tester, key, 'unlock-$tag');
      });
    }
  });
}

class _ProfileBench extends StatelessWidget {
  const _ProfileBench();

  @override
  Widget build(BuildContext context) {
    return ProfileItem(
      profile: const Profile(
        id: 'p',
        label: 'Mango Network',
        autoUpdateDuration: Duration(days: 1),
      ),
      groupValue: null,
      onChanged: (_) {},
    );
  }
}
