// T588 bench: the twelve-theme contact sheet.
//
// Seats the real homepage panel once per theme and
// brightness (24 captures) with the production theme
// wiring (the variant's own colour scheme and the
// app-wide zodiacSwitchTheme), both toggle switches on,
// and writes the tiles to the goal's hidden_files/t588/
// for the contact sheet. The sheet is the visual proof
// of the T588 rulings: themes clearly distinct, one
// restrained family, numbers and lit switches wearing
// each theme's colours, geometry untouched.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir =
    '${Directory.current.path}/../../goals/angelamihomo-bettbox-mihomo/'
    'hidden_files/t588';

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

ThemeData _theme(ZodiacThemeDef def, Brightness brightness) {
  final variant = def.variantFor(brightness);
  final scheme = variant.toColorScheme(brightness);
  return ThemeData(
    fontFamily: 'NotoSansSC',
    fontFamilyFallback: const ['NotoSansSymbols'],
    brightness: brightness,
    colorScheme: scheme,
    switchTheme: zodiacSwitchTheme(scheme, variant),
    extensions: [
      ZodiacThemeExtension.of(def, brightness),
      StarRailTokens.forBrightness(brightness),
    ],
  );
}

BlockHomeData _fixture(String activeZodiac) {
  return BlockHomeData(
    statusLabel: '连接状态',
    statusValue: '已连接',
    statusLit: true,
    durationLabel: '连接时长',
    durationText: '00:02:46',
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
    connectionsValue: '23',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '745.93 MB',
    memoryLabel: '内存信息',
    memoryValue: '63.78 MB',
    nodeName: 'US xtls-reality',
    nodeDelay: '267 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '主题',
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network  ZGO',
    updatedLabel: '更新时间',
    updatedAgo: '2 分钟前',
    remainingLabel: '剩余',
    remainingValue: '938.56 GB',
    totalLabel: '总量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (348 天)',
    usedLabel: '已用',
    usedValue: '85.44 GB (8.3%)',
    remainingText: '剩余 938.56 GB (91.7%)',
    remainingPctText: '剩余 91.7%',
    usedRatio: 0.083,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '0.00 B/s',
    upRate: '0.00 B/s',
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
  // MaterialApp animates theme changes (AnimatedTheme,
  // 200ms): ride the fake clock past the animation or the
  // capture keeps the previous theme — the extension's
  // lerp only flips halfway through.
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.5);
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
    testWidgets('contact sheet tiles ($tag)', (tester) async {
      await _loadFonts(tester);
      await AppLocalizations.load(
        const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
      );
      _seedState(brightness);
      tester.view.devicePixelRatio = 1.5;
      tester.view.physicalSize = const Size(411 * 1.5, 914 * 1.5);
      addTearDown(tester.view.reset);
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      for (final def in zodiacThemeDefs) {
        final key = GlobalKey();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: _theme(def, brightness),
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
                      const Positioned.fill(child: ZodiacBackdrop()),
                      MediaQuery(
                        data: MediaQueryData.fromView(
                          tester.view,
                        ).copyWith(textScaler: const TextScaler.linear(1.4)),
                        child: SingleChildScrollView(
                          controller: scroll,
                          child: Column(
                            children: [
                              const SizedBox(height: 4),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Stack(
                                  children: [
                                    const Positioned.fill(
                                      child: HeroCleanField(),
                                    ),
                                    BlockHomePanel(data: _fixture(def.id)),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              HomeWatermarkStrip(themeId: def.id),
                              const SizedBox(height: 84),
                            ],
                          ),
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
        await _capture(tester, key, 'tile-${def.id}-$tag');
        expect(tester.takeException(), isNull, reason: '${def.id} ($tag)');
        if (scroll.hasClients) scroll.jumpTo(0);
      }
    });
  }
}
