import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Combined51 分路 C: combined33 视觉余项九条清零的
/// 回归钉。逐项对应任务清单，源码级断言防回退
/// （半径/形状/裸 AppBar/阴影字面量），组件级断言
/// 验共用开关与分段收敛，金图验模块面均匀无漏光。
void main() {
  String src(String path) => File(path).readAsStringSync();

  test('浮层半径统一: dialog 20 / sheet 28 / menu 14 一源', () {
    expect(StarRailRadius.dialog, 20);
    expect(StarRailRadius.sheet, 28);
    expect(StarRailRadius.menu, 14);
    for (final f in [
      'lib/widgets/dialog.dart',
      'lib/widgets/sheet.dart',
      'lib/widgets/detent_sheet.dart',
    ]) {
      expect(src(f), isNot(contains('Radius.circular(28')), reason: f);
      expect(src(f), isNot(contains('circular(26)')), reason: f);
      expect(src(f), contains('StarRailRadius.'), reason: f);
    }
  });

  test('形状超椭圆统一: lib 无 RoundedRectangleBorder 残留', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        if (entity.readAsStringSync().contains('RoundedRectangleBorder')) {
          offenders.add(entity.path.replaceAll('\\', '/'));
        }
      }
    }
    expect(offenders, isEmpty);
  });

  test('字体补档: 十五档齐全且每档自带字号/字重/行高', () {
    final theme = applyStarRailTypeScale(ThemeData.dark().textTheme);
    final slots = [
      theme.displayLarge,
      theme.displayMedium,
      theme.displaySmall,
      theme.headlineLarge,
      theme.headlineMedium,
      theme.headlineSmall,
      theme.titleLarge,
      theme.titleMedium,
      theme.titleSmall,
      theme.bodyLarge,
      theme.bodyMedium,
      theme.bodySmall,
      theme.labelLarge,
      theme.labelMedium,
      theme.labelSmall,
    ];
    for (final slot in slots) {
      expect(slot, isNotNull);
      expect(slot!.fontSize, isNotNull);
      expect(slot.fontWeight, isNotNull);
      expect(slot.height, isNotNull);
    }
    // 令牌本身不再靠 merge 借行高。
    for (final rung in [
      StarRailType.titleMd,
      StarRailType.titleSm,
      StarRailType.bodySm,
      StarRailType.labelLg,
      StarRailType.labelMd,
      StarRailType.labelSm,
    ]) {
      expect(rung.height, isNotNull);
      expect(rung.fontWeight, isNotNull);
    }
  });

  test('边距对齐: 内容线一源 pageMargin=16', () {
    expect(StarRailSpace.pageMargin, 16);
    expect(StarRailSpace.md, StarRailSpace.pageMargin);
    expect(
      src('lib/widgets/scaffold.dart'),
      contains('StarRailSpace.pageMargin'),
    );
  });

  testWidgets('开关共用组件: CommonSwitch 唯一尺寸源且可切换', (tester) async {
    var value = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CommonSwitch(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(Switch), findsOneWidget);
    await tester.tap(find.byType(CommonSwitch));
    await tester.pumpAndSettle();
    expect(value, isTrue);
    // 全仓不得再裸用 Switch(（CommonSwitch 是唯一尺寸源，
    // setting.dart 内的实现本身除外）。
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        if (entity.path.endsWith('setting.dart')) {
          continue;
        }
        final s = entity.readAsStringSync();
        if (RegExp(r'(?<![A-Za-z])Switch\(').hasMatch(s)) {
          offenders.add(entity.path.replaceAll('\\', '/'));
        }
      }
    }
    expect(offenders, isEmpty);
  });

  testWidgets('分段收敛: 两套分段同读 SegmentMetrics', (tester) async {
    expect(SegmentButton.defaultHeight, SegmentMetrics.height);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SegmentButtonGroup<String>(
                options: const [
                  SegmentOption(value: 'a', label: '甲'),
                  SegmentOption(value: 'b', label: '乙'),
                ],
                selected: 'a',
                onSelected: (_) {},
              ),
              SlidingSegmentedControl(
                segments: const [
                  SlidingSegment(label: '规则'),
                  SlidingSegment(label: '全局'),
                ],
                selectedIndex: 0,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    final groupSize = tester.getSize(find.byType(SegmentButtonGroup<String>));
    final slidingSize = tester.getSize(find.byType(SlidingSegmentedControl));
    expect(groupSize.height, SegmentMetrics.height);
    expect(slidingSize.height, SegmentMetrics.primaryHeight);
  });

  test('TV 底栏: 等宽座位、无阴影、选中墨一致', () {
    final home = src('lib/pages/home.dart');
    final tv = home.substring(home.indexOf('_buildTVBottomNavBar'));
    expect(tv, contains('Expanded('));
    expect(tv, isNot(contains('BoxShadow')));
    expect(tv, contains('StarRailType.microLabelSize'));
    expect(tv, isNot(contains('onSecondaryContainer')));
  });

  test('裸 AppBar: 只剩编辑器标题框与扫码相机两处有意保留', () {
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final s = entity.readAsStringSync();
        for (final m in RegExp(r'(?<![A-Za-z])AppBar\(').allMatches(s)) {
          final before = s.substring(0, m.start);
          if (before.endsWith('common') || before.endsWith('_build')) {
            continue;
          }
          offenders.add(entity.path.replaceAll('\\', '/'));
        }
      }
    }
    expect(offenders.toSet(), {
      'lib/pages/editor.dart',
      'lib/pages/scan.dart',
      'lib/widgets/scaffold.dart',
    });
    final bar = commonAppBar(title: const Text('t'));
    expect(bar.elevation, 0);
    expect(bar.backgroundColor, Colors.transparent);
    expect(bar.surfaceTintColor, Colors.transparent);
  });

  test('阴影高光收敛: 令牌档位与局部光斑禁令', () {
    expect(StarRailShadow.floating(Brightness.dark), hasLength(1));
    expect(StarRailShadow.segmentLens(Brightness.dark), hasLength(1));
    expect(SpecularStrength.module, lessThan(SpecularStrength.lens));
    expect(SpecularStrength.lens, lessThan(SpecularStrength.bar));
    // 模块面无折射亮斑/对角光泽：高光画家只许均匀描边。
    final glass = src('lib/common/liquid_glass.dart');
    expect(glass, isNot(contains('RadialGradient')));
    expect(src('lib/widgets/card.dart'), isNot(contains('BoxShadow')));
  });

  testWidgets('金图: 模块面均匀、开关与分段同场', (tester) async {
    tester.view.physicalSize = const Size(780, 900);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          backgroundColor: const Color(0xFF171130),
          body: Padding(
            padding: const EdgeInsets.all(StarRailSpace.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CommonCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('模块面 · 均匀透感'),
                        CommonSwitch(value: true, onChanged: (_) {}),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CommonCard(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('第二模块 · 同宽同高'),
                        CommonSwitch(value: false, onChanged: (_) {}),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentButtonGroup<String>(
                  options: const [
                    SegmentOption(value: 'a', label: '规则'),
                    SegmentOption(value: 'b', label: '全局'),
                    SegmentOption(value: 'c', label: '直连'),
                  ],
                  selected: 'a',
                  onSelected: (_) {},
                ),
                const SizedBox(height: 16),
                SlidingSegmentedControl(
                  segments: const [
                    SlidingSegment(label: '规则'),
                    SlidingSegment(label: '全局'),
                    SlidingSegment(label: '直连'),
                  ],
                  selectedIndex: 1,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/c51_visual.png'),
    );
    // Golden text rasterisation differs on Windows and
    // macOS (font fallback pixel diffs, both seen in CI);
    // the golden is pinned on Linux runners only.
  }, skip: !Platform.isLinux);
}
