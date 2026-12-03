import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T435 reopen, items 7/8 (user ruling 2026-11-30, item 7
/// as superseded the same day): the subscription card is
/// a fixed homepage fixture — out of the catalog and the
/// wall entirely, so stored layouts drop its name on
/// decode — and the media unlock card takes the resize:
/// wider forms show the pinned platforms in two columns,
/// taller forms stack more of them, the refresh button
/// re-checking exactly what is displayed (the card's
/// standing rule, now size-dependent).
///
/// T511/T512 (user, 2026-12-02): the unlock card retires
/// into the hero's left side entry and the subscription
/// card into the satellite — the resize tests below cover
/// what remains: the decode rules and the catalog's one
/// surviving tile, which is fixed-form (one size, no
/// resize handle).
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

const _pinned8 = [
  MediaPlatform.reddit,
  MediaPlatform.gemini,
  MediaPlatform.cloudflare,
  MediaPlatform.openai,
  MediaPlatform.claude,
  MediaPlatform.grok,
  MediaPlatform.netflix,
  MediaPlatform.youtube,
];

void _setupGlobalState({List<MediaPlatform> pinned = const []}) {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    version: 0,
    viewSize: const Size(393, 873),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    appSetting: AppSettingProps(pinnedMediaPlatforms: pinned),
    proxiesStyle: defaultProxiesStyle,
  );
}

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('zh'),
    theme: ThemeData(
      fontFamily: 'NotoSansSC',
      extensions: [
        ZodiacThemeExtension.of(
          resolveZodiacTheme('sagittarius'),
          Brightness.dark,
        ),
      ],
    ),
    localizationsDelegates: const [AppLocalizations.delegate],
    home: Scaffold(
      body: Builder(
        builder: (context) {
          globalState.theme = CommonTheme.of(context, 1);
          globalState.measure = Measure.of(context, 1);
          return DashboardWidgetMetrics(
            unitHeight: 84,
            spacing: 12,
            columns: 8,
            child: home,
          );
        },
      ),
    ),
  );
}

void main() {
  group('T435 reopen 条目 7/8：尺寸目录口径', () {
    test('订阅卡退出目录：存量布局解码时被丢弃', () {
      expect(
        DashboardWidget.values.map((item) => item.name),
        isNot(contains('subscription')),
      );
      expect(dashboardWidgetsSafeFromJson(['subscription', 'wakelockSwitch']), [
        DashboardWidget.wakelockSwitch,
      ]);
      // T511/T512: the unlock card and the toolbox shortcut
      // retire into the hero's side entries — their names
      // decode away like the subscription's.
      expect(
        mobileDashboardWidgetsSafeFromJson([
          'subscription',
          'connectivityTest',
          'toolboxShortcut',
          'wakelockSwitch',
        ]),
        [DashboardWidget.wakelockSwitch],
      );
    });

    test('末卡固定形态：单档、不可变形', () {
      expect(DashboardWidget.wakelockSwitch.sizes, [
        DashboardTileSize.small,
      ]);
      expect(DashboardWidget.wakelockSwitch.resizable, isFalse);
      expect(
        resolveDashboardSize(DashboardWidget.wakelockSwitch, const {
          'wakelockSwitch': 'large',
        }),
        DashboardTileSize.small,
      );
    });
  });

  testWidgets('编辑态：固定形态卡无变形钮（删除钮在）', (tester) async {
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 873);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    _setupGlobalState();
    // T511/T512: the catalog holds one fixed-form tile now
    // — the unlock card that used to carry the ⤢ retired
    // into the hero's left side entry.
    final items = <DashboardTile>[
      (widget: DashboardWidget.wakelockSwitch, size: DashboardTileSize.small),
    ];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _app(
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: EditableGrid<DashboardTile>(
              items: items,
              editing: true,
              crossAxisCount: 8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              keyOf: (tile) => tile.widget.family,
              crossAxisCellCountOf: (tile) => tile.size.cross * 4,
              itemBuilder: (_, tile) => buildDashboardTile(tile),
              canResize: (tile) => tile.widget.resizable,
              onResize: (_) {},
              canDelete: (tile) => tile.widget.widget.isDeletable,
              onDelete: (_) {},
              onMove: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);

    // The grid keys its items with ValueKey(family) through
    // an Object-typed keyOf, so match on the key's value.
    Finder itemOf(DashboardWidget family) {
      return find.byWidgetPredicate(
        (widget) =>
            widget is GridItem && (widget.key as ValueKey?)?.value == family,
      );
    }

    final fixedItem = itemOf(DashboardWidget.wakelockSwitch);
    expect(fixedItem, findsOneWidget);
    // A fixed-form tile carries no ⤢; its delete badge is
    // untouched. (The subscription card is not in the wall
    // at all — see the decode test above.)
    expect(
      find.descendant(
        of: fixedItem,
        matching: find.byIcon(Icons.open_in_full_rounded),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: fixedItem,
        matching: find.byIcon(Icons.close_rounded),
      ),
      findsOneWidget,
    );

    // Drain the readout band's refresh ticks (see the drag
    // test) so no timer is left pending at teardown.
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
  });
}
