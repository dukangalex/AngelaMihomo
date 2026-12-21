// T669 regression (combined11 dual check): privacy mode
// masked the proxies/profiles rows but the homepage block
// panel rendered its identity lines as plain Text /
// EmojiText.buildSpans, bypassing PrivacyMask entirely —
// the current node name (and subscription, group, exit
// location, intranet address) stayed readable in a
// screenshot. The panel's two text paths (_FitText,
// _BlockInk.text) now route through the mask, identity
// values collapse whole (flag included), and the generic
// cards (traffic / connections / memory / unlock /
// toolbox / theme) keep their labels and readings.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/block_home.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  subscriptionLabel: '当前订阅',
  subscriptionBadge: '使用中',
  modeLabel: '规则',
  tunLabel: '虚拟网卡',
  tunCompactLabel: 'VPN',
  tunOn: true,
  sysProxyLabel: '系统代理',
  sysProxyOn: true,
  unlockLabel: '解锁检测',
  toolboxLabel: '工具箱',
  groupLabel: '节点选择',
  groupName: 'Example Group',
  groupLocation: 'Exampleland · Example City',
  intranetLabel: '内网 IP',
  intranetValue: '192.16…',
  connectionsLabel: '活跃连接',
  connectionsValue: '12',
  todayTrafficLabel: '今日流量',
  todayTrafficValue: '1.20 GB',
  memoryLabel: '内存信息',
  memoryValue: '48.00 MB',
  nodeName: '🇺🇸 Example Node 01',
  nodeDelay: '128 ms',
  speedTestLabel: '当前节点',
  zodiacLabel: '主题',
  activeZodiac: 'sagittarius',
  onZodiacTap: (_) {},
  subscriptionName: 'Example Plan',
  updatedLabel: '更新于',
  updatedAgo: '5 分钟前',
  remainingLabel: '剩余',
  remainingValue: '600.00 GB',
  totalLabel: '总量',
  totalValue: '1000.00 GB',
  expiryLabel: '到期',
  expiryValue: '2028-06-30',
  usedLabel: '已用',
  usedValue: '400.00 GB (40.0%)',
  remainingText: '剩余 600.00 GB (60.0%)',
  remainingPctText: '剩余 60.0%',
  usageRemainingFraction: 0.6,
  downLabel: '下行速率',
  upLabel: '上行速率',
  downRate: '20.00 KB/s',
  upRate: '5.00 KB/s',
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

const _identity = [
  'Example Plan',
  'Example Group',
  'Exampleland',
  'Example City',
  'Example Node 01',
  '192.16',
];

void main() {
  tearDown(PrivacyMask.resetForTest);

  test('maskWhole and the half-masked intranet form', () {
    PrivacyMask.enabled.value = true;
    expect(
      PrivacyMask.maskWhole('🇺🇸 Example Node 01'),
      PrivacyMask.maskGlyph,
    );
    expect(PrivacyMask.maskWhole(''), '');
    expect(PrivacyMask.mask('192.16…'), PrivacyMask.maskGlyph);
    expect(PrivacyMask.mask('fe80:…'), PrivacyMask.maskGlyph);
    // Readings are not identity: they survive untouched.
    expect(PrivacyMask.mask('1.20 GB'), '1.20 GB');
    expect(PrivacyMask.mask('01:02:03'), '01:02:03');
    PrivacyMask.enabled.value = false;
    expect(PrivacyMask.maskWhole('Example Plan'), 'Example Plan');
  });

  for (final desktop in [false, true]) {
    testWidgets(
      'homepage identity masks in privacy mode (${desktop ? 'desktop' : 'phone'})',
      (tester) async {
        _seedState();
        tester.view.devicePixelRatio = 2.0;
        tester.view.physicalSize = desktop
            ? const Size(1280 * 2, 800 * 2)
            : const Size(411 * 2, 914 * 2);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: _theme(),
              locale: const Locale('zh'),
              localizationsDelegates: const [AppLocalizations.delegate],
              home: Scaffold(
                body: desktop
                    ? Center(
                        child: SizedBox(
                          width: 1088,
                          child: BlockHomePanel(data: _fixture()),
                        ),
                      )
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: BlockHomePanel(data: _fixture()),
                        ),
                      ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        for (final text in _identity) {
          expect(find.textContaining(text), findsWidgets, reason: text);
        }

        PrivacyMask.enabled.value = true;
        await tester.pump();
        expect(tester.takeException(), isNull);
        for (final text in _identity) {
          expect(find.textContaining(text), findsNothing, reason: text);
        }
        expect(find.textContaining('🇺🇸'), findsNothing);
        expect(
          find.textContaining(PrivacyMask.maskGlyph),
          findsWidgets,
          reason: 'mask placeholder shows',
        );
        // Generic labels and readings stay: masking identity
        // must not blank the rest of the homepage.
        for (final text in ['当前订阅', '节点选择', '当前节点', '128 ms']) {
          expect(find.textContaining(text), findsWidgets, reason: text);
        }

        PrivacyMask.enabled.value = false;
        await tester.pump();
        for (final text in _identity) {
          expect(find.textContaining(text), findsWidgets, reason: text);
        }
      },
    );
  }
}
