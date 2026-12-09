// T563/T564 bench.
//
// T563 (user ruling 2026-12-06): the home's pieces
// carry the user's numbered reading order — 1 status,
// 2 mode, 3 VPN, 4 system proxy, 5 subscription,
// 6 node selection, 7 current node, 8 traffic,
// 9 connections, 10 memory, 11 intranet, 12 unlock,
// 13 toolbox, 14 zodiac — on every layout kind: the
// phone stack reads top-to-bottom, left-to-right;
// the duo/trio/wide reflows read column by column.
// This bench seats each kind at its design size,
// locates every piece by its label, and asserts the
// pairwise reading order of the full sequence, in
// both brightnesses, with captures for the visual
// audit.
//
// T565 (user ruling 2026-12-07): ONE deliberate
// exception to the strict sequence — on the stack,
// duo and trio the system proxy (4) and the node
// selection (6) form a side-by-side pair row above
// the subscription, so those kinds read 4, 6 before
// 5. The wide reflow keeps its columns (and with
// them the strict 4, 5, 6). The pair assertions
// themselves (one shared row, long names whole)
// live in t565_test.dart.
//
// T564 (user ruling 2026-12-06): the watermark's
// name + date text shares the figure's presence —
// the same opacity and the same blur, painted at
// full-strength ink — so the words no longer strike
// through content the trio overlays. The acceptance
// sample is the proxies-page scene: the trio seated
// over group cards, in both brightnesses.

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

final _outDir =
    '${Directory.current.path}/../../goals/angelamihomo-bettbox-mihomo/'
    'hidden_files/t563-t564';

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

