import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:angelamihomo/views/proxies/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Group member sheet carries a whole-group delay-test button in
/// its header (user 2026-12-12): visible at top-right, shows
/// progress and disables while this group is being measured.
void main() {
  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(390, 844),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });
  tearDown(delayTestCoordinator.cancel);

  Future<void> pumpSheet(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sortedGroupProxiesProvider('', 'Alpha').overrideWithValue(const [
            Proxy(name: 'Node 1', type: 'Vless'),
            Proxy(name: 'Node 2', type: 'Snell'),
          ]),
        ],
        child: MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showGroupProxySheet(context, 'Alpha'),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('header shows delay-test button enabled when idle', (
    tester,
  ) async {
    await pumpSheet(tester);
    expect(find.text('Alpha'), findsWidgets);
    final button = find.byIcon(Icons.network_ping);
    expect(button, findsOneWidget);
    final iconButton = tester.widget<IconButton>(
      find.ancestor(of: button, matching: find.byType(IconButton)),
    );
    expect(iconButton.onPressed, isNotNull);
  });

  testWidgets('while this group tests, button shows progress disabled', (
    tester,
  ) async {
    await pumpSheet(tester);
    // Hold the coordinator in the testing state for this group.
    final gate = Completer<void>();
    final run = delayTestCoordinator.run('Alpha', () => gate.future);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.network_ping), findsNothing);
    delayTestCoordinator.cancel();
    await tester.pump();
    expect(find.byIcon(Icons.network_ping), findsOneWidget);
    gate.complete();
    await run;
  });
}
