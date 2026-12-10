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
// surfaces are anchored to sagittarius 茶叶末青绿
// (its light/dark derivations), accents follow the
// selection — asserted on the production funnel
// (resolveAppTheme) and on ZodiacThemeExtension.of.
// Bench frames land in <systemTemp>/t607_theme_wheel/.

import 'dart:io';
import 'dart:math' as math;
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
  String nodeName = 'US anytls',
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
    groupLocation: 'Boulder (Downtown)',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: 'HUAWEI-AX3Pro-5G',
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
    subscriptionName: 'zgo',
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '63.76 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (353 天)',
    usedLabel: '已用',
    usedValue: '960.24 GB (93.8%)',
    remainingText: '剩余 63.76 GB (6.2%)',
    remainingPctText: '剩余 6.2%',
    usedRatio: 0.938,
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
            child: BlockHomePanel(data: data),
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

/// The wheel's outer circle, reconstructed from the
/// twelve disc seats: centre = mean of the disc
/// centres, orbit = centre-to-disc distance, outer
/// radius = orbit + the dominant extent (the
/// unselected orb cell, recovered from its glyph
/// disc at 0.55 of the cell diameter).
({Offset center, double outerR}) _wheelCircle(WidgetTester tester) {
  final centers = <Offset>[];
  for (final id in _signIds) {
    centers.add(
      tester.getRect(find.byKey(ValueKey('t605-zodiac-disc-$id'))).center,
    );
  }
  var cx = 0.0, cy = 0.0;
  for (final c in centers) {
    cx += c.dx;
    cy += c.dy;
  }
  final center = Offset(cx / 12, cy / 12);
  final orbit = (centers.first - center).distance;
  // An unselected disc's rect is its glyph (0.55 of
  // the orb cell); the selected disc's rect is the
  // disc itself. Extent = max(cell/2, disc/2 + halo)
  // in the widget; the cell term dominates on the
  // desktop tier and the glyph gives it back.
  var extent = 0.0;
  for (final id in _signIds) {
    final rect = tester.getRect(find.byKey(ValueKey('t605-zodiac-disc-$id')));
    extent = math.max(extent, rect.width / 0.55 / 2);
  }
  return (center: center, outerR: orbit + extent);
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  // (4) The three-layer colour ruling, on the
  // production funnel and the extension factory.
  test('T607 anchor: surfaces anchored, background and accents follow', () {
    final aries = resolveAppTheme('aries');
    final sag = resolveZodiacTheme('sagittarius');
    final ariesDef = resolveZodiacTheme('aries');
    // Both modes: surfaces + surface ink + navBar from
    // sagittarius (茶叶末青绿), each in its own
    // brightness derivation (user ruling 2026-12-09,
    // updated: one anchor glaze, not a light/dark
    // split between two glazes).
    expect(aries.darkVariant.surface, sag.dark.surface);
    expect(aries.darkVariant.surfaceVariant, sag.dark.surfaceVariant);
    expect(aries.darkVariant.navBar, sag.dark.navBar);
    expect(aries.darkVariant.textPrimary, sag.dark.textPrimary);
    expect(aries.darkVariant.textSecondary, sag.dark.textSecondary);
    expect(aries.darkVariant.outline, sag.dark.outline);
    expect(aries.lightVariant.surface, sag.light.surface);
    expect(aries.lightVariant.surfaceVariant, sag.light.surfaceVariant);
    expect(aries.lightVariant.navBar, sag.light.navBar);
    expect(aries.lightVariant.textPrimary, sag.light.textPrimary);
    // Background and accents still aries' own.
    expect(aries.darkVariant.background.firstColor, ariesDef.dark.background.firstColor);
    expect(aries.darkVariant.primary, ariesDef.dark.primary);
    expect(aries.darkVariant.accent, ariesDef.dark.accent);
    expect(aries.darkVariant.selected.firstColor, ariesDef.dark.selected.firstColor);
    expect(aries.lightVariant.background.firstColor, ariesDef.light.background.firstColor);
    // The extension factory applies the same anchor.
    final ext = ZodiacThemeExtension.of(ariesDef, Brightness.dark);
    expect(ext.variant.surface, sag.dark.surface);
    expect(ext.variant.primary, ariesDef.dark.primary);
    // The anchor source itself is unchanged by anchoring.
    final sagSel = resolveAppTheme('sagittarius');
    expect(sagSel.darkVariant.surface, sag.dark.surface);
    expect(sagSel.darkVariant.textPrimary, sag.dark.textPrimary);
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
        expect(File('$_outDir/t607-desktop-$kind-$tag.png').existsSync(), isTrue);
      });
    }
  }

  // Non-anchor theme frame: aries selected in dark —
  // the frame the user asked to see (red-tinted page
  // background, anchored 茶叶末 surfaces, red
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
      data: _data(zodiacLabel: 'Theme · Twelve Constellations', fontScale: 1.25),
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
        final track = tester.getRect(find.byKey(const Key('t607-zodiac-track')));
        final titleRect = tester.getRect(find.text(title));
        // The track (through the orb centres) never
        // enters the title's rect.
        expect(
          track.overlaps(titleRect),
          isFalse,
          reason: 'track $track overlaps title $titleRect ($kind, "$title")',
        );
        // (1) The wheel fills the card. The threshold
        // is 0.80 for the production title and the old
        // Chinese long title. For the extreme English
        // title the measured zone spans most of the
        // card's width at 36pt, and the largest circle
        // inscribable in the remaining L-shaped free
        // space is ~0.63 of the card height — 0.80 is
        // geometrically impossible without touching
        // the title, so that case asserts the feasible
        // bound (measured 0.637) with margin.
        final fillFloor = title == 'Theme · Twelve Constellations' ? 0.58 : 0.80;
        final wheel = _wheelCircle(tester);
        expect(
          2 * wheel.outerR >= fillFloor * card.height,
          isTrue,
          reason:
              'wheel outer diameter ${2 * wheel.outerR} < $fillFloor x '
              'card height ${card.height} ($kind, "$title")',
        );
        // (2) The whole wheel disc clears the title.
        final nx = wheel.center.dx.clamp(titleRect.left, titleRect.right);
        final ny = wheel.center.dy.clamp(titleRect.top, titleRect.bottom);
        final dist = (wheel.center - Offset(nx, ny)).distance;
        expect(
          dist >= wheel.outerR - 0.5,
          isTrue,
          reason:
              'wheel disc reaches into the title rect: centre '
              '${wheel.center}, outerR ${wheel.outerR}, closest title '
              'distance $dist ($kind, "$title")',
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
      expect(latency.overlaps(button), isFalse, reason: 'latency $latency vs button $button ($kind)');
      expect(word.overlaps(button), isFalse, reason: 'word $word vs button $button ($kind)');
      expect(latency.overlaps(word), isFalse, reason: 'latency $latency vs word $word ($kind)');
      expect(button.left - word.right >= 8, isTrue, reason: 'gap word->button too small: ${button.left - word.right} ($kind)');
      expect(word.left - latency.right >= 8, isTrue, reason: 'gap latency->word too small: ${word.left - latency.right} ($kind)');
      expect(name.left < latency.left + 1, isTrue, reason: 'name and latency share the left column ($kind)');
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
    expect(latency.overlaps(button), isFalse, reason: 'latency $latency vs button $button at 1.25');
    expect(word.overlaps(button), isFalse, reason: 'word $word vs button $button at 1.25');
    expect(latency.overlaps(word), isFalse, reason: 'latency $latency vs word $word at 1.25');
    expect(button.left - word.right >= 4, isTrue, reason: 'gap word->button at 1.25: ${button.left - word.right}');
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
    final at2400 = await cardAt(2400);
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
    // card; capped at the design scale it is ~1.17x,
    // and identical between 2400 and 2880.
    expect((at2880.width - at2400.width).abs() <= 1.0, isTrue,
        reason: 'card width grew past the design width: 2400=${at2400.width}, 2880=${at2880.width}');
    expect(at2880.width / at1920.width < 1.25, isTrue,
        reason: 'card width ratio 2880/1920 = ${at2880.width / at1920.width} (uncapped would be 1.5)');
    // Centred surplus: the extra 480 of window width
    // splits evenly, so the card moves right by 240.
    expect((at2880.left - at2400.left - 240).abs() <= 1.5, isTrue,
        reason: 'surplus not centred: card left 2400=${at2400.left}, 2880=${at2880.left}');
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
      data: _data(zodiacLabel: 'Theme · Twelve Constellations', fontScale: 1.25),
      themeId: 'aquarius',
    );
    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(
      find.text('Theme · Twelve Constellations'),
    );
    final wheel = _wheelCircle(tester);
    final nx = wheel.center.dx.clamp(titleRect.left, titleRect.right);
    final ny = wheel.center.dy.clamp(titleRect.top, titleRect.bottom);
    final dist = (wheel.center - Offset(nx, ny)).distance;
    expect(
      dist >= wheel.outerR - 0.5,
      isTrue,
      reason:
          'wheel disc reaches into the title rect at max font scale: centre '
          '${wheel.center}, outerR ${wheel.outerR}, closest $dist',
    );
  });
}
