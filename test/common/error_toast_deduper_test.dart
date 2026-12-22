import 'package:angelamihomo/common/error_toast_deduper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ErrorToastDeduper (T462)', () {
    late DateTime now;
    late ErrorToastDeduper deduper;

    setUp(() {
      now = DateTime(2026, 12, 1, 10, 0);
      deduper = ErrorToastDeduper(clock: () => now);
    });

    test('window is 30 seconds', () {
      expect(deduper.window, const Duration(seconds: 30));
    });

    test('first occurrence shows', () {
      expect(deduper.shouldShow('boom'), isTrue);
    });

    test('same payload repeated within the window shows only once', () {
      // The T461 zombie case: the identical core error arrives once per
      // second. Only the first may become a toast inside the window.
      var shown = 0;
      for (var i = 0; i < 5; i++) {
        if (deduper.shouldShow('proxyName[美国] not found')) shown++;
        now = now.add(const Duration(seconds: 1));
      }
      expect(shown, 1);
    });

    test('same payload shows again after the window elapses', () {
      expect(deduper.shouldShow('boom'), isTrue);
      now = now.add(const Duration(seconds: 29));
      expect(deduper.shouldShow('boom'), isFalse);
      now = now.add(const Duration(seconds: 1));
      expect(deduper.shouldShow('boom'), isTrue);
    });

    test('alternating classes cannot re-show inside their window', () {
      // A/B/A within seconds: the old last-payload-only memory
      // let the second A through and stacked toasts.
      expect(deduper.shouldShow('a'), isTrue);
      now = now.add(const Duration(milliseconds: 100));
      expect(deduper.shouldShow('b'), isTrue);
      now = now.add(const Duration(milliseconds: 100));
      expect(deduper.shouldShow('a'), isFalse);
      expect(deduper.shouldShow('b'), isFalse);
      now = now.add(const Duration(seconds: 30));
      expect(deduper.shouldShow('a'), isTrue);
    });

    test('a different payload shows immediately, even inside the window', () {
      expect(deduper.shouldShow('first'), isTrue);
      now = now.add(const Duration(milliseconds: 100));
      expect(deduper.shouldShow('second'), isTrue);
      now = now.add(const Duration(milliseconds: 100));
      expect(deduper.shouldShow('second'), isFalse);
    });
  });
}
