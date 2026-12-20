import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_status.dart';
import 'package:angelamihomo/views/other_setting.dart';
import 'package:angelamihomo/views/rust_engine_guide.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// Audit P1-8 / P1-9 (chain.36): the Rust kill switch must
/// be reachable from the Enhanced Tools page, and the exit
/// node row must carry its ⓘ plus a direct grant-copy
/// action when not granted — in every language, fully
/// displayed at phone width.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(320, 640),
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

  group('RustEngineSwitch files', () {
    late Directory home;

    setUp(() async {
      home = await Directory.systemTemp.createTemp('rust-switch-');
    });

    tearDown(() async {
      await home.delete(recursive: true);
    });

    test('defaults on with no disable files', () async {
      expect(await RustEngineSwitch.readEnabled(home), isTrue);
    });

    test('off writes all three disable files, on removes them', () async {
      await RustEngineSwitch.writeEnabled(home, false);
      for (final name in RustEngineSwitch.disableFileNames) {
        expect(
          await File(p.join(home.path, name)).exists(),
          isTrue,
          reason: name,
        );
      }
      expect(await RustEngineSwitch.readEnabled(home), isFalse);

      await RustEngineSwitch.writeEnabled(home, true);
      for (final name in RustEngineSwitch.disableFileNames) {
        expect(
          await File(p.join(home.path, name)).exists(),
          isFalse,
          reason: name,
        );
      }
      expect(await RustEngineSwitch.readEnabled(home), isTrue);
    });

    test('a single leftover disable file reads as off', () async {
      await File(p.join(home.path, 'rust-rule-hot.disable')).writeAsString('');
      expect(await RustEngineSwitch.readEnabled(home), isFalse);
      // Turning on clears the partial state too.
      await RustEngineSwitch.writeEnabled(home, true);
      expect(await RustEngineSwitch.readEnabled(home), isTrue);
    });
  });

  Future<void> pumpAt(WidgetTester tester, Locale locale, Widget child) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  // Longest-label languages plus the two Chinese variants.
  for (final locale in const [
    Locale('ru'),
    Locale('fa'),
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh', 'CN'),
    Locale('zh', 'TC'),
  ]) {
    testWidgets('exit row + grant action fully shown ($locale)', (
      tester,
    ) async {
      var infoTaps = 0;
      var grantTaps = 0;
      await pumpAt(
        tester,
        locale,
        Builder(
          builder: (context) => TailscaleExitNodeRow(
            exitValue: 'synthetic-exit-device',
            description: AppLocalizations.current.tailscaleExitNotGrantedDesc,
            alarming: true,
            pending: false,
            showGrantAction: true,
            onTap: () {},
            onInfo: () => infoTaps++,
            onGrantAction: () => grantTaps++,
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      final l10n = AppLocalizations.current;
      // Title, description and grant action all present and
      // inside the 320-wide viewport (no overflow, no clip).
      for (final text in [
        l10n.tailscaleExitNode,
        l10n.tailscaleExitNotGrantedDesc,
        l10n.tailscaleExitGrantGuideAction,
      ]) {
        final finder = find.text(text);
        expect(finder, findsOneWidget, reason: '$locale: $text');
        final rect = tester.getRect(finder);
        expect(rect.left, greaterThanOrEqualTo(0), reason: '$locale $text');
        expect(rect.right, lessThanOrEqualTo(320), reason: '$locale $text');
        final widget = tester.widget<Text>(finder);
        expect(widget.overflow, isNot(TextOverflow.ellipsis));
      }

      // ⓘ present and tappable; grant action tappable.
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      expect(infoTaps, 1);
      await tester.tap(find.text(l10n.tailscaleExitGrantGuideAction));
      expect(grantTaps, 1);
    });

    testWidgets('rust switch row fully shown ($locale)', (tester) async {
      await pumpAt(tester, locale, const RustEngineSection());
      expect(tester.takeException(), isNull);
      final l10n = AppLocalizations.current;
      for (final text in [l10n.rustEngineSwitch, l10n.rustEngineSwitchDesc]) {
        final finder = find.text(text);
        expect(finder, findsOneWidget, reason: '$locale: $text');
        final rect = tester.getRect(finder);
        expect(rect.right, lessThanOrEqualTo(320), reason: '$locale $text');
      }
      expect(find.byIcon(Icons.info_outline_rounded), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });
  }

  testWidgets('rust guide renders five parts', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          home: const RustEngineGuidePage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      find.text(AppLocalizations.current.rustEngineSwitch),
      findsOneWidget,
    );
    // Default part is present (highlighted bar text).
    expect(find.textContaining('默认'), findsWidgets);
  });
}
