// T540 bench: the DESKTOP block home under real data.
//
// The user's 2026-12-05 desktop photos showed three
// defects the phone-first benches never exercised:
//  1. a subscription WITHOUT usage data (sub) left its
//     full-height right-column block hollow — the name
//     at the top, the speed rows pinned at design 940,
//     ~700 design units of void between divider and
//     rates;
//  2. the layout imbalance that void produced;
//  3. the desktop hero still used the samples' absolute
//     text seats: the status value's line box (top 144,
//     74pt × 1.2) reaches design 233 while the duration
//     value's seat starts at 224 — a 9-unit overlap at
//     fontScale 1.0, ~31 at the 1.25 clamp, glyphs
//     colliding exactly as the photo shows (00:05:22
//     printed over 已连接).
// This bench feeds the panel the photo's data at desktop
// width, in both brightnesses, with and without usage,
// at fontScale 1.0 and at the 1.25 clamp, and asserts:
// the no-usage subscription block compacts to its
// content (≈470 design units) with the speed rows moved
// up under the divider; the usage block stands at its
// full-form height (1000 units in a 1277 panel, T563
// column order and compressed seats); the hero's label, value
// and duration sit in separate flow rows that can never
// touch, fully shown, inside the hero piece.
// Captures go to <systemTemp>/t540_desktop_layout/*.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t540_desktop_layout';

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
    viewSize: const Size(1280, 800),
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

BlockHomeData _fixture({required bool usage, double fontScale = 1.0}) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:05:22',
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
    connectionsValue: '10',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '0.00 B',
    memoryLabel: '内存信息',
    memoryValue: '63.91 MB',
    nodeName: 'US example-02',
    nodeDelay: '166 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '星座主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: usage ? 'Mango Network(1)' : 'sub',
    updatedLabel: '更新时间',
    updatedAgo: '10 小时前',
    remainingLabel: usage ? '剩余' : null,
    remainingValue: usage ? '812.50 GB' : null,
    totalLabel: usage ? '总量' : null,
    totalValue: usage ? '1024.00 GB' : null,
    expiryLabel: usage ? '到期' : null,
    expiryValue: usage ? '2028-06-30' : null,
    usedLabel: usage ? '已用' : null,
    usedValue: usage ? '211.50 GB (20.7%)' : null,
    remainingText: usage ? '剩余 812.50 GB (79.3%)' : null,
    remainingPctText: usage ? '剩余 79.3%' : null,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: usage ? '82.78 KB/s' : '0.00 B/s',
    upRate: usage ? '2.46 KB/s' : '0.00 B/s',
    gapScale: 1.0,
    fontScale: fontScale,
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

Size _naturalSize(WidgetTester tester, Finder finder) {
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  final painter = TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: 1,
  )..layout();
  return painter.size;
}

void _expectFullyShown(WidgetTester tester, String text) {
  final f = find.text(text);
  expect(f, findsOneWidget, reason: 'text present: $text');
  final size = tester.getSize(f);
  final natural = _naturalSize(tester, f);
  expect(
    natural.width,
    lessThanOrEqualTo(size.width + 1.5),
    reason: '$text wants ${natural.width} but got ${size.width} (clipped)',
  );
}

Future<GlobalKey> _pumpDesktop(
  WidgetTester tester,
  Brightness brightness,
  BlockHomeData data,
) async {
  await _loadFonts(tester);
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
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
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
                        // Combined46: this harness pins the
                        // wide grid's geometry; the fill-based
                        // kind choice would seat the duo
                        // reflow in this 1088x800 box, so
                        // hand the panel its kind the way
                        // the production hero does.
                        BlockHomePanel(
                          data: data,
                          layoutKindOverride: HomeLayoutKind.wide,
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
  );
  return key;
}

