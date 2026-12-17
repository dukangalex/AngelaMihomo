// T605 (batch 5) bench for the v6 homepage:
// (1) the sealed sample numbers live in exactly one token
// family (HomeRadius / HomeBodyMetrics / HomePanelShadow);
// (2) bench screenshots of the panel at phone and desktop
// sizes, dark + light, with worst-case data values — PNGs
// land in <systemTemp>/t605_home_layout/ for comparison
// against the t600-samples-v6 frames; captures wear the
// t600-glaze pairing (dark = aquarius 青花, light =
// gemini 雨过天青) and the theme-card title 「主题」
// (shortened by the T607 ruling, 2026-12-09);
// (3) the panel renders without overflow at both sizes;
// (4) T605 batch 5 (Worker B2): the five-cluster
// composition — the theme card's selected disc stays
// inside the card in all twelve positions (phone arc +
// desktop wheel, containment by construction), and the
// subscription name ladder shows the full string at
// every stress tier (no ellipsis, no clip).

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t605_home_layout';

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

ThemeData _theme(Brightness brightness, [String themeId = 'scorpio']) =>
    ThemeData(
      fontFamily: 'NotoSansSC',
      fontFamilyFallback: const ['NotoSansSymbols'],
      brightness: brightness,
      extensions: [
        ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
        StarRailTokens.forBrightness(brightness),
      ],
    );

// Bench-capture glaze pairing (t600-glaze sealed frames):
// dark frames wear aquarius · 青花苏麻离青 (the identity
// glaze), light frames wear gemini · 雨过天青.
String _benchGlaze(Brightness brightness) =>
    brightness == Brightness.dark ? 'aquarius' : 'gemini';

const _pathologicalName = '星辰云SuperPremium至尊专线机场（HK·SG·JP·US全节点解锁旗舰）';
const _chineseName = '星辰云·至尊专线机场（全节点解锁）';
const _latinName = 'SuperPremium-Cloud-HK-SG-JP-US-Line';

