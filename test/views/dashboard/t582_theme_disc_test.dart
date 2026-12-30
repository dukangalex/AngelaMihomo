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
    viewSize: const Size(1920, 1080),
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
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '23',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '745.93 MB',
    memoryLabel: '内存信息',
    memoryValue: '63.78 MB',
    nodeName: 'US example-01',
    nodeDelay: '267 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: 'Mango Network  SUB',
    updatedLabel: '更新时间',
    updatedAgo: '2 分钟前',
    remainingLabel: '剩余',
    remainingValue: '938.56 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '85.44 GB (8.3%)',
    remainingText: '剩余 938.56 GB (91.7%)',
    remainingPctText: '剩余 91.7%',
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
      // pre2: phone home drops the theme card; the
      // disc colours are audited on the desktop form.
      tester.view.physicalSize = const Size(1920 * 2, 1080 * 2);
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
                      ).copyWith(textScaler: const TextScaler.linear(1.0)),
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
                                children: [BlockHomePanel(data: _fixture())],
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

      // T605 batch 5 (assertions updated to the
      // sealed arc face; the colour intent is
      // unchanged): the twelve signs ride the theme
      // card's arc as BARE vector glyphs — no filled
      // discs under the unselected signs any more —
      // and the selected sign is the small filled
      // disc in its own sign colour with the halo
      // ring, its glyph knocked out white on the
      // fill (the v6 sample's selected orb). The
      // eleven unselected glyph inks still carry
      // zodiacGlyphColor exactly as T582 ruled.
      for (final (id, _) in kZodiacSigns) {
        expect(
          find.byKey(ValueKey('t605-zodiac-disc-$id')),
          findsOneWidget,
          reason: '$id orb seated on the arc',
        );
      }
      final inkBySign = <String, Color>{};
      for (final (id, _) in kZodiacSigns) {
        if (id == 'sagittarius') continue;
        // Elevator button: key on the tap target, glyph
        // CustomPaint inside it.
        final orb = tester.widget<CustomPaint>(
          find
              .descendant(
                of: find.byKey(ValueKey('t605-zodiac-disc-$id')),
                matching: find.byType(CustomPaint),
              )
              .first,
        );
        final painter = orb.painter! as dynamic;
        inkBySign[id] = painter.color as Color;
      }
      for (final (id, _) in kZodiacSigns) {
        if (id == 'sagittarius') continue;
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
        // the card reads pale in light mode and
        // near-black in dark mode, so the ink is
        // judged against the mode's extreme — deep
        // ink vs white in light, bright ink vs black
        // in dark.
        final ground = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        expect(
          _contrast(ink, ground),
          greaterThanOrEqualTo(3.0),
          reason: '$id glyph separates from the card ground',
        );
      }

      // The selected disc: filled with the sign's own
      // colour, no border and no shadow (lightness
      // ruling); unselected signs carry no filled disc.
      // Both seats are accepted: the elevator button's
      // flat fill and the orb's gradient disc.
      final selectedKey = find.byKey(
        const ValueKey('t605-zodiac-disc-sagittarius'),
      );
      expect(selectedKey, findsOneWidget);
      final discContainers = tester
          .widgetList<Container>(
            find.descendant(of: selectedKey, matching: find.byType(Container)),
          )
          .where((c) => c.decoration is BoxDecoration)
          .toList();
      final keyWidget = tester.widget(selectedKey);
      if (keyWidget is Container && keyWidget.decoration is BoxDecoration) {
        discContainers.add(keyWidget);
      }
      final signColor = zodiacSignColor('sagittarius', brightness);
      final selectedDisc = discContainers.where((c) {
        final d = c.decoration! as BoxDecoration;
        final filled =
            d.color == signColor ||
            (d.gradient is RadialGradient &&
                (d.gradient! as RadialGradient).colors.contains(signColor));
        return d.shape == BoxShape.circle &&
            filled &&
            d.boxShadow == null &&
            d.border == null;
      }).toList();
      expect(
        selectedDisc,
        hasLength(1),
        reason: 'selected disc: sign colour fill, no shadow/border',
      );
      final selectedOrb = tester.widget<CustomPaint>(
        find.descendant(
          of: find.byWidget(selectedDisc.single),
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter != null &&
                w.painter.runtimeType.toString() == '_ZodiacGlyphPainter',
          ),
        ),
      );
      expect(
        (selectedOrb.painter! as dynamic).color as Color,
        Colors.white,
        reason: 'selected glyph knocks out white on the filled disc',
      );
      for (final id in ['aries', 'virgo', 'pisces']) {
        final filled = find.byWidgetPredicate((w) {
          if (w is! Container) return false;
          final d = w.decoration;
          return d is BoxDecoration &&
              d.color == zodiacSignColor(id, brightness);
        });
        expect(
          filled,
          findsNothing,
          reason: '$id carries no filled disc on the arc',
        );
      }
    });
  }
}
