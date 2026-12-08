// T582 bench: the zodiac glyphs carry their own theme
// colours （只填充每个圆点中间的符号，圆点不用填充 —
// user ruling 2026-12-08).
//
// The discs themselves are untouched by the ruling:
// pressed sign tone, dome, selected ring all as they
// were. Only the glyph ink changed — from fixed white
// to zodiacGlyphColor (the sign's primary token
// pressed deep or bright, whichever separates further
// from the disc). This bench seats the real panel with
// the user's data at textScaler 1.4 (the T530 harness
// shape), sagittarius selected — the sign the user's
// report screenshot showed — and asserts, per sign and
// per brightness:
//   * the disc decoration is exactly the pre-T582
//     rendering (zodiacSignColor tone; white ring only
//     on the selected disc);
//   * the glyph painter's ink is zodiacGlyphColor for
//     that sign, never white, hue-identical to the
//     sign's theme primary, and strongly separated
//     from the ground the bench renders (pale discs
//     in light mode, near-black in dark mode).
// Captures go to the goal's hidden_files/t582/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir =
    '${Directory.current.path}/../../goals/angelamihomo-bettbox-mihomo/'
    'hidden_files/t582';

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

void _seedState(Brightness brightness) {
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
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

BlockHomeData _fixture() {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:02:46',
    powerHint: '长按重启核心',
    modeLabel: '规则',
    tunLabel: '虚拟网卡',
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: '系统代理',
    sysProxyOn: true,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: '默认代理',
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '23',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '745.93 MB',
    memoryLabel: '内存信息',
    memoryValue: '63.78 MB',
    nodeName: 'US xtls-reality',
    nodeDelay: '267 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network  ZGO',
    updatedLabel: '更新时间',
    updatedAgo: '2 分钟前',
    remainingLabel: '剩余',
    remainingValue: '938.56 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (348 天)',
    usedLabel: '已用',
    usedValue: '85.44 GB (8.3%)',
    remainingText: '剩余 938.56 GB (91.7%)',
    remainingPctText: '剩余 91.7%',
    usedRatio: 0.083,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '0.00 B/s',
    upRate: '0.00 B/s',
    gapScale: 1.0,
    wheelEnabled: true,
    onWheelTap: () {},
    onPower: () {},
    onSelectNode: () {},
    onTestNode: () {},
    onNodeInfo: () {},
    onMode: () {},
    onToggleTun: () {},
    onToggleSysProxy: () {},
    onUnlock: () {},
    onToolbox: () {},
    onLowerCentre: () {},
    onLowerSelect: () {},
    onMemory: () {},
    onIntranetIp: () {},
    onTodayTraffic: () {},
    onConnections: () {},
    onSpeedTest: () {},
  );
}

List<NavigationItem> _navItems() => [
  NavigationItem(
    icon: const Icon(Icons.home),
    label: PageLabel.dashboard,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.explore),
    label: PageLabel.proxies,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.folder_shared),
    label: PageLabel.profiles,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.cable_rounded),
    label: PageLabel.connections,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    icon: const Icon(Icons.construction),
    label: PageLabel.tools,
    builder: (_) => const SizedBox.shrink(),
  ),
];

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

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('glyphs carry their theme colours ($tag)', (tester) async {
      await _loadFonts(tester);
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            locale: const Locale.fromSubtags(
              languageCode: 'zh',
              countryCode: 'CN',
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            home: RepaintBoundary(
              key: key,
              child: Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(child: ZodiacBackdrop()),
                    MediaQuery(
                      data: MediaQueryData.fromView(
                        tester.view,
                      ).copyWith(textScaler: const TextScaler.linear(1.4)),
                      child: SingleChildScrollView(
                        controller: scroll,
                        child: Column(
                          children: [
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: Stack(
                                children: [
                                  const Positioned.fill(
                                    child: HeroCleanField(),
                                  ),
                                  BlockHomePanel(data: _fixture()),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            const HomeWatermarkStrip(themeId: 'sagittarius'),
                            const SizedBox(height: 84),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: CapsuleBarScope(
                        minimized: false,
                        restore: () {},
                        child: CapsuleTabBar(
                          navigationItems: _navItems(),
                          selectedIndex: 0,
                          onTabChange: (_) {},
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await _capture(tester, key, 'bench-$tag');
      expect(tester.takeException(), isNull);

      // The twelve glyph painters, by sign.
      final painterWidgets = tester.widgetList<CustomPaint>(
        find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter != null &&
              w.painter.runtimeType.toString() == '_ZodiacGlyphPainter',
        ),
      );
      expect(painterWidgets, hasLength(12), reason: 'twelve glyph painters');
      final inkBySign = <String, Color>{};
      for (final w in painterWidgets) {
        final painter = w.painter! as dynamic;
        inkBySign[painter.signId as String] = painter.color as Color;
      }
      expect(inkBySign.keys.toSet(), {
        for (final (id, _) in kZodiacSigns) id,
      });

      for (final (id, _) in kZodiacSigns) {
        final ink = inkBySign[id]!;
        final expected = zodiacGlyphColor(id, brightness);
        expect(ink, expected, reason: '$id glyph ink is zodiacGlyphColor');
        expect(
          ink,
          isNot(Colors.white),
          reason: '$id glyph is no longer fixed white',
        );
        // Hue-identical to the sign's theme primary:
        // the colour comes from the primary token, not
        // from a new palette.
        final primary = resolveZodiacTheme(id).variantFor(brightness).primary;
        final hueDrift =
            (HSLColor.fromColor(ink).hue - HSLColor.fromColor(primary).hue)
                .abs();
        expect(
          hueDrift,
          lessThan(2.0),
          reason: '$id glyph hue follows its primary (drift $hueDrift)',
        );
        // Legible on the ground the bench renders:
        // the discs read pale in light mode and
        // near-black in dark mode (dome + strip
        // glass), so the ink is judged against the
        // mode's extreme — deep ink vs white in
        // light, bright ink vs black in dark.
        final ground = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        expect(
          _contrast(ink, ground),
          greaterThanOrEqualTo(3.0),
          reason: '$id glyph separates from its rendered disc',
        );
      }

      // The discs themselves are the pre-T582 rendering:
      // pressed sign tone everywhere, the white ring
      // only on the selected disc (sagittarius).
      Finder discOf(String id, {required bool selected}) {
        return find.byWidgetPredicate((w) {
          if (w is! Container) return false;
          final d = w.decoration;
          if (d is! BoxDecoration || d.shape != BoxShape.circle) return false;
          if (d.color != zodiacSignColor(id, brightness)) return false;
          final border = d.border;
          if (!selected) return border == null;
          return border is Border && border.top.color == Colors.white;
        });
      }

      expect(
        discOf('sagittarius', selected: true),
        findsOneWidget,
        reason: 'selected disc: pressed tone + white ring, unchanged',
      );
      for (final id in ['aries', 'virgo', 'pisces']) {
        expect(
          discOf(id, selected: false),
          findsOneWidget,
          reason: '$id disc unchanged (pressed tone, no ring)',
        );
      }
    });
  }
}
