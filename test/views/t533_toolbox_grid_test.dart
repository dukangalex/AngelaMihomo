// T533 bench: the toolbox as a fixed small-module grid.
//
// The ruling (user, 2026-12-05): the toolbox's tools
// become small modules in the sample's two-column card
// form, skinned in the app's own design language, and
// the whole inventory fits ONE screen — no scrolling —
// at the real entries under the phone's 1.4 text scale.
//
// Assertions:
//  * the grid never scrolls (physics + zero scroll
//    extent + a drag moves nothing) and every one of
//    the fourteen tiles lands inside the body, in the
//    saved order, titles and short summaries as shipped;
//  * every tile text fits its slot: the painted
//    paragraph neither exceeds its line cap nor paints
//    wider/taller than its box (the T530/T532 per-slot
//    rule, applied to every word on the page);
//  * the tile fill is REALLY translucent: rendered over
//    two flat scaffold fields (pure red, pure green —
//    the field plays the role production's zodiac
//    backgroundBase plays), the show-through measured
//    from captured pixels sits in the porcelain band,
//    nowhere near solid;
//  * desktop width reflows to four columns, still one
//    screen, still no scrolling.
//
// Combined31 (2026-12-25) breathing rework: fixed-
// geometry centred content block, reserved two-line
// summary slot, painted-size fonts, 10dp grid gap,
// columns from a ~300dp max tile width, tile height
// clamped [96, 124] (short bodies scroll at 96, tall
// ones centre the capped grid). The bench also pins
// equal tile size, chip/title/summary edge alignment
// and painted font bounds across all seven locales
// and several widths.
//
// Captures go to <systemTemp>/t533_toolbox/*.png.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/theme.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/toolbox.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _outDir = '${Directory.systemTemp.path}/t533_toolbox';

bool _fontsLoaded = false;

Future<void> _loadFonts(WidgetTester tester) async {
  if (_fontsLoaded) return;
  _fontsLoaded = true;
  await tester.runAsync(() async {
    final sc = await File('assets/fonts/NotoSansSC-Regular.ttf').readAsBytes();
    await (FontLoader(
      'NotoSansSC',
    )..addFont(Future.value(ByteData.view(sc.buffer)))).load();
    final sym = await File(
      'test/fixtures/fonts/NotoSansSymbols-Regular.ttf',
    ).readAsBytes();
    await (FontLoader(
      'NotoSansSymbols',
    )..addFont(Future.value(ByteData.view(sym.buffer)))).load();
    final icons = await File(
      'test/fixtures/fonts/MaterialIcons-Regular.otf',
    ).readAsBytes();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(Future.value(ByteData.view(icons.buffer)))).load();
  });
}

void _seedState(Size viewSize) {
  globalState.appState = AppState(
    brightness: Brightness.dark,
    isInit: true,
    version: 0,
    viewSize: viewSize,
    pageLabel: PageLabel.tools,
    requests: FixedList(maxLength),
    logs: FixedList(maxLogLength),
    traffics: FixedList<Traffic>(30),
    totalTraffic: Traffic(),
    systemUiOverlayStyle: const SystemUiOverlayStyle(),
  );
  globalState.config = Config(
    themeProps: const ThemeProps(themeMode: ThemeMode.system),
    currentProfileId: null,
    profiles: const [],
    proxiesStyle: defaultProxiesStyle,
  );
}

/// The production theme shape: the colour scheme is the
/// selected constellation's own variant table (the
/// genColorScheme path), the extensions are the zodiac
/// theme + the star-rail skeleton.
ThemeData _theme(Brightness brightness) {
  final selection = resolveAppTheme('scorpio');
  return ThemeData(
    fontFamily: 'NotoSansSC',
    fontFamilyFallback: const ['NotoSansSymbols'],
    brightness: brightness,
    colorScheme: selection.variantFor(brightness).toColorScheme(brightness),
    extensions: [
      ZodiacThemeExtension.of(resolveZodiacTheme('scorpio'), brightness),
      StarRailTokens.forBrightness(brightness),
    ],
  );
}

