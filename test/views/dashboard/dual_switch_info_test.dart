// The home start card's VPN/TUN and system-proxy
// switches each carry an in-place ⓘ opening the
// both-on division-of-labour guide (kernel map §1/§14).
// It must sit inside the existing row (no seat grows,
// no one-screen squeeze) and its tap must neither
// toggle the switch nor open the settings sheet —
// the same body/control split as T570.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Counts {
  int info = 0;
  int tunToggle = 0;
  int tunSheet = 0;
  int sysToggle = 0;
  int sysSheet = 0;
}

BlockHomeData _fixture(_Counts counts) {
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
    dualSwitchInfoLabel: '虚拟网卡与系统代理：双开分工',
    onDualSwitchInfo: () => counts.info++,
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
    subscriptionName: 'Mango Network Premium Plus (1)',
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
    onPower: () {},
    onSelectNode: () {},
    onTestNode: () {},
    onNodeInfo: () {},
    onMode: () {},
    onToggleTun: () => counts.tunToggle++,
    onTunSettings: () => counts.tunSheet++,
    onToggleSysProxy: () => counts.sysToggle++,
    onSysProxySettings: () => counts.sysSheet++,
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

void _seedState(Size viewSize) {
  globalState.appState = AppState(
    brightness: Brightness.dark,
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

Future<void> _pumpPanel(
  WidgetTester tester,
  _Counts counts, {
  required Size viewSize,
}) async {
  _seedState(viewSize);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = viewSize;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'NotoSansSC',
          brightness: Brightness.dark,
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
            StarRailTokens.forBrightness(Brightness.dark),
          ],
        ),
        locale: const Locale('zh'),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BlockHomePanel(data: _fixture(counts)),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _contract(WidgetTester tester, _Counts counts) async {
  final infos = find.byIcon(Icons.info_outline);
  expect(infos, findsNWidgets(2), reason: 'one ⓘ per switch seat');
  await tester.tap(infos.first);
  await tester.tap(infos.last);
  expect(counts.info, 2, reason: 'both ⓘ open the guide');
  expect(counts.tunToggle, 0, reason: 'ⓘ never toggles TUN/VPN');
  expect(counts.sysToggle, 0, reason: 'ⓘ never toggles system proxy');
  expect(counts.tunSheet, 0, reason: 'ⓘ opens no TUN/VPN sheet');
  expect(counts.sysSheet, 0, reason: 'ⓘ opens no system-proxy sheet');
  expect(tester.takeException(), isNull, reason: 'no row overflow');
}

void main() {
  testWidgets('phone: ⓘ on both switch seats, tap-isolated', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(411, 914));
    await _contract(tester, counts);
  });

  testWidgets('wide: ⓘ on both switch seats, tap-isolated', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(1800, 1200));
    await _contract(tester, counts);
  });
}
