// T526 (Apple-design batch 2) evidence renders: the
// five production items at phone size, dark + light,
// written as PNGs so the parent review can see exactly
// what shipped. Output goes to a portable temp directory
// (never a machine-specific absolute path, so CI runners
// can create it): <systemTemp>/apple_batch2_evidence/*.png

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/views/proxies/actions.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/apple_batch2_evidence';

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

BlockHomeData get _blockData => BlockHomeData(
  statusLabel: '连接状态',
  statusValue: '已连接',
  statusLit: true,
  durationLabel: '连接时长',
  durationText: '02:17:23',
  powerHint: '长按重启核心',
  modeLabel: '规则',
  tunLabel: '虚拟网卡',
  tunCompactLabel: 'VPN',
  tunOn: true,
  sysProxyLabel: '系统代理',
  sysProxyOn: false,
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
  onZodiacTap: (_) {},
  subscriptionName: 'Mango Network(1)',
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
  downLabel: '实时下载',
  upLabel: '实时上传',
  downRate: '18.75 KB/s',
  upRate: '12.24 KB/s',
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

ThemeData _theme(Brightness brightness) => ThemeData(
  fontFamily: 'NotoSansSC',
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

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

void _setPhone(WidgetTester tester) {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = const Size(411 * 2, 914 * 2);
  addTearDown(tester.view.reset);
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

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in Brightness.values) {
    final tag = brightness.name;

    testWidgets('evidence: block hero ($tag)', (tester) async {
      // T528: the batch-2 glass-hero evidence retires
      // with the ribbon; the same seat now renders the
      // block panel (the current home face) so the
      // evidence set keeps a hero shot per brightness.
      await _loadFonts(tester);
      _seedState(brightness);
      _setPhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            locale: const Locale('zh', 'CN'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            home: Scaffold(
              body: RepaintBoundary(
                key: key,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(child: ZodiacBackdrop()),
                    Center(
                      child: SizedBox(
                        width: 379,
                        child: BlockHomePanel(data: _blockData),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await _capture(tester, key, 's1-hero-block-$tag');
      expect(tester.takeException(), isNull);
    });

    testWidgets('evidence: capsule bar full + mini ($tag)', (tester) async {
      await _loadFonts(tester);
      _seedState(brightness);
      _setPhone(tester);
      final key = GlobalKey();
      Widget page({required bool minimized}) => ProviderScope(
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
                  ListView.builder(
                    itemCount: 30,
                    itemBuilder: (_, i) => ListTile(title: Text('节点 ${i + 1}')),
                  ),
                ],
              ),
              bottomNavigationBar: CapsuleBarScope(
                minimized: minimized,
                restore: () {},
                child: CapsuleTabBar(
                  navigationItems: _navItems(),
                  selectedIndex: 1,
                  onTabChange: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpWidget(page(minimized: false));
      await _capture(tester, key, 's2-capsule-$tag');
      await tester.pumpWidget(page(minimized: true));
      // Let the morph spring settle into the pill
      // before capturing.
      await tester.pump(const Duration(milliseconds: 1400));
      await _capture(tester, key, 's2-capsule-mini-$tag');
      expect(tester.takeException(), isNull);
    });

    testWidgets('evidence: sliding segmented mid-flight ($tag)', (
      tester,
    ) async {
      await _loadFonts(tester);
      _seedState(brightness);
      _setPhone(tester);
      final key = GlobalKey();
      var selected = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            home: Scaffold(
              body: RepaintBoundary(
                key: key,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(child: ZodiacBackdrop()),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: StatefulBuilder(
                          builder: (context, setState) =>
                              SlidingSegmentedControl(
                                segments: const [
                                  SlidingSegment(
                                    icon: Icons.alt_route_rounded,
                                    label: '规则',
                                  ),
                                  SlidingSegment(
                                    icon: Icons.language_rounded,
                                    label: '全局',
                                  ),
                                  SlidingSegment(
                                    icon: Icons.east_rounded,
                                    label: '直连',
                                  ),
                                ],
                                selectedIndex: selected,
                                onChanged: (i) => setState(() => selected = i),
                              ),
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
      await tester.tap(find.text('直连'));
      // One frame to flush the rebuild and start the
      // spring, then catch it mid-flight (the sample's
      // overshoot keyframe), then the settled seat.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 280));
      await _capture(tester, key, 's3-segmented-mid-$tag');
      await tester.pump(const Duration(milliseconds: 700));
      await _capture(tester, key, 's3-segmented-end-$tag');
      expect(tester.takeException(), isNull);
    });

    testWidgets('evidence: long-press preview menu ($tag)', tags: ['golden'], (
      tester,
    ) async {
      await _loadFonts(tester);
      _seedState(brightness);
      _setPhone(tester);
      await AppLocalizations.load(const Locale('zh'));
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            locale: const Locale('zh'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: const [Locale('zh'), Locale('en')],
            home: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  const Positioned.fill(child: ZodiacBackdrop()),
                  ListView.builder(
                    itemCount: 12,
                    itemBuilder: (_, i) => ListTile(title: Text('节点 ${i + 1}')),
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      // Wire the global controller the
                      // way application.dart does, so
                      // the preview's delay read has a
                      // provider ref to read through.
                      globalState.appController = AppController(context, ref);
                      return Center(
                        child: ElevatedButton(
                          onPressed: () => showProxyPreviewMenu(
                            context,
                            groupName: '默认代理',
                            groupType: GroupType.URLTest,
                            proxy: Proxy(name: 'US snell-v6', type: 'Snell'),
                            testUrl: 'https://www.gstatic.com/generate_204',
                            locked: false,
                            coreRunning: true,
                          ),
                          child: const Text('open'),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('open'));
      // One frame to flush the route push, then let
      // the entrance transition settle.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('US snell-v6'), findsOneWidget);
      // The dialog lives in the navigator's overlay,
      // outside the app boundary's layer subtree, so
      // this one scene is captured through the golden
      // machinery aimed at the Overlay itself (run
      // with --update-goldens when regenerating the
      // evidence set), then copied next to the other
      // evidence frames.
      await expectLater(
        find.byType(Overlay),
        matchesGoldenFile('goldens/s4-preview-menu-$tag.png'),
      );
      File(
        'test/views/dashboard/goldens/s4-preview-menu-$tag.png',
      ).copySync('$_outDir/s4-preview-menu-$tag.png');
      expect(tester.takeException(), isNull);
    });

    testWidgets('evidence: layered icons ($tag)', (tester) async {
      await _loadFonts(tester);
      _seedState(brightness);
      _setPhone(tester);
      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: _theme(brightness),
            home: Scaffold(
              body: RepaintBoundary(
                key: key,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Positioned.fill(child: ZodiacBackdrop()),
                    Center(
                      child: Card(
                        margin: const EdgeInsets.all(24),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LayeredIcon(
                                    icon: Icons.speed_rounded,
                                    color: Color(0xFF2F80ED),
                                  ),
                                  Text('分层'),
                                ],
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LayeredIcon(
                                    icon: Icons.data_usage_rounded,
                                    color: Color(0xFFAA47BC),
                                    style: LayeredIconStyle.palette,
                                  ),
                                  Text('流量'),
                                ],
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LayeredConnectionIcon(
                                    color: Color(0xFF00838F),
                                  ),
                                  Text('连接'),
                                ],
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [LayeredUnlockIcon(), Text('解锁')],
                              ),
                            ],
                          ),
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
      await _capture(tester, key, 's5-layered-icons-$tag');
      expect(tester.takeException(), isNull);
    });
  }
}
