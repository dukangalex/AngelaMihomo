// Pre-release audit (2026-12-24): every zodiac sign's date
// capsule, every locale, phone and desktop widths — the
// date must paint whole (shrink-to-fit), never clip.
// Found and fixed in this batch: Russian/Korean ranges
// clipped on phone widths.
// Combined24 (2026-12-23, user: 首页模块横向占屏比
// 稍加大): the home modules' share of the window
// grows a restrained step on every surface — scroll
// side padding 16 -> 12, phone module margin 12 -> 8,
// duo/trio margin 18 -> 12, wide design width
// 2242 -> 2336 at the same height, content cap
// 2400 -> 2464. These cases pin the resulting
// module-width ratios across phone and desktop
// widths (solver geometry, exact chrome accounts),
// the one-screen fit at the gap slider's extremes,
// and render the panel at phone and desktop widths
// with long names, the watermark seat and the
// bottom-bar reserve in frame (widget + golden).
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

ThemeData _theme() => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

const _longSubscription = 'Example Network International Premium Plan';
const _longNode = 'Example City · Premium Relay Node 01 · Optimized Route';
const _longGroup = 'Default Proxy · Automatic Selection Group';

BlockHomeData _data(String sign) {
  void noop() {}
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:59:47',
    powerHint: '长按重启核心',
    modeLabel: '运行模式',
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
    groupName: _longGroup,
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    intranetFootnote: '半隐显示',
    connectionsLabel: '活跃连接',
    connectionsValue: '20',
    connectionsFootnote: 'TCP 20 · UDP 0',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '2.56 GB',
    trafficFootnote: '↓1.72 GB ↑0.84 GB',
    memoryLabel: '内存信息',
    memoryValue: '64.23 MB',
    memoryFootnote: '核心占用',
    nodeName: _longNode,
    nodeDelay: '128 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: sign,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '当前使用',
    subscriptionName: _longSubscription,
    updatedLabel: '更新时间',
    updatedAgo: '12 小时前',
    remainingLabel: '剩余',
    remainingValue: '856.20 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-06-30',
    usedLabel: '已用',
    usedValue: '167.80 GB (16.4%)',
    remainingText: '剩余 856.20 GB (83.6%)',
    remainingPctText: '剩余 83.6%',
    usageRemainingFraction: 0.836,
    downLabel: '下行',
    upLabel: '上行',
    downRate: '2.75 KB/s',
    upRate: '2.88 KB/s',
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
    trendLabel: '今日流量趋势',
    trendValues: const [1, 3, 2, 5, 4, 6, 5, 8],
    trendEmptyLabel: '暂无数据',
    trendNowLabel: '21:30',
    onTrendTap: noop,
  );
}


void main() {
  const signs = [
    'aries','taurus','gemini','cancer','leo','virgo','libra','scorpio',
    'sagittarius','capricorn','aquarius','pisces',
  ];
  const locales = [
    Locale('zh','CN'), Locale('zh','TW'), Locale('en'), Locale('ja'),
    Locale('ko'), Locale('ru'), Locale('fa'),
  ];
  const frames = <(String, Size, double, bool)>[
    ('phone360', Size(360, 740), 84, false),
    ('phone390', Size(390, 844), 84, false),
    ('phone430', Size(430, 932), 84, false),
    ('desktop1280', Size(1280, 800), 90, true),
    ('desktop1920', Size(1920, 1080), 90, true),
  ];
  for (final (name, window, _, desktop) in frames) {
    for (final locale in locales) {
      testWidgets('zodiac date full display $name $locale', (tester) async {
        await _loadFonts(tester);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = window;
        addTearDown(tester.view.reset);
        final avail = math.min(window.width, dashboardMaxGridWidth) -
            2 * dashboardHorizontalPadding;
        final budget = desktop ? window.height - 230 : window.height - 180;
        final fit = solveBlockHomeFit(
          desktop: desktop,
          availWidth: avail,
          heightBudget: budget,
          userGapScale: 1.0,
          subHasUsage: true,
        );
        for (final sign in signs) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              theme: _theme(),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    dashboardHorizontalPadding, 16,
                    dashboardHorizontalPadding, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: fit.size.width * fit.scale,
                      height: fit.size.height * fit.scale,
                      child: BlockHomePanel(
                        data: _data(sign),
                        gapScaleOverride: fit.gapScale,
                        layoutKindOverride: fit.kind,
                        densityOverride: fit.density,
                        extraHeightOverride: fit.extraHeight,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          final exc = tester.takeException();
          expect(exc, isNull, reason: '$name $locale $sign exception: $exc');
          final capsule = find.byKey(const Key('t649-zodiac-capsule'));
          expect(capsule, findsOneWidget, reason: '$name $locale $sign capsule');
          final expected = zodiacDateRangeLabel(sign, locale)
              .replaceAll(' - ', ' \u2013 ');
          final textFinder = find.descendant(
            of: capsule, matching: find.text(expected));
          expect(textFinder, findsOneWidget,
              reason: '$name $locale $sign capsule text "$expected"');
          final paragraph =
              tester.renderObject<RenderParagraph>(textFinder);
          expect(paragraph.didExceedMaxLines, isFalse,
              reason: '$name $locale $sign date exceeded lines');
          final size = tester.getSize(textFinder);
          final widget = tester.widget<Text>(textFinder);
          final element = tester.element(textFinder);
          final effective =
              DefaultTextStyle.of(element).style.merge(widget.style);
          final painter = TextPainter(
            text: TextSpan(text: widget.data, style: effective),
            textDirection: Directionality.of(element),
            textScaler: MediaQuery.textScalerOf(element),
            maxLines: 1,
          )..layout();
          expect(painter.width, lessThanOrEqualTo(size.width + 1.5),
              reason: '$name $locale $sign date clipped: '
                  'natural ${painter.width} > slot ${size.width}');
          final capsuleRect = tester.getRect(capsule);
          final panelRect = tester.getRect(find.byType(BlockHomePanel));
          expect(capsuleRect.right, lessThanOrEqualTo(panelRect.right + 1),
              reason: '$name $locale $sign capsule escapes panel');
        }
      });
    }
  }
}
