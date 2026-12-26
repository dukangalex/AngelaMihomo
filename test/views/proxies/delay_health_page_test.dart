// Health page video logic (2026-12-25): group chips on
// top, ranked member cards with score and grade word,
// settings behind the gear. Compact row rhythm.
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/delay_health.dart';
import 'package:angelamihomo/widgets/widgets.dart' show CommonCard;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class _Enabled extends DelayHistoryEnabled {
  @override
  bool build() => true;
}

class _Groups extends Groups {
  final List<Group> value;
  _Groups(this.value);
  @override
  List<Group> build() => value;
}

Group _group(String name, List<String> members, {String? now}) => Group(
  name: name,
  type: GroupType.Selector,
  now: now,
  all: [for (final m in members) Proxy(name: m, type: 'Selector')],
);

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  testWidgets('group chips, ranked cards, settings gear', (tester) async {
    globalState.config = Config(themeProps: defaultThemeProps);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 900),
      requests: FixedList(10),
      logs: FixedList(10),
      traffics: FixedList(10),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final groups = [
      _group('默认代理', ['美国', '链式落地'], now: '链式落地'),
      _group('链式落地', ['US node-01'], now: 'US node-01'),
      _group('美国', ['US node-02'], now: 'US node-02'),
      _group('YouTube', ['美国'], now: '美国'),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          delayHistoryEnabledProvider.overrideWith(() => _Enabled()),
          currentGroupsStateProvider.overrideWith(
            (ref) => GroupsState(value: groups),
          ),
          groupsProvider.overrideWith(() => _Groups(groups)),
          selectedMapProvider.overrideWith((ref) => const {}),
        ],
        child: MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
              StarRailTokens.forBrightness(Brightness.dark),
            ],
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, 1);
                return const DelayHealthView();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();

    // Chips for every group, default group selected.
    expect(find.text('默认代理'), findsWidgets);
    expect(find.text('YouTube'), findsOneWidget);
    // Ranked member cards of the default group, resolved
    // through sub-groups, current member checked.
    expect(find.text('美国'), findsWidgets);
    expect(find.text('→ US node-02'), findsOneWidget);
    expect(find.text('→ US node-01'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(find.textContaining('已评分'), findsOneWidget);
    final cardHeights = tester
        .widgetList(find.byType(CommonCard))
        .take(2)
        .map((w) => tester.getSize(find.byWidget(w)).height)
        .toSet();
    expect(cardHeights.length, 1, reason: 'member cards equal height');
    expect(tester.takeException(), isNull);

    // Settings live behind the gear.
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('健康度设置'), findsOneWidget);
    expect(find.text('记录测速历史'), findsOneWidget);
    expect(find.text('智能接管'), findsOneWidget);
    expect(find.text('切换灵敏度'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
