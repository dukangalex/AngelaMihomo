import 'dart:convert';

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
// (T562), and beside it sits the hosted tier — deploy
// into the user's OWN Cloudflare account. Since T580
// the entry is the token template link: the card
// offers the deploy button immediately (there is no
// not-open state and nothing waits on a publisher
// registration), tapping it opens Cloudflare's
// pre-filled token page and moves the card to its
// awaiting state — instructions, a token field, a
// clipboard paste button — and submitting an empty
// field explains itself without any network call.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String clipboardText = '';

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
    clipboardText = '';
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') {
        return {'text': clipboardText};
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => true,
    );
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
    // The hosted tier is present as its own card, and
    // its entry is live from the start: the deploy
    // button is offered, there is no coming-soon note
    // and no token field until the flow asks for one.
    expect(find.text('云端转换器'), findsWidgets);
    expect(find.text('一键部署'), findsOneWidget);
    expect(find.text('云端部署即将开放，敬请期待。'), findsNothing);
    expect(find.text('Cloudflare API 令牌'), findsNothing);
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

  testWidgets('deploy opens the awaiting state; paste fills the field; '
      'cancel returns', (tester) async {
    await pumpHub(tester);
    await tester.ensureVisible(find.text('一键部署'));
    await tester.pump();
    await tester.tap(find.text('一键部署'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Awaiting: instructions, the token field and the
    // paste button are all on the card.
    expect(find.textContaining('在 Cloudflare 页面'), findsOneWidget);
    expect(find.text('Cloudflare API 令牌'), findsOneWidget);
    expect(find.text('粘贴'), findsOneWidget);
    // The clipboard paste button fills the field.
    clipboardText = 'tok-from-clipboard';
    await tester.tap(find.text('粘贴'));
    await tester.pump();
    expect(find.text('tok-from-clipboard'), findsOneWidget);
    // Cancel returns to the plain deploy entry.
    await tester.tap(find.text('取消'));
    await tester.pump();
    expect(find.text('Cloudflare API 令牌'), findsNothing);
    expect(find.text('一键部署'), findsOneWidget);
    // Let the hint snackbar's dismiss timer run out.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('submitting an empty token explains itself, no network', (
    tester,
  ) async {
    await pumpHub(tester);
    await tester.ensureVisible(find.text('一键部署'));
    await tester.pump();
    await tester.tap(find.text('一键部署'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // In the awaiting state the entry button is gone —
    // the card switched states — so the submit is the
    // only FilledButton with the upload icon.
    await tester.tap(
      find.widgetWithIcon(FilledButton, Icons.cloud_upload_rounded),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.text('还没有令牌。在 Cloudflare 页面点新令牌旁边的复制按钮，再回到这里粘贴。'),
      findsOneWidget,
    );
    // Still in the awaiting state, ready for a paste.
    expect(find.text('Cloudflare API 令牌'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a pending deployment shows its state, the concrete '
      'reason and the re-check (T581)', (tester) async {
    SharedPreferences.setMockInitialValues({
      'converterDeployment.v1': jsonEncode({
        'accountId': 'acc1',
        'accountName': 'My Account',
        'workerUrl':
            'https://subscription-chain-converter.my-account.workers.dev',
        'version': '1.1.16',
        'scriptSha256': 'abc',
        'hasD1': true,
        'hasR2': true,
        'deployedAt': '2026-12-08T00:00:00.000Z',
        'smokePending': true,
        'smokeDetail': 'smoke check: last failure: HTTP 530',
      }),
    });
    await pumpHub(tester);
    // The card keeps the deployment: address shown,
    // pending note shown, the concrete failure shown,
    // and the re-check offered. No import section yet.
    expect(
      find.textContaining(
        'subscription-chain-converter.my-account.workers.dev',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('待确认'), findsOneWidget);
    expect(find.textContaining('HTTP 530'), findsOneWidget);
    expect(find.text('重新自检'), findsOneWidget);
    expect(find.text('生成并导入'), findsNothing);
    expect(find.text('一键部署'), findsNothing);
  });
}
