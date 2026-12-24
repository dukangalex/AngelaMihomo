import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/tailscale_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Guide layout (user-approved sample 2026-12-19): overview
/// card + chapter directory, one card per chapter, five-part
/// labels as pills with the default part highlighted, and
/// the everyday-uses sub-items as collapsible rows. The
/// chapter the info icon jumped to is outlined.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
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

  Future<void> pumpGuide(
    WidgetTester tester,
    TailscaleGuideSection section,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: TailscaleGuidePage(initialSection: section),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('overview, directory, pills and default bar render', (
    tester,
  ) async {
    await pumpGuide(tester, TailscaleGuideSection.what);
    final l10n = AppLocalizations.current;

    expect(find.text(l10n.tailscaleGuideOverviewTitle), findsOneWidget);
    expect(find.byType(ChoiceChip), findsWidgets);

    // Five-part labels are their own pills; the default part
    // is a highlighted bar carrying label and text together.
    expect(find.text('What it is'), findsWidgets);
    expect(find.textContaining('Default：'), findsWidgets);
    expect(find.textContaining('off. While off'), findsWidgets);

    // The jumped-to chapter card is the outlined one.
    final selected = tester
        .widgetList<CommonCard>(find.byType(CommonCard))
        .where((card) => card.isSelected)
        .toList();
    expect(selected, hasLength(1));
  });

  testWidgets('everyday-uses sub-items expand on tap', (tester) async {
    await pumpGuide(tester, TailscaleGuideSection.uses);

    final row = find.text('Use a local AI model on your computer');
    expect(row, findsOneWidget);
    expect(find.textContaining('start Ollama'), findsNothing);

    // Scroll the row clear of the floating top bar the
    // way a user would before tapping it (ensureVisible's
    // default top alignment parks it under the pill).
    await Scrollable.ensureVisible(tester.element(row), alignment: 0.2);
    await tester.pump();
    expect(tester.getRect(row).top, greaterThan(68));
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('start Ollama'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
