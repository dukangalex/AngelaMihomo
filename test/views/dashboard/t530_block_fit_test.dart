// T530 bench: the block home under REAL device data.
//
// The T528 bench used the samples' fictional data at text
// scale 1.0, and every real-device defect shipped through
// it: the user's phone runs the app text scale at its 1.4
// clamp, and the production strings are longer and wider
// than the samples' (group name 默认代理, the four-character
// 当前节点 label, the full expiry line). This bench feeds
// the panel the exact strings and values from the user's
// 2026-12-05 screenshots at textScaler 1.4 and asserts, for
// every key text, that it is FULLY shown (its natural
// painted size fits its laid-out box) and seated inside
// its piece — overflow must fail here, never reach a phone
// again. Captures go to <systemTemp>/t530_block_fit/*.png.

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

final _outDir = '${Directory.systemTemp.path}/t530_block_fit';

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
    ZodiacThemeExtension.of(resolveZodiacTheme('scorpio'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

/// The user's real data, transcribed from the 2026-12-05
/// device screenshots (light + dark pair).
BlockHomeData _realFixture() {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:00:24',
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
    connectionsValue: '55',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    memoryLabel: '内存信息',
    memoryValue: '40.30 MB',
    nodeName: 'US xtls-reality',
    nodeDelay: '239 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '星座主题',
    activeZodiac: 'scorpio',
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network(1)',
    updatedLabel: '更新时间',
    updatedAgo: '7 小时前',
    remainingLabel: '剩余',
    remainingValue: '956.28 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (351 天)',
    usedLabel: '已用',
    usedValue: '67.72 GB (6.6%)',
    remainingText: '剩余 956.28 GB (93.4%)',
    remainingPctText: '剩余 93.4%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '82.78 KB/s',
    upRate: '2.46 KB/s',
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

/// The natural painted size of a Text at the bench's text
/// scaler — the size it WANTS to be. If the laid-out rect
/// is smaller, the phone clips or overlaps it.
Size _naturalSize(WidgetTester tester, Finder finder) {
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  // Measure with the EFFECTIVE style (ambient
  // DefaultTextStyle merged in): the bare local style
  // carries no font family and falls back to the test
  // font at 1em per glyph, which is not the width the
  // phone paints.
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  final painter = TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: 1,
  )..layout();
  return painter.size;
}

void _expectFullyShown(WidgetTester tester, String text, {Finder? finder}) {
  final f = finder ?? find.text(text);
  expect(f, findsOneWidget, reason: 'text present: $text');
  // Compare in the text's LOCAL layout space (getSize, not
  // getRect): pieces that ride the _net FittedBox carry a
  // uniform down-scale transform, which shrinks the global
  // rect and the painted glyphs together — that is the
  // sanctioned shrink-to-fit, not a clip. A clip is the
  // paragraph being narrower, in its own layout space,
  // than the glyphs it paints.
  final size = tester.getSize(f);
  final natural = _naturalSize(tester, f);
  expect(
    natural.width,
    lessThanOrEqualTo(size.width + 1.5),
    reason: '$text wants ${natural.width} but got ${size.width} (clipped)',
  );
}

void _expectInside(WidgetTester tester, String text, Rect piece, String why) {
  final rect = tester.getRect(find.text(text));
  expect(
    rect.left >= piece.left - 1 &&
        rect.right <= piece.right + 1 &&
        rect.top >= piece.top - 1 &&
        rect.bottom <= piece.bottom + 1,
    isTrue,
    reason: '$text at $rect escapes its piece $piece ($why)',
  );
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  // Phone design-space piece rects at gapScale 1
  // (see _phoneLayout): origin at the panel's top-left,
  // multiplied by the bench scale.
  const designPieces = <String, Rect>{
    // T605 batch 5 (pinned geometry updated to the
    // sealed v6 composition; the behavioural
    // assertions below are unchanged): the phone
    // stack is five cluster cards — the status hub
    // (hero + the inset control cabin's three rows),
    // the subscription chain (subscription + group
    // row + node row in one card), the strict 2x2
    // meter block (equal halves at 185.5, rows 52,
    // one 4-unit seam), the tool dock's two rows and
    // the 113-tall theme card. The stack stands 858
    // tall at gapScale 1; the fit solver buys the
    // one-screen fit with scale alone.
    // T608 (pinned geometry updated again): the side
    // margin narrows 18 -> 12 (cards 387 wide, the
    // cabin at 26/359), the meter block and the tool
    // dock merge into ONE uniform 2x3 tile grid
    // (tiles 191.5 x 54, rows at 534/592/650), and
    // the freed height enlarges the theme card
    // (712..858, 146 tall). The stack still stands
    // 858 tall at gapScale 1.
    // T618/T623: subscription chain first (170+54+50),
    // hub below (hero 293..385, cabin rows 395/433/471),
    // tiles 536/596/656, theme 721..873.
    'subscription': Rect.fromLTWH(12, 0, 387, 170),
    'group': Rect.fromLTWH(12, 171, 387, 54),
    'nodeLine': Rect.fromLTWH(12, 226, 387, 50),
    'hero': Rect.fromLTWH(12, 293, 387, 92),
    'tun': Rect.fromLTWH(30, 433, 351, 38),
    'sysProxy': Rect.fromLTWH(30, 471, 351, 38),
    'todayTraffic': Rect.fromLTWH(12, 536, 190.5, 54),
    'connections': Rect.fromLTWH(208.5, 536, 190.5, 54),
    'memory': Rect.fromLTWH(12, 596, 190.5, 54),
    'intranet': Rect.fromLTWH(208.5, 596, 190.5, 54),
    'zodiac': Rect.fromLTWH(12, 721, 387, 152),
  };

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('real data phone composition ($tag)', (tester) async {
      await _loadFonts(tester);
      // The app loads its locale into the global
      // AppLocalizations.current at startup; the bench
      // must do the same or locale-driven words (the
      // switch state word, T532) read the default.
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
                      // T536: the strip grew again (the
                      // figure's ink is now the quarter) and
                      // panel + strip pass the 914 field by
                      // ~48 — the bench seats the column in
                      // the production dashboard's own
                      // SingleChildScrollView; the phone
                      // scrolls the excess, no overflow.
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
                                  BlockHomePanel(data: _realFixture()),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            const HomeWatermarkStrip(themeId: 'scorpio'),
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
      await _capture(tester, key, 'phone-$tag');
      expect(tester.takeException(), isNull);

      final panel = tester.getRect(find.byType(BlockHomePanel));
      final s = panel.width / 411;
      Rect piece(String name) {
        final d = designPieces[name]!;
        return Rect.fromLTWH(
          panel.left + d.left * s,
          panel.top + d.top * s,
          d.width * s,
          d.height * s,
        );
      }

      // 1 — hero: the status label and value never touch,
      // the duration is fully shown inside the block.
      final labelRect = tester.getRect(find.text('连接状态'));
      final valueRect = tester.getRect(find.text('已连接'));
      expect(
        labelRect.right,
        lessThanOrEqualTo(valueRect.left + 0.5),
        reason: 'hero label and value overlap',
      );
      _expectFullyShown(tester, '连接状态');
      _expectFullyShown(tester, '已连接');
      _expectFullyShown(tester, '00:00:24');
      _expectInside(tester, '00:00:24', piece('hero'), 'duration in hero');
      _expectFullyShown(tester, '连接时长');
      // T532 item 4/5: the power hint is the short line now,
      // and it too must be fully shown inside the hero.
      _expectFullyShown(tester, '长按重启核心');
      _expectInside(tester, '长按重启核心', piece('hero'), 'power hint in hero');

      // 2 — group: three rows, each in its own place.
      final gLabel = tester.getRect(find.text('节点选择'));
      final gName = tester.getRect(find.text('默认代理'));
      final gLoc = tester.getRect(find.text('Boulder (Downtown)'));
      expect(gLabel.bottom, lessThanOrEqualTo(gName.top + 1));
      // T605: in the chain card the group row is the
      // sample's row form — label over name at the
      // left, the location at the right end — so the
      // second stacking assertion becomes a
      // side-by-side non-overlap assertion.
      expect(gName.right, lessThanOrEqualTo(gLoc.left + 1));
      _expectFullyShown(tester, '默认代理');
      _expectInside(tester, '默认代理', piece('group'), 'group name seated');

      // 3 — every numeric value fully shown, inside its
      // own piece; the expiry rides one line, whole.
      _expectFullyShown(tester, '2.56 GB');
      _expectInside(tester, '2.56 GB', piece('todayTraffic'), 'traffic value');
      _expectFullyShown(tester, '40.30 MB');
      _expectInside(tester, '40.30 MB', piece('memory'), 'memory value');
      _expectFullyShown(tester, '956.28 GB');
      _expectInside(tester, '956.28 GB', piece('subscription'), 'remaining');
      _expectFullyShown(tester, '1024.00 GB');
      // T614 F: the expiry seats on two lines (date,
      // day count), both fully shown inside the piece.
      _expectFullyShown(tester, '2027-11-22');
      _expectFullyShown(tester, '(351 天)');
      _expectInside(
        tester,
        '2027-11-22',
        piece('subscription'),
        'expiry date line',
      );
      _expectInside(
        tester,
        '(351 天)',
        piece('subscription'),
        'expiry days line',
      );
      _expectFullyShown(tester, '192.16…');

      // 4 — node line: the delay is back in the row, the
      // test word and the round button never collide.
      _expectFullyShown(tester, 'US xtls-reality');
      _expectFullyShown(tester, '239 ms');
      _expectInside(tester, '239 ms', piece('nodeLine'), 'delay in row');
      _expectFullyShown(tester, '当前节点');
      final speedRect = tester.getRect(find.text('当前节点'));
      final nodeRect = piece('nodeLine');
      expect(
        speedRect.right,
        lessThanOrEqualTo(nodeRect.right - 48 * s + 1),
        reason: 'speed-test word runs under the round button',
      );
      final nameRect = tester.getRect(find.text('US xtls-reality'));
      final delayRect = tester.getRect(find.text('239 ms'));
      expect(nameRect.right, lessThanOrEqualTo(delayRect.left + 0.5));
      expect(delayRect.right, lessThanOrEqualTo(speedRect.left + 0.5));

      // 5 — switch rows: label, state word and switch
      // keep token gaps between them.
      final switches = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_BlockSwitch',
      );
      expect(switches, findsNWidgets(2));
      final words = find.text('开');
      expect(words, findsNWidgets(2));
      // System-proxy row (the lower switch block).
      final sysLabel = tester.getRect(find.text('系统代理'));
      final sysPiece = piece('sysProxy');
      final sysWord = tester.getRect(words.at(1));
      final sysSwitch = tester.getRect(switches.at(1));
      expect(
        sysWord.center.dy,
        inInclusiveRange(sysPiece.top, sysPiece.bottom),
      );
      // T605: the cabin label rides an Expanded slot
      // (the switch must hug the row's right edge at
      // any label length), so the label's box abuts
      // the state word by construction; the visible
      // token gap is the word-to-switch one, asserted
      // next, and the label's glyphs are covered by
      // the fully-shown checks below.
      expect(sysWord.left, greaterThanOrEqualTo(sysLabel.left));
      expect(sysSwitch.left - sysWord.right, greaterThanOrEqualTo(3));
      _expectFullyShown(tester, '系统代理');
      _expectFullyShown(tester, 'VPN');

      // 6 — zodiac (T549 B1 invariant, T605 face):
      // the glyphs are the app's own vector line work
      // — never a text glyph (the T530 text approach
      // fell through to each platform's emoji / symbol
      // font on real devices: purple squares on
      // Windows, OEM colour discs on the phone). The
      // T605 sealed composition changes the FACE: the
      // twelve signs ride the arc band as bare vector
      // glyphs (no filled discs), and the SELECTED
      // sign is the small filled disc in its own sign
      // colour with the halo ring (a soft shadow, not
      // the retired white border ring).
      for (final (id, glyph) in kZodiacSigns) {
        expect(
          find.textContaining(glyph),
          findsNothing,
          reason: '$id glyph is vector work, never text',
        );
        expect(
          find.byKey(ValueKey('t605-zodiac-disc-$id')),
          findsOneWidget,
          reason: '$id orb seated on the arc',
        );
      }
      final glyphPainters = find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter != null &&
            w.painter.runtimeType.toString() == '_ZodiacGlyphPainter',
      );
      // Twelve orbs + the centre label's glyph + the
      // footer watermark's glyph.
      expect(
        glyphPainters,
        findsNWidgets(14),
        reason: 'fourteen vector glyph painters',
      );
      final ariesDisc = find.byWidgetPredicate((w) {
        if (w is! Container) return false;
        final d = w.decoration;
        return d is BoxDecoration &&
            d.shape == BoxShape.circle &&
            d.color == zodiacSignColor('aries', brightness) &&
            d.border == null;
      });
      expect(
        ariesDisc,
        findsNothing,
        reason: 'unselected signs carry no filled disc on the arc',
      );
      final selectedDisc = find.byWidgetPredicate((w) {
        if (w is! Container) return false;
        final d = w.decoration;
        if (d is! BoxDecoration || d.shape != BoxShape.circle) return false;
        return d.color == zodiacSignColor('scorpio', brightness) &&
            d.boxShadow != null &&
            d.boxShadow!.any((sh) => sh.spreadRadius > 0);
      });
      expect(
        selectedDisc,
        findsOneWidget,
        reason: 'selected disc: sign colour with the halo ring',
      );
      final discRect = tester.getRect(selectedDisc);
      expect(
        discRect.center.dx,
        inInclusiveRange(piece('zodiac').left, piece('zodiac').right),
      );

      // 7 — T624 watermark: line art only, ink one
      // third of the screen, lower-right, whole above
      // the capsule.
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      final watermark = tester.getRect(
        find.byType(ZodiacGuardianWatermark),
      );
      final capsule = tester.getRect(find.byType(CapsuleTabBar));
      expect(watermark.right, closeTo(411 - kWatermarkSideMargin, 1));
      expect(watermark.width, closeTo(411 / 3, 1));
      expect(watermark.bottom, lessThanOrEqualTo(capsule.top - 8));
      expect(watermark.height, greaterThanOrEqualTo(80));
      expect(tester.takeException(), isNull);
    });

    testWidgets('real data desktop composition ($tag)', (tester) async {
      await _loadFonts(tester);
      // The app loads its locale into the global
      // AppLocalizations.current at startup; the bench
      // must do the same or locale-driven words (the
      // switch state word, T532) read the default.
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(1280 * 2, 800 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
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
                    Center(
                      child: SizedBox(
                        width: 1088,
                        child: Stack(
                          children: [
                            const Positioned.fill(child: HeroCleanField()),
                            BlockHomePanel(data: _realFixture()),
                          ],
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      left: 0,
                      child: HomeWatermarkStrip(themeId: 'scorpio'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await _capture(tester, key, 'desktop-$tag');
      expect(tester.takeException(), isNull);
      _expectFullyShown(tester, '00:00:24');
      _expectFullyShown(tester, '默认代理');
      _expectFullyShown(tester, '2027-11-22');
      _expectFullyShown(tester, '(351 天)');
      _expectFullyShown(tester, '956.28 GB');
      _expectFullyShown(tester, '当前节点');
      expect(tester.takeException(), isNull);
    });

    // Item 8: a sheet over the REAL busy home. The sheet
    // ground must take the sheet tier (not the content
    // tier), and its bottom edge must stop on the
    // floating bar's reserve line (84 at this bench's
    // zero view padding), never running under the
    // capsule zone.
    testWidgets('sheet over real home ($tag)', (tester) async {
      await _loadFonts(tester);
      // The app loads its locale into the global
      // AppLocalizations.current at startup; the bench
      // must do the same or locale-driven words (the
      // switch state word, T532) read the default.
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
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
                body: MediaQuery(
                  data: MediaQueryData.fromView(
                    tester.view,
                  ).copyWith(textScaler: const TextScaler.linear(1.4)),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const Positioned.fill(child: ZodiacBackdrop()),
                      Column(
                        children: [
                          const SizedBox(height: 24 + 56),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Stack(
                              children: [
                                const Positioned.fill(child: HeroCleanField()),
                                BlockHomePanel(data: _realFixture()),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: AdaptiveSheetScaffold(
                          type: SheetType.bottomSheet,
                          title: '出站模式',
                          body: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            children: const [
                              Text(
                                '选择全局出站的模式，规则模式按规则分流，'
                                '全局模式所有流量走代理，直连模式不经过代理。',
                              ),
                              ListTile(
                                title: Text('规则'),
                                subtitle: Text('按规则分流出站流量'),
                              ),
                              ListTile(
                                title: Text('全局'),
                                subtitle: Text('所有流量走代理节点'),
                              ),
                              ListTile(
                                title: Text('直连'),
                                subtitle: Text('所有流量直连，不经过代理'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await _capture(tester, key, 'sheet-$tag');
      expect(tester.takeException(), isNull);

      // The ground fill is the sheet tier, strictly more
      // opaque than the content tier.
      expect(
        PorcelainSurface.sheetAlphaFor(brightness),
        greaterThan(PorcelainSurface.alphaFor(brightness)),
      );
      final groundFill = find.byWidgetPredicate((w) {
        return w is Container &&
            w.color == PorcelainSurface.sheetFillFor(brightness);
      });
      expect(groundFill, findsOneWidget, reason: 'sheet-tier ground fill');
      // The sheet's bottom edge stops on the reserve line.
      final ground = find.byWidgetPredicate((w) {
        return w is Container && w.decoration is ShapeDecoration;
      });
      expect(ground, findsOneWidget, reason: 'sheet ground shape');
      final groundRect = tester.getRect(ground);
      expect(
        groundRect.bottom,
        lessThanOrEqualTo(914 - 84 + 1.5),
        reason: 'sheet bottom edge above the capsule reserve line',
      );
      expect(
        groundRect.bottom,
        greaterThanOrEqualTo(914 - 84 - 1.5),
        reason: 'sheet bottom edge seated on the reserve line',
      );
      _expectFullyShown(tester, '出站模式');
      expect(tester.takeException(), isNull);
    });
  }
}
