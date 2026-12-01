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

/// T468 (user real-device report, 2026-12-01): the root
/// batch's rows on the application settings page "do not
/// fit the page's other rows" — they carried leading icons
/// and indented text blocks while the page's own rows
/// (auto-launch, auto-connect, background-hide, haptics)
/// are plain ListItem rows: no leading, title + subtitle
/// left-aligned, control on the right. The fix puts every
/// root row on the page's own pattern: same ListItem forms
/// without leading or dense shrink, and the operation-guide
/// entries become ListItem.next navigation rows (the
/// settings hub's form in lib/views/config/config.dart)
/// instead of loose text buttons under the rows.
///
/// These tests pin the structure on the same fork-Material
/// harness as t452: every tile under the three root items
/// has no leading and no dense flag, the old leading glyphs
/// are gone from the page, the guide entries are chevron
/// navigation rows, and every functional row (mode picker,
/// probe status rows, both switches) is still present.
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
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

List<ListTile> _tilesUnder(WidgetTester tester, Finder ancestor) {
  return tester
      .widgetList<ListTile>(
        find.descendant(of: ancestor, matching: find.byType(ListTile)),
      )
      .toList();
}

void _expectPagePattern(WidgetTester tester, Finder ancestor, String name) {
  final tiles = _tilesUnder(tester, ancestor);
  expect(tiles, isNotEmpty, reason: '$name renders tiles');
  for (final tile in tiles) {
    expect(tile.leading, isNull, reason: '$name tile has no leading');
    expect(tile.dense, isNot(isTrue), reason: '$name tile is not dense');
  }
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

  testWidgets('Root 区三行与全页同版型: 无前导图标、无 dense、说明为导航行', (tester) async {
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

    // The page pattern, asserted on the root items and on a
    // pre-existing row alike: no leading, no dense shrink.
    _expectPagePattern(tester, find.byType(RunModeItem), 'RunModeItem');
    _expectPagePattern(
      tester,
      find.byType(RootDaemonWatchItem),
      'RootDaemonWatchItem',
    );
    _expectPagePattern(
      tester,
      find.byType(ZygiskEnhanceItem),
      'ZygiskEnhanceItem',
    );
    _expectPagePattern(
      tester,
      find.byType(NavBarHapticFeedbackItem),
      'NavBarHapticFeedbackItem (page baseline)',
    );

    // The old leading glyphs are gone from the whole page.
    for (final glyph in [
      Icons.alt_route_outlined,
      Icons.fact_check_outlined,
      Icons.shield_outlined,
      Icons.dns_outlined,
      Icons.extension_outlined,
      Icons.menu_book_outlined,
    ]) {
      expect(find.byIcon(glyph), findsNothing, reason: '$glyph');
    }

    // Functional rows all present (function table intact):
    // mode picker, both probe status rows with their exact
    // status texts, both switches.
    for (final label in [
      '运行模式',
      'Root 权限：不可用',
      'eBPF：不支持',
      '规则守护',
      'Zygisk DNS 增强',
      '未检测到 Zygisk',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(
      find.descendant(
        of: find.byType(RootDaemonWatchItem),
        matching: find.byType(Switch),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ZygiskEnhanceItem),
        matching: find.byType(Switch),
      ),
      findsOneWidget,
    );

    // Guide entries are navigation rows now: a tile titled
    // 操作说明 whose trailing is the settings chevron, under
    // both items that carry one in VPN mode.
    for (final itemType in [RootDaemonWatchItem, ZygiskEnhanceItem]) {
      final guideTiles = _tilesUnder(tester, find.byType(itemType)).where((
        tile,
      ) {
        final title = tile.title;
        return title is Text && title.data == appLocalizations.rootGuide;
      }).toList();
      expect(guideTiles, hasLength(1), reason: '$itemType guide row');
      final trailing = guideTiles.single.trailing;
      expect(trailing, isA<Icon>(), reason: '$itemType guide trailing');
      expect(
        (trailing as Icon).icon,
        Icons.chevron_right_rounded,
        reason: '$itemType guide chevron',
      );
    }
    // No guide row under the run-mode item while in VPN mode
    // (it appears only for root modes, as before).
    final runModeGuide = _tilesUnder(tester, find.byType(RunModeItem)).where((
      tile,
    ) {
      final title = tile.title;
      return title is Text && title.data == appLocalizations.rootGuide;
    });
    expect(runModeGuide, isEmpty);
  });

  testWidgets('Root 模式: 运行模式行下同样有导航行形态的操作说明', (tester) async {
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

    _expectPagePattern(tester, find.byType(RunModeItem), 'RunModeItem');
    final guideTiles = _tilesUnder(tester, find.byType(RunModeItem)).where((
      tile,
    ) {
      final title = tile.title;
      return title is Text && title.data == appLocalizations.rootGuide;
    }).toList();
    expect(guideTiles, hasLength(1));
    final trailing = guideTiles.single.trailing;
    expect(trailing, isA<Icon>());
    expect((trailing as Icon).icon, Icons.chevron_right_rounded);
    // Three guide entries on the page in root mode, as
    // before the re-patterning (mode, daemon, zygisk).
    expect(find.text(appLocalizations.rootGuide), findsNWidgets(3));
  });
}
