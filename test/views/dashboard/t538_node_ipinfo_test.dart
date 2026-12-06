// T538 bench: the block home node line's two tap
// actions (user ruling 2026-12-05).
//
// (1) Routing, phone and desktop forms: the row body
//     (node name, latency, the '当前节点' label) fires
//     onNodeInfo and never the delay test; the round
//     speed-test button at the row's right end fires
//     onTestNode and never the detail.
// (2) The production tap with no exit IP on hand
//     (showCurrentExitIpInfo, core stopped): no page
//     or dialog opens; the not-connected hint shows.
// (3) The jump target itself: showIpDetailDialog
//     with a preloaded exit IP renders the '更多 IP
//     信息' view with the IP, country/region,
//     province/city and operator/ASN fields — the
//     same dialog the toolbox IP lookup opens.
// (4) Composition captures (phone / desktop panel,
//     desktop dialog) written to
//     <systemTemp>/t538_node_ipinfo/*.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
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

final _outDir = '${Directory.systemTemp.path}/t538_node_ipinfo';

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

void _seedState(Brightness brightness, {Size viewSize = const Size(411, 914)}) {
  globalState.appState = AppState(
    brightness: brightness,
    isInit: true,
    version: 0,
    viewSize: viewSize,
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
  int testNode = 0;
  int nodeInfo = 0;
}

BlockHomeData _fixture(_Taps taps) {
  return BlockHomeData(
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
    sysProxyOn: true,
    unlockLabel: '解锁检测',
    toolboxLabel: '工具箱',
    groupLabel: '节点选择',
    groupName: 'PROXY',
    groupLocation: 'Boulder',
    intranetLabel: '内网 IP',
    intranetValue: '192.16…',
    connectionsLabel: '活跃连接',
    connectionsValue: '24',
    todayTrafficLabel: '今日流量',
    todayTrafficValue: '7.13 GB',
    memoryLabel: '内存信息',
    memoryValue: '38.18 MB',
    nodeName: 'US xtls-reality',
    nodeDelay: '299 ms',
    speedTestLabel: '当前节点',
    zodiacLabel: '星座主题',
    activeZodiac: 'sagittarius',
    onZodiacTap: (_) {},
    subscriptionName: 'Kitty Network(1)',
    updatedLabel: '更新时间',
    updatedAgo: '4 小时前',
    remainingLabel: '剩余',
    remainingValue: '953.35 GB',
    totalLabel: '容量',
    totalValue: '1024.00 GB',
    expiryLabel: '到期',
    expiryValue: '2027-11-22 (351 天)',
    usedLabel: '已用',
    usedValue: '70.65 GB (6.9%)',
    remainingText: '剩余 953.35 GB (93.1%)',
    remainingPctText: '剩余 93.1%',
    usedRatio: 0.069,
    downLabel: '下行速率',
    upLabel: '上行速率',
    downRate: '1.49 KB/s',
    upRate: '0.00 B/s',
    onPower: () {},
    onSelectNode: () {},
    onTestNode: () => taps.testNode++,
    onNodeInfo: () => taps.nodeInfo++,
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
    Directory(_outDir).createSync(recursive: true);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Finder _speedButton() => find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_SpeedButton',
);

Future<void> pumpPanel(
  WidgetTester tester,
  BlockHomeData data, {
  required bool desktop,
  GlobalKey? boundaryKey,
}) async {
  _seedState(Brightness.dark);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = desktop
      ? const Size(1280, 800)
      : const Size(411, 914);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(Brightness.dark),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: RepaintBoundary(
          key: boundaryKey,
          child: Scaffold(
            body: desktop
                ? Center(
                    child: SizedBox(
                      width: 1088,
                      child: BlockHomePanel(data: data),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: BlockHomePanel(data: data),
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('phone: node line body opens IP detail, button tests', (
    tester,
  ) async {
    await _loadFonts(tester);
    final taps = _Taps();
    final key = GlobalKey();
    await pumpPanel(tester, _fixture(taps), desktop: false, boundaryKey: key);

    // The node name is row body.
    await tester.tap(find.text('US xtls-reality'));
    expect(taps.nodeInfo, 1, reason: 'node name opens the IP detail');
    expect(taps.testNode, 0, reason: 'node name never tests');

    // The latency value is row body.
    await tester.tap(find.text('299 ms'));
    expect(taps.nodeInfo, 2, reason: 'latency opens the IP detail');
    expect(taps.testNode, 0);

    // The '当前节点' label is row body.
    await tester.tap(find.text('当前节点'));
    expect(taps.nodeInfo, 3, reason: 'the label opens the IP detail');
    expect(taps.testNode, 0);

    // The round button at the right end is the test.
    await tester.tap(_speedButton());
    expect(taps.testNode, 1, reason: 'the button tests the current node');
    expect(taps.nodeInfo, 3, reason: 'the button never opens the detail');
    expect(tester.takeException(), isNull);

    await _capture(tester, key, 'phone-panel-dark');
  });

  testWidgets('desktop: node line body opens IP detail, button tests', (
    tester,
  ) async {
    await _loadFonts(tester);
    final taps = _Taps();
    final key = GlobalKey();
    await pumpPanel(tester, _fixture(taps), desktop: true, boundaryKey: key);

    await tester.tap(find.text('US xtls-reality'));
    expect(taps.nodeInfo, 1, reason: 'node name opens the IP detail');
    expect(taps.testNode, 0, reason: 'node name never tests');

    await tester.tap(find.text('当前节点'));
    expect(taps.nodeInfo, 2, reason: 'the label opens the IP detail');
    expect(taps.testNode, 0);

    await tester.tap(_speedButton());
    expect(taps.testNode, 1, reason: 'the button tests the current node');
    expect(taps.nodeInfo, 2, reason: 'the button never opens the detail');
    expect(tester.takeException(), isNull);

    await _capture(tester, key, 'desktop-panel-dark');
  });

  testWidgets('no exit IP: the tap degrades to a hint, never a page', (
    tester,
  ) async {
    await _loadFonts(tester);
    _seedState(Brightness.dark);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(411, 914);
    addTearDown(tester.view.reset);
    // The detection singleton starts empty in this
    // isolate: no check has run, so there is no exit
    // IP — the unconnected state.
    expect(detectionState.rawIpInfo, isNull);
    late BuildContext tapContext;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          theme: _theme(Brightness.dark),
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) {
                tapContext = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    showCurrentExitIpInfo(tapContext, coreRunning: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('检测未能完成。网络或当前出口可能不可用；请稍等片刻后重试。'),
      findsOneWidget,
      reason: 'the not-connected hint shows instead of a page',
    );
    expect(
      find.text('更多 IP 信息'),
      findsNothing,
      reason: 'no detail view opens without an exit IP',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the jump target renders the exit IP fields', (tester) async {
    await _loadFonts(tester);
    // Desktop view size: the adaptive sheet takes
    // its dialog form, as on the desktop app.
    _seedState(Brightness.dark, viewSize: const Size(1600, 1000));
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1600, 1000);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    late BuildContext tapContext;
    await tester.pumpWidget(
      ProviderScope(
        // The boundary wraps the app itself: the
        // dialog rides the navigator's overlay, above
        // the home route.
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            navigatorKey: globalState.navigatorKey,
            theme: _theme(Brightness.dark),
            locale: const Locale('zh'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  tapContext = context;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Production's ThemeManager does this on every
    // build; the dialog reads the shared theme.
    globalState.theme = CommonTheme.of(tapContext, 1.0);

    // The exact call the production tap makes, with
    // the exit IP the user's recording showed.
    await showIpDetailDialog(
      tapContext,
      '104.28.157.20',
      preloaded: IpInfo(
        ip: '104.28.157.20',
        countryCode: 'US',
        country: 'United States',
        province: 'Colorado',
        city: 'Boulder',
        isp: 'Google Fiber Webpass',
        asn: 'AS396982',
        asName: 'GOOGLE-FIBER-WEBPASS',
      ),
      detectionActions: true,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('更多 IP 信息'), findsOneWidget, reason: 'the dialog title');
    expect(find.text('104.28.157.20'), findsWidgets, reason: 'the exit IP');
    expect(find.textContaining('Boulder'), findsWidgets, reason: 'the city');
    expect(
      find.textContaining('AS396982'),
      findsWidgets,
      reason: 'the ASN field',
    );
    expect(
      find.textContaining('Google Fiber Webpass'),
      findsWidgets,
      reason: 'the operator field',
    );
    expect(tester.takeException(), isNull);

    await _capture(tester, key, 'desktop-ip-dialog-dark');
  });
}
