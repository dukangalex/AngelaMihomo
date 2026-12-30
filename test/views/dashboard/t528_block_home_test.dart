// T528 test bench for the block home panel:
// (1) four composition screenshots (phone/desktop ×
// dark/light) in the samples' own framing — panel,
// watermark strip at the lower-left anchor (T530:
// moved from the lower right, enlarged 1.5×) and the
// real capsule bar on the phone set — written to
// <systemTemp>/t528_block_home/*.png for the report;
// (2) the interaction contract: every block's tap
// lands on its callback (power, both switch toggles,
// node test, subscription refresh, zodiac switch,
// and the subscription block's three tap zones);
// (3) the long subscription name only ever shrinks;
// (4) the module-gap setting moves the panel height;
// (5) the settings set itself: 模块间距 in, 轨道宽度
// out, the slider writes the store, and a stored
// ribbon-era homeTrackWidth is ignored on read.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/dashboard/widgets/home_layout_settings.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t528_block_home';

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
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

class _Taps {
  int power = 0;
  int mode = 0;
  int tun = 0;
  int tunSheet = 0;
  int sysProxy = 0;
  int sysProxySheet = 0;
  int toolbox = 0;
  int unlock = 0;
  int selectNode = 0;
  int intranet = 0;
  int connections = 0;
  int traffic = 0;
  int memory = 0;
  int testNode = 0;
  int nodeInfo = 0;
  int centre = 0;
  int select = 0;
  int speed = 0;
  int wheel = 0;
  String? zodiac;
}

BlockHomeData _fixture(
  _Taps taps, {
  String subscriptionName = 'Mango Network Premium Plus (1)',
  double gapScale = 1.0,
  bool tunOn = true,
  bool sysProxyOn = false,
}) {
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
    tunOn: tunOn,
    sysProxyLabel: '系统代理',
    sysProxyOn: sysProxyOn,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: 'PROXY',
    groupLocation: 'Example City',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '56',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '1.82 GB',
    memoryLabel: '内存信息',
    memoryValue: '51.07 MB',
    nodeName: 'US snell-v6',
    nodeDelay: '230 ms',
    speedTestLabel: '测速',
    zodiacLabel: '星座主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (id) => taps.zodiac = id,
    subscriptionName: subscriptionName,
    updatedLabel: '更新时间',
    updatedAgo: '5 分钟前',
    remainingLabel: '剩余',
    remainingValue: '96.28 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2028-06-30',
    usedLabel: '已用',
    usedValue: '927.72 GB (90.6%)',
    remainingText: '剩余 96.28 GB (9.4%)',
    remainingPctText: '剩余 9.4%',
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '18.75 KB/s',
    upRate: '12.24 KB/s',
    gapScale: gapScale,
    wheelEnabled: true,
    onWheelTap: () => taps.wheel++,
    onPower: () => taps.power++,
    onSelectNode: () => taps.selectNode++,
    onTestNode: () => taps.testNode++,
    onNodeInfo: () => taps.nodeInfo++,
    onMode: () => taps.mode++,
    onToggleTun: () => taps.tun++,
    onTunSettings: () => taps.tunSheet++,
    onToggleSysProxy: () => taps.sysProxy++,
    onSysProxySettings: () => taps.sysProxySheet++,
    onUnlock: () => taps.unlock++,
    onToolbox: () => taps.toolbox++,
    onLowerCentre: () => taps.centre++,
    onLowerSelect: () => taps.select++,
    onMemory: () => taps.memory++,
    onIntranetIp: () => taps.intranet++,
    onTodayTraffic: () => taps.traffic++,
    onConnections: () => taps.connections++,
    onSpeedTest: () => taps.speed++,
  );
}

/// The two painted switches (T570: they carry the
/// toggles through their own hit zones) — first is
/// the VPN block's, last the system proxy's, in the
/// panel's piece order.
Finder _switchFinder() =>
    find.byWidgetPredicate((w) => w.runtimeType.toString() == '_BlockSwitch');

