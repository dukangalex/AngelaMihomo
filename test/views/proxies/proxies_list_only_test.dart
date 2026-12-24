// List-only proxies page: the tab style is retired,
// so the list is the one surface on phone and
// desktop alike — group headers render, groups
// expand to their node cards, long node names are
// carried in full, and no tab strip appears.
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/proxies/card.dart';
import 'package:angelamihomo/views/proxies/list.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _longName = 'US Los Angeles 05 · Anycast Premium Line Number One · Relay';

void _seed(Size viewSize) {
  globalState.appState = AppState(
    brightness: Brightness.light,
    version: 0,
    viewSize: viewSize,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
    groups: [
      Group(
        type: GroupType.Selector,
        name: '默认代理',
        now: _longName,
        all: [
          const Proxy(name: _longName, type: 'Vless'),
          const Proxy(name: '香港 01 · IEPL 专线', type: 'Shadowsocks'),
        ],
      ),
      Group(
        type: GroupType.URLTest,
        name: '自动优选',
        now: '日本东京 03 · SoftBank',
        all: [
          const Proxy(name: '日本东京 03 · SoftBank', type: 'Trojan'),
          const Proxy(name: 'Singapore 04 · Premium', type: 'Hysteria2'),
        ],
      ),
    ],
  );
  globalState.config = Config(
    themeProps: defaultThemeProps,
    currentProfileId: 'p',
    profiles: const [
      Profile(
        id: 'p',
        label: 'p',
        autoUpdateDuration: Duration(days: 1),
        unfoldSet: {'默认代理'},
      ),
    ],
    proxiesStyle: defaultProxiesStyle,
  );
}

Future<void> _pumpList(WidgetTester tester, Size viewSize) async {
  _seed(viewSize);
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = viewSize;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              globalState.measure = Measure.of(context, 1);
              return const ProxiesListView();
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (label, size) in [
    ('手机', const Size(400, 800)),
    ('桌面', const Size(1280, 800)),
  ]) {
    testWidgets('列表渲染与组展开（$label）', (tester) async {
      await _pumpList(tester, size);

      // Both group headers render in the one list;
      // no tab strip exists on either form factor.
      expect(find.text('默认代理'), findsWidgets);
      expect(find.text('自动优选'), findsWidgets);
      expect(find.byType(TabBar), findsNothing);

      // The unfolded group shows its node cards with
      // the long name carried in full.
      expect(find.byType(ProxyCard), findsNWidgets(2));
      expect(find.text(_longName), findsWidgets);

      // Expanding the folded group reveals its nodes.
      await tester.tap(find.byType(CommonExpandIcon).last);
      await tester.pumpAndSettle();
      expect(find.byType(ProxyCard), findsNWidgets(4));
      expect(find.text('Singapore 04 · Premium'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
