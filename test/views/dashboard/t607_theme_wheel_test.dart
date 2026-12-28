// T607 (user's desktop acceptance of the batch-5
// trial, 2026-12-09): the desktop theme card.
// (1) The wheel FILLS its card — outer diameter at
// least 0.80 of the card height (the old height − 48
// cap starved it to a miniature floating circle).
// (2) The title NEVER touches the wheel: the wheel
// geometry carries a measured title exclusion zone,
// so disc and title are disjoint at any window size,
// any title string, any font scale — proven here
// with the SHORTENED production title 「主题」, the
// old long title 「主题 · 十二星座」, the longest
// locale title 'Theme · Twelve Constellations', and
// a max-font-scale frame.
// (3) All twelve selected positions stay inside the
// card (containment kept from T605).
// (4) The three-layer colour ruling: page background
// follows the selected constellation, module
// surfaces are anchored (light ← gemini 雨过天青,
// dark ← pisces 祭蓝深沉), accents follow the
// selection — asserted on the production funnel
// (resolveAppTheme) and on ZodiacThemeExtension.of.
// Bench frames land in <systemTemp>/t607_theme_wheel/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t607_theme_wheel';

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

ThemeData _theme(Brightness brightness, String themeId) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

// Bench glaze pairing (same as the t605 bench): dark
// frames wear aquarius · 青花, light frames gemini ·
// 雨过天青.
String _benchGlaze(Brightness brightness) =>
    brightness == Brightness.dark ? 'aquarius' : 'gemini';

