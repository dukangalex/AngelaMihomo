// T672 regression (combined11 dual check): weak-network
// adaptation logic, switch and guide shipped, but the only
// entry sat in the proxies advanced-settings sheet behind
// the overflow menu — a whole-interface search never found
// it. The settings page's network section now carries the
// same shared WeakNetworkItem row (and settings search
// indexes it), beside basic config / other settings. This
// pins reachability, the live tier text, the off switch,
// and the ⓘ guide button on the settings page, plus the
// original advanced-sheet home still carrying the row.

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/advanced_settings.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() {
    WeakNetworkMonitor.instance.resetForTest();
    debouncer.cancel(FunctionTag.applyProfile);
  });

  Future<ProviderContainer> pump(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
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
          home: Consumer(
            builder: (context, ref, _) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              globalState.appController = AppController(context, ref);
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('settings page carries the weak-network row with live '
      'tier, switch and guide button', (tester) async {
    final container = await pump(tester, const ToolsView());
    expect(tester.takeException(), isNull);

    final item = find.byType(WeakNetworkItem);
    expect(item, findsOneWidget);
    expect(
      find.descendant(
        of: item,
        matching: find.text(appLocalizations.weakNetwork),
      ),
      findsOneWidget,
    );
    // Default on, no weak evidence yet: the tier reads normal.
    expect(container.read(weakNetworkEnabledProvider), isTrue);
    expect(find.text(appLocalizations.weakNetworkTierNormal), findsOneWidget);
    expect(
      find.descendant(of: item, matching: find.byIcon(Icons.info_outline)),
      findsOneWidget,
      reason: 'ⓘ jumps to the weak-network guide chapter',
    );

    // Weak evidence lands: the tier text follows the real
    // assessment, not a static label.
    WeakNetworkMonitor.instance.assessment.value = const WeakNetworkAssessment(
      tier: WeakNetworkTier.weak,
      sampleCount: 24,
      nodeCount: 6,
    );
    await tester.pump();
    expect(find.text(appLocalizations.weakNetworkTierWeak), findsOneWidget);
    expect(find.text(appLocalizations.weakNetworkTierNormal), findsNothing);

    // The switch turns adaptation off (config follows) and
    // the row falls back to its description.
    final toggle = find.descendant(of: item, matching: find.byType(Switch));
    expect(toggle, findsOneWidget);
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pump();
    debouncer.cancel(FunctionTag.applyProfile);
    expect(container.read(weakNetworkEnabledProvider), isFalse);
    expect(globalState.config.weakNetworkEnabled, isFalse);
    expect(find.text(appLocalizations.weakNetworkDesc), findsOneWidget);
    expect(find.text(appLocalizations.weakNetworkTierWeak), findsNothing);

    // Back on: the weak tier shows again.
    await tester.tap(toggle);
    await tester.pump();
    debouncer.cancel(FunctionTag.applyProfile);
    expect(container.read(weakNetworkEnabledProvider), isTrue);
    expect(globalState.config.weakNetworkEnabled, isTrue);
    expect(find.text(appLocalizations.weakNetworkTierWeak), findsOneWidget);
  });

  testWidgets('proxies advanced sheet still carries the same row', (
    tester,
  ) async {
    await pump(tester, const Scaffold(body: ProxiesAdvancedSettings()));
    expect(tester.takeException(), isNull);
    expect(find.byType(WeakNetworkItem), findsOneWidget);
    expect(find.text(appLocalizations.weakNetwork), findsOneWidget);
    expect(find.text(appLocalizations.weakNetworkTierNormal), findsOneWidget);
  });
}