/// Pumps the toolbox page over a backdrop. [field] null
/// rides the production ZodiacBackdrop (the shell's
/// app-wide page background); a colour paints that
/// flat field instead, for the pixel show-through
/// measurement.
Future<GlobalKey> _pumpPage(
  WidgetTester tester, {
  required Brightness brightness,
  Color? field,
  Size logical = const Size(411, 914),
  Locale locale = const Locale('zh'),
}) async {
  _seedState(logical);
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(logical.width * 2, logical.height * 2);
  addTearDown(tester.view.reset);
  final key = GlobalKey();
  final container = ProviderContainer();
  addTearDown(container.dispose);
  final media = MediaQueryData.fromView(
    tester.view,
  ).copyWith(textScaler: const TextScaler.linear(1.4));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: _theme(brightness),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: RepaintBoundary(
          key: key,
          child: MediaQuery(
            data: media,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: field == null
                      ? const ZodiacBackdrop()
                      : ColoredBox(color: field),
                ),
                Builder(
                  builder: (context) {
                    globalState.theme = CommonTheme.of(context, 1);
                    globalState.measure = Measure.of(context, 1);
                    return const ToolboxPage();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return key;
}

Future<void> _saveShot(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$_outDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
  });
}

Future<(ByteData, int)> _shotBytes(WidgetTester tester, GlobalKey key) async {
  await tester.pump();
  late ByteData data;
  late int w;
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    w = image.width;
    data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  });
  return (data, w);
}

(int, int, int) _px(ByteData data, int imgW, double x, double y) {
  final ix = (x * 2).round();
  final iy = (y * 2).round();
  final o = (iy * imgW + ix) * 4;
  return (data.getUint8(o), data.getUint8(o + 1), data.getUint8(o + 2));
}

Finder _tiles() => find.descendant(
  of: find.byType(GridView),
  matching: find.byType(CommonCard),
);

/// Every text painted inside the tiles fits its slot:
/// the paragraph stays within its line cap and never
/// paints past its box in either dimension.
void _assertTileTextsFit(WidgetTester tester) {
  final tiles = tester.widgetList(_tiles()).toList();
  // T558: the converter hub is the fourteenth tool.
  expect(tiles.length, 16, reason: 'all sixteen tools are on the page');
  for (final tile in tiles) {
    final texts = tester.widgetList<Text>(
      find.descendant(of: find.byWidget(tile), matching: find.byType(Text)),
    );
    expect(texts.length, 2, reason: 'a tile is title + summary');
    for (final text in texts) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.byWidget(text),
      );
      expect(
        paragraph.didExceedMaxLines,
        isFalse,
        reason: '"${text.data}" exceeds its line cap',
      );
      expect(
        paragraph.textSize.width,
        lessThanOrEqualTo(paragraph.size.width + 0.6),
        reason: '"${text.data}" paints wider than its slot',
      );
      expect(
        paragraph.textSize.height,
        lessThanOrEqualTo(paragraph.size.height + 0.6),
        reason: '"${text.data}" paints taller than its slot',
      );
    }
  }
}

