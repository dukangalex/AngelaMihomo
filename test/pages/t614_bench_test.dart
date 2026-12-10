// T614 bench frames (Finding C): mid-swipe captures of
// (A) the shell watermark trio — BENCH_FIXED=0 paints it as
// the pre-fix shell does (one fixed overlay over the
// PageView); BENCH_FIXED=1 paints one overlay inside each
// page so it travels with the page. (B) SlidePages with two
// text-heavy pages held at a half-page offset (the snapshot
// ghosting suspect). Prefix via --dart-define=BENCH_PREFIX.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/slide_pages.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefix = String.fromEnvironment('BENCH_PREFIX', defaultValue: 'before');
const _fixed = bool.fromEnvironment('BENCH_FIXED', defaultValue: false);
// NB: not systemTemp — this box's /tmp is a 512MB tmpfs
// shared with parallel lines and fills up; the worktree's
// build dir is on the workspace filesystem.
final _outDir = '${Directory.current.path}/build/t614_bench';
const _goalDir = '../../goals/angelamihomo-bettbox-mihomo/hidden_files/t614-bench';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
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
}

ThemeData _theme(Brightness brightness, String themeId) => ThemeData(
  fontFamily: 'NotoSansSC',
  brightness: brightness,
  extensions: [
    ZodiacThemeExtension.of(resolveZodiacTheme(themeId), brightness),
    StarRailTokens.forBrightness(brightness),
  ],
);

Widget _trioSeat() {
  // The overlay's own anchor (ZodiacWatermarkOverlay):
  // left edge, bottom edge on the floating-bar reserve line.
  return const Positioned(
    left: 0,
    bottom: 84,
    child: Padding(
      padding: EdgeInsets.only(left: 16),
      child: ZodiacGuardianWatermark(themeId: 'sagittarius'),
    ),
  );
}

Widget _page(int i) {
  return ColoredBox(
    color: i == 0 ? const Color(0xFFDCE9F2) : const Color(0xFFF2E8DC),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 90, 18, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  i == 0 ? '主题 · 十二星座' : '设置 · 通用',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(i == 0 ? '当前主题卡片文本行一' : '设置行文本一'),
                Text(i == 0 ? '当前主题卡片文本行二' : '设置行文本二'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          for (var r = 0; r < 6; r++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('页面 $i 文本行 ${r + 1} · The quick brown fox'),
            ),
        ],
      ),
    ),
  );
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final bytes = data!.buffer.asUint8List();
    File('$_outDir/$name.png').writeAsBytesSync(bytes);
    Directory(_goalDir).createSync(recursive: true);
    File('$_goalDir/$name.png').writeAsBytesSync(bytes);
  });
}

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
    Directory(_goalDir).createSync(recursive: true);
  });

  testWidgets('T614 bench A watermark mid-swipe $_prefix', (tester) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: _theme(Brightness.light, 'sagittarius'),
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: Stack(
            fit: StackFit.expand,
            children: [
              PageView(
                controller: controller,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 2; i++)
                    _fixed
                        ? Stack(
                            fit: StackFit.expand,
                            children: [_page(i), _trioSeat()],
                          )
                        : _page(i),
                ],
              ),
              if (!_fixed) _trioSeat(),
            ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await _capture(tester, key, '$_prefix-watermark-rest');
    // Hold the swipe exactly half-way between the pages.
    controller.jumpTo(411 * 0.5);
    await tester.pump();
    await _capture(tester, key, '$_prefix-watermark-midswipe');
    expect(File('$_outDir/$_prefix-watermark-midswipe.png').existsSync(), isTrue);
  });

  testWidgets('T614 bench B slidepages mid-swipe $_prefix', (tester) async {
    await _loadFonts(tester);
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final controller = PageController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: _theme(Brightness.light, 'sagittarius'),
          home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: SlidePages(
              index: 0,
              controller: controller,
              onChanged: (_) {},
              children: [_page(0), _page(1)],
            ),
          ),
          ),
        ),
      ),
    );
    await tester.pump();
    controller.jumpTo(411 * 0.5);
    await tester.pump();
    await _capture(tester, key, '$_prefix-slidepages-midswipe');
    expect(File('$_outDir/$_prefix-slidepages-midswipe.png').existsSync(), isTrue);
  });
}
