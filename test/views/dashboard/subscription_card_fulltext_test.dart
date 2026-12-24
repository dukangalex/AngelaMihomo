// Subscription card full-display stress (user ruling:
// display fully, never ellipsise or clip; long text
// shrinks elastically, then wraps). Long-locale header
// (updated label + ago), long name, usage, expiry and
// rates at phone and desktop width tiers. Generic
// sample data only.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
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
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

void _seedState() {
  globalState.appState = AppState(
    brightness: Brightness.dark,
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

ThemeData _theme() => ThemeData(
  fontFamily: 'NotoSansSC',
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

BlockHomeData _fixture() => BlockHomeData(
  statusLabel: '连接状态',
  statusValue: '已连接',
  statusLit: true,
  durationLabel: '连接时长',
  durationText: '01:02:03',
  powerHint: '长按重启核心',
  modeSegments: const ['规则', '全局', '直连'],
  modeIndex: 0,
  subscriptionLabel: 'Current subscription',
  subscriptionBadge: 'In use now',
  modeLabel: '规则',
  tunLabel: '虚拟网卡',
  tunCompactLabel: 'VPN',
  tunOn: true,
  sysProxyLabel: '系统代理',
  sysProxyOn: true,
  unlockLabel: '解锁检测',
  toolboxLabel: '工具箱',
  groupLabel: '节点选择',
  groupName: '出口优选',
  groupLocation: 'Example City',
  intranetLabel: '内网 IP',
  intranetValue: '192.16…',
  connectionsLabel: '活跃连接',
  connectionsValue: '12',
  todayTrafficLabel: '今日流量',
  todayTrafficValue: '1.20 GB',
  memoryLabel: '内存信息',
  memoryValue: '48.00 MB',
  nodeName: 'Example Node 01',
  nodeDelay: '128 ms',
  speedTestLabel: '当前节点',
  zodiacLabel: '主题',
  activeZodiac: 'sagittarius',
  onZodiacTap: (_) {},
  subscriptionName:
      'Example Premium Plan With A Very Long Subscription '
      'Name 2028 Edition Plus Extra',
  updatedLabel: 'Время обновления',
  updatedAgo: '12 months ago',
  remainingLabel: 'Remaining traffic',
  remainingValue: '8123.50 GB',
  totalLabel: 'Total quota',
  totalValue: '10240.00 GB',
  expiryLabel: 'Expires on',
  expiryValue: '2028-06-30 (128 days)',
  usedLabel: '已用',
  usedValue: '400.00 GB (40.0%)',
  remainingText: '剩余 8123.50 GB (79.3%)',
  remainingPctText: 'Remaining 79.3%',
  usageRemainingFraction: 0.793,
  downLabel: '下行速率',
  upLabel: '上行速率',
  downRate: '123.45 MB/s',
  upRate: '98.76 MB/s',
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

/// A text is fully shown when its paragraph did not
/// exceed its line cap and every laid-out line fits
/// the width the paragraph was given (a clipped line
/// is wider than its slot). Wrapped lines count as
/// shown; a single line wider than the slot does not.
void _expectFullyShown(WidgetTester tester, String text) {
  final finder = find.text(text);
  expect(finder, findsOneWidget, reason: 'text present: $text');
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(
    paragraph.didExceedMaxLines,
    isFalse,
    reason: '$text exceeded its line cap (clipped)',
  );
  final size = tester.getSize(finder);
  final widget = tester.widget<Text>(finder);
  final element = tester.element(finder);
  final effective = DefaultTextStyle.of(element).style.merge(widget.style);
  TextPainter measure({double? maxWidth, int? maxLines}) => TextPainter(
    text: TextSpan(text: widget.data, style: effective),
    textDirection: Directionality.of(element),
    textScaler: MediaQuery.textScalerOf(element),
    maxLines: maxLines,
  )..layout(maxWidth: maxWidth ?? double.infinity);
  if (widget.softWrap == false) {
    // A no-wrap line paints at its natural width and
    // clips whatever passes the slot.
    final natural = measure(maxLines: 1);
    expect(
      natural.width,
      lessThanOrEqualTo(size.width + 1.5),
      reason:
          '$text wants ${natural.width} but got '
          '${size.width} (clipped)',
    );
    return;
  }
  final painter = measure(maxWidth: size.width, maxLines: widget.maxLines);
  expect(
    painter.didExceedMaxLines,
    isFalse,
    reason: '$text exceeded its line cap (clipped)',
  );
  for (final line in painter.computeLineMetrics()) {
    expect(
      line.width,
      lessThanOrEqualTo(size.width + 1.5),
      reason:
          '$text line wants ${line.width} but got '
          '${size.width} (clipped)',
    );
  }
  expect(
    painter.height,
    lessThanOrEqualTo(size.height + 1.5),
    reason:
        '$text wrapped height ${painter.height} exceeds '
        'its seat ${size.height} (clipped)',
  );
}

const _cardTexts = [
  'Current subscription',
  'In use now',
  'Время обновления',
  '12 months ago',
  'Example Premium Plan With A Very Long Subscription '
      'Name 2028 Edition Plus Extra',
  'Remaining traffic',
  '8123.50 GB',
  'Total quota',
  '10240.00 GB',
  'Remaining 79.3%',
  'Expires on',
  '2028-06-30 (128 days)',
  '123.45 MB/s',
  '98.76 MB/s',
];

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  double textScale = 1,
  GlobalKey? goldenKey,
}) async {
  await _loadFonts(tester);
  _seedState();
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, 1200);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: RepaintBoundary(
                key: goldenKey,
                child: BlockHomePanel(data: _fixture()),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason: exception is FlutterError
        ? exception.diagnostics.map((d) => d.toStringDeep()).join('\n')
        : '$exception',
  );
}

void main() {
  for (final width in [320.0, 360.0, 411.0, 430.0]) {
    testWidgets('subscription card full text phone ${width.toInt()}', (
      tester,
    ) async {
      await _pump(tester, width: width);
      for (final text in _cardTexts) {
        _expectFullyShown(tester, text);
      }
    });
  }

  testWidgets('subscription card full text phone 360 textScale 1.15', (
    tester,
  ) async {
    await _pump(tester, width: 360, textScale: 1.15);
    for (final text in _cardTexts) {
      _expectFullyShown(tester, text);
    }
  });

  for (final width in [1280.0, 1920.0]) {
    testWidgets('subscription card full text desktop ${width.toInt()}', (
      tester,
    ) async {
      await _pump(tester, width: width);
      for (final text in _cardTexts) {
        _expectFullyShown(tester, text);
      }
    });
  }

  testWidgets(
    'subscription card full text golden phone 360',
    tags: ['golden'],
    (tester) async {
      final key = GlobalKey();
      await _pump(tester, width: 360, goldenKey: key);
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/subcard_fulltext_phone360.png'),
      );
    },
  );

  testWidgets(
    'subscription card full text golden desktop 1280',
    tags: ['golden'],
    (tester) async {
      final key = GlobalKey();
      await _pump(tester, width: 1280, goldenKey: key);
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/subcard_fulltext_desktop1280.png'),
      );
    },
  );
}
