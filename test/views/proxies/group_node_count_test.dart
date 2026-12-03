import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/list.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T134: every group header on the proxies list shows its node count —
/// the number of members in the group's `all` list, nested groups
/// counted as members, empty groups showing 0.
List<Group> _fixtureGroups() {
  return const [
    Group(
      type: GroupType.Selector,
      name: '入口组',
      now: 'HK-02',
      all: [
        Proxy(name: 'HK-01', type: 'Trojan'),
        Proxy(name: 'HK-02', type: 'Trojan'),
      ],
    ),
    Group(
      type: GroupType.Selector,
      name: '出口组',
      now: 'US-01',
      all: [
        Proxy(name: 'US-01', type: 'Shadowsocks'),
        // A nested group counts as one member, not as its own members.
        Proxy(name: '入口组', type: 'Selector'),
      ],
    ),
    Group(
      type: GroupType.URLTest,
      name: '自动组',
      now: 'JP-01',
      all: [
        Proxy(name: 'JP-01', type: 'Vless'),
        Proxy(name: 'JP-02', type: 'Vless'),
        Proxy(name: 'REJECT', type: 'Reject'),
      ],
    ),
    Group(type: GroupType.Selector, name: '空组', all: []),
  ];
}

Future<void> _pumpList(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.appState = AppState(
    brightness: Brightness.light,
    version: 0,
    viewSize: const Size(400, 800),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: _fixtureGroups(),
    delayMap: const {},
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        selectedMap: {'入口组': 'HK-02', '出口组': 'US-01'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return const ProxiesListView();
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// T514: the user's real shape — a group whose selected entry is a
/// nested group named 默认代理 that carries an icon. On device the
/// selected name wrapped inside the fixed-height header (no
/// maxLines), burst the header and painted over the node rows; the
/// node count sat on that same sub-row and crowded it further.
const _defaultProxyIcon =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

List<Group> _userShapeGroups() {
  return const [
    Group(
      type: GroupType.Selector,
      name: '默认代理',
      icon: _defaultProxyIcon,
      now: '节点甲',
      all: [
        Proxy(name: '节点甲', type: 'Trojan'),
        Proxy(name: '节点乙', type: 'Trojan'),
      ],
    ),
    Group(
      type: GroupType.Selector,
      name: '主入口策略组',
      now: '默认代理',
      all: [
        Proxy(name: '默认代理', type: 'Selector'),
        Proxy(name: '直连节点', type: 'Vless'),
        Proxy(name: '备用节点', type: 'Vless'),
      ],
    ),
  ];
}

Future<void> _pumpUserShape(WidgetTester tester) async {
  tester.view.physicalSize = const Size(411, 914);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  globalState.appState = AppState(
    brightness: Brightness.light,
    version: 0,
    viewSize: const Size(411, 914),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: _userShapeGroups(),
    delayMap: const {},
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        selectedMap: {'主入口策略组': '默认代理', '默认代理': '节点甲'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: ThemeData(
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return const ProxiesListView();
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Finder _headerOf(String groupName) =>
    find.byKey(ValueKey('header_$groupName'));

Finder _emojiTextIn(Finder ancestor, String text) => find.descendant(
  of: ancestor,
  matching: find.byWidgetPredicate(
    (widget) => widget is EmojiText && widget.text == text,
  ),
);

void _expectSelectedSingleLine(Finder header) {
  final selected = _emojiTextIn(header, '默认代理');
  expect(selected, findsOneWidget, reason: 'selected name in header');
  final widget = selected.evaluate().single.widget as EmojiText;
  expect(widget.maxLines, 1, reason: 'selected name must not wrap');
  // One label line is ~20dp; a wrapped stack of the four characters
  // (the on-device failure) is several times that.
  final height = selected.evaluate().single.size?.height ?? 0;
  expect(height, lessThan(28), reason: 'selected name renders one line');
}

void _expectCount(String groupName, String text) {
  final header = find.byKey(ValueKey('header_$groupName'));
  expect(header, findsOneWidget, reason: 'header for $groupName');
  expect(
    find.descendant(of: header, matching: find.text(text)),
    findsOneWidget,
    reason: '$groupName should show "$text"',
  );
}

void main() {
  testWidgets('each group header shows its member count', (tester) async {
    await _pumpList(tester);
    _expectCount('入口组', '2 nodes');
    _expectCount('出口组', '2 nodes');
    _expectCount('自动组', '3 nodes');
    _expectCount('空组', '0 nodes');
  });

  testWidgets(
    'T514: node count shares the group-name row; selected name one line',
    (tester) async {
      await _pumpUserShape(tester);
      expect(tester.takeException(), isNull);
      final header = _headerOf('主入口策略组');
      expect(header, findsOneWidget);
      final name = _emojiTextIn(header, '主入口策略组');
      expect(name, findsOneWidget);
      final count = find.descendant(of: header, matching: find.text('3 nodes'));
      expect(count, findsOneWidget);
      final nameCenter = tester.getCenter(name);
      final countCenter = tester.getCenter(count);
      expect(
        (nameCenter.dy - countCenter.dy).abs(),
        lessThan(2),
        reason: 'node count sits on the group-name row',
      );
      _expectSelectedSingleLine(header);
    },
  );

  testWidgets(
    'T514: expanded header stays one line; rows fade in uniformly',
    (tester) async {
      await _pumpUserShape(tester);
      final header = _headerOf('主入口策略组');
      await tester.tap(
        find.descendant(of: header, matching: find.byType(CommonExpandIcon)),
      );
      // Mid-animation frames: no overflow error, and every row of
      // the expanding group shares a single fade value (the old
      // staggered intervals left later rows invisible in a blank
      // field and slid them into the header spacing).
      for (final step in [80, 80]) {
        await tester.pump(Duration(milliseconds: step));
        expect(tester.takeException(), isNull);
        final fades = tester
            .widgetList<FadeTransition>(
              find.descendant(
                of: find.byKey(const ValueKey('group_主入口策略组')),
                matching: find.byType(FadeTransition),
              ),
            )
            .toList();
        expect(fades, isNotEmpty, reason: 'expanding rows are fading in');
        final values = fades.map((f) => f.opacity.value).toSet();
        expect(values.length, 1, reason: 'rows share one uniform fade');
      }
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      _expectSelectedSingleLine(_headerOf('主入口策略组'));
    },
  );
}
