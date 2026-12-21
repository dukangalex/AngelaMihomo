import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/connection/chain_diagnosis_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// User video 2026-12-20: with ~25 policy groups the
/// preview-rule dialog's chip wrap spilled past the dialog,
/// covering cancel/confirm and running off-screen. The chip
/// area must scroll inside the dialog; actions and the
/// preview line stay pinned and reachable at phone size.
void main() {
  testWidgets('many groups: no overflow, actions pinned, chips scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final targets = [
      'GLOBAL',
      for (var i = 0; i < 29; i++) 'GroupNumber$i',
      'AveryLongPolicyGroupNameThatExceedsTheDialogWidthByFar',
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: const [Locale('en')],
        home: Scaffold(
          body: Center(
            child: AlertDialog(
              title: const Text('预览规则'),
              content: RulePreviewContent(
                targets: targets,
                target: 'GLOBAL',
                onSelected: (_) {},
                previewText: 'DOMAIN-SUFFIX,example.com,GLOBAL',
              ),
              actions: [
                TextButton(onPressed: () {}, child: const Text('取消')),
                FilledButton(onPressed: () {}, child: const Text('确定')),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Actions fully on-screen, not covered by chips.
    for (final label in ['取消', '确定']) {
      final rect = tester.getRect(find.text(label));
      expect(rect.bottom, lessThanOrEqualTo(640), reason: label);
      expect(rect.top, greaterThan(0), reason: label);
    }
    // Preview line pinned visible.
    expect(find.textContaining('DOMAIN-SUFFIX'), findsOneWidget);
    // Last chip reachable by scrolling the chip area.
    await tester.scrollUntilVisible(
      find.textContaining('AveryLongPolicyGroupName'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final chipRect = tester.getRect(
      find.textContaining('AveryLongPolicyGroupName'),
    );
    expect(chipRect.right, lessThanOrEqualTo(360));
    expect(chipRect.bottom, lessThanOrEqualTo(640));
  });
}
