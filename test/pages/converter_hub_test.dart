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

// Hub smoke: the local conversion form is the whole
// page (T562). The hosted tier that used to sit beside
// it — deploy into the user's own Cloudflare account —
// was removed by the user's 2026-12-08 ruling (T586):
// no hosted card, no deploy entry, no token field.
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

  testWidgets('hub renders the local conversion form directly', (tester) async {
    await pumpHub(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('订阅转换'), findsWidgets);
    expect(find.text('订阅来源'), findsOneWidget);
    expect(find.text('转换并导入'), findsOneWidget);
    expect(find.text('选已有订阅'), findsOneWidget);
    // T586: the hosted tier is gone — no hosted card,
    // no deploy entry, no token field anywhere.
    expect(find.text('云端转换器'), findsNothing);
    expect(find.text('一键部署'), findsNothing);
    expect(find.text('Cloudflare API 令牌'), findsNothing);
    expect(find.textContaining('workers.dev'), findsNothing);
    // The guide still lists its sections, now closing
    // with the removed-cloud-deployment note.
    expect(find.text('云端部署（已下线）'), findsOneWidget);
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
