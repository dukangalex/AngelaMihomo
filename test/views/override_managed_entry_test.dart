import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/override_profile.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// combined53 (user): the override page carries the managed
/// switch too, in one homogeneous group with the override
/// switch, reading the same profile state as the profile
/// card. Managed sets overall routing; override rules are
/// added on top — the relation line says both can be on.
class _SeededOverrideState extends ProfileOverrideState {
  @override
  ProfileOverrideStateModel build() => ProfileOverrideStateModel(
    selectedRules: const {},
    overrideData: const OverrideData(enable: false),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Profile profile({required bool managed}) => Profile(
    id: 'p-1',
    label: 'profile',
    autoUpdateDuration: const Duration(hours: 1),
    managed: managed,
  );

  Future<void> pump(
    WidgetTester tester, {
    required bool managed,
    Locale locale = const Locale('zh', 'CN'),
  }) async {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(360, 640),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(
      themeProps: const ThemeProps(themeMode: ThemeMode.system),
      currentProfileId: 'p-1',
      profiles: [profile(managed: managed)],
      proxiesStyle: defaultProxiesStyle,
    );
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileOverrideStateProvider.overrideWith(
            _SeededOverrideState.new,
          ),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: OverrideSwitch(profileId: 'p-1'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('managed on: both rows and relation shown', (tester) async {
    await pump(tester, managed: true);
    expect(find.text('托管模式'), findsOneWidget);
    expect(find.text('开：中国直连 · 国外代理'), findsOneWidget);
    expect(find.text('启用覆写'), findsOneWidget);
    expect(
      find.text('托管管整体分流，覆写规则附加在原始规则上，两者可同时开，互不替代'),
      findsOneWidget,
    );
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.length, 2);
    expect(switches.first.value, isTrue);
    expect(switches.last.value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('managed off: subscription as authored', (tester) async {
    await pump(tester, managed: false);
    expect(find.text('关：按订阅原样'), findsOneWidget);
    final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
    expect(switches.first.value, isFalse);
    expect(tester.takeException(), isNull);
  });

  for (final locale in const [
    Locale('en'),
    Locale('fa'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('zh', 'TC'),
  ]) {
    testWidgets('renders without overflow ($locale)', (tester) async {
      await pump(tester, managed: true, locale: locale);
      expect(find.byType(Switch), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  }
}
