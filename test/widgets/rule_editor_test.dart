import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/override_profile.dart';
import 'package:angelamihomo/widgets/rule_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Bettbox add-rule form (user video 2026-12-23) widget
/// scenes: prefill, per-type retention while switching,
/// full-screen target list with 默认代理 preselected, and
/// the override dialog's default/edit behaviour. Generic
/// identifiers only.
TrackerInfo _info() => TrackerInfo(
  id: '1',
  start: DateTime(2026),
  metadata: const Metadata(
    host: 'www.example.com',
    destinationIP: '203.0.113.7',
    destinationPort: '443',
    process: 'browser',
    network: 'tcp',
  ),
  chains: const ['Node A', '默认代理'],
  rule: 'DomainSuffix',
  rulePayload: 'example.com',
);

const _groups = ['GLOBAL', '流媒体', '默认代理'];

Widget _app(Widget child) => ProviderScope(
  child: MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: const [Locale('zh', 'CN')],
    locale: const Locale('zh', 'CN'),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

String _fieldText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  setUp(() {
    // CommonDialog reads the global app state (view size).
    globalState.appState = AppState(
      brightness: Brightness.dark,
      version: 0,
      viewSize: const Size(420, 900),
      requests: FixedList(maxLength),
      logs: FixedList(maxLogLength),
      traffics: FixedList(30),
      totalTraffic: Traffic(),
      systemUiOverlayStyle: const SystemUiOverlayStyle(),
    );
  });

  testWidgets('connection editor: prefill and per-type retention', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final info = _info();
    final editor = RuleEditorController(
      action: initialConnectionRuleAction(info),
      initialContents: connectionRulePrefill(info),
      target: defaultRuleTarget(info, _groups),
    );
    await tester.pumpWidget(
      _app(
        RuleEditorForm(controller: editor, targets: ruleTargetOptions(_groups)),
      ),
    );
    await tester.pumpAndSettle();
    // Category tabs + subtype chips + description.
    for (final label in ['域名', 'IP', '进程', '其他', 'DOMAIN-SUFFIX']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.textContaining('子域名'), findsOneWidget);
    // Prefilled suffix; default target is the hit group.
    expect(_fieldText(tester), 'example.com');
    expect(find.text('默认代理'), findsOneWidget);

    // Domain suffix -> regex keeps the host; edit it.
    await tester.tap(find.text('DOMAIN-REGEX'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), 'www.example.com');
    await tester.enterText(find.byType(TextField), r'.*\.example\.com');
    await tester.pumpAndSettle();

    // Other tab: DST-PORT prefilled with the target port.
    await tester.tap(find.text('其他'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DST-PORT'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '443');

    // IN-USER has no record value: empty, no carry-over.
    await tester.tap(find.text('IN-USER'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '');

    // Back to DST-PORT: its own text retained.
    await tester.tap(find.text('DST-PORT'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '443');

    // Back to the domain tab: lands on regex, edit retained.
    await tester.tap(find.text('域名'));
    await tester.pumpAndSettle();
    expect(editor.action, RuleAction.DOMAIN_REGEX);
    expect(_fieldText(tester), r'.*\.example\.com');
    expect(editor.parsedRule?.value, r'DOMAIN-REGEX,.*\.example\.com,默认代理');
  });

  testWidgets('target picker: full list, GLOBAL present, pick DIRECT', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final editor = RuleEditorController(
      action: RuleAction.DOMAIN_SUFFIX,
      initialContents: const {RuleAction.DOMAIN_SUFFIX: 'example.com'},
      target: defaultOverrideRuleTarget(_groups),
    );
    await tester.pumpWidget(
      _app(
        RuleEditorForm(controller: editor, targets: ruleTargetOptions(_groups)),
      ),
    );
    await tester.pumpAndSettle();
    expect(editor.target, '默认代理');
    await tester.tap(find.text('默认代理'));
    await tester.pumpAndSettle();
    // Full-screen single-select: DIRECT/REJECT localised,
    // every group listed, GLOBAL included.
    for (final label in ['直连', '拒绝', '流媒体', '默认代理', 'GLOBAL']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await tester.tap(find.text('直连'));
    await tester.pumpAndSettle();
    expect(editor.target, 'DIRECT');
    expect(find.text('直连'), findsOneWidget);
  });

  testWidgets('override dialog: new rule defaults to 默认代理', (tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final snippet = ClashConfigSnippet(
      proxyGroups: [
        for (final name in _groups)
          ProxyGroup(name: name, type: GroupType.Selector),
      ],
    );
    Rule? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              result = await showDialog<Rule>(
                context: context,
                builder: (_) => AddRuleDialog(snippet: snippet),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    // Default target is 默认代理 even though 流媒体 comes
    // first among non-GLOBAL groups.
    expect(find.text('默认代理'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'example.com');
    await tester.pumpAndSettle();
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(result?.value, 'DOMAIN,example.com,默认代理');
  });

  testWidgets('override dialog: edit prefills, switch keeps own text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final snippet = ClashConfigSnippet(
      proxyGroups: [
        for (final name in _groups)
          ProxyGroup(name: name, type: GroupType.Selector),
      ],
      ruleProvider: const [RuleProvider(name: 'provider-a')],
      subRules: const [SubRule(name: 'sub-a')],
    );
    Rule? result;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () async {
              result = await showDialog<Rule>(
                context: context,
                builder: (_) => AddRuleDialog(
                  snippet: snippet,
                  rule: const Rule(
                    id: 'r1',
                    value: 'IP-CIDR,203.0.113.0/24,流媒体,src,no-resolve',
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '203.0.113.0/24');
    expect(find.text('流媒体'), findsOneWidget);
    // Switching to DOMAIN shows empty (no carry-over)...
    await tester.tap(find.text('域名'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '');
    // ...and back to IP-CIDR restores the original text.
    await tester.tap(find.text('IP'));
    await tester.pumpAndSettle();
    expect(_fieldText(tester), '203.0.113.0/24');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    // src/no-resolve flags survive the round trip.
    expect(result?.value, 'IP-CIDR,203.0.113.0/24,流媒体,src,no-resolve');
  });

  testWidgets('many groups: editor scrolls, no overflow at phone size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final groups = [
      'GLOBAL',
      for (var i = 0; i < 29; i++) 'GroupNumber$i',
      'AveryLongPolicyGroupNameThatExceedsTheDialogWidthByFar',
    ];
    final editor = RuleEditorController(
      action: RuleAction.DOMAIN_SUFFIX,
      initialContents: const {RuleAction.DOMAIN_SUFFIX: 'example.com'},
      target: 'AveryLongPolicyGroupNameThatExceedsTheDialogWidthByFar',
    );
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('添加规则'),
                content: SizedBox(
                  width: 312,
                  child: SingleChildScrollView(
                    child: RuleEditorForm(
                      controller: editor,
                      targets: ruleTargetOptions(groups),
                    ),
                  ),
                ),
                actions: [
                  TextButton(onPressed: () {}, child: const Text('取消')),
                  FilledButton(onPressed: () {}, child: const Text('确定')),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final label in ['取消', '确定']) {
      final rect = tester.getRect(find.text(label));
      expect(rect.bottom, lessThanOrEqualTo(640), reason: label);
    }
    // Long group name shown in full (wraps, not truncated).
    expect(
      find.text('AveryLongPolicyGroupNameThatExceedsTheDialogWidthByFar'),
      findsOneWidget,
    );
  });
}
