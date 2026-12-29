import 'package:angelamihomo/widgets/magic_motion.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host({required bool reduced}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: const Scaffold(
        body: BlurFadeIn(
          delay: Duration(milliseconds: 90),
          child: Text('home'),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('blur-fade resolves to the untouched child', (tester) async {
    await tester.pumpWidget(_host(reduced: false));
    // Mid-entrance: filtered/transparent wrapper present.
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(ImageFiltered), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    // Steady state pays nothing: no filter, no opacity.
    expect(find.byType(ImageFiltered), findsNothing);
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('reduced motion renders child with no animation', (tester) async {
    await tester.pumpWidget(_host(reduced: true));
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
