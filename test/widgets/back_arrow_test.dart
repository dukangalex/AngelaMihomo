import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/scaffold.dart';
import 'package:angelamihomo/widgets/sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T651 regression: settings subpages (scripts / providers) showed a
/// back arrow that did not respond to clicks on desktop, while every
/// explicit IconButton on the same page worked. The arrow was the
/// AppBar-implied BackButton; both scaffolds now supply an explicit
/// leading IconButton. These tests tap the arrow itself.
void main() {
  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(1280, 800),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  Future<void> pumpOpener(WidgetTester tester, Widget page) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(1280, 800);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [isMobileViewProvider.overrideWith((ref) => false)],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => page),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Root page carries no back arrow.
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('pushed CommonScaffold page: back arrow returns', (
    tester,
  ) async {
    await pumpOpener(
      tester,
      const CommonScaffold(title: 'sub', body: Text('sub body')),
    );
    expect(find.text('sub body'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('sub body'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('AdaptiveSheetScaffold with actions: back arrow returns', (
    tester,
  ) async {
    await pumpOpener(
      tester,
      AdaptiveSheetScaffold(
        type: SheetType.sideSheet,
        title: 'providers',
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.sync)),
        ],
        body: const Text('sheet body'),
      ),
    );
    expect(find.text('sheet body'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('sheet body'), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
