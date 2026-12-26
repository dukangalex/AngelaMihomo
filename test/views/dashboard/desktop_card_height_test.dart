// Subscription card reference layout (2026-12-12,
// layout only): header / name / remaining-total /
// usage bar / rates+expiry, then node-group selection
// and current node as two distinct rows with distinct
// tap targets. Generic sample data only. Bench shots
// land in hidden_files/desktop-card-height-bench/.

import 'dart:io';
import 'dart:ui' as ui;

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

final _outDir =
    '${Platform.environment['HOME']}/workspace/goals/'
    'angelamihomo-bettbox-mihomo/hidden_files/desktop-card-height-bench';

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
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme('sagittarius'), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

class _Taps {
  int selectNode = 0;
  int nodeInfo = 0;
  int testNode = 0;
  int wheel = 0;
  int speed = 0;
}

BlockHomeData _fixture(_Taps taps) => BlockHomeData(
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
  onWheelTap: () => taps.wheel++,
  onPower: () {},
  onSelectNode: () => taps.selectNode++,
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
  onSpeedTest: () => taps.speed++,
);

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

void main() {
  // (name, surface, panel width, kind override)
  const cases = <(String, Size, double, HomeLayoutKind?)>[
    ('duo-800x900', Size(800, 900), 764, HomeLayoutKind.duo),
    ('trio-1280x600', Size(1280, 600), 1156, HomeLayoutKind.trio),
    ('wide-1920x1080', Size(1920, 1080), 1600, null),
  ];
  for (final brightness in Brightness.values) {
    for (final (name, surface, panelW, kind) in cases) {
      testWidgets('equal-height cards $name (${brightness.name})',
          (tester) async {
        await _loadFonts(tester);
        _seedState(brightness);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = surface;
        addTearDown(tester.view.reset);
        final key = GlobalKey();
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
                          width: panelW,
                          child: BlockHomePanel(
                            data: _fixture(_Taps()),
                            layoutKindOverride: kind,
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
        expect(tester.takeException(), isNull);
        // Both cards open on the same top line and their
        // last rows (current node / mode row, which
        // sank to the foot 2026-12-25) close
        // on near enough the same bottom line: the
        // shells stand level, no blank pool either side.
        final nodeBottom =
            tester.getRect(find.text('Example Node 01').first).bottom;
        final proxyBottom =
            tester.getRect(find.text('直连').first).bottom;
        expect((nodeBottom - proxyBottom).abs(), lessThan(48),
            reason: '$name bottoms $nodeBottom vs $proxyBottom');
        await _capture(tester, key, '$name-${brightness.name}');
      });
    }
  }
}
