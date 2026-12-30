import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/profiles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// combined52 regression to the simple model: no separate
/// routing page anywhere; the card menu carries the
/// existing override-rules entry, and the current card
/// itself carries the one managed switch (off = the
/// subscription as authored, on = China direct, elsewhere
/// proxy).
void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  group('profileWithScriptChoice (the shared binding write)', () {
    const base = Profile(id: 'p', autoUpdateDuration: Duration.zero);

    test('a fresh profile defaults to no script and stays off', () {
      expect(base.managed, isFalse);
      expect(base.scriptId, isNull);
      expect(base.runsManagedScript, isFalse);
      final untouched = profileWithScriptChoice(base, null);
      expect(untouched.managed, isFalse);
      expect(untouched.scriptId, isNull);
    });

    test('choosing managed sets the flag and clears any library binding', () {
      final withLibrary = base.copyWith(scriptId: 'user-1');
      final chosen = profileWithScriptChoice(withLibrary, managedScriptId);
      expect(chosen.managed, isTrue);
      expect(chosen.scriptId, isNull);
      expect(chosen.runsManagedScript, isTrue);
    });

    test('choosing a library script clears the managed flag', () {
      final managed = base.copyWith(managed: true);
      final chosen = profileWithScriptChoice(managed, 'user-1');
      expect(chosen.managed, isFalse);
      expect(chosen.scriptId, 'user-1');
      expect(chosen.runsManagedScript, isFalse);
    });

    test('choosing none clears both (the menu toggle off position)', () {
      final managed = base.copyWith(managed: true);
      final chosen = profileWithScriptChoice(managed, null);
      expect(chosen.managed, isFalse);
      expect(chosen.scriptId, isNull);
      expect(chosen.runsManagedScript, isFalse);
    });

    test('bundle profiles never run the managed script', () {
      final bundle = base.copyWith(bundle: const ProfileBundle());
      final chosen = profileWithScriptChoice(bundle, managedScriptId);
      expect(chosen.runsManagedScript, isFalse);
    });
  });

  group('profile card menu and managed switch (combined52)', () {
    const profile = Profile(
      id: 'p1',
      label: 'Sub One',
      autoUpdateDuration: Duration(hours: 1),
    );

    late ProviderContainer container;

    Future<void> pumpItem(
      WidgetTester tester,
      Profile item, {
      bool current = false,
    }) async {
      globalState.appState = AppState(
        brightness: Brightness.light,
        version: 0,
        viewSize: const Size(400, 800),
        requests: FixedList(maxLength),
        logs: FixedList(maxLogLength),
        traffics: FixedList(30),
        totalTraffic: Traffic(),
        systemUiOverlayStyle: const SystemUiOverlayStyle(),
      );
      globalState.config = Config(
        themeProps: defaultThemeProps,
        currentProfileId: 'someone-else',
        profiles: [item],
      );
      container = ProviderContainer();
      addTearDown(container.dispose);
      container.listen(profilesProvider, (_, _) {});
      final zodiac = resolveZodiacTheme('sagittarius');
      final variant = zodiac.dark;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.delegate.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            theme: ThemeData(
              colorScheme: variant.toColorScheme(Brightness.dark),
              extensions: [ZodiacThemeExtension.of(zodiac, Brightness.dark)],
            ),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  globalState.appController = AppController(context, ref);
                  final fresh =
                      ref.watch(profilesProvider).getProfile(item.id) ?? item;
                  return ProfileItem(
                    profile: fresh,
                    groupValue: current ? item.id : null,
                    onChanged: (_) {},
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> openMenu(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
    }

    testWidgets('menu carries the rules entry, no routing page', (
      tester,
    ) async {
      await pumpItem(tester, profile);
      await openMenu(tester);
      expect(find.text('自主分流'), findsNothing);
      final rulesFinder = find.text('覆写');
      expect(rulesFinder, findsOneWidget);
      final rulesY = tester.getCenter(rulesFinder).dy;
      final chainY = tester.getCenter(find.text('链式代理')).dy;
      expect(rulesY < chainY, isTrue);
    });

    testWidgets('bundle profiles also get the rules entry', (tester) async {
      await pumpItem(
        tester,
        profile.copyWith(id: 'p1', bundle: const ProfileBundle()),
      );
      await openMenu(tester);
      expect(find.text('自主分流'), findsNothing);
      expect(find.text('覆写'), findsOneWidget);
    });

    testWidgets('current card switch: off is as-authored, tap turns '
        'managed on', (tester) async {
      await pumpItem(tester, profile, current: true);
      expect(find.text('托管模式'), findsOneWidget);
      expect(find.text('关：按订阅原样'), findsOneWidget);
      expect(find.text('当前规则为托管模式'), findsNothing);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      final updated = container.read(profilesProvider).getProfile('p1');
      expect(updated, isNotNull);
      expect(
        updated!
            .effectiveRouting(globalState.config.autonomousRouting)
            .isManaged,
        isTrue,
      );
      expect(find.text('开：中国直连 · 国外代理'), findsOneWidget);
    });
  });
}
