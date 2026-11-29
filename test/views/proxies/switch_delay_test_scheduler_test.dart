import 'package:angelamihomo/views/proxies/common.dart';
import 'package:flutter_test/flutter_test.dart';

/// T370: the scheduler decides when a switch-triggered delay test
/// fires. Rapid consecutive switches must collapse into one test for
/// the final landing group; separate landings each get their test.
void main() {
  const window = Duration(milliseconds: 40);

  SwitchDelayTestScheduler buildScheduler(List<String> fired) {
    return SwitchDelayTestScheduler(
      settleWindow: window,
      onSettled: (groupName) async {
        fired.add(groupName);
      },
    );
  }

  Future<void> settle() => Future<void>.delayed(window * 3);

  test('a single switch fires one test for its group', () async {
    final fired = <String>[];
    final scheduler = buildScheduler(fired);

    scheduler.schedule('入口组');
    expect(scheduler.pendingGroupName, '入口组');
    expect(fired, isEmpty);

    await settle();
    expect(fired, ['入口组']);
    expect(scheduler.pendingGroupName, isNull);
  });

  test('rapid consecutive switches only test the final landing', () async {
    final fired = <String>[];
    final scheduler = buildScheduler(fired);

    scheduler.schedule('入口组');
    await Future<void>.delayed(window ~/ 2);
    scheduler.schedule('出口组');
    await Future<void>.delayed(window ~/ 2);
    scheduler.schedule('入口组');
    expect(fired, isEmpty);

    await settle();
    expect(fired, ['入口组']);
  });

  test('separate landings each fire their own test', () async {
    final fired = <String>[];
    final scheduler = buildScheduler(fired);

    scheduler.schedule('入口组');
    await settle();
    scheduler.schedule('出口组');
    await settle();

    expect(fired, ['入口组', '出口组']);
  });

  test('cancel drops a pending test (core stop / restart)', () async {
    final fired = <String>[];
    final scheduler = buildScheduler(fired);

    scheduler.schedule('入口组');
    scheduler.cancel();
    expect(scheduler.pendingGroupName, isNull);

    await settle();
    expect(fired, isEmpty);
  });

  test('nothing scheduled means nothing fires', () async {
    final fired = <String>[];
    buildScheduler(fired);

    await settle();
    expect(fired, isEmpty);
  });
}
