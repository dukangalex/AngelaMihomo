import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Tailscale settings professional layout (2026-12-19
/// sample, user: 很好,这样专业很多,但实物要做到位):
/// status hero card, option values as full-width pills
/// under the subtitle (never crushing it into a strip),
/// info marks hugging titles, default badges, icon
/// tiles, and two group columns on wide windows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(400, 800),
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
  });

  Future<void> pumpPage(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: Scaffold(body: TailscaleListView()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('hero, value pills and badges on a phone width', (tester) async {
    await pumpPage(tester, const Size(400, 900));

    // Hero: phase headline + default badge + connect switch.
    expect(find.text('未开启'), findsOneWidget);
    expect(find.text('默认: 关'), findsWidgets);
    expect(find.byType(Switch), findsNWidgets(4));

    // Front proxy value is a pill under the subtitle; the
    // subtitle keeps the full column width (not a strip).
    expect(find.text('前置代理'), findsOneWidget);
    expect(find.text('直连优先，代理兜底'), findsOneWidget);
    final subtitle = tester.getSize(find.text('连服务器走哪条路，默认不用动。'));
    expect(subtitle.width, greaterThan(180));
    expect(find.text('默认'), findsWidgets);

    // Device name pill shows automatic + the auto name.
    expect(find.textContaining('自动 · angelamihomo-'), findsOneWidget);

    // Scroll the login group into view: control server and
    // auth key values are pills too.
    await tester.scrollUntilVisible(
      find.text('使用浏览器登录'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('官方（Tailscale）'), findsOneWidget);
    expect(find.text('使用浏览器登录'), findsOneWidget);
  });

  testWidgets('wide window lays groups out in two columns', (tester) async {
    await pumpPage(tester, const Size(1280, 900));
    final front = tester.getTopLeft(find.text('前置代理'));
    final routes = tester.getTopLeft(find.text('接受子网路由'));
    // Routing group sits in the right column, level with
    // the connection group instead of below everything.
    expect(routes.dx, greaterThan(front.dx + 200));
    expect((routes.dy - front.dy).abs(), lessThan(80));
  });
}
