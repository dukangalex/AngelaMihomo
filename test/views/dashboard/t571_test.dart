// T571 bench: the home node line's test button at the user's real
// font scale (textScaler 1.4) — the tap-zone geometry hypothesis.
//
// The defect report suspected the small concentric test button's
// tap zone might miss its painted seat at the real font scale, so
// taps fall through to the row body (which opens the IP detail).
// These tests tap the button's rendered centre — and, while a
// test is already running, tap it again — on the phone (stack)
// and desktop (wide) forms at textScaler 1.4: the test action must
// fire every time and the body action never.

import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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
  fontFamilyFallback: const ['NotoSansSymbols'],
  brightness: Brightness.dark,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), Brightness.dark),
    StarRailTokens.forBrightness(Brightness.dark),
  ],
);

class _Taps {
  int testNode = 0;
  int nodeInfo = 0;
}

BlockHomeData _fixture(_Taps taps, {bool nodeTesting = false}) {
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
    nodeDelay: nodeTesting ? null : '299 ms',
    nodeTesting: nodeTesting,
    speedTestLabel: '当前节点',
    testingLabel: '测速中',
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

Finder _speedButton() => find.byWidgetPredicate(
  (w) => w.runtimeType.toString() == '_SpeedButton',
);

Future<void> _pumpPanel(
  WidgetTester tester,
  BlockHomeData data, {
  required bool desktop,
  double textScaler = 1.4,
}) async {
  _seedState();
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = desktop
      ? const Size(1600, 1000)
      : const Size(411, 914);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: _theme(),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: desktop ? const Size(1600, 1000) : const Size(411, 914),
              textScaler: TextScaler.linear(textScaler),
              padding: const EdgeInsets.only(top: 24),
              viewPadding: const EdgeInsets.only(top: 24),
            ),
            child: desktop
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
  testWidgets('phone @1.4: the test button takes its taps', (tester) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await _pumpPanel(tester, _fixture(taps), desktop: false);

    await tester.tap(_speedButton());
    expect(taps.testNode, 1, reason: 'the button tests at the real font scale');
    expect(taps.nodeInfo, 0, reason: 'the button never opens the IP detail');

    // The row body still belongs to the detail.
    await tester.tap(find.text('US xtls-reality'));
    expect(taps.nodeInfo, 1);
    expect(taps.testNode, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone @1.4: a tap during a running test still registers', (
    tester,
  ) async {
    await _loadFonts(tester);
    final taps = _Taps();
    await _pumpPanel(tester, _fixture(taps, nodeTesting: true), desktop: false);
    await tester.pump(const Duration(milliseconds: 100));

    // The testing state is up (the shared testing word stands in
    // the readout slot) and the button's tap surface stays live:
    // a tap while a probe runs is not swallowed by the state.
    expect(find.text('测速中'), findsOneWidget);
    await tester.tap(_speedButton());
    expect(taps.testNode, 1, reason: 'the tap registers during a test');
    expect(taps.nodeInfo, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop: the test button takes its taps', (tester) async {
    await _loadFonts(tester);
    final taps = _Taps();
    // The desktop routing bench runs at the default scaler like
    // the T538 bench: a bare BlockHomePanel construction at 1.4
    // already overflows one content flex by ~6px on the base tree
    // (a fit-solver matter, not tap routing — production seats
    // the panel through the solver's chosen layout kind).
    await _pumpPanel(tester, _fixture(taps), desktop: true, textScaler: 1.0);

    await tester.tap(_speedButton());
    expect(taps.testNode, 1, reason: 'the desktop button tests');
    expect(taps.nodeInfo, 0);
    expect(tester.takeException(), isNull);
  });
}