/// Combined31 geometry: every tile the same size, the
/// grid gap uniform, and inside each tile the chip,
/// title and summary on shared edges — chip inset by
/// [padH], title [titleGap] after the chip and centred
/// on it, summary starting on the chip's edge
/// [summaryGap] below it. Painted font sizes (design
/// size x the bench's 1.4 scaler) stay inside the drawn
/// geometry: title at most [titlePainted], summary
/// between the 12.5 legibility floor and
/// [summaryPainted]. LTR only; the fa case asserts
/// equal size and text fit instead.
void _assertEqualAndAligned(
  WidgetTester tester, {
  required int columns,
  required double padH,
  required double titleGap,
  required double summaryGap,
  required double titlePainted,
  required double summaryPainted,
}) {
  final tiles = tester.widgetList(_tiles()).toList();
  final rects = [for (final t in tiles) tester.getRect(find.byWidget(t))];
  for (final rect in rects) {
    expect(rect.width, closeTo(rects.first.width, 0.6), reason: 'equal width');
    expect(
      rect.height,
      closeTo(rects.first.height, 0.6),
      reason: 'equal height',
    );
  }
  // Uniform 10dp grid gap, both axes.
  expect(rects[1].left - rects[0].right, closeTo(10, 0.6));
  expect(rects[columns].top - rects[0].bottom, closeTo(10, 0.6));
  final entries = orderedToolboxEntries(const []);
  for (var i = 0; i < tiles.length; i++) {
    final chip = tester.getRect(
      find.byKey(Key('toolboxChip-${entries[i].id}')),
    );
    final texts = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byWidget(tiles[i]),
            matching: find.byType(Text),
          ),
        )
        .toList();
    final title = tester.getRect(find.byWidget(texts[0]));
    final summary = tester.getRect(find.byWidget(texts[1]));
    expect(chip.left - rects[i].left, closeTo(padH, 0.6), reason: 'tile $i');
    expect(title.left - chip.right, closeTo(titleGap, 0.6), reason: 'tile $i');
    expect(
      title.center.dy,
      closeTo(chip.center.dy, 1.0),
      reason: 'tile $i title centred on chip',
    );
    expect(summary.left, closeTo(chip.left, 0.6), reason: 'tile $i summary');
    expect(
      summary.top - chip.bottom,
      closeTo(summaryGap, 0.6),
      reason: 'tile $i summary gap',
    );
    // Header sits at the same offset in every tile of
    // its row (centred block, reserved summary slot).
    expect(
      chip.top - rects[i].top,
      closeTo(
        tester.getRect(find.byKey(Key('toolboxChip-${entries[0].id}'))).top -
            rects[0].top,
        0.6,
      ),
      reason: 'tile $i header offset',
    );
    final titleSize = texts[0].style!.fontSize! * 1.4;
    final summarySize = texts[1].style!.fontSize! * 1.4;
    expect(titleSize, lessThanOrEqualTo(titlePainted + 0.1));
    expect(titleSize, greaterThanOrEqualTo(12.4));
    expect(summarySize, lessThanOrEqualTo(summaryPainted + 0.1));
    expect(summarySize, greaterThanOrEqualTo(12.4));
  }
}

void _assertOneScreen(WidgetTester tester) {
  final grid = find.byType(GridView);
  expect(grid, findsOneWidget);
  final gridView = tester.widget<GridView>(grid);
  expect(gridView.physics, isA<NeverScrollableScrollPhysics>());
  final scrollable = find.descendant(
    of: grid,
    matching: find.byType(Scrollable),
  );
  final position = tester.state<ScrollableState>(scrollable).position;
  expect(
    position.maxScrollExtent,
    0,
    reason: 'the grid has nothing to scroll to',
  );
  final viewport = tester.getRect(grid);
  for (final tile in tester.widgetList(_tiles())) {
    final rect = tester.getRect(find.byWidget(tile));
    expect(
      viewport.contains(rect.topLeft) &&
          viewport.contains(rect.bottomRight - const Offset(0.01, 0.01)),
      isTrue,
      reason: 'tile at $rect escapes the one-screen grid $viewport',
    );
  }
}

(ByteData, int)? _redRender;
Rect? _redTileRect;

