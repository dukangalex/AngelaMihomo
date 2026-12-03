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

/// T341 regression: on a real device the T337 tiles rendered
/// their content flush against the card borders — the tile
/// title touched the left edge and the subscription card's
/// content ran to the card's right edge, reading as clipped /
/// overflowing. Root cause: those tiles pass their content
/// inset as CommonCard's `padding`, which CommonCard never
/// applied.
///
/// T350/T351 update: the exit-node tile is retired (its
/// presentation lives in the hero now) and the subscription
/// card shed its usage bar and speed-test button to the hero
/// and the traffic tile, so the inset assertions ride on the
/// surviving tiles; the T341 solid-face assertions are replaced
/// by the T350 rule — new and old tiles resolve the very same
/// glass background colour.
///
/// This pumps the dashboard's grid in the same composition
/// DashboardView builds (scroll view with 16dp side padding,
/// stretch column, 8-column editable grid, 12dp spacing) at
/// common phone logical widths, with the app's bundled
/// NotoSansSC loaded so text metrics match a device, and
/// asserts: no layout overflow anywhere, every tile inside the
/// padded column, and the tiles' content inset by the padding
/// they declare instead of flush with the card edge.
const _widths = [320.0, 360.0, 393.0, 412.0];

bool _fontLoaded = false;

/// Loads the bundled font with real async (testWidgets bodies run
/// in a fake-async zone where dart:io futures never complete).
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

Profile _profile() {
  return Profile(
    id: 'p1',
    label: 'Kitty Network(1)',
    url: 'https://example.com/sub',
    lastUpdateDate: DateTime(2026, 11, 28, 8, 0),
    autoUpdateDuration: defaultUpdateDuration,
    currentGroupName: 'GLOBAL',
    subscriptionInfo: SubscriptionInfo(
      upload: 977 * 1024,
      download: 2410 * 1024,
      total: 1024 * 1024 * 1024 * 1024,
      expire: DateTime(2027, 11, 22).millisecondsSinceEpoch ~/ 1000,
    ),
  );
}

Future<void> _pumpGrid(WidgetTester tester, double width) async {
  await _loadRealFont(tester);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(width, 1400);
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      // T366: the today-traffic provider now always queries the
      // core (no feature-switch short-circuit); this layout
      // harness has no core, so pin the readout to its no-data
      // state like the subscription-card suite does.
      todayTrafficProvider.overrideWith((ref) async => null),
    ],
  );
  addTearDown(container.dispose);
  globalState.appState = AppState(
    brightness: Brightness.dark,
    version: 0,
    viewSize: Size(width, 1400),
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    profiles: [_profile()],
    proxiesStyle: defaultProxiesStyle,
  );
  const spacing = 12.0;
  final tiles = <DashboardTile>[
    (widget: DashboardWidget.wakelockSwitch, size: DashboardTileSize.small),
    (widget: DashboardWidget.connectivityTest, size: DashboardTileSize.tall),
  ];
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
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
                spacing: spacing,
                columns: 8,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // T435 reopen: the subscription card is
                      // the fixed header above the wall now —
                      // pumped as one, exactly where the page
                      // puts it; its content-overflow checks
                      // below are unchanged.
                      const SubscriptionCard(),
                      const SizedBox(height: spacing),
                      EditableGrid<DashboardTile>(
                        items: tiles,
                        editing: false,
                        crossAxisCount: 8,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        keyOf: (tile) => tile.widget.family,
                        crossAxisCellCountOf: (tile) => tile.size.cross * 4,
                        itemBuilder: (_, tile) => buildDashboardTile(tile),
                      ),
                    ],
                  ),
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
}

void main() {
  for (final width in _widths) {
    testWidgets('default layout fits at ${width}dp wide', (tester) async {
      await _pumpGrid(tester, width);
      expect(tester.takeException(), isNull);

      // Every tile stays inside the padded content column.
      for (final type in [SubscriptionCard, WakelockSwitch, MediaUnlockCard]) {
        final tileRect = tester.getRect(find.byType(type));
        expect(tileRect.left, greaterThanOrEqualTo(16 - 0.5));
        expect(tileRect.right, lessThanOrEqualTo(width - 16 + 0.5));
      }

      // The subscription card's content stays inside the card,
      // inset by its declared padding (16dp), not flush with the
      // card's edge.
      final subRect = tester.getRect(find.byType(SubscriptionCard));
      final subLabel = tester.getRect(
        find
            .descendant(
              of: find.byType(SubscriptionCard),
              matching: find.byType(Text),
            )
            .first,
      );
      expect(
        subLabel.left,
        greaterThanOrEqualTo(subRect.left + 16 - 0.5),
        reason: 'subscription label must be inset from the card edge',
      );
      for (final element
          in find
              .descendant(
                of: find.byType(SubscriptionCard),
                matching: find.byType(Text),
              )
              .evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(
          rect.left,
          greaterThanOrEqualTo(subRect.left - 0.5),
          reason: 'subscription text paints left of its card: $rect',
        );
        expect(
          rect.right,
          lessThanOrEqualTo(subRect.right + 0.5),
          reason: 'subscription text paints right of its card: $rect',
        );
      }

      // T350 (supersedes the T341 solid faces): new and old tiles
      // resolve the very same glass background — one surface for
      // the whole page, so the watermark blurs behind every card
      // alike instead of striking through the new ones.
      final context = tester.element(find.byType(SubscriptionCard));
      Color? resolvedBackgroundOf(Type tileType) {
        final element = find
            .descendant(
              of: find.byType(tileType),
              matching: find.byType(CommonCard),
            )
            .evaluate()
            .first;
        return (element.widget as CommonCard).getBackgroundColor(
          context,
          const <WidgetState>{},
        );
      }

      expect(
        resolvedBackgroundOf(SubscriptionCard),
        resolvedBackgroundOf(WakelockSwitch),
      );
      expect(
        resolvedBackgroundOf(MediaUnlockCard),
        resolvedBackgroundOf(WakelockSwitch),
      );
    });
  }
}
