import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:angelamihomo/views/tailscale_guide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Guide ⓘ direct jump (2026-12-19 user video): tapping an
/// item's info icon opened the guide at the top chapter
/// instead of the matching one. The lazy ListView left far
/// chapters unbuilt, so their GlobalKey had no context and
/// ensureVisible silently no-opped. The page must land
/// directly on the requested chapter, with no scroll
/// animation overlapping the route transition.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // The app scaffold reads the global app state; seed
    // it the way the toolbox benches do.
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
  });

  testWidgets('tailscale guide lands directly on a far chapter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: const TailscaleGuidePage(
            initialSection: TailscaleGuideSection.logout,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);

    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));

    // The directory chip repeats the chapter title; the
    // chapter heading is the titleLarge one.
    final title = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.data == AppLocalizations.current.tailscaleGuideLogoutTitle &&
          widget.style?.fontSize == 22,
    );
    expect(title, findsOneWidget);
    final dy = tester.getTopLeft(title).dy;
    expect(dy, greaterThanOrEqualTo(0));
    expect(dy, lessThan(400));
  });
}