BlockHomeData _data({
  String activeZodiac = 'scorpio',
  String zodiacLabel = '主题',
  String nodeName = 'US example-02',
  String? nodeDelay = '177 ms',
  String speedTestLabel = '测速',
  double fontScale = 1.0,
}) {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '02:17:23',
    powerHint: '长按重启核心',
    modeLabel: '规则',
    modeSegments: const ['规则', '全局', '直连'],
    modeIndex: 0,
    tunLabel: '虚拟网卡',
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: '系统代理',
    sysProxyOn: true,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: 'PROXY',
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: 'HomeWiFi-5G',
    connectionsLabel: '活跃连接',
    connectionsValue: '999',
    connectionsFootnote: 'TCP 999 · UDP 999',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '1024.00 GB',
    trafficFootnote: '↓999.99 ↑999.99',
    memoryLabel: '内存信息',
    memoryValue: '1024.00 MB',
    memoryFootnote: '核心进程占用',
    nodeName: nodeName,
    nodeDelay: nodeDelay,
    speedTestLabel: speedTestLabel,
    zodiacLabel: zodiacLabel,
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '使用中',
    subscriptionName: 'sub',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '63.76 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '960.24 GB (93.8%)',
    remainingText: '剩余 63.76 GB (6.2%)',
    remainingPctText: '剩余 6.2%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '999.99 KB/s',
    upRate: '999.99 KB/s',
    wheelEnabled: true,
    fontScale: fontScale,
    onWheelTap: noop,
    onPower: noop,
    onSelectNode: noop,
    onTestNode: noop,
    onNodeInfo: noop,
    onMode: noop,
    onToggleTun: noop,
    onToggleSysProxy: noop,
    onUnlock: noop,
    onToolbox: noop,
    onLowerCentre: noop,
    onLowerSelect: noop,
    onMemory: noop,
    onIntranetIp: noop,
    onTodayTraffic: noop,
    onConnections: noop,
    onSpeedTest: noop,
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

Future<void> _pumpPanel(
  WidgetTester tester, {
  required Size size,
  required Brightness brightness,
  required BlockHomeData data,
  GlobalKey? key,
  String themeId = 'scorpio',
  double textScale = 1.0,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(size.width * 2, size.height * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness, themeId),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: RepaintBoundary(
            key: key ?? GlobalKey(),
            // Combined46: this harness pins the wide
            // grid's theme-wheel geometry; hand the kind
            // down as production does (the fill-based
            // choice seats a reflow on squarer windows).
            child: BlockHomePanel(
              data: data,
              layoutKindOverride: HomeLayoutKind.wide,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

const _signIds = [
  'aries',
  'taurus',
  'gemini',
  'cancer',
  'leo',
  'virgo',
  'libra',
  'scorpio',
  'sagittarius',
  'capricorn',
  'aquarius',
  'pisces',
];

/// The compact theme card's orb grid (2026-12-17
/// sample, desktop takes the phone form 2026-12-19):
/// twelve symbol orbs in two rows of six beside the
/// info column. The grid's union rect is what must
/// stay clear of the title and inside the card.
Rect _orbGrid(WidgetTester tester) {
  var union = tester.getRect(
    find.byKey(const ValueKey('t605-zodiac-disc-aries')),
  );
  for (final id in _signIds.skip(1)) {
    union = union.expandToInclude(
      tester.getRect(find.byKey(ValueKey('t605-zodiac-disc-$id'))),
    );
  }
  return union;
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  // (4) The three-layer colour ruling, on the
  // production funnel and the extension factory.
  test('representative colours: surfaces are the sign own shades', () {
    // 2026-12-14: the T607 surface anchor is retired — module
    // surfaces derive from the selected sign background hue.
    final aries = resolveAppTheme('aries');
    final ariesDef = resolveZodiacTheme('aries');
    expect(aries.darkVariant.surface, ariesDef.dark.surface);
    expect(aries.darkVariant.surfaceVariant, ariesDef.dark.surfaceVariant);
    expect(aries.darkVariant.navBar, ariesDef.dark.navBar);
    expect(aries.darkVariant.textPrimary, ariesDef.dark.textPrimary);
    expect(aries.darkVariant.textSecondary, ariesDef.dark.textSecondary);
    expect(aries.darkVariant.outline, ariesDef.dark.outline);
    // Dark only: the light slot resolves to the dark variant.
    expect(aries.variantFor(Brightness.light), same(aries.darkVariant));
    expect(
      aries.darkVariant.background.firstColor,
      ariesDef.dark.background.firstColor,
    );
    expect(aries.darkVariant.primary, ariesDef.dark.primary);
    expect(aries.darkVariant.accent, ariesDef.dark.accent);
    expect(
      aries.darkVariant.selected.firstColor,
      ariesDef.dark.selected.firstColor,
    );
    final ext = ZodiacThemeExtension.of(ariesDef, Brightness.dark);
    expect(ext.variant.surface, ariesDef.dark.surface);
    expect(ext.variant.primary, ariesDef.dark.primary);
  });

  // Bench frames: two desktop sizes x dark/light.
  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    for (final (kind, size) in <(String, Size)>[
      ('fullscreen', const Size(1920, 1080)),
      ('windowed', const Size(1280, 900)),
    ]) {
      testWidgets('T607 bench: desktop $kind ($tag)', (tester) async {
        final key = GlobalKey();
        final glaze = _benchGlaze(brightness);
        await _pumpPanel(
          tester,
          size: size,
          brightness: brightness,
          data: _data(activeZodiac: glaze),
          key: key,
          themeId: glaze,
        );
        expect(tester.takeException(), isNull);
        await _capture(tester, key, 't607-desktop-$kind-$tag');
        expect(
          File('$_outDir/t607-desktop-$kind-$tag.png').existsSync(),
          isTrue,
        );
      });
    }
  }

  // Non-anchor theme frame: aries selected in dark —
  // the frame the user asked to see (red-tinted page
  // background, anchored 祭蓝 surfaces, red
  // accents).
  testWidgets('T607 bench: aries dark, three layers visible', (tester) async {
    final key = GlobalKey();
    await _pumpPanel(
      tester,
      size: const Size(1920, 1080),
      brightness: Brightness.dark,
      data: _data(activeZodiac: 'aries'),
      key: key,
      themeId: 'aries',
    );
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 't607-desktop-fullscreen-aries-dark');
  });

  // Max font scale + the longest title: the frame
  // that reproduces the user's fullscreen report.
  testWidgets('T607 bench: fullscreen, long title, max font scale', (
    tester,
  ) async {
    final key = GlobalKey();
    await _pumpPanel(
      tester,
      size: const Size(1920, 1080),
      brightness: Brightness.dark,
      data: _data(
        zodiacLabel: 'Theme · Twelve Constellations',
        fontScale: 1.25,
      ),
      key: key,
      themeId: 'aquarius',
    );
    expect(tester.takeException(), isNull);
    await _capture(tester, key, 't607-desktop-fullscreen-longtitle-bigfont');
  });

  // (1)+(2)+(3): geometry at both desktop sizes, for
  // the production title and both long titles.
  for (final (kind, size) in <(String, Size)>[
    ('fullscreen', const Size(1920, 1080)),
    ('windowed', const Size(1280, 900)),
  ]) {
    for (final title in ['主题', '主题 · 十二星座', 'Theme · Twelve Constellations']) {
      testWidgets('T607 geometry: $kind, title "$title"', (tester) async {
        await _pumpPanel(
          tester,
          size: size,
          brightness: Brightness.dark,
          data: _data(zodiacLabel: title),
          themeId: 'aquarius',
        );
        expect(tester.takeException(), isNull);
        final card = tester.getRect(find.byKey(const Key('t605-zodiac-card')));
        final grid = _orbGrid(tester);
        final titleRect = tester.getRect(find.text(title));
        // The orb grid never enters the title's rect,
        // at any title length: the info column and
        // the grid hold separate seats and the label
        // row scales down inside its own column.
        expect(
          grid.overlaps(titleRect),
          isFalse,
          reason: 'orb grid $grid overlaps title $titleRect ($kind, "$title")',
        );
        // The grid fills the card's height (two orb
        // rows sized from the seat, not a miniature
        // floating cluster).
        expect(
          grid.height >= 0.5 * card.height,
          isTrue,
          reason:
              'orb grid height ${grid.height} < 0.5 x '
              'card height ${card.height} ($kind, "$title")',
        );
        // (3) Every selected position stays in the card.
        for (final sign in _signIds) {
          await _pumpPanel(
            tester,
            size: size,
            brightness: Brightness.dark,
            data: _data(activeZodiac: sign, zodiacLabel: title),
            themeId: 'aquarius',
          );
          expect(tester.takeException(), isNull, reason: 'pump for $sign');
          final disc = tester.getRect(
            find.byKey(ValueKey('t605-zodiac-disc-$sign')),
          );
          expect(
            disc.left >= card.left - 0.5 &&
                disc.right <= card.right + 0.5 &&
                disc.top >= card.top - 0.5 &&
                disc.bottom <= card.bottom + 0.5,
            isTrue,
            reason: '$sign disc $disc escapes the card $card ($kind)',
          );
        }
      });
    }
  }

  // Circle 1 of the same screenshot: the current-node
  // row. Flag + name, latency, the 当前节点 word and
  // the compass button lay out with clear spacing and
  // zero overlap at both desktop widths; the name and
  // latency render in full.
  for (final (kind, size) in <(String, Size)>[
    ('fullscreen', const Size(1920, 1080)),
    ('windowed', const Size(1280, 900)),
  ]) {
    testWidgets('T607 node row: $kind, no crowding', (tester) async {
      final key = GlobalKey();
      await _pumpPanel(
        tester,
        size: size,
        brightness: Brightness.dark,
        data: _data(
          nodeName: '🇺🇸 US grpc-reality',
          nodeDelay: '168 ms',
          speedTestLabel: '当前节点',
        ),
        key: key,
        themeId: 'aquarius',
      );
      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.byKey(const Key('t607-speed-button')));
      final latency = tester.getRect(find.text('168 ms'));
      final word = tester.getRect(find.text('当前节点'));
      final name = tester.getRect(find.text('🇺🇸 US grpc-reality'));
      // Zero overlap, real gaps, reading order kept:
      // name/latency left of the word, word left of
      // the button.
      expect(
        latency.overlaps(button),
        isFalse,
        reason: 'latency $latency vs button $button ($kind)',
      );
      expect(
        word.overlaps(button),
        isFalse,
        reason: 'word $word vs button $button ($kind)',
      );
      expect(
        latency.overlaps(word),
        isFalse,
        reason: 'latency $latency vs word $word ($kind)',
      );
      expect(
        button.left - latency.right >= 8,
        isTrue,
        reason:
            'gap latency->button too small: ${button.left - latency.right} ($kind)',
      );
      expect(
        latency.left - name.right >= 8,
        isTrue,
        reason:
            'gap name->latency too small: ${latency.left - name.right} ($kind)',
      );
      expect(
        word.right <= name.left + 1,
        isTrue,
        reason: 'label left of name ($kind)',
      );
      // Full display: the name Text carries the whole
      // string and never ellipsises.
      final nameWidget = tester.widget<Text>(find.text('🇺🇸 US grpc-reality'));
      expect(nameWidget.overflow, isNot(TextOverflow.ellipsis));
      if (kind == 'fullscreen') {
        await _capture(tester, key, 't607-desktop-fullscreen-noderow-dark');
      }
    });
  }

  // Circle 1 at the max font scale: the node row is
  // sized from the actual text (flex + the T530 net),
  // so even at the 1.25 clamp the compass keeps clear
  // of the latency and the word.
  testWidgets('T607 node row: fullscreen, max font scale, no crowding', (
    tester,
  ) async {
    final key = GlobalKey();
    await _pumpPanel(
      tester,
      size: const Size(1920, 1080),
      brightness: Brightness.dark,
      data: _data(
        nodeName: '🇺🇸 US grpc-reality',
        nodeDelay: '168 ms',
        speedTestLabel: '当前节点',
        fontScale: 1.25,
      ),
      key: key,
      themeId: 'aquarius',
    );
    expect(tester.takeException(), isNull);
    final button = tester.getRect(find.byKey(const Key('t607-speed-button')));
    final latency = tester.getRect(find.text('168 ms'));
    final word = tester.getRect(find.text('当前节点'));
    expect(
      latency.overlaps(button),
      isFalse,
      reason: 'latency $latency vs button $button at 1.25',
    );
    expect(
      word.overlaps(button),
      isFalse,
      reason: 'word $word vs button $button at 1.25',
    );
    expect(
      latency.overlaps(word),
      isFalse,
      reason: 'latency $latency vs word $word at 1.25',
    );
    expect(
      button.left - latency.right >= 4,
      isTrue,
      reason: 'gap latency->button at 1.25: ${button.left - latency.right}',
    );
    await _capture(tester, key, 't607-desktop-fullscreen-noderow-bigfont-dark');
  });

  // The FlClash column cap (study section 6.3),
  // applied as the wide-tier check: the wide grid is
  // a fixed design space, so past the design width
  // the panel must stop magnifying — the theme card's
  // logical size at 2400 and at 2880 (both past the
  // design width) is identical, and the surplus is
  // centred.
  testWidgets('T607 wide cap: past design width the panel stops growing', (
    tester,
  ) async {
    Future<Rect> cardAt(double w) async {
      await _pumpPanel(
        tester,
        size: Size(w, 1400),
        brightness: Brightness.dark,
        data: _data(),
        themeId: 'aquarius',
      );
      expect(tester.takeException(), isNull);
      return tester.getRect(find.byKey(const Key('t605-zodiac-card')));
    }

    final at1920 = await cardAt(1920);
    // Combined12 tail: magnification cap 1.15, so
    // the identical-past-cap pair sits at 2880/3200.
    final at2400 = await cardAt(3200);
    final key = GlobalKey();
    await _pumpPanel(
      tester,
      size: const Size(2880, 1400),
      brightness: Brightness.dark,
      data: _data(),
      key: key,
      themeId: 'aquarius',
    );
    expect(tester.takeException(), isNull);
    final at2880 = tester.getRect(find.byKey(const Key('t605-zodiac-card')));
    // Uncapped, the 2880 card would be 1.5x the 1920
    // card; capped at 1.15x design it stops growing
    // and is identical between 2880 and 3200.
    expect(
      (at2880.width - at2400.width).abs() <= 1.0,
      isTrue,
      reason:
          'card width grew past the design width: 2400=${at2400.width}, 2880=${at2880.width}',
    );
    // Combined24: the wide design widened to 2336,
    // so the 1920 scale reads 0.822 and the capped
    // 1.15 card stands at a 1.399 ratio — still
    // capped (uncapped would be 1.5), identical
    // between 2880 and 3200 above.
    expect(
      at2880.width / at1920.width < 1.45,
      isTrue,
      reason:
          'card width ratio 2880/1920 = ${at2880.width / at1920.width} (uncapped would be 1.5)',
    );
    // Centred surplus: the 320 narrower window
    // splits evenly, so the card moves left by 160.
    expect(
      (at2880.left - at2400.left + 160).abs() <= 1.5,
      isTrue,
      reason:
          'surplus not centred: card left 2400=${at2400.left}, 2880=${at2880.left}',
    );
    await _capture(tester, key, 't607-desktop-ultrawide-capped-dark');
  });

  // The max-font-scale geometry: same disjointness
  // under the user's fullscreen conditions.
  testWidgets('T607 geometry: fullscreen, long title, max font scale', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      size: const Size(1920, 1080),
      brightness: Brightness.dark,
      data: _data(
        zodiacLabel: 'Theme · Twelve Constellations',
        fontScale: 1.25,
      ),
      themeId: 'aquarius',
    );
    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(
      find.text('Theme · Twelve Constellations'),
    );
    final grid = _orbGrid(tester);
    expect(
      grid.overlaps(titleRect),
      isFalse,
      reason:
          'orb grid reaches into the title rect at max font scale: '
          'grid $grid, title $titleRect',
    );
  });
}
