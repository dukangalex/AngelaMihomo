import 'dart:ui' show PointerDeviceKind;

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/a11y.dart';
import 'package:angelamihomo/widgets/capsule_tab_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T526 locking tests for the floating capsule tab bar
/// (successor of the T371 orbit-rail tests): every
/// face's name is always on screen in the full capsule,
/// a tap reports the tapped face's index, and the
/// minimizer scope follows the T614 D dwell policy
/// (5s without genuine interaction minimises the bar
/// to the current face's pill; interaction restores).
void main() {
  final labels = [
    PageLabel.dashboard,
    PageLabel.proxies,
    PageLabel.profiles,
    PageLabel.connections,
    PageLabel.tools,
    PageLabel.palace,
  ];

  List<NavigationItem> items() => [
    for (final label in labels)
      NavigationItem(
        icon: const Icon(Icons.circle),
        label: label,
        builder: (_) => const SizedBox.shrink(),
      ),
  ];

  Future<void> pumpBar(
    WidgetTester tester, {
    required int currentIndex,
    required ValueChanged<int> onTap,
    Brightness brightness = Brightness.dark,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            bottomNavigationBar: CapsuleTabBar(
              navigationItems: items(),
              selectedIndex: currentIndex,
              onTabChange: onTap,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  // The bar renders each face's name twice in the
  // tree — once in the full row and once in the
  // minimised pill — with opacities cross-fading
  // between them. Since the 12.5 small-print floor
  // both layers share one font size, so the finders
  // separate them by key.
  Finder itemLabel(String name) => find.byKey(Key('capsule-face-label-$name'));
  Finder pillLabel(String name) => find.byKey(const Key('capsule-mini-label'));

  testWidgets('all six face names are visible at once', (tester) async {
    await pumpBar(tester, currentIndex: 0, onTap: (_) {});
    for (final label in labels) {
      expect(itemLabel(label.localizedName), findsOneWidget, reason: '$label');
    }
  });

  testWidgets('tapping a face reports its index', (tester) async {
    int? tapped;
    await pumpBar(tester, currentIndex: 0, onTap: (i) => tapped = i);
    await tester.tap(itemLabel(PageLabel.palace.localizedName));
    expect(tapped, 5);
    await tester.tap(itemLabel(PageLabel.profiles.localizedName));
    expect(tapped, 2);
  });

  testWidgets('floating glass capsule: rim, frost, ellipse highlight', (
    tester,
  ) async {
    await pumpBar(tester, currentIndex: 0, onTap: (_) {});
    // Combined22: near-clear floating capsule with a
    // hairline rim and inner top highlight over a
    // backdrop blur, selected ellipse highlight, no
    // bar-wide shadow; zodiac palette unchanged.
    expect(
      find.byWidgetPredicate((w) => w.runtimeType.toString() == 'GlassSurface'),
      findsNothing,
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    final frost = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(BackdropFilter),
        matching: find.byType(DecoratedBox),
      ),
    );
    final frostDecoration = frost.decoration as BoxDecoration;
    final frostGradient = frostDecoration.gradient! as LinearGradient;
    expect(
      frostGradient.colors.last.a,
      closeTo(0.22, 0.001),
      reason: 'dark frost alpha',
    );
    expect(
      frostGradient.colors.first.a,
      greaterThan(frostGradient.colors.last.a),
      reason: 'inner top highlight',
    );
    expect(frostDecoration.border, isNotNull, reason: 'hairline rim');
    expect(frostDecoration.boxShadow, isNull);
    // The ellipse highlight is the travelling lens
    // behind the faces (report batch 2) — gradient +
    // hairline, no shadow (lightness ruling); faces
    // themselves stay transparent so the lens reads
    // through while travelling.
    final lens = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((d) => d.decoration)
        .whereType<BoxDecoration>()
        .where((d) => d.gradient != null && d.border != null)
        .toList();
    expect(lens.length, greaterThanOrEqualTo(2), reason: 'frost + lens');
    expect(lens.every((d) => d.boxShadow == null), isTrue);
    BoxDecoration faceDecoration(String name) => tester
        .widgetList<Container>(
          find.ancestor(of: itemLabel(name), matching: find.byType(Container)),
        )
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .first;
    final selected = faceDecoration(PageLabel.dashboard.localizedName);
    expect(selected.color, Colors.transparent);
    expect(selected.gradient, isNull);
    final idle = faceDecoration(PageLabel.proxies.localizedName);
    expect(idle.color, Colors.transparent);
    expect(idle.gradient, isNull);
    expect(idle.boxShadow, isNull);
  });

  testWidgets('desktop dock: capped width, large faces, hover reports', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final hovers = <(int, bool)>[];
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            bottomNavigationBar: CapsuleTabBar(
              navigationItems: items(),
              selectedIndex: 0,
              onTabChange: (_) {},
              maxWidth: 780,
              largeFaces: true,
              onFaceHover: (index, hovering) => hovers.add((index, hovering)),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // The capsule seats centred at its cap instead of
    // stretching across the wide window, at dock
    // height, with the large face label size.
    final bar = tester.getSize(find.byType(CapsuleTabBar));
    expect(bar.width, 1920);
    final frost = find.byType(BackdropFilter);
    expect(tester.getSize(frost).width, 780);
    expect(tester.getSize(frost).height, CapsuleTabBar.dockBarHeight);
    expect(tester.getCenter(frost).dx, closeTo(960, 1), reason: 'dock centred');
    final dockLabel = find.byWidgetPredicate(
      (w) =>
          w is Text &&
          w.data == PageLabel.tools.localizedName &&
          w.style?.fontSize == 12.5,
    );
    expect(dockLabel, findsWidgets);
    // Hovering a face reports enter and exit with its
    // index (the shell raises the settings panel).
    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await gesture.moveTo(tester.getCenter(dockLabel.first));
    await tester.pump();
    expect(hovers, contains((4, true)));
    await gesture.moveTo(const Offset(10, 10));
    await tester.pump();
    expect(hovers, contains((4, false)));
  });

  testWidgets('frost tint stays translucent in light too', (tester) async {
    await pumpBar(
      tester,
      currentIndex: 0,
      onTap: (_) {},
      brightness: Brightness.light,
    );
    final frost = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(BackdropFilter),
        matching: find.byType(DecoratedBox),
      ),
    );
    final frostGradient =
        (frost.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(
      frostGradient.colors.last.a,
      closeTo(0.30, 0.001),
      reason: 'light frost alpha',
    );
    // Idle labels keep the stepped-up ink so they win
    // over blurred list text behind the frost.
    final idleLabel = tester.widget<Text>(
      itemLabel(PageLabel.proxies.localizedName),
    );
    expect(idleLabel.style?.color?.a, closeTo(0.70, 0.001));
  });

  testWidgets('minimised scope shows only the current face pill', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: Scaffold(
            bottomNavigationBar: CapsuleBarScope(
              minimized: true,
              restore: () {},
              child: CapsuleTabBar(
                navigationItems: items(),
                selectedIndex: 1,
                onTabChange: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    // The current face's name rides the pill at full
    // opacity while the full row (including the same
    // face's item label) is faded out completely.
    final pill = pillLabel(PageLabel.proxies.localizedName);
    expect(pill, findsOneWidget);
    double opacityOf(Finder target) => tester
        .widgetList<Opacity>(
          find.ancestor(of: target, matching: find.byType(Opacity)),
        )
        .first
        .opacity;
    expect(opacityOf(pill), 1);
    expect(opacityOf(itemLabel(PageLabel.proxies.localizedName)), 0);
    expect(opacityOf(itemLabel(PageLabel.dashboard.localizedName)), 0);
  });

  testWidgets('narrow bar: longest locales fully shown, no ellipsis', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    for (final locale in [
      const Locale('en'),
      const Locale('ru'),
      const Locale('fa'),
    ]) {
      await AppLocalizations.load(locale);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: ThemeData(brightness: Brightness.dark),
            locale: locale,
            localizationsDelegates: const [AppLocalizations.delegate],
            home: Scaffold(
              bottomNavigationBar: CapsuleTabBar(
                navigationItems: items(),
                selectedIndex: 0,
                onTabChange: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull, reason: '$locale');
      for (final label in labels) {
        final finder = itemLabel(label.localizedName);
        expect(finder, findsOneWidget, reason: '$locale $label');
        final text = tester.widget<Text>(finder);
        expect(
          text.overflow,
          isNot(TextOverflow.ellipsis),
          reason: '$locale $label must not ellipsise',
        );
        // Six faces in 320px: the shrunk label fits its
        // slot whole instead of truncating. ShrinkWrapText
        // replaced the unbounded FittedBox (combined31):
        // shrink to the documented floor, never ellipsise.
        final box = find.ancestor(
          of: finder,
          matching: find.byType(ShrinkWrapText),
        );
        expect(box, findsOneWidget, reason: '$locale $label fitted');
        expect(
          tester.getSize(box).width,
          lessThanOrEqualTo(320 / 6),
          reason: '$locale $label fits its face',
        );
      }
    }
    await AppLocalizations.load(const Locale('zh'));
  });

  testWidgets('dwell minimises and interaction restores through the scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: CapsuleBarMinimizer(
            child: Scaffold(
              body: ListView.builder(
                itemCount: 60,
                itemBuilder: (_, i) => SizedBox(height: 48, child: Text('r$i')),
              ),
              bottomNavigationBar: CapsuleTabBar(
                navigationItems: items(),
                selectedIndex: 0,
                onTabChange: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    CapsuleBarScope scope() =>
        tester.widget<CapsuleBarScope>(find.byType(CapsuleBarScope));
    expect(scope().minimized, isFalse);
    // Scroll travel alone no longer minimises (the old
    // delta-accumulation mechanism is gone, T614 D):
    // a drag is interaction and keeps the bar full.
    await tester.drag(find.text('r10'), const Offset(0, -600));
    await tester.pump();
    expect(scope().minimized, isFalse);
    // Five idle seconds minimise it.
    await tester.pump(const Duration(seconds: 5, milliseconds: 100));
    expect(scope().minimized, isTrue);
    // A fresh interaction (a drag on the list) restores.
    await tester.drag(find.text('r20'), const Offset(0, 600));
    await tester.pump();
    expect(scope().minimized, isFalse);
  });

  testWidgets('lens spring: travels, stretches, settles on target face', (
    tester,
  ) async {
    await pumpBar(tester, currentIndex: 0, onTap: (_) {});
    double lensLeft() =>
        tester.getTopLeft(find.byKey(const Key('capsule-lens'))).dx;

    final startLeft = lensLeft();
    await pumpBar(tester, currentIndex: 5, onTap: (_) {});
    await tester.pump(const Duration(milliseconds: 90));
    final midLeft = lensLeft();
    expect(midLeft, greaterThan(startLeft), reason: 'lens travelling');
    final midTransform = tester
        .widgetList<Transform>(find.byType(Transform))
        .where((t) => t.transform.getMaxScaleOnAxis() > 1.01)
        .toList();
    expect(midTransform, isNotEmpty, reason: 'stretch while travelling');
    await tester.pumpAndSettle();
    final endLeft = lensLeft();
    expect(endLeft, greaterThan(midLeft));
    // Settled lens seats over the last face.
    final lastFace = tester.getTopLeft(
      itemLabel(PageLabel.palace.localizedName),
    );
    expect((endLeft - lastFace.dx).abs(), lessThan(80));
  });
}
