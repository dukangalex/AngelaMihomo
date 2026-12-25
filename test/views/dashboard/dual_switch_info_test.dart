// The home start card carries no ⓘ symbols beside its
// VPN/TUN and system-proxy switches (2026-12-25 user
// ruling: the front page stays clean, both symbols
// gone). The both-on division-of-labour guide
// (kernel map §1/§14) is not lost: it sits on the
// settings/sheet switch items (TUNItem, SystemProxyItem,
// VPNItem, VpnSystemProxyItem), reached by tapping a
// switch row's body or through settings. Switch
// semantics labels stay on the home rows.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/network.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Counts {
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
  // Both symbols gone: no ⓘ anywhere on the front page.
  expect(
    find.byIcon(Icons.info_outline),
    findsNothing,
    reason: 'start card carries no ⓘ symbols',
  );
  // Accessibility labels survive the symbols' removal:
  // each switch still announces itself and its state.
  final semantics = tester.ensureSemantics();
  expect(
    find.bySemanticsLabel(RegExp('VPN|虚拟网卡')),
    findsWidgets,
    reason: 'VPN/TUN switch keeps its semantics label',
  );
  expect(
    find.bySemanticsLabel(RegExp('系统代理')),
    findsWidgets,
    reason: 'system-proxy switch keeps its semantics label',
  );
  semantics.dispose();
  expect(tester.takeException(), isNull, reason: 'no row overflow');
}

void main() {
  testWidgets('phone: no ⓘ on either switch seat', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(411, 914));
    await _contract(tester, counts);
  });

  testWidgets('wide: no ⓘ on either switch seat', (tester) async {
    final counts = _Counts();
    await _pumpPanel(tester, counts, viewSize: const Size(1800, 1200));
    await _contract(tester, counts);
  });

  testWidgets('guide reachable on the settings switch items', (tester) async {
    _seedState(const Size(411, 914));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  VPNItem(),
                  VpnSystemProxyItem(),
                  TUNItem(),
                  SystemProxyItem(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Every switch item carries its guide ⓘ in settings,
    // so removing the home symbols lost no entry point.
    final infos = find.byIcon(Icons.info_outline);
    expect(infos, findsNWidgets(4), reason: 'one guide ⓘ per settings item');
    // The guide entry announces itself: the dual-switch
    // guide's title rides the ⓘ tooltip/semantics, so the
    // entry point is reachable and labelled in settings.
    expect(
      find.byTooltip('虚拟网卡与系统代理：双开分工'),
      findsNWidgets(3),
      reason: 'dual-switch guide ⓘ on VPN/TUN/system-proxy items',
    );
    expect(
      find.byTooltip('安卓上的系统代理'),
      findsOneWidget,
      reason: 'Android system-proxy guide ⓘ stays reachable',
    );
    expect(tester.takeException(), isNull);
  });
}