/// combined52: three switches stand in the launch
/// card (VPN, system proxy, Tailscale); tree order
/// differs per tier, so tap the top row by position.
Future<void> _tapSwitch(WidgetTester tester, int index) async {
  final finder = _switchFinder();
  final rects = [
    for (var i = 0; i < finder.evaluate().length; i++)
      tester.getRect(finder.at(i)),
  ]..sort((a, b) => a.top.compareTo(b.top));
  final topRow = [
    for (final r in rects)
      if ((r.top - rects.first.top).abs() < 8) r,
  ]..sort((a, b) => a.left.compareTo(b.left));
  await tester.tapAt(topRow[index].center);
  await tester.pump();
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

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('bench: phone composition ($tag)', (tester) async {
      await _loadFonts(tester);
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(411 * 2, 914 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final taps = _Taps();
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            locale: const Locale('zh'),
            localizationsDelegates: const [AppLocalizations.delegate],
            home: RepaintBoundary(
              key: key,
              child: Scaffold(
                body: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(child: ZodiacBackdrop()),
                    // T536: the strip grew again (the figure's
                    // ink is now the quarter, ~+61 over T532) —
                    // panel + strip no longer fit the 914 field
                    // standing still. The bench seats the
                    // column in the same SingleChildScrollView
                    // the production dashboard uses and
                    // scrolls it to the seat, exactly as the
                    // phone does; the strip's anchor assertions
                    // below are taken at that seat.
                    SingleChildScrollView(
                      controller: scroll,
                      child: Column(
                        children: [
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: dashboardHorizontalPadding,
                            ),
                            child: Stack(
                              children: [BlockHomePanel(data: _fixture(taps))],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const HomeWatermarkStrip(themeId: 'sagittarius'),
                          const SizedBox(height: 84),
                        ],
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
      await tester.pump();
      // Seat the composition: scroll the strip onto the
      // reserve line, as the phone's own scroll does.
      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      await _capture(tester, key, 'phone-$tag');
      expect(tester.takeException(), isNull);

      // T624: line-art watermark at the lower RIGHT,
      // ink one third of the screen width, bottom edge
      // clear of the capsule bar's top edge.
      final watermark = tester.getRect(find.byType(ZodiacGuardianWatermark));
      expect(watermark.right, closeTo(411, 1));
      expect(watermark.width, closeTo(watermarkArtWidth(411), 1));
    });

    testWidgets('bench: desktop composition ($tag)', (tester) async {
      await _loadFonts(tester);
      _seedState(brightness);
      tester.view.devicePixelRatio = 2.0;
      tester.view.physicalSize = const Size(1280 * 2, 800 * 2);
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      final taps = _Taps();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            locale: const Locale('zh'),
            localizationsDelegates: const [AppLocalizations.delegate],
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
                          children: [BlockHomePanel(data: _fixture(taps))],
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 0,
                      bottom: 0,
                      left: 0,
                      child: HomeWatermarkStrip(themeId: 'sagittarius'),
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
      // The desktop form is the three-column layout:
      // the subscription block owns the first column,
      // so the panel is much wider than tall.
      final panel = tester.getRect(find.byType(BlockHomePanel));
      expect(panel.width, greaterThan(panel.height));
    });
  }

  testWidgets('bench: layout settings sheet (dark)', (tester) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(Brightness.dark),
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: RepaintBoundary(
            key: key,
            child: const Scaffold(body: HomeLayoutSettingsView()),
          ),
        ),
      ),
    );
    await _capture(tester, key, 'settings-dark');
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpPanel(
    WidgetTester tester,
    BlockHomeData data, {
    bool disableAnimations = false,
  }) async {
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(Brightness.dark),
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: disableAnimations),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: dashboardHorizontalPadding,
                ),
                child: BlockHomePanel(data: data),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('interactions: every block tap lands', (tester) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await pumpPanel(tester, _fixture(taps));

    // Three-row start card: the power mark is the
    // painted PowerButtonWell (no material power icon);
    // tapping it (the hero piece) starts/stops.
    await tester.tap(find.byType(PowerButtonWell));
    expect(taps.power, 1, reason: 'hero block starts/stops');
    await tester.tap(find.text('规则'));
    expect(taps.mode, 1, reason: 'mode block opens the mode sheet');
    // T570: the VPN block's body tap opens its
    // settings sheet; only the switch itself toggles.
    await tester.tap(find.text('VPN'));
    expect(taps.tunSheet, 1, reason: 'VPN block body opens its sheet');
    expect(taps.tun, 0, reason: 'VPN block body never toggles');
    await _tapSwitch(tester, 0);
    expect(taps.tun, 1, reason: 'VPN switch toggles');
    expect(taps.tunSheet, 1, reason: 'VPN switch never opens the sheet');
    await tester.tap(find.text('工具箱'));
    expect(taps.toolbox, 1, reason: 'toolbox block opens the toolbox');
    await tester.tap(find.text('系统代理'));
    expect(
      taps.sysProxySheet,
      1,
      reason: 'system proxy block body opens its sheet',
    );
    expect(taps.sysProxy, 0, reason: 'system proxy body never toggles');
    await _tapSwitch(tester, 1);
    expect(taps.sysProxy, 1, reason: 'system proxy switch toggles');
    expect(
      taps.sysProxySheet,
      1,
      reason: 'system proxy switch never opens the sheet',
    );
    await tester.tap(find.text('解锁检测'));
    expect(taps.unlock, 1, reason: 'unlock block opens media unlock');
    await tester.tap(find.text('PROXY'));
    expect(taps.selectNode, 1, reason: 'node block opens the group sheet');
    await tester.tap(find.text('192.16…'));
    expect(taps.intranet, 1, reason: 'intranet block opens its sheet');
    await tester.tap(find.text('56'));
    expect(taps.connections, 1, reason: 'connections block opens its sheet');
    await tester.tap(find.text('1.82 GB'));
    expect(taps.traffic, 1, reason: 'traffic block opens the stats page');
    await tester.tap(find.text('51.07 MB'));
    expect(taps.memory, 1, reason: 'memory block opens its dialog');
    // T538 (user ruling): the node line's body opens
    // the current exit IP's detail; only the round
    // speed-test button at the row's right end still
    // tests the current node.
    await tester.tap(find.text('US snell-v6'));
    expect(taps.nodeInfo, 1, reason: 'node line body opens the IP detail');
    expect(taps.testNode, 0, reason: 'the body no longer tests the node');
    await tester.tap(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == '_SpeedButton'),
    );
    expect(taps.testNode, 1, reason: 'speed button tests the current node');
    expect(taps.nodeInfo, 1, reason: 'the button does not open the detail');
    // T565: the round refresh button's face is the
    // helm wheel now — tap it by its painter, the way
    // the zodiac discs are tapped below.
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter != null &&
            w.painter.runtimeType.toString() == '_HelmWheelPainter',
      ),
    );
    expect(taps.wheel, 1, reason: 'round refresh button updates');
    // Tap the leo disc by its containment key (the
    // centre label carries the same glyph painter).
    await tester.tap(find.byKey(const ValueKey('t605-zodiac-disc-leo')));
    expect(taps.zodiac, 'leo', reason: 'zodiac chip switches the theme');
    await tester.tap(find.text('96.28 GB'));
    expect(taps.select, 1, reason: 'usage row goes to profiles');
    await tester.tap(find.text('18.75 KB/s'));
    expect(taps.speed, 1, reason: 'rates go to the speed test page');
    await tester.tap(find.text('Mango Network Premium Plus (1)'));
    expect(taps.centre, 1, reason: 'name zone goes to profiles');
    expect(tester.takeException(), isNull);
  });

  testWidgets('interactions hold under reduced motion', (tester) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await pumpPanel(
      tester,
      _fixture(taps, tunOn: false, sysProxyOn: true),
      disableAnimations: true,
    );
    await _tapSwitch(tester, 0);
    expect(taps.tun, 1);
    await _tapSwitch(tester, 1);
    expect(taps.sysProxy, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long subscription name fits whole, never truncates', (
    tester,
  ) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await pumpPanel(tester, _fixture(taps));
    final name = find.text('Mango Network Premium Plus (1)');
    expect(name, findsOneWidget);
    // T605 batch 5 (pinned geometry updated to the
    // cluster composition; the behavioural point —
    // never truncates — is unchanged): the name zone
    // is now the card's full inner width, 339 design
    // units; at the bench scale (379/411) that is
    // ~313 logical px. In tier 2 (this fixture's
    // name is too wide to share its row with the
    // rates) the name takes its own full row.
    // T608: the phone card widened (375 -> 387), so
    // the name zone is 351 design units; Combined24
    // widened it again (card 395, bench padding
    // 16 -> 12), so the zone is 359 units at the
    // 387/411 bench scale; the bound moves with it.
    final size = tester.getSize(name);
    expect(size.width, lessThanOrEqualTo(359 * 387 / 411 + 0.5));
    final widget = tester.widget<Text>(name);
    // The ladder's top rung is the 20-unit design
    // size; the rendered size never exceeds it, and
    // the name never ellipsizes.
    expect(widget.style!.fontSize!, lessThanOrEqualTo(20 * 387 / 411 + 0.01));
    expect(widget.overflow, isNot(TextOverflow.ellipsis));
    expect(tester.takeException(), isNull);
  });

  testWidgets('module gap scales the panel height', (tester) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await pumpPanel(tester, _fixture(taps, gapScale: 0.5));
    final compact = tester.getSize(find.byType(BlockHomePanel)).height;
    await pumpPanel(tester, _fixture(taps, gapScale: 1.0));
    final standard = tester.getSize(find.byType(BlockHomePanel)).height;
    await pumpPanel(tester, _fixture(taps, gapScale: 1.75));
    final loose = tester.getSize(find.byType(BlockHomePanel)).height;
    expect(compact, lessThan(standard));
    expect(standard, lessThan(loose));
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings: module spacing in, track width out', (tester) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: _theme(Brightness.dark),
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(body: HomeLayoutSettingsView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('模块间距'), findsOneWidget);
    expect(find.text('轨道宽度'), findsNothing);
    expect(find.byType(Slider), findsNWidgets(3));
    // The second slider is the module gap: dragging
    // it writes the store immediately.
    final before = container.read(appSettingProvider).homeModuleGap;
    await tester.drag(find.byType(Slider).at(1), const Offset(80, 0));
    await tester.pump();
    final after = container.read(appSettingProvider).homeModuleGap;
    expect(after, greaterThan(before));
    expect(tester.takeException(), isNull);
  });

  test('model: ribbon-era homeTrackWidth is ignored on read', () {
    final props = AppSettingProps.fromJson({
      'homeTrackWidth': 1.3,
      'homeModuleGap': 1.75,
    });
    expect(props.homeModuleGap, 1.75);
    expect(props.toJson().containsKey('homeTrackWidth'), isFalse);
    expect(props.toJson().containsKey('homeModuleGap'), isTrue);
    expect(AppSettingProps.fromJson(const {}).homeModuleGap, 1.0);
  });
}
