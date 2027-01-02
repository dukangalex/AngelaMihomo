import 'package:angelamihomo/widgets/card.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// One-card ruling (2027-01-02): consecutive grouped
/// sections merge into ONE card with category titles
/// inside (Bettbox grouping voice).
void main() {
  testWidgets('generateListView merges sections into one card', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: generateListView([
            ...generateSection(
              title: 'General',
              items: const [ListItem(title: Text('Alpha'))],
            ),
            ...generateSection(
              title: 'FakeIP',
              items: const [
                ListItem(title: Text('Beta')),
                ListItem(title: Text('Gamma')),
              ],
            ),
          ]),
        ),
      ),
    );
    expect(find.byType(OneCardSections), findsOneWidget);
    expect(find.byType(SectionContainer), findsNothing);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('FakeIP'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Gamma'), findsOneWidget);
  });
}
