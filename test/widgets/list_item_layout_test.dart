import 'package:angelamihomo/widgets/list.dart';
import 'package:angelamihomo/widgets/setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// Layout ruling 2026-12-22: ⓘ on the title row hugging the
// item name; subtitle full width, one line, shrink to fit.
void main() {
  testWidgets('info button hugs title, subtitle one full-width line', (
    tester,
  ) async {
    const longSubtitle =
        'Eine sehr lange Beschreibung, die in sieben Sprachen '
        'nicht umbrechen und nicht überlaufen darf, sondern '
        'auf einer einzigen Zeile Platz finden muss.';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: ListItem.switchItem(
              title: const Text('Einstellungen'),
              subtitle: const Text(longSubtitle),
              trailing: GuideInfoButton(tooltip: 'guide', onTap: () {}),
              delegate: SwitchDelegate(value: true, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(find.text('Einstellungen'));
    final infoRect = tester.getRect(find.byType(GuideInfoButton));
    final subtitleRect = tester.getRect(find.text(longSubtitle));
    // ⓘ on the title row, immediately after the name.
    expect((infoRect.center.dy - titleRect.center.dy).abs(), lessThan(12));
    expect(infoRect.left - titleRect.right, lessThan(16));
    // Subtitle below the title row, spanning (nearly) the full
    // width on a single line: height of one scaled line only.
    expect(subtitleRect.top, greaterThan(titleRect.bottom - 4));
    expect(subtitleRect.width, greaterThan(300));
    expect(subtitleRect.height, lessThan(24));
  });

  testWidgets('long title and subtitle do not overflow narrow row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 280,
            child: ListItem.switchItem(
              title: const Text('A very long settings item name here'),
              subtitle: const Text(
                'A very long subtitle that must shrink onto one line',
              ),
              trailing: GuideInfoButton(tooltip: 'guide', onTap: () {}),
              delegate: SwitchDelegate(value: false, onChanged: (_) {}),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('switch pins to right edge under loose-width parent', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListItem.switchItem(
                  title: const Text('开机启动'),
                  subtitle: const Text('跟随系统自启动'),
                  delegate: SwitchDelegate(value: true, onChanged: (_) {}),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final itemRect = tester.getRect(find.byType(ListItem));
    final switchRect = tester.getRect(find.byType(Switch));
    expect(itemRect.width, 360);
    expect(itemRect.right - switchRect.right, lessThan(24));
  });
}
