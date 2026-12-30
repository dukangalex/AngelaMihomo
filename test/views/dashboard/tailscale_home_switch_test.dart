// Launch-card Tailscale row (combined52; header switch
// 2026-12-16 user
// ruling): the switch reads the same per-profile
// enabled state as the settings page and says the
// phase in words next to the dot — 未开启 while off,
// 未启动 while enabled with the core stopped (the
// status read finds no outbound). Long-press opens
// the Tailscale page. The tap-toggle commit path
// (persist + re-apply) is the settings page's own
// tailscaleCommitProps, shared verbatim.

import 'package:angelamihomo/common/common.dart'
    show FixedList, maxLength, maxLogLength;
import 'package:angelamihomo/enum/enum.dart' show PageLabel;
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpSwitch(
  WidgetTester tester, {
  required bool enabled,
  VoidCallback? onOpen,
}) async {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: const Size(411, 914),
    pageLabel: PageLabel.dashboard,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: 'p1',
    appSetting: AppSettingProps(
      tailscaleByProfile: {'p1': TailscaleProps(enabled: enabled)},
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('zh', 'CN'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: 360,
              child: TailscaleHomeSwitch(onOpen: onOpen ?? () {}, unit: 0.92),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('off: switch off, phase word 未开启', (tester) async {
    await _pumpSwitch(tester, enabled: false);
    final toggle = tester.widget<Switch>(find.byType(Switch));
    expect(toggle.value, isFalse);
    expect(find.text('未开启'), findsOneWidget);
  });

  testWidgets('enabled, core stopped: switch on, phase word 未启动', (
    tester,
  ) async {
    await _pumpSwitch(tester, enabled: true);
    final toggle = tester.widget<Switch>(find.byType(Switch));
    expect(toggle.value, isTrue);
    expect(find.text('未启动'), findsOneWidget);
    // Dispose so the 3-second status poll stops with
    // the widget instead of outliving the test, then
    // run out the status IPC's own timeout timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('tapping the phase word or icon opens the page', (tester) async {
    var opened = 0;
    await _pumpSwitch(tester, enabled: false, onOpen: () => opened++);
    await tester.tap(find.text('未开启'));
    expect(opened, 1);
    await tester.tap(find.byType(TailscaleMarkIcon));
    expect(opened, 2);
    // The switch itself is outside the doorway's
    // tap area: it only ever toggles.
    expect(
      find.ancestor(
        of: find.byType(Switch),
        matching: find.byWidgetPredicate(
          (w) => w is GestureDetector && w.onTap != null,
        ),
      ),
      findsNothing,
    );
    // Tapping the word did not flip the switch.
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('long-press opens the Tailscale page', (tester) async {
    var opened = 0;
    await _pumpSwitch(tester, enabled: false, onOpen: () => opened++);
    await tester.longPress(find.byType(TailscaleMarkIcon));
    expect(opened, 1);
  });
}
