// T608 bench for the phone-tier layout adjustment
// (user ruling 2026-12-09):
// (1) the six uniform tiles — the four data tiles and
// the two tool entries at ONE size (191.5 x 54 design)
// in reading order, tap areas >= 44px at the seated
// scale;
// (2) the theme card enlarged (146 tall) with its
// footer watermark row fully inside the card and,
// in the production seating model (toolbar + the
// floating bottom bar's reserve deducted), fully
// above the bar's clearance line — batch 5 leftover 2
// closed;
// (3) the solver's achieved scale on the bench phone
// model, measured and printed for the report;
// (4) seated bench frames (phone dark aquarius·青花,
// phone light gemini·雨过天青, worst-case data) with
// the floating-bar clearance band modelled at the
// bottom of the viewport.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t608_bench';
const _goalDir =
    '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t608-bench';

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

BlockHomeData _worstCase({required String activeZodiac}) {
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
    nodeName: 'US example-02',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: '主题 · 十二星座',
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

/// The production seating model on the bench phone
/// (411 x 914): the hero's room is the viewport minus
/// the status/toolbar band (56), the floating bottom
/// bar's reserve (84, getFloatingBottomBarReserveHeight
/// at zero bottom inset) and the 16-unit margin; the
/// watermark band's text zone (stripReserve minus the
/// figure height, the hero's own formula) comes off
/// the height budget as well.
({double scale, Size size, double budget, int density, double extra}) _phoneFit(
  String themeId, {
  double textScaler = 1.0,
}) {
  const room = 914 - 56 - 84 - 16;
  final stripReserve = watermarkStripHeightFor(
    411,
    textScaler: 1,
    themeId: themeId,
  );
  final guardian = zodiacGuardianForTheme(themeId);
  final bandReserve = guardian != null
      ? stripReserve - watermarkFigureHeight(guardian, 411)
      : stripReserve;
  final fit = solveBlockHomeFit(
    desktop: false,
    availWidth: 411,
    heightBudget: room - bandReserve,
    userGapScale: 1.0,
    subHasUsage: true,
    textScaler: textScaler,
  );
  return (
    scale: fit.scale,
    size: fit.size,
    budget: room - bandReserve,
    density: fit.density,
    extra: fit.extraHeight,
  );
}

Future<void> _pumpSeated(
  WidgetTester tester, {
  required Brightness brightness,
  required String themeId,
  required GlobalKey key,
  double textScaler = 1.0,
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
  final fit = _phoneFit(themeId, textScaler: textScaler);
  final panelW = 411 * fit.scale;
  final panelH = fit.size.height * fit.scale;
  final variant = resolveZodiacTheme(themeId).variantFor(brightness);
  Widget panel = BlockHomePanel(
    data: _worstCase(activeZodiac: themeId),
    gapScaleOverride: 1.0,
    layoutKindOverride: HomeLayoutKind.stack,
    densityOverride: fit.density,
    extraHeightOverride: fit.extra,
  );
  if (textScaler != 1.0) {
    panel = MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScaler)),
      child: panel,
    );
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness, themeId),
      home: Scaffold(
        body: RepaintBoundary(
          key: key,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: variant.background.firstColor),
              // The hero's seat: the room under the
              // toolbar, the panel centred in it.
              Positioned(
                left: 0,
                right: 0,
                top: 56,
                bottom: 84 + 16,
                child: Center(
                  child: SizedBox(width: panelW, height: panelH, child: panel),
                ),
              ),
              // The floating bottom bar's clearance
              // band, modelled: the bar's capsule rides
              // inside the 84-unit reserve.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 84,
                child: Center(
                  child: Container(
                    width: 340,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: brightness == Brightness.dark
                            ? const Color(0x66FFFFFF)
                            : const Color(0x66000000),
                      ),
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
  await tester.pump();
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
    try {
      Directory(_goalDir).createSync(recursive: true);
      File('$_goalDir/$name.png').writeAsBytesSync(bytes);
    } catch (_) {
      // The goal-dir copy is a convenience for the
      // report; the systemTemp capture is canonical.
    }
  });
}

