import 'dart:convert';

import 'package:angelamihomo/common/app_localizations.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/widgets/input.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// Excluded-domains page reported blank: the defaults must show
/// for a never-set config, a deliberate clear must stay cleared
/// (with an explained empty state + restore action), and corrupt
/// stored entries must not blank the page.
void main() {
  group('bypassDomainSafeFromJson', () {
    test('never set (null) seeds the built-in defaults', () {
      expect(bypassDomainSafeFromJson(null), defaultBypassDomain);
      expect(defaultBypassDomain, contains('localhost'));
      expect(defaultBypassDomain, contains('192.168.*'));
    });

    test('deliberately cleared ([]) is respected, not refilled', () {
      expect(bypassDomainSafeFromJson(const []), isEmpty);
    });

    test('custom list is kept verbatim', () {
      expect(bypassDomainSafeFromJson(['*.example.com', '10.*']), [
        '*.example.com',
        '10.*',
      ]);
    });

    test('blanks, legacy ::1 and duplicates are cleaned', () {
      expect(
        bypassDomainSafeFromJson(['', '  ', '::1', 'localhost', 'LOCALHOST']),
        ['localhost'],
      );
    });

    test('non-empty list cleaning to nothing reseeds defaults', () {
      expect(bypassDomainSafeFromJson(['', '::1']), defaultBypassDomain);
    });

    test('NetworkProps round-trip: missing key defaults, [] stays', () {
      final missing = NetworkProps.fromJson(
        json.decode('{"systemProxy":true}') as Map<String, Object?>,
      );
      expect(missing.bypassDomain, defaultBypassDomain);
      final cleared = NetworkProps.fromJson(
        json.decode('{"bypassDomain":[]}') as Map<String, Object?>,
      );
      expect(cleared.bypassDomain, isEmpty);
      final fresh = const NetworkProps();
      expect(fresh.bypassDomain, defaultBypassDomain);
    });
  });

  group('ListInputPage empty/default rendering', () {
    setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

    Widget host(Widget child) => MaterialApp(home: Scaffold(body: child));

    testWidgets('default entries all render', (tester) async {
      await tester.pumpWidget(
        host(
          ListInputPage(
            title: '排除域名',
            items: defaultBypassDomain,
            titleBuilder: (item) => Text(item),
            onChange: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('*.jd.com'), findsOneWidget);
      expect(find.text('localhost'), findsOneWidget);
    });

    testWidgets('duplicate stored values do not blank the page', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          ListInputPage(
            title: '排除域名',
            items: const ['localhost', 'localhost'],
            titleBuilder: (item) => Text(item),
            onChange: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('localhost'), findsNWidgets(2));
    });

    testWidgets('empty list explains itself and offers restore', (
      tester,
    ) async {
      var restored = false;
      await tester.pumpWidget(
        host(
          ListInputPage(
            title: '排除域名',
            items: const [],
            emptyDescription: appLocalizations.bypassDomainEmptyDesc,
            emptyActionLabel: appLocalizations.restoreDefaults,
            onEmptyAction: () => restored = true,
            titleBuilder: (item) => Text(item),
            onChange: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text(appLocalizations.noData), findsOneWidget);
      expect(find.text(appLocalizations.bypassDomainEmptyDesc), findsOneWidget);
      await tester.tap(find.text(appLocalizations.restoreDefaults));
      expect(restored, isTrue);
    });

    testWidgets('map input page entries render (same key bug)', (tester) async {
      await tester.pumpWidget(
        host(
          MapInputPage(
            title: 'x',
            map: const {'a.example.com': '1.1.1.1'},
            titleBuilder: (item) => Text(item.key),
            onChange: (_) {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('a.example.com'), findsOneWidget);
    });

    testWidgets('generic empty list still explains the + action', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          ListInputPage(
            title: 'x',
            items: const [],
            titleBuilder: (item) => Text(item),
            onChange: (_) {},
          ),
        ),
      );
      expect(find.text(appLocalizations.listEmptyDesc), findsOneWidget);
    });
  });
}
