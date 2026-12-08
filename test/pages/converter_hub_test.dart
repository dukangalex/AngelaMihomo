import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/toolbox/converter_hub.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Hub smoke: the local conversion form is the base
// (T562), and beside it sits the T567 hosted tier —
// one-click deploy into the user's OWN Cloudflare
// account. In a build whose OAuth client id is not
// filled in yet (the publisher registration has not
// happened), the hosted card shows its not-open note
// and offers no deploy action and no token field:
// credentials only ever arrive via OAuth, never by
// pasting.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // The app scaffold reads the global app state; seed
    // it the way the toolbox benches do.
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(411, 915),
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
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpHub(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: ConverterHubPage())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('hub renders the local conversion form directly', (
    tester,
  ) async {
    await pumpHub(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('订阅转换'), findsWidgets);
    expect(find.text('订阅来源'), findsOneWidget);
    expect(find.text('转换并导入'), findsOneWidget);
    expect(find.text('选已有订阅'), findsOneWidget);
    // The hosted tier is present as its own card. The
    // test build has no OAuth client id filled in, so
    // the card is in its not-open state: no deploy
    // button, no address, no token field anywhere.
    expect(find.text('云端转换器'), findsWidgets);
    expect(find.text('云端部署即将开放，敬请期待。'), findsOneWidget);
    expect(find.text('一键部署'), findsNothing);
    expect(find.textContaining('workers.dev'), findsNothing);
  });

  testWidgets('convert with no sources explains itself on the page', (
    tester,
  ) async {
    await pumpHub(tester);
    await tester.tap(find.text('转换并导入'));
    await tester.pump();
    expect(find.text('先填至少一个订阅来源。'), findsOneWidget);
  });
}