BlockHomeData _worstCase({
  String subscriptionName = 'sub',
  String activeZodiac = 'scorpio',
  String zodiacLabel = '主题',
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
    nodeName: 'US example-02',
    nodeDelay: '177 ms',
    speedTestLabel: '测速',
    zodiacLabel: zodiacLabel,
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: '当前订阅',
    subscriptionBadge: '使用中',
    subscriptionName: subscriptionName,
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
}) async {
  await _loadFonts(tester);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(size.width * 2, size.height * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: _theme(brightness, themeId),
      home: Scaffold(
        body: RepaintBoundary(
          key: key ?? GlobalKey(),
          child: BlockHomePanel(data: data),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  test('T605 tokens carry the sealed v6 sample numbers', () {
    // 2026-12-16 （厚实、圆润、悬浮）: radii stepped
    // up one rung from the sealed sample numbers.
    expect(HomeRadius.panelLarge, 44);
    expect(HomeRadius.innerLarge, 33);
    expect(HomeRadius.blockLarge, 42);
    expect(HomeRadius.seamLarge, 19);
    expect(HomeRadius.panelPhone, 44);
    expect(HomeRadius.innerPhone, 29);
    expect(HomeRadius.blockPhone, 36);
    expect(HomeRadius.seamPhone, 17);
    expect(HomeRadius.segmented, 999);
    expect(HomeBodyMetrics.switchWidthLarge, 58);
    expect(HomeBodyMetrics.switchHeightLarge, 34);
    expect(HomeBodyMetrics.switchKnobLarge, 28);
    expect(HomeBodyMetrics.switchWidthPhone, 44);
    expect(HomeBodyMetrics.switchHeightPhone, 26);
    expect(HomeBodyMetrics.switchKnobPhone, 20);
    // The switch knob is height - 6 of padding at both tiers.
    expect(
      HomeBodyMetrics.switchHeightPhone - HomeBodyMetrics.switchKnobPhone,
      6,
    );
    expect(
      HomeBodyMetrics.switchHeightLarge - HomeBodyMetrics.switchKnobLarge,
      6,
    );
    expect(HomeBodyMetrics.powerWellLarge, 132);
    expect(HomeBodyMetrics.powerWellPhone, 84);
    expect(HomeBodyMetrics.roundButtonPhoneNode, 34);
    // 2026-12-15: helm enlarged, inset from card edge.
    expect(HomeBodyMetrics.roundButtonPhoneRefresh, 44);
    expect(HomeBodyMetrics.toolButtonPhone, 36);
    expect(HomeBodyMetrics.toolRowMinHeight, 44);
    expect(HomeBodyMetrics.meterBarLarge, 9);
    expect(HomeBodyMetrics.meterBarPhone, 8);
    expect(HomeBodyMetrics.panelPaddingLarge, 28);
    expect(HomePanelShadow.dark.single.offset, const Offset(0, 18));
    expect(HomePanelShadow.dark.single.blurRadius, 38);
    expect(HomePanelShadow.light.single.blurRadius, 36);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    for (final (kind, size) in <(String, Size)>[
      ('phone', const Size(411, 914)),
      ('desktop', const Size(1280, 900)),
    ]) {
      testWidgets('T605 bench: $kind composition ($tag), worst-case data', (
        tester,
      ) async {
        final key = GlobalKey();
        final glaze = _benchGlaze(brightness);
        await _pumpPanel(
          tester,
          size: size,
          brightness: brightness,
          data: _worstCase(activeZodiac: glaze, zodiacLabel: '主题'),
          key: key,
          themeId: glaze,
        );
        expect(tester.takeException(), isNull);
        await _capture(tester, key, 't605-$kind-$tag');
        expect(File('$_outDir/t605-$kind-$tag.png').existsSync(), isTrue);
      });
    }
  }

  // The stress frames: the pathological 41-char name on
  // phone + desktop (dark), same worst-case data.
  for (final (kind, size) in <(String, Size)>[
    ('phone', const Size(411, 914)),
    ('desktop', const Size(1280, 900)),
  ]) {
    testWidgets('T605 stress: $kind, pathological subscription name', (
      tester,
    ) async {
      final key = GlobalKey();
      final glaze = _benchGlaze(Brightness.dark);
      await _pumpPanel(
        tester,
        size: size,
        brightness: Brightness.dark,
        data: _worstCase(
          subscriptionName: _pathologicalName,
          activeZodiac: glaze,
          zodiacLabel: '主题',
        ),
        key: key,
        themeId: glaze,
      );
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 't605-$kind-stress');
      expect(File('$_outDir/t605-$kind-stress.png').existsSync(), isTrue);
    });
  }

  // Item 4: the name ladder — all three stress names
  // render in full on phone and desktop: the name's
  // Text carries the whole string, never ellipsises,
  // and the wrap the ladder picked is allowed.
  for (final name in [_chineseName, _latinName, _pathologicalName]) {
    for (final (kind, size) in <(String, Size)>[
      ('phone', const Size(411, 914)),
      ('desktop', const Size(1280, 900)),
    ]) {
      testWidgets('T605 name ladder: $kind, "$name"', (tester) async {
        await _pumpPanel(
          tester,
          size: size,
          brightness: Brightness.dark,
          data: _worstCase(subscriptionName: name),
        );
        expect(tester.takeException(), isNull);
        final finder = find.byWidgetPredicate(
          (w) => w is Text && w.data == name,
        );
        expect(finder, findsOneWidget);
        final widget = tester.widget<Text>(finder);
        expect(widget.overflow, isNot(TextOverflow.ellipsis));
        expect(widget.maxLines, isNotNull);
        expect(widget.maxLines!, greaterThanOrEqualTo(1));
        if (name == _pathologicalName) {
          expect(
            widget.maxLines,
            greaterThanOrEqualTo(2),
            reason: 'the pathological name must be allowed to wrap',
          );
        }
        // Exactly one 'in use' badge on the card (item 6).
        expect(find.text('使用中'), findsOneWidget);
      });
    }
  }

  // Item 2: containment by construction — for every
  // one of the twelve selected positions, the selected
  // disc's rect lies within the theme card's rect, on
  // the phone arc and the desktop wheel.
  const signIds = [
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
  for (final (kind, size) in <(String, Size)>[
    ('phone', const Size(411, 914)),
    ('desktop', const Size(1280, 900)),
  ]) {
    testWidgets('T605 zodiac containment: $kind, all 12 positions', (
      tester,
    ) async {
      for (final sign in signIds) {
        await _pumpPanel(
          tester,
          size: size,
          brightness: Brightness.dark,
          data: _worstCase(activeZodiac: sign),
        );
        expect(tester.takeException(), isNull, reason: 'pump for $sign');
        final card = tester.getRect(find.byKey(const Key('t605-zodiac-card')));
        final disc = tester.getRect(
          find.byKey(ValueKey('t605-zodiac-disc-$sign')),
        );
        expect(
          disc.left >= card.left - 0.5 &&
              disc.right <= card.right + 0.5 &&
              disc.top >= card.top - 0.5 &&
              disc.bottom <= card.bottom + 0.5,
          isTrue,
          reason: '$sign disc $disc escapes the theme card $card ($kind)',
        );
      }
    });
  }

  // Item 3: the worst-case footnotes render inside
  // their tiles without overflow.
  testWidgets('T605 tile footnotes: worst case stays in its tile', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      size: const Size(411, 914),
      brightness: Brightness.dark,
      data: _worstCase(),
    );
    expect(tester.takeException(), isNull);
    for (final text in [
      '↓999.99 ↑999.99',
      'TCP 999 · UDP 999',
      '核心进程占用',
      'HomeWiFi-5G',
      '999',
      '1024.00 MB',
      '192.16…',
    ]) {
      expect(find.text(text), findsOneWidget, reason: 'tile text: $text');
    }
    // '1024.00 GB' is both today's traffic and the
    // subscription total — two legitimate seats.
    expect(find.text('1024.00 GB'), findsNWidgets(2));
  });
  // 2026-12-16: the power key and the duration
  // column never overlap, small screens included —
  // the key's rect stays clear of the duration
  // label and figure, and nothing overflows.
  for (final size in [
    const Size(411, 914),
    const Size(360, 640),
    const Size(320, 568),
  ]) {
    testWidgets('hero key clear of duration at $size', (tester) async {
      await _pumpPanel(
        tester,
        size: size,
        brightness: Brightness.dark,
        data: _worstCase(),
      );
      expect(tester.takeException(), isNull);
      final well = tester.getRect(find.byType(PowerButtonWell));
      final label = tester.getRect(find.text('连接时长'));
      final figure = tester.getRect(find.text('02:17:23'));
      expect(
        well.overlaps(label),
        isFalse,
        reason: 'well $well vs label $label',
      );
      expect(
        well.overlaps(figure),
        isFalse,
        reason: 'well $well vs figure $figure',
      );
      expect(figure.right, lessThanOrEqualTo(size.width));
    });
  }
}