void main() {
  setUpAll(() {
    Directory(_outDir).createSync(recursive: true);
  });

  for (final brightness in [Brightness.dark, Brightness.light]) {
    testWidgets('one screen of small modules, ${brightness.name}, zh', (
      tester,
    ) async {
      await _loadFonts(tester);
      final key = await _pumpPage(tester, brightness: brightness);
      await _saveShot(tester, key, 'phone-${brightness.name}');
      _assertOneScreen(tester);
      // Titles and short summaries, in the shipped order.
      final entries = orderedToolboxEntries(const []);
      expect(entries.length, 16);
      final tiles = tester.widgetList(_tiles()).toList();
      for (var i = 0; i < entries.length; i++) {
        final texts = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byWidget(tiles[i]),
                matching: find.byType(Text),
              ),
            )
            .toList();
        expect(texts[0].data, entries[i].title, reason: 'tile $i title');
        expect(
          texts[1].data,
          entries[i].shortDescription,
          reason: 'tile $i summary',
        );
        // The summary is the SHORT form for the nine
        // tools that gained a *DescShort string; the
        // speed test's full text is itself one short
        // line, and the three T510 entries always
        // shipped short descriptions.
        const shortened = {
          'routeTrace',
          'ipLookup',
          'mrsLookup',
          'dnsQuery',
          'natTest',
          'localPing',
          'iperf',
          'ageTool',
          'trafficStats',
        };
        if (shortened.contains(entries[i].id)) {
          expect(
            entries[i].shortDescription,
            isNot(entries[i].description),
            reason: 'tile $i carries the short summary',
          );
        }
      }
      _assertTileTextsFit(tester);
      _assertEqualAndAligned(
        tester,
        columns: 2,
        padH: 12,
        titleGap: 10,
        summaryGap: 7,
        titlePainted: 16,
        summaryPainted: 13.5,
      );
      // A drag moves nothing: the page does not scroll.
      final before = tester.getTopLeft(find.byWidget(tiles.first));
      await tester.drag(find.byType(GridView), const Offset(0, -240));
      await tester.pump();
      expect(tester.getTopLeft(find.byWidget(tiles.first)), before);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('one screen, en (long-word locale)', (tester) async {
    await _loadFonts(tester);
    final key = await _pumpPage(
      tester,
      brightness: Brightness.dark,
      locale: const Locale('en'),
    );
    await _saveShot(tester, key, 'phone-en-dark');
    _assertOneScreen(tester);
    _assertTileTextsFit(tester);
    _assertEqualAndAligned(
      tester,
      columns: 2,
      padH: 12,
      titleGap: 10,
      summaryGap: 7,
      titlePainted: 16,
      summaryPainted: 13.5,
    );
    expect(tester.takeException(), isNull);
  });

  // All seven locales at the normal phone size: one
  // screen, every summary whole inside its slot.
  for (final locale in AppLocalizations.delegate.supportedLocales) {
    testWidgets('one screen, locale $locale', (tester) async {
      await _loadFonts(tester);
      await _pumpPage(tester, brightness: Brightness.dark, locale: locale);
      _assertOneScreen(tester);
      _assertTileTextsFit(tester);
      final sizes = [
        for (final t in tester.widgetList(_tiles()))
          tester.getSize(find.byWidget(t)),
      ];
      for (final size in sizes) {
        expect(size.width, closeTo(sizes.first.width, 0.6));
        expect(size.height, closeTo(sizes.first.height, 0.6));
      }
      expect(tester.takeException(), isNull);
    });
  }

  // Width adaptation: a small window gains a third
  // column, a laptop width five; tiles stay equal,
  // capped at 124dp tall, one screen throughout.
  testWidgets('small window reflows to three columns', (tester) async {
    await _loadFonts(tester);
    await _pumpPage(
      tester,
      brightness: Brightness.dark,
      logical: const Size(800, 1000),
    );
    _assertOneScreen(tester);
    _assertTileTextsFit(tester);
    final tiles = tester.widgetList(_tiles()).toList();
    final tops = [
      for (final t in tiles.take(3)) tester.getTopLeft(find.byWidget(t)).dy,
    ];
    expect(tops.toSet().length, 1, reason: 'three tiles share the first row');
    expect(
      tester.getTopLeft(find.byWidget(tiles[3])).dy,
      greaterThan(tops.first),
    );
    expect(tester.getSize(find.byWidget(tiles.first)).height, 124);
    _assertEqualAndAligned(
      tester,
      columns: 3,
      padH: 16,
      titleGap: 11,
      summaryGap: 9,
      titlePainted: 17,
      summaryPainted: 14,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('laptop width reflows to five columns, en', (tester) async {
    await _loadFonts(tester);
    await _pumpPage(
      tester,
      brightness: Brightness.dark,
      logical: const Size(1280, 800),
      locale: const Locale('en'),
    );
    _assertOneScreen(tester);
    _assertTileTextsFit(tester);
    final tiles = tester.widgetList(_tiles()).toList();
    final tops = [
      for (final t in tiles.take(5)) tester.getTopLeft(find.byWidget(t)).dy,
    ];
    expect(tops.toSet().length, 1, reason: 'five tiles share the first row');
    expect(
      tester.getTopLeft(find.byWidget(tiles[5])).dy,
      greaterThan(tops.first),
    );
    expect(tester.getSize(find.byWidget(tiles.first)).height, 124);
    expect(tester.takeException(), isNull);
  });

  // Short body: below the 96dp breathing tile the grid
  // scrolls at that height instead of squeezing or
  // clipping text (combined31; combined30 scrolled at
  // a compact 74dp).
  testWidgets('short body scrolls at min tile height, no clip', (tester) async {
    await _loadFonts(tester);
    final key = await _pumpPage(
      tester,
      brightness: Brightness.dark,
      logical: const Size(360, 640),
    );
    await _saveShot(tester, key, 'phone-short-dark');
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(grid.physics, isA<ClampingScrollPhysics>());
    for (final tile in tester.widgetList(_tiles())) {
      expect(tester.getSize(find.byWidget(tile)).height, 96);
      for (final text in tester.widgetList<Text>(
        find.descendant(of: find.byWidget(tile), matching: find.byType(Text)),
      )) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.byWidget(text),
        );
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: '"${text.data}" exceeds its line cap',
        );
        expect(
          paragraph.textSize.height,
          lessThanOrEqualTo(paragraph.size.height + 0.6),
          reason: '"${text.data}" paints taller than its slot',
        );
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop width reflows to six columns, still one screen', (
    tester,
  ) async {
    await _loadFonts(tester);
    final key = await _pumpPage(
      tester,
      brightness: Brightness.light,
      logical: const Size(1600, 1000),
    );
    await _saveShot(tester, key, 'desktop-light');
    _assertOneScreen(tester);
    // Six columns at the ~300dp tile-width target: the
    // first six tiles share one row, height capped.
    final tiles = tester.widgetList(_tiles()).toList();
    final tops = [
      for (final t in tiles.take(6)) tester.getTopLeft(find.byWidget(t)).dy,
    ];
    expect(tops.toSet().length, 1, reason: 'six tiles share the first row');
    final seventh = tester.getTopLeft(find.byWidget(tiles[6])).dy;
    expect(seventh, greaterThan(tops.first), reason: 'the seventh wraps');
    expect(tester.getSize(find.byWidget(tiles.first)).height, 124);
    _assertTileTextsFit(tester);
    _assertEqualAndAligned(
      tester,
      columns: 6,
      padH: 16,
      titleGap: 11,
      summaryGap: 9,
      titlePainted: 17,
      summaryPainted: 14,
    );
    expect(tester.takeException(), isNull);
  });

  // The tile fill is the porcelain token made visible:
  // over a pure-red field and a pure-green field the
  // painted tile pixel must mix the two fields in the
  // token's proportion — solid would read ~0. Two
  // one-pump tests (a page mounted twice in one test
  // leaves a pending timer behind in its furniture);
  // the red render hands its pixels over.
  testWidgets('tile fills really let the field through (red)', (tester) async {
    await _loadFonts(tester);
    final key = await _pumpPage(
      tester,
      brightness: Brightness.dark,
      field: const Color(0xFFFF0000),
    );
    _redRender = await _shotBytes(tester, key);
    _redTileRect = tester.getRect(_tiles().first);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tile fills really let the field through (green)', (
    tester,
  ) async {
    await _loadFonts(tester);
    final key = await _pumpPage(
      tester,
      brightness: Brightness.dark,
      field: const Color(0xFF00FF00),
    );
    final (bytesG, wG) = await _shotBytes(tester, key);
    final (bytesR, wR) = _redRender!;
    final rect = _redTileRect!;
    // Sample the first tile's right interior: clear of
    // the glyph chip, the title and the summary (the
    // centred content block leaves the right side bare).
    final samples = <double>[];
    for (var dx = 14.0; dx <= 60; dx += 6) {
      final x = rect.right - dx;
      final y = rect.center.dy;
      final pxR = _px(bytesR, wR, x, y);
      final pxG = _px(bytesG, wG, x, y);
      samples.add(
        ((pxR.$1 - pxG.$1).abs() / 255 + (pxR.$2 - pxG.$2).abs() / 255) / 2,
      );
    }
    samples.sort();
    final through = samples[samples.length ~/ 2];
    expect(
      through,
      inInclusiveRange(0.05, 0.18),
      reason: 'dark tile show-through $through (2026-12-27 去漏光 thick tier, not solid)',
    );
    expect(tester.takeException(), isNull);
  });
}