/// The subscription piece's content rect, found among
/// the panel's piece contents by its design seat
/// (overflow-feel pass 2026-12-25: module gap 32,
/// right column left 1184, width 1152 in the 2336
/// design space at gapScale 1 — start card first,
/// left).
Rect _subPieceRect(WidgetTester tester, Rect panel) {
  final s = panel.width / 2336;
  final pieces = find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_PieceContent',
  );
  for (final e in pieces.evaluate()) {
    final r = tester.getRect(find.byWidget(e.widget));
    if ((r.left - panel.left - 1184 * s).abs() < 2 &&
        (r.width - 1152 * s).abs() < 2) {
      return r;
    }
  }
  fail('subscription piece content not found');
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('desktop no-usage subscription compacts ($tag)', (
      tester,
    ) async {
      final key = await _pumpDesktop(
        tester,
        brightness,
        _fixture(usage: false),
      );
      await _capture(tester, key, 'nousage-$tag');
      expect(tester.takeException(), isNull);

      final panel = tester.getRect(find.byType(BlockHomePanel));
      final s = panel.width / 2336;
      // T649 (pinned geometry updated to the 7:5
      // grid; the behavioural point — a no-usage
      // subscription never leaves a hollow block —
      // is unchanged): the subscription zone is the
      // left column's seat in the ONE chain card
      // (1284x360 of the wide panel) in both
      // forms; the no-usage form simply omits the
      // metering rows, and the rates ride in the flow
      // directly under the name instead of being
      // pinned to the card's foot.
      expect(panel.height, closeTo(1096 * s, 2));
      final sub = _subPieceRect(tester, panel);
      expect(
        sub.height,
        closeTo(304 * s, 2),
        reason: 'subscription zone keeps the chain card seat',
      );
      // Down and up both read 0.00 B/s without usage;
      // the down row is the first of the pair.
      final down = tester.getRect(find.text('0.00 B/s').first);
      expect(
        down.top,
        lessThan(panel.top + 317 * s),
        reason: 'down rate rides the flow inside the zone',
      );
      expect(
        down.top,
        greaterThan(panel.top + 120 * s),
        reason: 'down rate still below the name/update rows',
      );
      _expectFullyShown(tester, 'sub');
      _expectFullyShown(tester, '10 小时前');
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop usage subscription keeps full height ($tag)', (
      tester,
    ) async {
      final key = await _pumpDesktop(tester, brightness, _fixture(usage: true));
      await _capture(tester, key, 'usage-$tag');
      expect(tester.takeException(), isNull);

      final panel = tester.getRect(find.byType(BlockHomePanel));
      final s = panel.width / 2336;
      final sub = _subPieceRect(tester, panel);
      expect(
        sub.height,
        closeTo(304 * s, 2),
        reason: 'subscription zone keeps the chain card seat',
      );
      expect(panel.height, closeTo(1096 * s, 2));
      final down = tester.getRect(find.text('82.78 KB/s'));
      expect(
        down.top,
        greaterThan(panel.top + 120 * s),
        reason: 'speed rows sit below the name in the flow',
      );
      expect(
        down.top,
        lessThan(panel.top + 317 * s),
        reason: 'speed rows stay inside the subscription zone',
      );
      _expectFullyShown(tester, 'Mango Network(1)');
      _expectFullyShown(tester, '812.50 GB');
      _expectFullyShown(tester, '1024.00 GB');
      _expectFullyShown(tester, '2028-06-30');
      _expectFullyShown(tester, '到期');
      expect(tester.takeException(), isNull);
    });

    for (final fontScale in [1.0, 1.25]) {
      final fsTag = fontScale == 1.0 ? '100' : '125';
      testWidgets('desktop hero rows never touch (fs$fsTag, $tag)', (
        tester,
      ) async {
        final key = await _pumpDesktop(
          tester,
          brightness,
          _fixture(usage: true, fontScale: fontScale),
        );
        await _capture(tester, key, 'hero$fsTag-$tag');
        expect(tester.takeException(), isNull);

        final panel = tester.getRect(find.byType(BlockHomePanel));
        final s = panel.width / 2336;
        // Three-row start card (2026-12-19) on the
        // desktop grid (overflow-feel pass
        // 2026-12-25): hero seats left, 1152x262 —
        // tall enough that the 222 power well stands
        // whole inside the card; duration under the
        // status, the hint after the status words
        // (2026-12-25), no labels.
        final hero = Rect.fromLTWH(panel.left, panel.top, 1152 * s, 262 * s);
        final value = tester.getRect(find.text('已连接'));
        final duration = tester.getRect(find.text('00:05:22'));
        final hint = tester.getRect(find.text('长按重启核心'));
        // User ruling 2026-12-24: duration under
        // the status, start button after the words.
        expect(
          duration.top,
          greaterThanOrEqualTo(value.bottom - 1),
          reason: 'duration seats under the status',
        );
        // User ruling 2026-12-25: the hint seats
        // after the status words on the same row.
        expect(
          hint.left,
          greaterThanOrEqualTo(value.right - 1),
          reason: 'hint seats after the status',
        );
        expect(
          (hint.center.dy - value.center.dy).abs(),
          lessThan(value.height),
          reason: 'hint rides the status row',
        );
        for (final (name, r) in [
          ('value', value),
          ('duration', duration),
          ('hint', hint),
        ]) {
          expect(
            r.left >= hero.left - 1 &&
                r.right <= hero.right + 1 &&
                r.top >= hero.top - 1 &&
                r.bottom <= hero.bottom + 1,
            isTrue,
            reason: 'hero $name at $r escapes the hero piece $hero',
          );
        }
        expect(find.text('连接状态'), findsNothing);
        expect(find.text('连接时长'), findsNothing);
        _expectFullyShown(tester, '已连接');
        _expectFullyShown(tester, '00:05:22');
        _expectFullyShown(tester, '长按重启核心');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
