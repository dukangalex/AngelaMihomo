import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/dashboard.dart';
import 'package:angelamihomo/views/fcm_status.dart';
import 'package:angelamihomo/views/resources.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// T510 (user, 2026-12-02, annotated screenshot of the add
/// panel): the IPv6 / Sniffer / NTP switch cards leave the
/// dashboard — their switches were a second presentation of
/// settings that live in their own pages, so only the cards
/// go, never the functions. INFO, FCM and the online panel
/// move to the toolbox page, which carries their entries
/// with the cards' own content and actions. Stored layouts
/// drop all six names on decode, like every retirement
/// before them.
void main() {
  const retired = [
    'ipv6Switch',
    'snifferOverride',
    'ntpOverride',
    'providersInfo',
    'fcmStatus',
    'onlinePanel',
  ];

  test('the six cards are out of the enum and the add catalog', () {
    final names = {for (final item in DashboardWidget.values) item.name};
    for (final name in retired) {
      expect(names, isNot(contains(name)), reason: name);
    }
    final addable = {
      for (final item in addableDashboardWidgets(const [])) item.name,
    };
    for (final name in retired) {
      expect(addable, isNot(contains(name)), reason: name);
    }
    // The surviving catalog is untouched. (T511/T512 later
    // retired the unlock card and the toolbox shortcut into
    // the hero's side entries; the wakelock tile is the one
    // survivor.)
    expect(names, containsAll(['wakelockSwitch']));
  });

  test('a stored layout carrying the six decodes without them', () {
    final widgets = dashboardWidgetsSafeFromJson([
      'ipv6Switch',
      'connectivityTest',
      'snifferOverride',
      'providersInfo',
      'ntpOverride',
      'fcmStatus',
      'onlinePanel',
      'wakelockSwitch',
    ]);
    expect(widgets, [DashboardWidget.wakelockSwitch]);
    // A layout of nothing but the six decodes empty, never throws.
    expect(dashboardWidgetsSafeFromJson(retired), isEmpty);
  });

  test('saved sizes for the six are dropped, others kept', () {
    final props = AppSettingProps.safeFromJson({
      'mobileDashboardSizes': {
        'ipv6Switch': 'small',
        'snifferOverride': 'small',
        'ntpOverride': 'small',
        'providersInfo': 'small',
        'fcmStatus': 'small',
        'onlinePanel': 'small',
        'wakelockSwitch': 'wide',
      },
    });
    expect(props.mobileDashboardSizes, {'wakelockSwitch': 'wide'});
  });

  test('the toolbox gains the three entries after the ten tools', () async {
    // The entry titles read the intl singleton; load it the
    // way the add-panel preview test does.
    await AppLocalizations.load(const Locale('en'));
    final entries = orderedToolboxEntries(const []);
    // T558 appended the converter hub after these three;
    // add-rule + rule-matching joined the tools (2026-12-24):
    // 16 entries, the three sit after the twelve tools.
    expect(entries.length, 16);
    expect(entries[15].id, 'converter');
    final moved = entries.sublist(12, 15);
    expect(moved.map((e) => e.id), [
      'providersInfo',
      'fcmStatus',
      'onlinePanel',
    ]);
    // The entries carry the retired cards' faces.
    expect(moved[0].title, 'INFO');
    expect(moved[0].description, 'Geo & Providers');
    expect(moved[1].title, 'FCM');
    expect(moved[2].title, appLocalizations.onlinePanel);
    expect(moved[2].description, appLocalizations.openDashboard);
    // The ten tools keep their places ahead of them.
    expect(entries.first.id, 'speedTest');
    expect(entries[11].id, 'trafficStats');
  });

  Future<ProviderContainer> pumpToolbox(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(400, 1600);
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 1600),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: null,
      profiles: const [],
      proxiesStyle: defaultProxiesStyle,
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('zh'),
          localizationsDelegates: const [AppLocalizations.delegate],
          theme: ThemeData(
            extensions: [
              ZodiacThemeExtension.of(
                resolveZodiacTheme('sagittarius'),
                Brightness.dark,
              ),
            ],
          ),
          home: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              return const ToolboxPage();
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    return container;
  }

  testWidgets('toolbox page: the three moved rows are listed', (tester) async {
    await pumpToolbox(tester);
    expect(find.text('INFO'), findsOneWidget);
    expect(find.text('Geo & Providers'), findsOneWidget);
    expect(find.text('FCM'), findsOneWidget);
    expect(find.text(appLocalizations.onlinePanel), findsOneWidget);
    expect(find.text(appLocalizations.openDashboard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toolbox page: INFO row opens the resources page', (
    tester,
  ) async {
    await pumpToolbox(tester);
    await tester.ensureVisible(find.text('INFO'));
    await tester.tap(find.text('INFO'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ResourcesView), findsOneWidget);
    expect(tester.takeException(), isNull);
    // T647 C2: the resources rows load under the shared 15s UI
    // timeout; their file reads never complete under fake async,
    // so run the budget out instead of leaving timers pending.
    await tester.pump(const Duration(seconds: 16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('toolbox page: FCM row presents the FCM card itself', (
    tester,
  ) async {
    await pumpToolbox(tester);
    await tester.ensureVisible(find.text('FCM'));
    await tester.tap(find.text('FCM'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The card itself, with its live status readout area.
    expect(find.byType(FcmStatus), findsOneWidget);
    // Let the card's one-second init probe fire (its failure
    // path is silent by design), then drain the harness the
    // way the t435 tests do: stop the refresh ticks and run
    // out the core call's five-second timeout timer so none
    // is left pending at teardown.
    await tester.pump(const Duration(milliseconds: 1200));
    expect(tester.takeException(), isNull);
    dashboardRefreshManager.stop();
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('toolbox page: online panel row offers the '
      'external-controller sheet while the controller is closed', (
    tester,
  ) async {
    await pumpToolbox(tester);
    await tester.ensureVisible(find.text(appLocalizations.onlinePanel));
    // T523: the toolbox rows grew a few dp with the type-ladder
    // cleanup (ListItem subtitle 12.5 → 13pt), so this row now
    // starts off-screen and ensureVisible's scroll has to
    // actually run before the tap can land.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text(appLocalizations.onlinePanel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The retired card's own fallback: the external
    // controller settings sheet, titled as the card titled it.
    expect(find.text(appLocalizations.externalController), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the three switches stay alive in their own state', (
    tester,
  ) async {
    final container = await pumpToolbox(tester);
    // IPv6: the general settings page's switch writes this
    // very field of the clash config.
    expect(container.read(patchClashConfigProvider).ipv6, isA<bool>());
    // Sniffer / NTP: the config pages' override switches
    // drive these notifiers; flipping one sticks.
    expect(container.read(overrideSnifferProvider), isA<bool>());
    expect(container.read(overrideNtpProvider), isA<bool>());
    final sniffer = container.read(overrideSnifferProvider);
    container.read(overrideSnifferProvider.notifier).value = !sniffer;
    expect(container.read(overrideSnifferProvider), !sniffer);
    final ntp = container.read(overrideNtpProvider);
    container.read(overrideNtpProvider.notifier).value = !ntp;
    expect(container.read(overrideNtpProvider), !ntp);
  });
}
