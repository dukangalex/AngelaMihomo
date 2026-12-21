import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/chain_diagnosis.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/views/connection/chain_diagnosis_view.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// User 2026-12-21: the preview-rule dialog must offer 直连
/// and 拒绝 alongside every policy group, default never to
/// GLOBAL (domestic → 直连， otherwise the group the connection
/// currently hits), and warn + second-confirm before a
/// foreign target goes direct. Renders the real dialog body
/// in zh_CN for the four acceptance scenes; frames are
/// written only under --dart-define=RULE_PREVIEW_BENCH=true.
const _bench = bool.fromEnvironment('RULE_PREVIEW_BENCH');

TrackerInfo _info({
  String host = 'www.example.com',
  String rule = 'DomainSuffix',
  String rulePayload = 'example.com',
  List<String> chains = const ['Node A', '默认代理'],
}) => TrackerInfo(
  id: '1',
  start: DateTime(2026),
  metadata: Metadata(
    host: host,
    destinationIP: '93.184.216.34',
    destinationPort: '443',
    process: 'browser',
    network: 'tcp',
  ),
  chains: chains,
  rule: rule,
  rulePayload: rulePayload,
);

const _groups = ['GLOBAL', '默认代理', '链式落地', '链式入口', '流媒体'];

Future<void> _pumpScene(
  WidgetTester tester, {
  required String name,
  required TrackerInfo info,
  String? select,
}) async {
  tester.view.physicalSize = const Size(390, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
  final targets = ruleTargetOptions(_groups);
  var target = select ?? defaultRuleTarget(info, _groups);
  final key = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(fontFamily: 'NotoSansSC'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: const [Locale('zh', 'CN')],
      locale: const Locale('zh', 'CN'),
      home: Scaffold(
        body: RepaintBoundary(
          key: key,
          child: StatefulBuilder(
            builder: (context, setState) {
              final l10n = AppLocalizations.of(context);
              final proposal = proposeRule(info, target);
              final consequence = proposal == null
                  ? ''
                  : proposal.direct
                  ? (proposal.needsDirectWarning
                        ? l10n.ruleDirectForeignWarning
                        : l10n.ruleDirectConsequence)
                  : proposal.reject
                  ? l10n.ruleRejectConsequence
                  : l10n.ruleGroupConsequence;
              return Center(
                child: AlertDialog(
                  title: Text(l10n.rulePreviewTitle),
                  content: RulePreviewContent(
                    targets: targets,
                    target: target,
                    onSelected: (o) => setState(() => target = o),
                    labelFor: (o) => switch (o) {
                      'DIRECT' => l10n.ruleTargetDirect,
                      'REJECT' => l10n.ruleTargetReject,
                      _ => o,
                    },
                    consequenceText: consequence,
                    consequenceWarning: proposal?.needsDirectWarning ?? false,
                    previewText: proposal == null
                        ? ''
                        : l10n.rulePreviewBody(proposal.ruleText),
                  ),
                  actions: [
                    TextButton(onPressed: () {}, child: Text(l10n.cancel)),
                    FilledButton(onPressed: () {}, child: Text(l10n.confirm)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: name);
  if (_bench) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = Directory(
        '/home/hatch/workspace/goals/angelamihomo-bettbox-mihomo/'
        'hidden_files/combined13-preview',
      )..createSync(recursive: true);
      File(
        '${dir.path}/$name.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
}

void main() {
  testWidgets('domestic GeoIP(cn): default 直连， no warning', (tester) async {
    final cn = _info(
      host: 'cdn.example-cloud.cn',
      rule: 'GeoIP',
      rulePayload: 'cn',
      chains: const ['DIRECT'],
    );
    await _pumpScene(tester, name: 'domestic-default-direct', info: cn);
    expect(find.text('直连'), findsOneWidget);
    expect(find.text('拒绝'), findsOneWidget);
    expect(find.textContaining('判定为国内、内网或组网'), findsOneWidget);
    expect(
      find.textContaining('DOMAIN-SUFFIX,example-cloud.cn,DIRECT'),
      findsOneWidget,
    );
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(of: find.text('直连'), matching: find.byType(ChoiceChip)),
    );
    expect(chip.selected, isTrue);
  });

  testWidgets('foreign: default current group, 直连 warns', (tester) async {
    await _pumpScene(tester, name: 'foreign-default-group', info: _info());
    final chip = tester.widget<ChoiceChip>(
      find.ancestor(of: find.text('默认代理'), matching: find.byType(ChoiceChip)),
    );
    expect(chip.selected, isTrue);
    final global = tester.widget<ChoiceChip>(
      find.ancestor(of: find.text('GLOBAL'), matching: find.byType(ChoiceChip)),
    );
    expect(global.selected, isFalse);

    await _pumpScene(
      tester,
      name: 'foreign-direct-warning',
      info: _info(),
      select: 'DIRECT',
    );
    expect(find.textContaining('未判定为国内'), findsOneWidget);
    expect(find.textContaining('绕过代理'), findsOneWidget);
  });

  testWidgets('reject: consequence and rule text', (tester) async {
    await _pumpScene(
      tester,
      name: 'reject-selected',
      info: _info(),
      select: 'REJECT',
    );
    expect(find.textContaining('拦截这个目标'), findsOneWidget);
    expect(
      find.textContaining('DOMAIN-SUFFIX,example.com,REJECT'),
      findsOneWidget,
    );
  });
}
