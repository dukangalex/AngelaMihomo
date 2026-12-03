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
      expect(
        mobileDashboardWidgetsSafeFromJson([
          'subscription',
          'connectivityTest',
        ]),
        [DashboardWidget.connectivityTest],
      );
    });

    test('解锁卡可变形：四档齐备', () {
      expect(DashboardWidget.connectivityTest.sizes, [
        DashboardTileSize.small,
        DashboardTileSize.wide,
        DashboardTileSize.tall,
        DashboardTileSize.large,
      ]);
      expect(DashboardWidget.connectivityTest.resizable, isTrue);
      expect(
        resolveDashboardSize(DashboardWidget.connectivityTest, const {
          'connectivityTest': 'large',
        }),
        DashboardTileSize.large,
      );
    });
  });

  testWidgets('编辑态：固定形态卡无变形钮（删除钮在）、解锁卡有变形钮', (tester) async {
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 873);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [todayTrafficProvider.overrideWith((ref) async => null)],
    );
    addTearDown(container.dispose);
    _setupGlobalState();
    final items = <DashboardTile>[
      (widget: DashboardWidget.wakelockSwitch, size: DashboardTileSize.small),
      (widget: DashboardWidget.connectivityTest, size: DashboardTileSize.small),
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
    final unlockItem = itemOf(DashboardWidget.connectivityTest);
    expect(fixedItem, findsOneWidget);
    expect(unlockItem, findsOneWidget);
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
    // Item 8: the unlock tile carries the ⤢ now.
    expect(
      find.descendant(
        of: unlockItem,
        matching: find.byIcon(Icons.open_in_full_rounded),
      ),
      findsOneWidget,
    );

    // Drain the readout band's refresh ticks (see the drag
    // test) so no timer is left pending at teardown.
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('解锁卡变形档位与内容适配：small 3、wide 6、tall 6、large 8 行', (tester) async {
    await _loadRealFont(tester);
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(393, 873);
    addTearDown(tester.view.reset);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    _setupGlobalState(pinned: _pinned8);

    Future<int> rowCount(DashboardTileSize? size) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _app(
            Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width:
                    size == DashboardTileSize.wide ||
                        size == DashboardTileSize.large
                    ? 361
                    : 174,
                child: MediaUnlockCard(size: size),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      var count = 0;
      for (final platform in _pinned8) {
        if (find.text(platform.defaultName).evaluate().isNotEmpty) {
          count++;
        }
      }
      return count;
    }

    expect(await rowCount(null), 3);
    expect(await rowCount(DashboardTileSize.small), 3);
    final smallHeight = tester.getRect(find.byType(MediaUnlockCard)).height;
    expect(await rowCount(DashboardTileSize.wide), 6);
    expect(await rowCount(DashboardTileSize.tall), 6);
    final tallHeight = tester.getRect(find.byType(MediaUnlockCard)).height;
    expect(await rowCount(DashboardTileSize.large), 8);

    // Taller forms are actually taller; the refresh button
    // is present on the largest form (it re-checks exactly
    // the displayed platforms — the card's one list drives
    // both the rows and the refresh).
    expect(smallHeight, greaterThan(0));
    expect(tallHeight, greaterThan(smallHeight));
    expect(find.byIcon(Icons.sync), findsOneWidget);
  });
}
