import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/widgets.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T410 (user, on the t403batch build): the hero's control row
/// — mode chip left, TUN + system-proxy switches right —
/// hugged the hero card's edges while the cards below inset
/// their content («这些太靠边了»). The row now takes the cards'
/// own content inset (StarRailSpace.md = 16, the very value the
/// subscription card declares as its horizontal padding).
/// This suite measures the alignment instead of eyeballing
/// it: in one column, hero over subscription card, the mode
/// chip's left edge must sit exactly on the subscription
/// card's content left edge (its wheel button), and the last
/// switch's right edge must sit the card's declared right
/// padding inside the shared card edge — difference 0 on both
/// ends, in both brightnesses, at 400dp and at 320dp. The
/// row's internal layout (T396/T397: chip left, switches
/// right, order unchanged) is pinned by the ordering check.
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async => AppLocalizations.load(const Locale('zh', 'CN')));

  for (final brightness in Brightness.values) {
    for (final width in [400.0, 320.0]) {
      testWidgets(
        'control row ends align with the subscription card content '
        'edges (${brightness.name}, ${width}dp)',
        (tester) async {
          await _loadRealFont(tester);
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = Size(width, 1500);
          addTearDown(tester.view.reset);
          globalState.appState = AppState(
            brightness: brightness,
            isInit: true,
            version: 0,
            viewSize: Size(width, 1500),
            requests: FixedList(maxLength),
            logs: FixedList(maxLogLength),
            traffics: FixedList(30),
            totalTraffic: Traffic(),
            systemUiOverlayStyle: const SystemUiOverlayStyle(),
          );
          globalState.config = Config(
            themeProps: const ThemeProps(themeMode: ThemeMode.system),
            currentProfileId: 'p1',
            profiles: [
              Profile(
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
              ),
            ],
            proxiesStyle: defaultProxiesStyle,
          );
          final container = ProviderContainer();
          addTearDown(container.dispose);
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: Consumer(
                builder: (context, ref, _) {
                  globalState.appController = AppController(context, ref);
                  return MaterialApp(
                    locale: const Locale.fromSubtags(
                      languageCode: 'zh',
                      countryCode: 'CN',
                    ),
                    supportedLocales: const [
                      Locale.fromSubtags(
                        languageCode: 'zh',
                        countryCode: 'CN',
                      ),
                    ],
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      ...GlobalMaterialLocalizations.delegates,
                    ],
                    theme: ThemeData(
                      fontFamily: 'NotoSansSC',
                      extensions: [
                        ZodiacThemeExtension.of(
                          resolveZodiacTheme('sagittarius'),
                          brightness,
                        ),
                      ],
                    ),
                    home: Scaffold(
                      body: Builder(
                        builder: (context) {
                          globalState.theme = CommonTheme.of(context, 1);
                          globalState.measure = Measure.of(context, 1);
                          return const Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              OrbitHomeHero(),
                              SizedBox(height: 12),
                              SubscriptionCard(),
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
          await tester.pump();
          await tester.pump();
          expect(tester.takeException(), isNull);

          final heroRect = tester.getRect(find.byType(OrbitHomeHero));
          final card = tester.widget<CommonCard>(find.byType(CommonCard));
          final cardRect = tester.getRect(find.byType(CommonCard));

          // Premise: hero and card share the page's outer edges,
          // and the card's declared content inset is the shared
          // token the control row now takes.
          expect(heroRect.left, cardRect.left);
          expect(heroRect.right, cardRect.right);
          expect(card.padding?.left, StarRailSpace.md);
          expect(card.padding?.right, StarRailSpace.md);

          // Left end: the mode chip is the bottom-most pill in
          // the hero; the subscription card's content starts at
          // its wheel button. The two left edges must coincide.
          final pillFinder = find.descendant(
            of: find.byType(OrbitHomeHero),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is BoxDecoration &&
                  (w.decoration as BoxDecoration).borderRadius ==
                      BorderRadius.circular(StarRailRadius.pill),
            ),
          );
          final pillRects = [
            for (var i = 0; i < pillFinder.evaluate().length; i++)
              tester.getRect(pillFinder.at(i)),
          ];
          expect(pillRects, isNotEmpty);
          pillRects.sort((a, b) => a.top.compareTo(b.top));
          final chipRect = pillRects.last;
          final wheelRect = tester.getRect(
            find
                .descendant(
                  of: find.byType(SubscriptionCard),
                  matching: find.byType(IconButton),
                )
                .first,
          );
          expect(
            chipRect.left - wheelRect.left,
            closeTo(0, 0.5),
            reason: 'mode chip left edge on the card content left edge',
          );
          expect(chipRect.left - heroRect.left, closeTo(StarRailSpace.md, 0.5));

          // Right end: the last switch (system proxy) must end
          // the card's declared right padding inside the edge.
          final switches = find.descendant(
            of: find.byType(OrbitHomeHero),
            matching: find.byType(Switch),
          );
          expect(switches, findsNWidgets(2));
          final lastSwitchRect = tester.getRect(switches.last);
          expect(
            heroRect.right - lastSwitchRect.right,
            closeTo(card.padding!.right, 0.5),
            reason: 'system-proxy switch right edge on the card '
                'content right edge',
          );

          // Order preserved (T396/T397): chip, TUN, system proxy.
          final firstSwitchRect = tester.getRect(switches.first);
          expect(chipRect.center.dx, lessThan(firstSwitchRect.center.dx));
          expect(
            firstSwitchRect.center.dx,
            lessThan(lastSwitchRect.center.dx),
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
