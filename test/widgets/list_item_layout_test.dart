import 'package:angelamihomo/widgets/list.dart';
import 'package:angelamihomo/widgets/setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// Layout ruling 2026-12-22: ⓘ on the title row hugging the
// item name; subtitle full width below it. The small-print
// sweep (2026-12-23) made wrapping the default so long
// subtitles stay readable instead of shrinking to ant
// size; the one-line shrink seat remains opt-in via
// subtitleWrap: false.
void main() {
  testWidgets('info button hugs title, subtitle wraps full width', (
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
    // width and wrapping at normal size (more than one line
    // for this long copy), never shrinking to fit.
    expect(subtitleRect.top, greaterThan(titleRect.bottom - 4));
    expect(subtitleRect.width, greaterThan(300));
    expect(subtitleRect.height, greaterThan(24));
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

  // Settings layout ruling 2026-12-24: the subtitle
  // never occupies the leading identifier slot; it
  // aligns with the title's left edge.
  testWidgets('subtitle indents past the leading icon slot', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            child: ListItem(
              leading: const Icon(Icons.dark_mode_outlined),
              title: const Text('深色模式'),
              subtitle: const Text('跟随系统外观自动切换'),
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final titleRect = tester.getRect(find.text('深色模式'));
    final subtitleRect = tester.getRect(find.text('跟随系统外观自动切换'));
    final iconRect = tester.getRect(find.byIcon(Icons.dark_mode_outlined));
    expect((subtitleRect.left - titleRect.left).abs(), lessThan(1));
    expect(subtitleRect.left, greaterThan(iconRect.right));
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
