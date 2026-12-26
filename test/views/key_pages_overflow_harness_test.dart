import 'dart:io';

import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Key-pages overflow harness (chain.36 audit P1-1): the
/// toolbox inventory (incl. add-rule / rule-matching) and
/// long proxy/group names render without overflow at phone
/// and desktop widths in long-copy locales. Full-page
/// rendering of every page x width x locale is NOT covered
/// here and stays on the trial acceptance checklist.
void main() {
  const widths = [360.0, 430.0, 1280.0];
  const locales = [
    Locale('zh', 'CN'),
    Locale('en'),
    Locale('ru'),
    Locale('fa'),
  ];

  for (final locale in locales) {
    for (final width in widths) {
      testWidgets(
        'toolbox entries fit ${locale.languageCode} at $width',
        (tester) async {
          tester.view.physicalSize = Size(width, 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: AppLocalizations.delegate.supportedLocales,
              home: Builder(
                builder: (context) {
                  final l = AppLocalizations.of(context);
                  final entries = <(String, String)>[
                    (l.addRule, l.toolAddRuleDesc),
                    (l.routeTraceRules, l.toolRuleMatchDesc),
                    (l.dnsQuery, l.dnsQueryDesc),
                    (l.mrsLookup, l.mrsLookupDesc),
                    (l.speedTest, l.toolSpeedTestDesc),
                    (l.routeTrace, l.routeTraceDesc),
                  ];
                  return Scaffold(
                    body: ListView(
                      children: [
                        for (final (title, desc) in entries)
                          ListTile(
                            title: Text(title),
                            subtitle: Text(desc),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('long node name wraps whole, never ellipsises', (tester) async {
    const name =
        'Example City Premium Relay Node 01 Optimized Route '
        'With A Very Long Suffix That Keeps Going And Going';
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            child: EmojiText(name),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(EmojiText));
    // More than two lines tall at this width: it wrapped
    // instead of truncating into a fixed slot.
    expect(size.height, greaterThan(44));
  });

  test('proxy name seats carry no ellipsis; toolbox has four circled tools',
      () {
    final card = File('lib/views/proxies/card.dart').readAsStringSync();
    final nameSeat = card.substring(
      card.indexOf('_buildProxyNameText'),
      card.indexOf('_buildFooter'),
    );
    expect(nameSeat, isNot(contains('TextOverflow.ellipsis')));
    final toolbox = File('lib/views/toolbox.dart').readAsStringSync();
    for (final id in ['addRule', 'ruleMatch', 'dnsQuery', 'mrsLookup']) {
      expect(toolbox, contains("id: '$id'"), reason: id);
    }
  });
}
