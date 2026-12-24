// combined14 batch I (user ruling 2026-12-21): long-pressing
// the home title enters privacy mode — enter only. Leaving
// stays on the banner's tap-to-turn-off; a second long press
// while on must not unmask. Desktop right-click is the same
// entry, with a hover tooltip for discoverability. The Tools
// switch remains as the other entry.
import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/privacy.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(PrivacyMask.resetForTest);

  Future<void> pumpTitle(WidgetTester tester, {bool desktop = false}) async {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      isInit: true,
      version: 0,
      viewSize: const Size(411, 914),
      pageLabel: PageLabel.dashboard,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList<Traffic>(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          home: PrivacyMaskScope(
            child: Scaffold(
              appBar: AppBar(
                title: PrivacyTitleToggle(
                  showHintTooltip: desktop,
                  child: const Text('Angela Mihomo'),
                ),
              ),
              body: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('long press enters, banner syncs, second long press '
      'does not exit, banner tap exits', (tester) async {
    await pumpTitle(tester);
    expect(PrivacyMask.enabled.value, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);

    await tester.longPress(find.text('Angela Mihomo'));
    await tester.pump();
    expect(PrivacyMask.enabled.value, isTrue);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Enter-only: long-pressing again must not unmask.
    await tester.longPress(find.text('Angela Mihomo'));
    await tester.pump();
    expect(PrivacyMask.enabled.value, isTrue);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Exit is the banner, as before.
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(PrivacyMask.enabled.value, isFalse);
    expect(find.byIcon(Icons.visibility_off_outlined), findsNothing);
  });

  testWidgets('desktop right-click enters; hover tooltip present', (
    tester,
  ) async {
    await pumpTitle(tester, desktop: true);
    expect(find.byType(Tooltip), findsOneWidget);

    await tester.tap(find.text('Angela Mihomo'), buttons: kSecondaryButton);
    await tester.pump();
    expect(PrivacyMask.enabled.value, isTrue);
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);

    // Right-click again: still enter-only.
    await tester.tap(find.text('Angela Mihomo'), buttons: kSecondaryButton);
    await tester.pump();
    expect(PrivacyMask.enabled.value, isTrue);
  });

  test('original Tools switch entry and dashboard wiring remain', () {
    final tools = File('lib/views/tools.dart').readAsStringSync();
    expect(tools, contains('_PrivacyModeItem'));
    expect(tools, contains('PrivacyMask.enabled.value = value'));
    final dashboard = File(
      'lib/views/dashboard/dashboard.dart',
    ).readAsStringSync();
    expect(dashboard, contains('PrivacyTitleToggle('));
    expect(dashboard, contains('showHintTooltip: system.isDesktop'));
  });
}
