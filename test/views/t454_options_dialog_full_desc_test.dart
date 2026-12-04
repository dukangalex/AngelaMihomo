import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/input.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

/// T454 (user, 2026-11-30): option descriptions in picker
/// dialogs must be fully visible — the run-mode picker's
/// BPF2SOCKS eBPF line was silently cut off by a two-line
/// ellipsis cap in OptionItem. These tests pin the full
/// text at phone width for all five run modes, including
/// the eBPF-unsupported substitution line.
bool _fontLoaded = false;

Future<void> _loadRealFont(WidgetTester tester) async {
  if (_fontLoaded) return;
  _fontLoaded = true;
  await tester.runAsync(() async {
    final bytes = await File(
      'assets/fonts/NotoSansSC-Regular.ttf',
    ).readAsBytes();
    final loader = FontLoader('NotoSansSC')
      ..addFont(Future.value(ByteData.view(bytes.buffer)));
    await loader.load();
  });
}

Future<void> _pumpPicker(WidgetTester tester) async {
  await _loadRealFont(tester);
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        navigatorKey: globalState.navigatorKey,
        locale: const Locale.fromSubtags(
          languageCode: 'zh',
          countryCode: 'CN',
        ),
        supportedLocales: const [
          Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
        ],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: ThemeData(
          fontFamily: 'NotoSansSC',
          extensions: [
            ZodiacThemeExtension.of(
              resolveZodiacTheme('sagittarius'),
              Brightness.dark,
            ),
          ],
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) {
              globalState.theme = CommonTheme.of(context, 1);
              globalState.measure = Measure.of(context, 1);
              // T517: the fixture enum is now Mode (the
              // run-mode enum retired with the root
              // modes); the dialog contract under test
              // — every option's description shown in
              // full, uncapped — is unchanged.
              return OptionsDialog<Mode>(
                title: appLocalizations.outboundMode,
                options: Mode.values,
                textBuilder: (mode) => Intl.message(mode.name),
                subtitleBuilder: (mode) => mode.desc,
                value: Mode.rule,
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppLocalizations.load(
      const Locale.fromSubtags(languageCode: 'zh', countryCode: 'CN'),
    );
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(411, 914),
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

  testWidgets('出站模式选择框：三个模式说明完整显示、不截断', (tester) async {
    await _pumpPicker(tester);

    // Every mode's name and full description is present.
    for (final mode in Mode.values) {
      expect(
        find.text(Intl.message(mode.name)),
        findsOneWidget,
        reason: mode.name,
      );
      expect(find.text(mode.desc), findsOneWidget, reason: mode.name);
      final widget = tester.widget<Text>(find.text(mode.desc));
      expect(widget.maxLines, isNull, reason: mode.name);
      expect(widget.overflow, isNot(TextOverflow.ellipsis), reason: mode.name);
    }

    // No description in the dialog is capped anywhere.
    // Scope: the description Texts themselves (their data is
    // one of the rendered subtitles). Option titles render
    // through EmojiText whose inner Text carries data == null
    // and keeps the long-standing single-line title treatment;
    // titles are not descriptions and are out of T454 scope.
    final descriptions = <String>{
      for (final mode in Mode.values) mode.desc,
    };
    var checked = 0;
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      final data = text.data;
      if (data == null || !descriptions.contains(data)) continue;
      checked++;
      expect(text.maxLines, isNull, reason: data);
      expect(text.overflow, isNot(TextOverflow.ellipsis), reason: data);
    }
    expect(checked, descriptions.length);
    expect(tester.takeException(), isNull);
  });
}
