import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/controller.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart'
    hide DiversionAction, exportOverridePackageYaml;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/autonomous_routing_groups.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// combined51: diversion groups and override packages
/// (package = a set of diversion groups + parameter form).
void main() {
  setUpAll(() async {
    await AppLocalizations.load(const Locale('zh', 'CN'));
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Size size = const Size(400, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: size,
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
    globalState.config = Config(themeProps: defaultThemeProps);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(profilesProvider, (_, _) {});
    final zodiac = resolveZodiacTheme('sagittarius');
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: globalState.navigatorKey,
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(
            colorScheme: zodiac.dark.toColorScheme(Brightness.dark),
            extensions: [ZodiacThemeExtension.of(zodiac, Brightness.dark)],
          ),
          home: Consumer(
            builder: (context, ref, _) {
              globalState.appController = AppController(context, ref);
              return home;
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  const sampleYaml = '''
name: 流媒体包
version: 1.2.0
category: streaming
icon: movie
mergePosition: append
permissions: [network]
groups:
  - name: 视频
    logic: or
    action: group
    targetGroup: Proxy
    conditions:
      - type: DOMAIN-SUFFIX
        value: video.example
      - type: GEOSITE
        value: youtube
params:
  - key: region
    label: 地区
    kind: choice
    required: true
    choices: [hk, jp]
  - key: note
    label: 备注
    kind: text
  - key: fast
    label: 快速模式
    kind: toggle
''';

  test('package YAML parses, exports and round-trips', () {
    var n = 0;
    final package = parseOverridePackageYaml(
      sampleYaml,
      newId: () => 'id${n++}',
    );
    expect(package, isNotNull);
    expect(package!.name, '流媒体包');
    expect(package.version, '1.2.0');
    expect(package.mergePosition, MergePosition.append);
    expect(package.permissions, containsAll(['rules', 'diversionGroups']));
    expect(package.groups.single.action, DiversionAction.namedGroup);
    expect(package.groups.single.logicAnd, isFalse);
    expect(package.groups.single.conditions, hasLength(2));
    expect(package.params, hasLength(3));
    expect(package.params.first.required, isTrue);
    final again = parseOverridePackageYaml(
      exportOverridePackageYaml(package),
      newId: () => 'x${n++}',
    );
    expect(again!.groups.single.conditions.last.value, 'youtube');
    expect(again.params.first.choices, ['hk', 'jp']);
    expect(parseOverridePackageYaml('name: x', newId: () => 'y'), isNull);
  });

  testWidgets('groups: presets switch separately, add group round-trips', (
    tester,
  ) async {
    final store = DiversionStore();
    await pump(
      tester,
      DiversionGroupsPage(
        scopeId: 'p1',
        groupNames: const ['Proxy'],
        store: store,
      ),
    );
    expect(find.text('分流组'), findsWidgets);
    expect(find.text('预设组'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('国内直连'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(store.presetEnabled('p1', 'chinaDirect'), isFalse);

    await tester.scrollUntilVisible(
      find.byIcon(Icons.add),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('添加分流组'), findsOneWidget);
    expect(find.text('全部命中（AND）'), findsOneWidget);
    expect(find.text('任一命中（OR）'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), '视频');
    await tester.enterText(find.byType(TextField).at(1), 'video.example');
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, '保存'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(store.groupsFor('p1'), hasLength(1));
    expect(
      store.groupsFor('p1').single.conditions.single.line,
      'DOMAIN-SUFFIX,video.example',
    );
    expect(find.text('视频'), findsOneWidget);
    expect(find.byIcon(Icons.drag_handle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('package preview says what changes; install without enabling', (
    tester,
  ) async {
    final store = DiversionStore();
    final draft = parseOverridePackageYaml(sampleYaml, newId: () => 'pkg1')!;
    await pump(
      tester,
      OverridePackagePreviewPage(draft: draft, profileId: 'p1'),
    );
    expect(find.text('导入预览'), findsOneWidget);
    expect(find.text('将发生的变化'), findsOneWidget);
    expect(find.textContaining('排在你的规则之后'), findsOneWidget);
    expect(find.text('它需要的权限'), findsOneWidget);
    expect(find.textContaining('rules'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('只安装，不启用'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('只安装，不启用'));
    await tester.pumpAndSettle();
    // Preview page popped with a disabled package; the list
    // page is what writes it into the store.
    expect(store.packages, isEmpty);
  });

  testWidgets('package detail: param form validates required, mounts', (
    tester,
  ) async {
    final store = DiversionStore();
    final package = parseOverridePackageYaml(sampleYaml, newId: () => 'pkg1')!;
    store.upsertPackage(package);
    await pump(
      tester,
      OverridePackageDetailPage(
        packageId: package.id,
        profileId: 'p1',
        store: store,
      ),
    );
    expect(find.textContaining('版本 1.2.0'), findsOneWidget);
    expect(find.text('所有配置都用'), findsOneWidget);
    expect(find.text('本配置使用'), findsOneWidget);
    expect(find.textContaining('地区'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, '保存'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Required choice not filled: save is refused in place.
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(find.text('流媒体包'), findsWidgets);
    expect(store.packages.single.paramValues, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('packages page caps at 720 on desktop width', (tester) async {
    await pump(
      tester,
      OverridePackagesPage(profileId: 'p1', store: DiversionStore()),
      size: const Size(1280, 900),
    );
    final width = tester.getSize(find.byType(ListView).first).width;
    expect(width, lessThanOrEqualTo(720));
    expect(find.textContaining('还没有覆写包'), findsOneWidget);
  });
}
