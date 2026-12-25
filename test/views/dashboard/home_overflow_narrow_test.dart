// Narrow-screen home overflow regression (2026-12-24
// device report): at a 360dp width with an enlarged
// system font the eyebrow title + PRE badge ran under
// the Tailscale header switch, and the today-traffic
// stat card clipped its value and its down/up footnote
// (the 12.5 micro-label floor left the footnote no
// shrink room and the _net FittedBox, width-constrained
// by the seat, never scaled the clipped line down).
// Generic long readings only — no device values.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  });
}

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: const Size(360, 800),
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
  globalState.isPre = true;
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
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '55',
    todayTrafficLabel: '今日流量',
    // Generic long readings: wider than the phone
    // stat seat at 360dp under a 1.3 text scaler.
    todayTrafficValue: '123.45 GB',
    trafficFootnote: '↓98.76 GB ↑54.32 GB',
    memoryLabel: '内存信息',
    memoryValue: '40.30 MB',
    nodeName: 'US example-01',
    nodeDelay: '239 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '星座主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: 'Example Network',
    updatedLabel: '更新时间',
    updatedAgo: '7 小时前',
    remainingLabel: '剩余',
    remainingValue: '812.50 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '211.50 GB (20.7%)',
    remainingText: '剩余 812.50 GB (79.3%)',
    remainingPctText: '剩余 79.3%',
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

/// A text is fully shown when its glyphs fit the box it
/// was laid out in (local space, so the _net scale-down
/// transform does not count as a clip): a non-wrapping
/// line must not want more width than it got, a wrapping
/// line must fit its allowed lines inside its height.
void _expectFullyShown(WidgetTester tester, String text) {
  final finder = find.text(text);
  expect(finder, findsOneWidget, reason: 'text present: $text');
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  final size = tester.getSize(finder);
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  final painter = TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: widget.maxLines,
  );
  if (widget.softWrap ?? true) {
    painter.layout(maxWidth: size.width);
    expect(
      painter.didExceedMaxLines,
      isFalse,
      reason: '$text exceeds its ${widget.maxLines} lines (clipped)',
    );
    expect(
      painter.height,
      lessThanOrEqualTo(size.height + 1.5),
      reason: '$text wants height ${painter.height}, got ${size.height}',
    );
  } else {
    painter.layout();
    expect(
      painter.width,
      lessThanOrEqualTo(size.width + 1.5),
      reason: '$text wants ${painter.width} but got ${size.width} (clipped)',
    );
  }
}

Rect _tapRectFor(WidgetTester tester, String label) {
  final centre = tester.getCenter(find.text(label).first);
  Rect? best;
  for (final e in find.byType(GestureDetector).evaluate()) {
    final rect = tester.getRect(find.byWidget(e.widget));
    if (rect.contains(centre) && rect.width > 60) {
      if (best == null || rect.width < best.width) best = rect;
    }
  }
  expect(best, isNotNull, reason: 'no tap overlay contains "$label"');
  return best!;
}

void main() {
  // Six small cards equal size (user ruling
  // 2026-12-24): one outer size and one internal
  // rhythm across both rows, tool cards included.
  for (final size in const [Size(360, 800), Size(390, 844)]) {
    testWidgets('six small cards equal size at $size', (tester) async {
      await _loadFonts(tester);
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState();
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(),
            locale: const Locale.fromSubtags(
              languageCode: 'zh',
              countryCode: 'CN',
            ),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: dashboardHorizontalPadding,
                  ),
                  child: BlockHomePanel(data: _fixture()),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      const labels = ['今日流量', '活跃连接', '内存信息', '内网 IP', '解锁检测', '工具箱'];
      final rects = [for (final l in labels) _tapRectFor(tester, l)];
      for (final r in rects) {
        expect((r.width - rects.first.width).abs(), lessThan(0.6));
        expect((r.height - rects.first.height).abs(), lessThan(0.6));
      }
      // Title tops align within each row (internal
      // rhythm, not just the outer box).
      final titleTops = [
        for (final l in labels) tester.getRect(find.text(l).first).top,
      ];
      for (var row = 0; row < 2; row++) {
        final base = titleTops[row * 3];
        for (var i = 1; i < 3; i++) {
          expect(
            (titleTops[row * 3 + i] - base).abs(),
            lessThan(1.0),
            reason: '${labels[row * 3 + i]} title off the row line',
          );
        }
      }
    });
  }

  testWidgets('stat card value and footnote fully shown at 360dp, scaler 1.3', (
    tester,
  ) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(),
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData.fromView(
                tester.view,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: dashboardHorizontalPadding,
                  ),
                  child: BlockHomePanel(data: _fixture()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    _expectFullyShown(tester, '123.45 GB');
    _expectFullyShown(tester, '↓98.76 GB ↑54.32 GB');

    // Both lines stay inside the 360dp field and the
    // footnote never paints over the value.
    final valueRect = tester.getRect(find.text('123.45 GB'));
    final footnoteRect = tester.getRect(find.text('↓98.76 GB ↑54.32 GB'));
    for (final rect in [valueRect, footnoteRect]) {
      expect(rect.left, greaterThanOrEqualTo(-0.5));
      expect(rect.right, lessThanOrEqualTo(360.5));
    }
    expect(
      footnoteRect.top,
      greaterThanOrEqualTo(valueRect.bottom - 1),
      reason: 'footnote overlaps the value',
    );
  });

  testWidgets('eyebrow title, PRE and Tailscale switch do not overlap '
      'at 360dp, scaler 1.3', (tester) async {
    await _loadFonts(tester);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    _seedState();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(),
          locale: const Locale.fromSubtags(
            languageCode: 'zh',
            countryCode: 'CN',
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData.fromView(
              tester.view,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: CommonScaffold(
              title: 'Angela Mihomo',
              titleWidget: const DashboardTitlePlate(
                title: 'Angela Mihomo',
                isPre: true,
              ),
              actions: [
                TailscaleHomeSwitch(onOpen: () {}),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz),
                ),
              ],
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    // Function preserved: the switch and its phase
    // word are still there and reachable.
    expect(find.byType(Switch), findsOneWidget);
    expect(find.text('未开启'), findsOneWidget);
    expect(find.text('Angela Mihomo'), findsOneWidget);

    final titleRect = tester.getRect(find.text('Angela Mihomo'));
    final tailscaleRect = tester.getRect(find.byType(TailscaleHomeSwitch));
    expect(
      titleRect.right,
      lessThanOrEqualTo(tailscaleRect.left + 0.5),
      reason: 'title runs under the Tailscale switch',
    );
    expect(titleRect.left, greaterThanOrEqualTo(-0.5));
    expect(tailscaleRect.right, lessThanOrEqualTo(360.5));

    // The PRE badge may hide on the narrow slot, but
    // when shown it must clear the switch too.
    final pre = find.text('PRE');
    if (pre.evaluate().isNotEmpty) {
      final preRect = tester.getRect(pre);
      expect(preRect.left, greaterThanOrEqualTo(titleRect.right - 0.5));
      expect(
        preRect.right,
        lessThanOrEqualTo(tailscaleRect.left + 0.5),
        reason: 'PRE badge runs under the Tailscale switch',
      );
    }
  });
}
