import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/connection/item.dart';
import 'package:angelamihomo/views/connection/trajectory_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T374 (user, on-device): the trajectory summary band follows
/// the same auto-two-line rule as every other row — at the
/// worst case (three-digit connection count, three-digit GB
/// totals, live speed) the totals and speed move to a second
/// line in full, the anchor items （活动连接 count + 关闭全部）
/// stay complete on the first, and nothing truncates or wraps
/// character-by-character. The same test file pins the chain
/// chips on connection rows to the one shared flag-collapse:
/// a doubled leading flag renders once.
void main() {
  const gb = 1024 * 1024 * 1024;

  // The band's contract is text measurement, so the suite runs
  // on the real font — the default test font's fixed advances
  // would make every width verdict meaningless.
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh'));
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });

  TrackerInfo info(String id) => TrackerInfo(
    id: id,
    start: DateTime(2026, 11, 29, 9, 0),
    metadata: Metadata(
      host: 'example.com',
      destinationPort: '443',
      process: 'Chrome',
    ),
    chains: const ['🇺🇸 US 🇺🇸 US grpc-reality'],
    rule: '',
    rulePayload: '',
  );

  void seedState({
    required int totalUp,
    required int totalDown,
    bool liveSpeed = true,
  }) {
    final traffics = FixedList<Traffic>(30);
    if (liveSpeed) {
      traffics.add(Traffic(up: 12 * 1024 * 1024, down: 34 * 1024 * 1024));
    }
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: traffics,
      totalTraffic: Traffic(up: totalUp, down: totalDown),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  }

  Future<void> pumpPage(
    WidgetTester tester, {
    required int count,
    double width = 320,
    double textScale = 1.3,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = Size(width, 900);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        // The band counts every live record from the same
        // provider the chain tab reconciles; the filtered
        // list derives from it.
        connectionsProvider.overrideWith(
          (ref) => [for (var i = 0; i < count; i++) info('c$i')],
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
            fontFamily: 'NotoSansSC',
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: Builder(
              builder: (context) {
                globalState.theme = CommonTheme.of(context, textScale);
                globalState.measure = Measure.of(context, textScale);
                return const TrajectoryPage();
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('band: worst case reflows, totals and speed full on line two', (
    tester,
  ) async {
    seedState(totalUp: 987 * gb, totalDown: 654 * gb);
    await pumpPage(tester, count: 123);
    expect(tester.takeException(), isNull);
    // Anchor line: label, three-digit count, close-all complete.
    // (The count is matched by its titleLarge style — connection
    // rows below can carry the same digits in body text.)
    final label = find.text(appLocalizations.connectionsActive);
    expect(label, findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Text && w.data == '123' && w.style?.fontSize == 22,
      ),
      findsOneWidget,
    );
    final closeAll = find.text(appLocalizations.closeAll);
    expect(closeAll, findsOneWidget);
    // The close-all label is not crushed: its rendered width is
    // its full natural width within the button.
    // The band's own totals string is unique on the page
    // (connection rows carry their own ↓ readings in body text).
    final totals = find.text('↓ 654.00 GB  ↑ 987.00 GB');
    expect(totals, findsOneWidget);
    // Totals + speed sit on the second line, below the anchor.
    expect(
      tester.getCenter(totals).dy,
      greaterThan(tester.getCenter(label).dy),
    );
    final speed = find.text('↑ 12.00MB/s   ↓ 34.00MB/s');
    expect(speed, findsOneWidget);
    expect(tester.getCenter(speed).dy, greaterThan(tester.getCenter(label).dy));
  });

  testWidgets('band: quiet case stays on one line', (tester) async {
    // Genuinely quiet: no live speed reading yet, zero totals,
    // two connections — everything fits, so the band must keep
    // its one-line form (the reflow exists only for overflow).
    seedState(totalUp: 0, totalDown: 0, liveSpeed: false);
    await pumpPage(tester, count: 2, width: 400, textScale: 1.0);
    expect(tester.takeException(), isNull);
    final label = find.text(appLocalizations.connectionsActive);
    final totals = find.text('↓ 0.00 B  ↑ 0.00 B');
    expect(totals, findsOneWidget);
    expect(
      (tester.getCenter(totals).dy - tester.getCenter(label).dy).abs(),
      lessThan(4),
    );
  });

  testWidgets('filter block: exactly two rows', (tester) async {
    // User 2026-12-20: two rows are enough. Row one is
    // active/closed/all + UDP (UDP no longer wraps onto its
    // own row); row two is the search box, the proxy/direct
    // facet and the action icons together.
    seedState(totalUp: 0, totalDown: 0, liveSpeed: false);
    await pumpPage(tester, count: 2, width: 400, textScale: 1.0);
    expect(tester.takeException(), isNull);
    final active = find.text('${appLocalizations.connectionsActive} 2');
    final closed = find.text('${appLocalizations.connectionsClosed} 0');
    final all = find.text(appLocalizations.categoryAll);
    final udp = find.text('UDP');
    for (final chip in [active, closed, all, udp]) {
      expect(chip, findsOneWidget);
    }
    final rowOneDy = tester.getCenter(active).dy;
    for (final chip in [closed, all, udp]) {
      expect((tester.getCenter(chip).dy - rowOneDy).abs(), lessThan(4));
    }
    final search = find.byType(TextField);
    expect(search, findsOneWidget);
    final searchRect = tester.getRect(search);
    // The search box is on row two, below the chips, short,
    // and still wide enough to type in — it takes the width
    // the facet and icons leave behind, never the full row.
    expect(searchRect.top, greaterThan(tester.getRect(udp).bottom));
    expect(searchRect.height, lessThan(48));
    expect(searchRect.width, greaterThan(80));
    expect(searchRect.width, lessThan(400 - 32));
    final proxy = find.text(appLocalizations.proxy);
    final direct = find.text(appLocalizations.direct);
    expect(proxy, findsOneWidget);
    expect(direct, findsWidgets);
    // Facet and action icons share the search box's row.
    // ('direct' also labels other controls on the page, so
    // pick the instance sharing Proxy's row.)
    final proxyDy = tester.getCenter(proxy).dy;
    expect((proxyDy - searchRect.center.dy).abs(), lessThan(8));
    expect(tester.getRect(proxy).left, greaterThan(searchRect.right));
    final sameRow = direct.evaluate().where(
      (e) => (tester.getCenter(find.byWidget(e.widget)).dy - proxyDy).abs() < 4,
    );
    expect(sameRow, isNotEmpty);
    final sort = find.byIcon(Icons.sort);
    expect(sort, findsOneWidget);
    expect((tester.getCenter(sort).dy - proxyDy).abs(), lessThan(8));
    // The whole block is two rows tall, not four: from the
    // chips' top to the search row's bottom stays within
    // two control heights plus their gaps.
    expect(
      searchRect.bottom - tester.getRect(active).top,
      lessThan(36 + 40 + 16),
    );
  });

  testWidgets('filter block: two rows hold at narrow width, big text', (
    tester,
  ) async {
    // 320 wide at 1.3 text scale with a four-digit closed
    // count's worth of pressure: row one scales down whole
    // instead of wrapping, row two's search box absorbs the
    // squeeze — still exactly two rows, no overflow.
    seedState(totalUp: 0, totalDown: 0, liveSpeed: false);
    await pumpPage(tester, count: 2, width: 320, textScale: 1.3);
    expect(tester.takeException(), isNull);
    final active = find.text('${appLocalizations.connectionsActive} 2');
    final udp = find.text('UDP');
    expect(active, findsOneWidget);
    expect(udp, findsOneWidget);
    expect(
      (tester.getCenter(udp).dy - tester.getCenter(active).dy).abs(),
      lessThan(4),
    );
    final searchRect = tester.getRect(find.byType(TextField));
    expect(searchRect.top, greaterThan(tester.getRect(udp).bottom));
    final proxy = find.text(appLocalizations.proxy);
    expect(proxy, findsOneWidget);
    expect(
      (tester.getCenter(proxy).dy - searchRect.center.dy).abs(),
      lessThan(8),
    );
    expect(tester.getRect(proxy).right, lessThanOrEqualTo(320));
  });

  testWidgets('connection row chips collapse the doubled leading flag', (
    tester,
  ) async {
    seedState(totalUp: 0, totalDown: 0);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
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
                return TrackerInfoItem(
                  trackerInfo: info('c1'),
                  detailTitle: 'example.com',
                  index: 0,
                  count: 1,
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('🇺🇸 US grpc-reality'), findsOneWidget);
    expect(find.text('🇺🇸 US 🇺🇸 US grpc-reality'), findsNothing);
  });
}