/// The whole-piece tap overlay rect for the piece
/// whose face carries [label].
Rect _tapRectFor(WidgetTester tester, String label) {
  final centre = tester.getCenter(find.text(label).first);
  final detectors = find.byType(GestureDetector);
  Rect? best;
  for (final e in detectors.evaluate()) {
    final rect = tester.getRect(find.byWidget(e.widget));
    if (rect.contains(centre) && rect.width > 100) {
      if (best == null || rect.width < best.width) best = rect;
    }
  }
  expect(best, isNotNull, reason: 'no tap overlay contains "$label"');
  return best!;
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final (brightness, themeId, tag) in [
    (Brightness.dark, 'aquarius', 'dark'),
    (Brightness.light, 'gemini', 'light'),
  ]) {
    testWidgets('T608 seated phone frame + geometry ($tag)', (tester) async {
      final key = GlobalKey();
      await _pumpSeated(
        tester,
        brightness: brightness,
        themeId: themeId,
        key: key,
      );
      expect(tester.takeException(), isNull);

      final fit = _phoneFit(themeId);
      // The fit comparison table (printed for the
      // report): pure scaling at step 0 vs the
      // density steps' achieved scales on this
      // budget.
      for (var d = 0; d <= 2; d++) {
        final h = homePhoneStackHeight(d, 1.0);
        final s = fit.budget / h > 1.0 ? 1.0 : fit.budget / h;
        // ignore: avoid_print
        print(
          'T608 fit table ($tag): step $d height=${h.toStringAsFixed(0)} '
          'scale=${s.toStringAsFixed(4)}',
        );
      }
      // ignore: avoid_print
      print(
        'T608 phone fit ($tag): chosen density=${fit.density} '
        'scale=${fit.scale.toStringAsFixed(4)} '
        'size=${fit.size} budget=${fit.budget.toStringAsFixed(1)}',
      );
      // The density steps buy the fit back to the
      // 0.92 target on the bench phone model.
      // 2026-12-12 vertical stack fits at density 0.
      expect(fit.density, 0);
      expect(fit.scale, greaterThanOrEqualTo(0.92));
      // Fullness stretch (2026-12-22): the width-bound
      // stack grows to fill its height budget exactly.
      expect(fit.size.height * fit.scale, closeTo(fit.budget, 0.6));
      expect(fit.size.width, 411);

      // (1) The six uniform tiles: equal tap rects,
      // reading order, >= 44px tall at the seated
      // scale.
      const labels = ['今日流量', '活跃连接', '内存信息', '内网 IP', '解锁检测', '工具箱'];
      final rects = [for (final l in labels) _tapRectFor(tester, l)];
      final first = rects.first;
      for (final r in rects) {
        expect((r.width - first.width).abs(), lessThan(0.6));
        expect((r.height - first.height).abs(), lessThan(0.6));
        expect(r.height, greaterThanOrEqualTo(44));
        expect(r.width, greaterThanOrEqualTo(44));
      }
      // Reading order (2026-12-18 home ruling): six
      // cards in a 3-column, 2-row grid, row-major.
      for (var i = 1; i < 3; i++) {
        expect((rects[i].top - rects[0].top).abs(), lessThan(0.6));
        expect(rects[i].left, greaterThan(rects[i - 1].left));
      }
      for (var i = 3; i < 6; i++) {
        expect(rects[i].top, greaterThan(rects[0].top));
        expect((rects[i].left - rects[i - 3].left).abs(), lessThan(0.6));
      }

      // (2) The theme card's footer watermark row:
      // fully inside the card with real bottom
      // clearance, and fully above the floating
      // bar's clearance line (914 - 84).
      final card = tester.getRect(find.byKey(const Key('t605-zodiac-card')));
      // Elevator card: the date capsule rides the
      // header; containment + clearance still hold.
      final footer = tester.getRect(
        find.byKey(const Key('t649-zodiac-capsule')),
      );
      expect(footer.left, greaterThanOrEqualTo(card.left - 0.5));
      expect(footer.right, lessThanOrEqualTo(card.right + 0.5));
      expect(footer.top, greaterThanOrEqualTo(card.top));
      expect(
        card.bottom - footer.bottom,
        greaterThanOrEqualTo(8 * fit.scale),
        reason: 'watermark row still rides the card rim',
      );
      expect(
        footer.bottom,
        lessThanOrEqualTo(914 - 84),
        reason: 'watermark row under the floating bar clearance',
      );

      await _capture(tester, key, 't608-phone-$tag');
      expect(File('$_outDir/t608-phone-$tag.png').existsSync(), isTrue);
    });
  }

  // §6.1 font-scale isolation case: the user's real
  // system text scale (1.4, the t530 account) over
  // the seated, density-solved panel. Containment
  // and the one-screen fit must hold and every
  // element must still render (full display is
  // never traded at any density step).
  testWidgets('T608 seated phone at system text scale 1.4', (tester) async {
    final key = GlobalKey();
    await _pumpSeated(
      tester,
      brightness: Brightness.dark,
      themeId: 'aquarius',
      key: key,
      textScaler: 1.4,
    );
    expect(tester.takeException(), isNull);
    final fit = _phoneFit('aquarius', textScaler: 1.4);
    // ignore: avoid_print
    print(
      'T608 phone fit (font14): chosen density=${fit.density} '
      'scale=${fit.scale.toStringAsFixed(4)} size=${fit.size}',
    );
    // At the enlarged text scale the subscription
    // chain holds its natural heights (§6.1), so
    // the steps buy less: density 2 at 0.900 — and
    // in exchange the stats row never strikes the
    // rates zone (probed below).
    expect(fit.density, 0);
    // Fullness stretch (2026-12-22): the width-bound
    // stack grows to fill its height budget exactly.
    expect(fit.size.height * fit.scale, closeTo(fit.budget, 0.6));
    expect(fit.size.width, 411);
    expect(fit.scale, greaterThanOrEqualTo(0.89));
    expect(fit.scale, greaterThanOrEqualTo(0.92));
    final expiryLabel = tester.getRect(find.text('到期'));
    final upRate = tester.getRect(find.text('999.99 KB/s').last);
    expect(
      expiryLabel.overlaps(upRate),
      isFalse,
      reason: 'stats row strikes the rates zone at text scale 1.4',
    );
    // Containment: the selected disc stays inside
    // the theme card at the large font scale.
    final card = tester.getRect(find.byKey(const Key('t605-zodiac-card')));
    final disc = tester.getRect(
      find.byKey(const ValueKey('t605-zodiac-disc-aquarius')),
    );
    expect(disc.left, greaterThanOrEqualTo(card.left - 0.5));
    expect(disc.right, lessThanOrEqualTo(card.right + 0.5));
    expect(disc.top, greaterThanOrEqualTo(card.top - 0.5));
    expect(disc.bottom, lessThanOrEqualTo(card.bottom + 0.5));
    // Full display: every tile label, reading and
    // footnote of the worst-case set still renders.
    for (final text in [
      '今日流量',
      '活跃连接',
      '内存信息',
      '内网 IP',
      '解锁检测',
      '工具箱',
      '1024.00 GB',
      '999',
      '1024.00 MB',
      '192.16…',
      '↓999.99 ↑999.99',
      'TCP 999 · UDP 999',
      '核心进程占用',
      'HomeWiFi-5G',
    ]) {
      expect(find.text(text), findsWidgets, reason: 'rendered: $text');
    }
    // The watermark row still clears the card rim
    // and the bar's clearance line.
    final footer = tester.getRect(find.byKey(const Key('t649-zodiac-capsule')));
    expect(card.bottom - footer.bottom, greaterThanOrEqualTo(8 * fit.scale));
    expect(footer.bottom, lessThanOrEqualTo(914 - 84));
    await _capture(tester, key, 't608-phone-dark-font14');
    expect(File('$_outDir/t608-phone-dark-font14.png').existsSync(), isTrue);
  });
}