BlockHomeData _fixture() {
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
    usedRatio: 0.066,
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

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// One layout kind at its design size: the surface
/// the bench seats, and the column split lines (in
/// design x) that define its reading order.
class _KindBench {
  final HomeLayoutKind kind;
  final Size design;
  final List<double> columnSplits;

  /// T605: the band split lines (design y) of the
  /// multi-band kinds — the sealed composition reads
  /// band by band (hub band before chain band is a
  /// column fact on trio, a band fact on duo/wide).
  final List<double> bandSplits;
  final String tunLabel;

  const _KindBench(
    this.kind,
    this.design,
    this.columnSplits,
    this.tunLabel, {
    this.bandSplits = const [],
  });
}

// T605 batch 5 (pinned geometry updated to the
// sealed v6 composition; the numbered reading
// order itself is unchanged): the stack stands
// 858, the duo 620 (bands at 292/412), the trio
// 331, the wide panel 1057 (band at 716). The T565
// pair exception is gone — the group row now sits
// inside the subscription chain card, after the
// subscription, on every kind.
const _benches = <_KindBench>[
  _KindBench(HomeLayoutKind.stack, Size(411, 858), [], 'VPN'),
  _KindBench(
    HomeLayoutKind.duo,
    Size(764, 620),
    [382],
    'VPN',
    bandSplits: [298, 418],
  ),
  _KindBench(HomeLayoutKind.trio, Size(1156, 331), [389, 767], 'VPN'),
  _KindBench(
    HomeLayoutKind.wide,
    Size(2242, 1057),
    [741, 1482],
    '虚拟网卡',
    bandSplits: [736],
  ),
];

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final bench in _benches) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'T563 reading order ${bench.kind.name} (${brightness.name})',
        (tester) async {
          await _loadFonts(tester);
          await AppLocalizations.load(
            const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          );
          _seedState(brightness);
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = Size(
            bench.design.width + 32,
            bench.design.height + 32,
          );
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
                    body: Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: bench.design.width,
                        child: BlockHomePanel(
                          data: _fixture(),
                          gapScaleOverride: 1.0,
                          layoutKindOverride: bench.kind,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
          await _capture(
            tester,
            key,
            't563-${bench.kind.name}-${brightness.name}',
          );

          // The panel stands at its design height
          // (scale 1 at the design width).
          final panel = tester.getRect(find.byType(BlockHomePanel));
          expect(panel.width, closeTo(bench.design.width, 1.5));
          expect(panel.height, closeTo(bench.design.height, 1.5));

          // The user's numbered sequence, located by
          // each piece's own label. T605: the chain
          // order (subscription, then selection) holds
          // on every kind — the T565 pair exception is
          // abolished with the pair row itself.
          final labels = <String>[
            '连接状态',
            '规则',
            bench.tunLabel,
            '系统代理',
            'Kitty Network(1)',
            '节点选择',
            '当前节点',
            '今日流量',
            '活跃连接',
            '内存信息',
            '内网 IP',
            '解锁检测',
            '工具箱',
            '星座主题',
          ];
          final rects = <String, Rect>{};
          for (final label in labels) {
            final f = find.text(label);
            expect(f, findsOneWidget, reason: 'label present: $label');
            rects[label] = tester.getRect(f);
          }
          int columnOf(Rect r, String label) {
            // The zodiac closes the page on every
            // reflow: the duo/wide strip spans columns,
            // and even the trio's column seat is the
            // page's last piece — it reads after every
            // column by rule.
            if (bench.kind != HomeLayoutKind.stack && label == '星座主题') {
              return bench.columnSplits.length + 1;
            }
            var col = 0;
            for (final split in bench.columnSplits) {
              if (r.center.dx - panel.left > split) col++;
            }
            return col;
          }

          int bandOf(Rect r) {
            var band = 0;
            for (final split in bench.bandSplits) {
              if (r.center.dy - panel.top > split) band++;
            }
            return band;
          }

          bool before(String aLabel, String bLabel) {
            final a = rects[aLabel]!;
            final b = rects[bLabel]!;
            // T605: bands read before columns on the
            // multi-band kinds (the duo's meter band
            // sits under BOTH first-band columns).
            final ba = bandOf(a);
            final bb = bandOf(b);
            if (ba != bb) return ba < bb;
            final ca = columnOf(a, aLabel);
            final cb = columnOf(b, bLabel);
            if (ca != cb) return ca < cb;
            // Same column: labels whose vertical ranges
            // overlap share a row band and read left to
            // right (their seats inside the row can sit
            // at different heights — the desktop VPN
            // label rides above the mode label's seat);
            // the rest read top down.
            if (a.top < b.bottom && b.top < a.bottom) return a.left < b.left;
            return a.top < b.top;
          }

          for (var i = 0; i + 1 < labels.length; i++) {
            expect(
              before(labels[i], labels[i + 1]),
              isTrue,
              reason:
                  '${bench.kind.name}: ${i + 1} ${labels[i]} must read '
                  'before ${i + 2} ${labels[i + 1]} '
                  '(${rects[labels[i]]} vs ${rects[labels[i + 1]]})',
            );
          }
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets('T564 watermark text shares the figure presence '
        '(${brightness.name})', (tester) async {
      await _loadFonts(tester);
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(411, 760);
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
                    // The proxies-page acceptance scene:
                    // group cards under the trio's seat.
                    Column(
                      children: [
                        for (final name in [
                          '默认代理',
                          'GitHub',
                          'YouTube',
                          'Google',
                        ])
                          Container(
                            margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                            height: 150,
                            decoration: BoxDecoration(
                              color: brightness == Brightness.dark
                                  ? const Color(0xFF2A3350)
                                  : const Color(0xFFE4E9F5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                '$name  13 个节点',
                                style: TextStyle(
                                  color: brightness == Brightness.dark
                                      ? const Color(0xFFE8ECF6)
                                      : const Color(0xFF232A3D),
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const Positioned(
                      left: kWatermarkSideMargin,
                      bottom: 96,
                      child: ZodiacWatermarkTrio(themeId: 'sagittarius'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 't564-proxies-${brightness.name}');

      final trio = find.byType(ZodiacWatermarkTrio);
      expect(trio, findsOneWidget);
      // Two blurs in the trio: the figure's and the
      // text's, both at the shared sigma.
      final filters = find.descendant(
        of: trio,
        matching: find.byType(ImageFiltered),
      );
      expect(filters, findsNWidgets(2));
      final figureFilter = tester.widget<ImageFiltered>(
        find.descendant(
          of: find.byType(ZodiacGuardianFigure),
          matching: find.byType(ImageFiltered),
        ),
      );
      final signText = find.descendant(of: trio, matching: find.text('射手座'));
      expect(signText, findsOneWidget);
      final textFilter = tester.widget<ImageFiltered>(
        find.ancestor(of: signText, matching: find.byType(ImageFiltered)),
      );
      expect(
        textFilter.imageFilter,
        figureFilter.imageFilter,
        reason: 'text and figure pass through the same blur',
      );
      // Two presences in the trio, one value: the
      // figure's opacity and the text's are the shared
      // per-brightness constant.
      final expected = watermarkPresenceOpacity(brightness);
      final figureOpacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(ZodiacGuardianFigure),
          matching: find.byType(Opacity),
        ),
      );
      expect(figureOpacity.opacity, closeTo(expected, 1e-9));
      final textOpacity = tester.widget<Opacity>(
        find.ancestor(of: signText, matching: find.byType(Opacity)),
      );
      expect(
        textOpacity.opacity,
        closeTo(expected, 1e-9),
        reason: 'the words sit at the figure\u2019s presence, not above it',
      );
      // The words are painted at full-strength ink:
      // the softening comes from the shared presence,
      // never from a per-element alpha again.
      final signWidget = tester.widget<Text>(signText);
      final scheme = Theme.of(tester.element(signText)).colorScheme;
      expect(signWidget.style?.color, scheme.onSurface);
      // The spec stands: figure ink a quarter of the
      // screen wide, figure over text, lower left.
      final figureRect = tester.getRect(find.byType(ZodiacGuardianFigure));
      expect(figureRect.width, closeTo(411 / 4, 1.5));
      expect(figureRect.left, closeTo(kWatermarkSideMargin, 1.5));
      expect(
        tester.getRect(signText).top,
        greaterThan(figureRect.bottom),
        reason: 'figure over text',
      );
      expect(tester.takeException(), isNull);
    });
  }
}
