// T565 bench (user rulings 2026-12-07).
//
// The pair: the system proxy (4) and the node
// selection (6) shortened into ONE side-by-side row
// at the system proxy's seat, above the subscription
// — the stack reads 4, 6 before 5 (the order itself
// is asserted in t563_t564_test.dart; here the pair's
// geometry, the story gap under the subscription,
// and the long-name rule). The two redrawn buttons:
// the subscription's refresh button is a ship's helm
// wheel that TURNS while an update runs (on the T561
// held signal), and the node line's speed-test button
// is a set of concentric circles whose radar pulse
// carries the testing state. Captures land in
// hidden_files/t565/ for the visual audit: every
// kind in both brightnesses, the user's phone surface
// whole, and zoomed crops of the pair and both
// buttons (idle and working frames).

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir =
    '${Directory.current.path}/../../goals/angelamihomo-bettbox-mihomo/'
    'hidden_files/t565';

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

class _Taps {
  int wheel = 0;
}

BlockHomeData _fixture({
  _Taps? taps,
  bool wheelUpdating = false,
  bool nodeTesting = false,
  String groupLocation = 'Boulder (Downtown)',
}) {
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
    groupLocation: groupLocation,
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
    nodeTesting: nodeTesting,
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
    wheelUpdating: wheelUpdating,
    wheelEnabled: true,
    onWheelTap: () => taps?.wheel++,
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

/// A zoomed crop out of the boundary's image: the
/// boundary seats the panel at the design origin, so
/// [designRect] is in panel design units.
Future<void> _captureCrop(
  WidgetTester tester,
  GlobalKey key,
  Rect designRect,
  String name, {
  double zoom = 3,
}) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImageRect(
      image,
      designRect,
      Rect.fromLTWH(0, 0, designRect.width * zoom, designRect.height * zoom),
      Paint()..filterQuality = FilterQuality.high,
    );
    final pic = recorder.endRecording();
    final out = await pic.toImage(
      (designRect.width * zoom).round(),
      (designRect.height * zoom).round(),
    );
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

/// The stack bench app: one fixed tree shape, so a
/// test can re-pump it with new data and keep widget
/// state (the held signals) alive across the change.
Widget _stackApp(Brightness brightness, BlockHomeData data, GlobalKey key) {
  return ProviderScope(
    child: MaterialApp(
      theme: _theme(brightness),
      locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 411,
              height: 730,
              child: BlockHomePanel(
                data: data,
                gapScaleOverride: 1.0,
                layoutKindOverride: HomeLayoutKind.stack,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Seats the stack panel at its exact design size
/// with the repaint boundary ON the panel, so image
/// coordinates are design coordinates.
Future<GlobalKey> _seatStack(
  WidgetTester tester,
  Brightness brightness,
  BlockHomeData data,
) async {
  await _loadFonts(tester);
  await AppLocalizations.load(
    const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
  );
  _seedState(brightness);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(411, 730);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  await tester.pumpWidget(_stackApp(brightness, data, key));
  await tester.pump();
  return key;
}

Finder _helmPaint() => find.byWidgetPredicate(
  (w) =>
      w is CustomPaint &&
      w.painter?.runtimeType.toString() == '_HelmWheelPainter',
);

Finder _speedPaint() => find.byWidgetPredicate(
  (w) =>
      w is CustomPaint &&
      w.painter?.runtimeType.toString() == '_SpeedButtonPainter',
);

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('T605 chain row geometry ($tag)', (tester) async {
      await _seatStack(tester, brightness, _fixture());
      expect(tester.takeException(), isNull);

      final sys = tester.getRect(find.text('系统代理'));
      var band = tester.getRect(find.text('节点选择'));
      for (final line in ['默认代理', 'Boulder (Downtown)']) {
        band = band.expandToInclude(tester.getRect(find.text(line)));
      }
      // T605: the T565 pair row is retired — the
      // system proxy rides in the status hub's
      // control cabin (above the subscription), and
      // the selection row sits inside the
      // subscription chain card, UNDER the
      // subscription zone. The bands no longer share
      // a row; they are strictly ordered.
      expect(
        sys.top < band.bottom && band.top < sys.bottom,
        isFalse,
        reason: 'cabin and chain no longer share a row band',
      );
      final subName = tester.getRect(find.text('Kitty Network(1)'));
      expect(
        sys.bottom,
        lessThanOrEqualTo(subName.top),
        reason: 'the cabin seats above the subscription',
      );
      expect(
        subName.top,
        lessThan(band.top),
        reason: 'the subscription reads before its chain row',
      );
      // The current-node strip hangs directly under
      // the selection row (hairline neighbours inside
      // the one card), and the rates stay inside the
      // subscription zone above it.
      final rates = tester.getRect(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data?.contains('2.46 KB/s') ?? false),
        ),
      );
      final node = tester.getRect(find.text('当前节点'));
      expect(node.top, greaterThan(band.bottom));
      expect(
        node.top - band.bottom,
        lessThan(40),
        reason: 'the node strip hangs directly under the selection row',
      );
      expect(
        rates.bottom,
        lessThanOrEqualTo(node.top),
        reason: 'the rates stay inside the subscription zone',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('T565 long node name stays whole ($tag)', (tester) async {
      const longName = 'Boulder (Downtown) · 第三十六号超长节点名称示例';
      await _seatStack(
        tester,
        brightness,
        _fixture(groupLocation: longName),
      );
      expect(tester.takeException(), isNull);
      final f = find.text(longName);
      expect(f, findsOneWidget, reason: 'the long name is present whole');
      final rect = tester.getRect(f);
      // T605: the name is the chain card's group-row
      // location (design 18..393 x, 425..477 y) —
      // shrink-fitted inside its bounded seat, never
      // clipped by the piece or the panel.
      expect(rect.left, greaterThanOrEqualTo(18));
      expect(rect.right, lessThanOrEqualTo(393 + 0.5));
      expect(rect.top, greaterThanOrEqualTo(425));
      expect(rect.bottom, lessThanOrEqualTo(477 + 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('T565 helm wheel ($tag)', (tester) async {
      final taps = _Taps();
      final key = await _seatStack(tester, brightness, _fixture(taps: taps));
      Finder turning() => find.ancestor(
        of: _helmPaint(),
        matching: find.byType(RotationTransition),
      );
      expect(_helmPaint(), findsOneWidget, reason: 'the helm face is painted');
      expect(turning(), findsNothing, reason: 'at rest the wheel stands still');

      // Same tap, same job: refresh this subscription.
      await tester.tapAt(tester.getCenter(_helmPaint()));
      await tester.pump();
      expect(taps.wheel, 1, reason: 'tapping the helm refreshes');

      // Working: the wheel turns (same tree shape, so
      // the held-signal state survives the change).
      await tester.pumpWidget(
        _stackApp(
          brightness,
          _fixture(taps: taps, wheelUpdating: true),
          key,
        ),
      );
      await tester.pump();
      expect(
        turning(),
        findsOneWidget,
        reason: 'the wheel turns while the update runs',
      );

      // Held signal: a refresh that ends at once
      // still turns for the minimum visible time.
      // The rise and the fall are pumped back to back:
      // the hold measures REAL elapsed time (T561's
      // pattern), so the test keeps the real gap
      // between the two edges as small as the frame
      // builder allows, then reads the state on fake
      // time alone.
      await tester.pumpWidget(
        _stackApp(
          brightness,
          _fixture(taps: taps, wheelUpdating: true),
          key,
        ),
      );
      await tester.pumpWidget(
        _stackApp(
          brightness,
          _fixture(taps: taps, wheelUpdating: false),
          key,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        turning(),
        findsOneWidget,
        reason: 'the held signal keeps the wheel turning past a fast end',
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(
        turning(),
        findsNothing,
        reason: 'the wheel rests once the hold elapses',
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('T565 concentric speed button ($tag)', (tester) async {
      await _seatStack(tester, brightness, _fixture());
      expect(_speedPaint(), findsWidgets, reason: 'the concentric face is painted');
      dynamic painterOf() =>
          (tester.widgetList<CustomPaint>(_speedPaint()).first).painter
              as dynamic;
      expect(painterOf().testing as bool, isFalse);
      expect(painterOf().phase as double, 0.0);

      await _seatStack(tester, brightness, _fixture(nodeTesting: true));
      final first = painterOf();
      expect(first.testing as bool, isTrue, reason: 'testing face while probing');
      await tester.pump(const Duration(milliseconds: 300));
      final later = painterOf();
      expect(
        later.phase as double,
        isNot(first.phase as double),
        reason: 'the radar pulse advances while the probe runs',
      );
      expect(tester.takeException(), isNull);
    });
  }

  // Evidence: every kind at its design size, both
  // brightnesses.
  const kindDesigns = <HomeLayoutKind, Size>{
    HomeLayoutKind.stack: Size(411, 730),
    HomeLayoutKind.duo: Size(764, 556),
    HomeLayoutKind.trio: Size(1156, 346),
    HomeLayoutKind.wide: Size(2242, 1277),
  };
  for (final entry in kindDesigns.entries) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'T565 capture ${entry.key.name} (${brightness.name})',
        (tester) async {
          await _loadFonts(tester);
          await AppLocalizations.load(
            const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
          );
          _seedState(brightness);
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = entry.value;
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
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: RepaintBoundary(
                      key: key,
                      child: SizedBox(
                        width: entry.value.width,
                        height: entry.value.height,
                        child: BlockHomePanel(
                          data: _fixture(),
                          gapScaleOverride: 1.0,
                          layoutKindOverride: entry.key,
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
          await _capture(tester, key, 'kind-${entry.key.name}-${brightness.name}');
        },
      );
    }
  }

  // Evidence: zoomed crops of the pair and of both
  // buttons, idle and working.
  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('T565 crops ($tag)', (tester) async {
      final key = await _seatStack(tester, brightness, _fixture());
      await _captureCrop(
        tester,
        key,
        const Rect.fromLTWH(8, 166, 395, 88),
        'crop-pair-$tag',
        zoom: 2,
      );
      await _captureCrop(
        tester,
        key,
        const Rect.fromLTWH(20, 260, 56, 56),
        'crop-helm-idle-$tag',
      );
      await _captureCrop(
        tester,
        key,
        const Rect.fromLTWH(336, 448, 56, 56),
        'crop-node-idle-$tag',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('T565 crops working frames (dark)', (tester) async {
    // The helm mid-turn, two frames apart. The wheel
    // has eightfold symmetry, so the frames are taken
    // ~23° apart (90 ms of the 1400 ms turn) — a
    // quarter turn would map the wheel onto itself
    // and prove nothing.
    var key = await _seatStack(
      tester,
      Brightness.dark,
      _fixture(wheelUpdating: true),
    );
    await _captureCrop(
      tester,
      key,
      const Rect.fromLTWH(20, 260, 56, 56),
      'crop-helm-turn-a',
    );
    await tester.pump(const Duration(milliseconds: 90));
    await _captureCrop(
      tester,
      key,
      const Rect.fromLTWH(20, 260, 56, 56),
      'crop-helm-turn-b',
    );
    // The radar pulse, three frames.
    key = await _seatStack(tester, Brightness.dark, _fixture(nodeTesting: true));
    await _captureCrop(
      tester,
      key,
      const Rect.fromLTWH(336, 448, 56, 56),
      'crop-node-test-0',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _captureCrop(
      tester,
      key,
      const Rect.fromLTWH(336, 448, 56, 56),
      'crop-node-test-300',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _captureCrop(
      tester,
      key,
      const Rect.fromLTWH(336, 448, 56, 56),
      'crop-node-test-600',
    );
    expect(tester.takeException(), isNull);
  });

  // Evidence: the user's own phone surface, whole —
  // the production seat (solver scale, watermark
  // overlay, 1.4 text), both brightnesses.
  for (final brightness in Brightness.values) {
    final tag = brightness.name;
    testWidgets('T565 user phone surface ($tag)', (tester) async {
      await _loadFonts(tester);
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(411, 915);
      addTearDown(tester.view.reset);
      const width = 411.0;
      const textScaler = 1.4;
      final strip = watermarkStripHeightFor(
        width,
        textScaler: textScaler,
        themeId: 'scorpio',
      );
      final figure = watermarkFigureHeight(
        zodiacGuardianForTheme('scorpio')!,
        width,
      );
      final room = 915 - 24 - 56 - 96 - 16;
      final fit = solveBlockHomeFit(
        desktop: false,
        availWidth: 379,
        heightBudget: room - (strip - figure),
        userGapScale: 1.0,
        subHasUsage: true,
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appSettingProvider.overrideWith(() => _FakeAppSetting(true)),
            currentPageLabelProvider.overrideWith(
              () => _FixedPageLabel(PageLabel.dashboard),
            ),
          ],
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
                  data: const MediaQueryData(
                    size: Size(411, 915),
                    textScaler: TextScaler.linear(textScaler),
                    padding: EdgeInsets.only(top: 24, bottom: 24),
                    viewPadding: EdgeInsets.only(top: 24, bottom: 24),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        top: 24 + 56 + 16,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SizedBox(
                            width: fit.size.width * fit.scale,
                            height: fit.size.height * fit.scale,
                            child: BlockHomePanel(
                              data: _fixture(),
                              gapScaleOverride: fit.gapScale,
                            ),
                          ),
                        ),
                      ),
                      const ZodiacWatermarkOverlay(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await _capture(tester, key, 'phone-$tag');
    });
  }
}

class _FakeAppSetting extends AppSetting {
  _FakeAppSetting(this.watermark);

  final bool watermark;

  @override
  AppSettingProps build() => AppSettingProps(dashboardWatermark: watermark);
}

class _FixedPageLabel extends CurrentPageLabel {
  _FixedPageLabel(this.label);

  final PageLabel label;

  @override
  PageLabel build() => label;
}
