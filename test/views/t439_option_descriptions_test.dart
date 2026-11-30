import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/general.dart';
import 'package:angelamihomo/widgets/dialog.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// T439 (full-scope rule): every settings item, switch and picker
/// option carries a one-line description. These tests pin the
/// picker layer: the index case (find-process modes) and the log
/// level picker render a description under every option, and every
/// picker enum wired in this batch resolves a non-empty, distinct
/// description per value.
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

Future<void> _pumpItem(WidgetTester tester, Widget item) async {
  await _loadRealFont(tester);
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
              return item;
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
      // Desktop-sized so option pickers open as dialogs in tests.
      viewSize: const Size(1200, 900),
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

  testWidgets('查找进程：三个选项各带一行说明，Strict 标明默认', (tester) async {
    await _pumpItem(tester, const FindProcessItem());
    expect(find.byType(FindProcessItem), findsOneWidget);
    await tester.tap(find.byType(FindProcessItem));
    await tester.pumpAndSettle();
    // All three options render with their one-line descriptions.
    // (Scoped to the dialog: the row behind it also shows the
    // current value's label as its own subtitle.)
    final dialog = find.byType(CommonDialog);
    expect(dialog, findsOneWidget);
    for (final mode in FindProcessMode.values) {
      expect(
        find.descendant(of: dialog, matching: find.text(mode.label)),
        findsOneWidget,
        reason: '${mode.label}',
      );
      expect(
        find.descendant(of: dialog, matching: find.text(mode.desc)),
        findsOneWidget,
        reason: '${mode.label}',
      );
    }
    // The strict line must say it is the current default.
    expect(appLocalizations.findProcessStrictDesc, contains('默认'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('日志级别：五个选项各带一行说明', (tester) async {
    await _pumpItem(tester, const LogLevelItem());
    await tester.tap(find.byType(LogLevelItem));
    await tester.pumpAndSettle();
    final dialog = find.byType(CommonDialog);
    expect(dialog, findsOneWidget);
    for (final level in LogLevel.values) {
      expect(
        find.descendant(of: dialog, matching: find.text(level.desc)),
        findsOneWidget,
        reason: '${level.label}',
      );
    }
    expect(tester.takeException(), isNull);
  });

  test('全部选择器枚举：每个选项都有非空且互不相同的说明', () {
    void checkGroup(String name, List<String> descs) {
      for (final desc in descs) {
        expect(desc.trim(), isNotEmpty, reason: '$name has an empty desc');
      }
      expect(
        descs.toSet().length,
        descs.length,
        reason: '$name descriptions must be distinct per option',
      );
    }

    checkGroup('Mode', [for (final v in Mode.values) v.desc]);
    checkGroup('DnsMode', [for (final v in DnsMode.values) v.desc]);
    checkGroup('FilterMode', [for (final v in FilterMode.values) v.desc]);
    checkGroup('CacheAlgorithm', [
      for (final v in CacheAlgorithm.values) v.desc,
    ]);
    checkGroup('TunStack', [for (final v in TunStack.values) v.desc]);
    checkGroup('RecoveryStrategy', [
      for (final v in RecoveryStrategy.values) v.desc,
    ]);
    checkGroup('ProfileUsageStyle', [
      for (final v in ProfileUsageStyle.values) v.desc,
    ]);
    checkGroup('LogLevel', [for (final v in LogLevel.values) v.desc]);
    checkGroup('FindProcessMode', [
      for (final v in FindProcessMode.values) v.desc,
    ]);
    // ConnectionsSortType.creationTime intentionally shares the
    // defaultSort line (identical ordering in the comparator), so
    // distinctness is only required across the three shown options.
    final shown = [
      ConnectionsSortType.defaultSort,
      ConnectionsSortType.realTimeSpeed,
      ConnectionsSortType.totalTraffic,
    ];
    checkGroup('ConnectionsSortType(shown)', [for (final v in shown) v.desc]);
  });
}
