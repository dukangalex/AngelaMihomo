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

// T558 hub smoke: with no deployment on record and
// no token stored, the hub renders the deploy guide
// state (never any shared instance address), and the
// guide page opens from it.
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
          (call) async => null,
        );
  });

  testWidgets('hub renders the undeployed state', (tester) async {
    // A tall surface so the whole deploy card is built
    // (the hub body is a lazy list).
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
    expect(tester.takeException(), isNull);
    expect(find.text('订阅转换'), findsWidgets);
    expect(find.text('一键部署到我的 Cloudflare'), findsOneWidget);
    expect(find.text('转换并导入'), findsNothing);
    // No instance address of anyone's is shown.
    expect(find.textContaining('workers.dev'), findsNothing);
  });
}
