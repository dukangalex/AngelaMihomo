import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/dashboard/widgets/profile_info.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// P0-1 (chain.36 audit): the homepage today-traffic readout
/// froze at its first fetch (typically 0.00 B at connect).
/// The provider now re-queries every 15s while watched,
/// recomputes the day on each read, retries after a failed
/// first read, and stops when nobody watches it. The desktop
/// trend card reads the same provider, so it inherits this.
void main() {
  Widget harness({
    required Future<TrafficStatsResult> Function({
      required String start,
      required String end,
      required int top,
    })
    fetcher,
    DateTime Function()? clock,
  }) {
    return ProviderScope(
      overrides: [
        todayTrafficFetcherProvider.overrideWithValue(fetcher),
        if (clock != null)
          todayTrafficClockProvider.overrideWithValue(clock),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          final value = ref.watch(todayTrafficProvider).value;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Text(value == null ? 'dash' : '${value.total}'),
          );
        },
      ),
    );
  }

  testWidgets('first read 0, second read after 15s shows real total', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        fetcher: ({required start, required end, required top}) async {
          calls++;
          expect(top, 1);
          return calls == 1
              ? const TrafficStatsResult()
              : const TrafficStatsResult(up: 100, down: 200);
        },
      ),
    );
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    expect(calls, 1);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(calls, 2);
    expect(find.text('300'), findsOneWidget);
  });

  testWidgets('failed first read shows dash then retries', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        fetcher: ({required start, required end, required top}) async {
          calls++;
          if (calls == 1) throw StateError('core not up');
          return const TrafficStatsResult(up: 1, down: 2);
        },
      ),
    );
    await tester.pump();
    expect(find.text('dash'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('day is recomputed on each read across midnight', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 20, 23, 59, 50);
    final days = <String>[];
    await tester.pumpWidget(
      harness(
        clock: () => now,
        fetcher: ({required start, required end, required top}) async {
          days.add(start);
          expect(end, start);
          return const TrafficStatsResult(up: 1);
        },
      ),
    );
    await tester.pump();
    expect(days, ['2026-12-20']);

    now = DateTime(2026, 12, 21, 0, 0, 10);
    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(days, ['2026-12-20', '2026-12-21']);
  });

  testWidgets('leaving the page stops the polling', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      harness(
        fetcher: ({required start, required end, required top}) async {
          calls++;
          return const TrafficStatsResult(up: 1);
        },
      ),
    );
    await tester.pump();
    expect(calls, 1);

    await tester.pumpWidget(const SizedBox());
    // autoDispose teardown may take a frame; then no timer
    // may fire a further query however long we wait.
    await tester.pump();
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(calls, 1);
  });

  testWidgets('background stops the 15s re-query, foreground '
      'refreshes immediately', (tester) async {
    addTearDown(() => globalState.backgroundMode.value = false);
    var calls = 0;
    await tester.pumpWidget(
      harness(
        fetcher: ({required start, required end, required top}) async {
          calls++;
          return TrafficStatsResult(up: calls);
        },
      ),
    );
    await tester.pump();
    expect(calls, 1);
    expect(find.text('1'), findsOneWidget);

    // Backgrounded: however long passes, no re-query.
    globalState.backgroundMode.value = true;
    await tester.pump(const Duration(minutes: 5));
    await tester.pump();
    expect(calls, 1);

    // Foreground again: immediate refresh, no 15s wait,
    // and the foreground cadence resumes from there.
    globalState.backgroundMode.value = false;
    await tester.pump();
    await tester.pump();
    expect(calls, 2);
    expect(find.text('2'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(calls, 3);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('a fetch settling in background does not re-arm, '
      'resume still refreshes', (tester) async {
    addTearDown(() => globalState.backgroundMode.value = false);
    var calls = 0;
    await tester.pumpWidget(
      harness(
        fetcher: ({required start, required end, required top}) async {
          calls++;
          return TrafficStatsResult(up: calls);
        },
      ),
    );
    await tester.pump();
    expect(calls, 1);

    globalState.backgroundMode.value = true;
    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(calls, 1);

    globalState.backgroundMode.value = false;
    await tester.pump();
    await tester.pump();
    expect(calls, 2);
  });
}
