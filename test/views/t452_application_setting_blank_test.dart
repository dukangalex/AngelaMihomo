import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/application_setting.dart';
import 'package:angelamihomo/views/root_mode_setting.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T452 (user real-device report, 2026-11-30): on the
/// application settings page everything below the run-mode
/// row was one huge blank. Cause, proven by widget test:
/// RunModeItem and ZygiskEnhanceItem rendered a bare
/// ListTile from package:flutter for their probe status
/// rows, but the app tree is built on the material_ui fork
/// — its Material is a different class than the ancestor
/// Flutter's ListTile looks up, so the build throws "No
/// Material widget found". In release builds the failed
/// subtree becomes an ErrorWidget whose grey box balloons
/// under the list's unbounded height, pushing all following
/// rows far below the fold. The fix renders the status rows
/// with ListItem, the fork-side row every other settings
/// item uses. (A pure package:flutter harness does not
/// reproduce this; the fork MaterialApp below is essential.)
///
/// These tests pin the Android item sequence of
/// ApplicationSettingView (from the run-mode row down) in
/// the same generateSection/generateListView structure the
/// page uses, across run-mode states: no exception, every
/// row present, and a sane total height (no ballooned
/// blank).
Map<String, String> _probeReply = const {};

void _mockServiceChannel() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('service'), (call) async {
        if (call.method == 'rootProbe') return _probeReply;
        return null;
      });
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required AppSettingProps appSetting,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: null,
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
    appSetting: appSetting,
  );
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        locale: const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        supportedLocales: const [
          Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              // The Android branch of ApplicationSettingView,
              // from the run-mode row down, in page order.
              return generateListView(
                generateSection(
                  items: [
                    const RunModeItem(),
                    const RootDaemonWatchItem(),
                    const ZygiskEnhanceItem(),
                    const NavBarHapticFeedbackItem(),
                    UsageItem(),
                    const AutoCheckUpdateItem(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  // Let the async rootProbe land and trigger the rebuild
  // that adds the probe status rows.
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(411, 914),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    _mockServiceChannel();
  });

  testWidgets('默认 VPN 模式＋无 root 探针：全页渲染、无异常、无空白膨胀', (tester) async {
    _probeReply = const {
      'hasRoot': 'false',
      'rootErrorCode': 'no_su',
      'ebpfSupported': 'false',
      'ebpfErrorCode': 'no_bpf_fs',
      'zygiskPresent': 'false',
      'magiskVersion': '',
    };
    await _pumpPage(tester, appSetting: const AppSettingProps());

    expect(tester.takeException(), isNull);
    // Every row from the run-mode row down is present,
    // including both probe status rows.
    for (final label in [
      '运行模式',
      'Root 权限：不可用',
      'eBPF：不支持',
      '规则守护',
      'Zygisk DNS 增强',
      '未检测到 Zygisk',
      '动效反馈',
      '自动检查更新',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    // No ballooned blank: the whole section stays within a
    // sane height for six settings rows.
    final sectionHeight = tester.getSize(find.byType(SectionContainer)).height;
    expect(sectionHeight, lessThan(900), reason: 'sectionHeight=$sectionHeight');
  });

  testWidgets('Root 模式（TPROXY）＋有 root 探针：状态行与操作说明入口齐全', (tester) async {
    _probeReply = const {
      'hasRoot': 'true',
      'rootErrorCode': '',
      'ebpfSupported': 'true',
      'ebpfErrorCode': '',
      'zygiskPresent': 'true',
      'magiskVersion': '30.1',
    };
    await _pumpPage(
      tester,
      appSetting: const AppSettingProps(runMode: RunMode.tproxy),
    );

    expect(tester.takeException(), isNull);
    for (final label in ['运行模式', 'Root 权限：已获得', '规则守护', 'Zygisk DNS 增强']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    // The per-mode operation-guide entry renders in root
    // mode (T448) — it sits below the status row that used
    // to blow up the page.
    expect(find.text(appLocalizations.rootGuide), findsWidgets);
    final sectionHeight = tester.getSize(find.byType(SectionContainer)).height;
    expect(sectionHeight, lessThan(1000), reason: 'sectionHeight=$sectionHeight');
  });
}
