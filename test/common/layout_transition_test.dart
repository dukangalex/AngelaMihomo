// Telegram-iOS eyebrow report, batches 2-3 (2026-12-23):
// unified layout transition + modal push factor,
// transition lock, ready gate, status-bar hysteresis,
// baked-foreground cache governance, text-measure cache
// bound, long-list working interval.

import 'dart:ui' as ui;

import 'package:angelamihomo/common/glass.dart';
import 'package:angelamihomo/common/layout_transition.dart';
import 'package:angelamihomo/common/measure.dart';
import 'package:angelamihomo/widgets/builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(ModalPushFactor.resetForTest);

  test('modal push factor: nested depth, last close releases', () async {
    ModalPushFactor.push(transition: const LayoutTransition.immediate());
    ModalPushFactor.push(transition: const LayoutTransition.immediate());
    expect(ModalPushFactor.factor.value, 1);
    expect(ModalPushFactor.depth, 2);
    ModalPushFactor.pop(transition: const LayoutTransition.immediate());
    expect(ModalPushFactor.factor.value, 1, reason: 'still one sheet up');
    ModalPushFactor.pop(transition: const LayoutTransition.immediate());
    expect(ModalPushFactor.factor.value, 0);
    expect(ModalPushFactor.depth, 0);
  });

  testWidgets('ModalPushDim dims and shrinks chrome with the factor', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ModalPushDim(child: SizedBox(width: 100, height: 50)),
      ),
    );
    expect(find.byType(Opacity), findsNothing);
    ModalPushFactor.push(transition: const LayoutTransition.immediate());
    await tester.pump();
    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, closeTo(0.55, 0.001));
    ModalPushFactor.pop(transition: const LayoutTransition.immediate());
    await tester.pump();
    expect(find.byType(Opacity), findsNothing);
  });

  testWidgets('TransitionLock absorbs taps mid-route-transition only', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        body: TransitionLock(
                          child: ElevatedButton(
                            onPressed: () => taps++,
                            child: const Text('chrome'),
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // Mid-transition: chrome tap is absorbed. The
    // incoming page is still offstage to finders, so
    // tap its centre coordinates directly.
    final chrome = find.text('chrome', skipOffstage: false);
    expect(chrome, findsOneWidget);
    await tester.tapAt(tester.getCenter(chrome));
    await tester.pump(const Duration(milliseconds: 50));
    expect(taps, 0);
    await tester.pumpAndSettle();
    await tester.tap(find.text('chrome'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('ReadyGate: skeleton translucency, same seat, then full', (
    tester,
  ) async {
    Widget gate(bool ready) => MaterialApp(
      home: Scaffold(
        body: ReadyGate(
          ready: ready,
          child: const SizedBox(width: 120, height: 40, child: Text('title')),
        ),
      ),
    );
    await tester.pumpWidget(gate(false));
    await tester.pumpAndSettle();
    final skeleton = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    expect(skeleton.opacity, closeTo(0.35, 0.001));
    final sizeBefore = tester.getSize(find.text('title'));
    await tester.pumpWidget(gate(true));
    await tester.pumpAndSettle();
    final full = tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));
    expect(full.opacity, 1);
    expect(tester.getSize(find.text('title')), sizeBefore);
  });

  test('status-bar hysteresis: mid-band keeps previous decision', () {
    final h = StatusBarHysteresis();
    expect(h.update(0.1), Brightness.light);
    // Hovering mid-band never flips.
    for (final lum in [0.4, 0.5, 0.36, 0.54, 0.45]) {
      expect(h.update(lum), Brightness.light);
    }
    expect(h.update(0.8), Brightness.dark);
    for (final lum in [0.5, 0.4, 0.54]) {
      expect(h.update(lum), Brightness.dark);
    }
    expect(h.update(0.2), Brightness.light);
  });

  test('bake cache: 12 constellations, no stepwise growth', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final cache = GlassBakeCache(maxEntries: 4);
    Future<ui.Image> tiny() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawRect(
        const Rect.fromLTWH(0, 0, 4, 4),
        Paint()..color = Colors.white,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(4, 4);
      picture.dispose();
      return image;
    }

    // Cycle twelve constellation tints, releasing each
    // before the next (theme switch seat).
    for (var i = 0; i < 12; i++) {
      final key = glassBakeKey(
        tint: Color(0xFF000000 + i * 0x010101),
        borderColor: Colors.white,
        borderRadius: BorderRadius.circular(24),
      );
      await cache.acquire(key, tiny);
      cache.release(key);
      expect(cache.entryCount, lessThanOrEqualTo(4));
    }
    expect(cache.bakeCount, 12);
    expect(cache.disposeCount, 8, reason: 'evicted bakes are disposed');

    // Same key again: cache hit, no re-bake — and the key
    // carries no size, so a window resize cannot re-bake.
    final key = glassBakeKey(
      tint: const Color(0xFF000000 + 11 * 0x010101),
      borderColor: Colors.white,
      borderRadius: BorderRadius.circular(24),
    );
    await cache.acquire(key, tiny);
    expect(cache.bakeCount, 12);
    cache.release(key);
    cache.clearUnreferenced();
    expect(cache.entryCount, 0);
  });

  test('bake key: radius bucketed and capped, size absent', () {
    final a = glassBakeKey(
      tint: Colors.red,
      borderColor: null,
      borderRadius: BorderRadius.circular(999),
    );
    final b = glassBakeKey(
      tint: Colors.red,
      borderColor: null,
      borderRadius: BorderRadius.circular(60),
    );
    expect(a, b);
  });

  testWidgets('text measure cache stays bounded under long scroll', (
    tester,
  ) async {
    late Measure measure;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            measure = Measure.of(context, 1);
            return const SizedBox();
          },
        ),
      ),
    );
    for (var i = 0; i < 2000; i++) {
      measure.cachedTextSize(Text('node-name-$i'));
    }
    expect(measure.cachedTextSizeCount, lessThanOrEqualTo(512));
    // Hot entry survives eviction of older ones.
    final size = measure.cachedTextSize(const Text('node-name-1999'));
    expect(size.width, greaterThan(0));
  });

  testWidgets('working interval: zero in transition, one viewport settled', (
    tester,
  ) async {
    ScrollCacheExtent? seen;
    await tester.pumpWidget(
      MaterialApp(
        home: RouteScrollCacheBuilder(
          builder: (_, cacheExtent) {
            seen = cacheExtent;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, const ScrollCacheExtent.pixels(0));
    await tester.pumpAndSettle();
    expect(seen, const ScrollCacheExtent.viewport(1.0));
  });
}
