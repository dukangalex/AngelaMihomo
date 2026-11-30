import 'dart:async';

import 'package:angelamihomo/manager/broadcast_control.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// T438: the broadcast control router — the gate, the four
/// routes, and the subscription-update coalescing. The
/// actions are fakes here; the wiring onto AppController's
/// own start/stop/update paths is AndroidManager's, and the
/// native gate in front of this router is the receiver's.
void main() {
  group('T438 广播控制路由', () {
    late bool enabled;
    late List<String> calls;
    late List<String> logs;
    late BroadcastControlRouter router;
    Completer<void>? updateGate;

    setUp(() {
      enabled = true;
      calls = [];
      logs = [];
      updateGate = null;
      router = BroadcastControlRouter(
        isEnabled: () => enabled,
        startProxy: () async => calls.add('start'),
        stopProxy: () async => calls.add('stop'),
        toggleProxy: () async => calls.add('toggle'),
        updateSubscriptions: () async {
          calls.add('update');
          await updateGate?.future;
        },
        log: logs.add,
      );
    });

    test('开关关断时四个动作全部不响应', () async {
      enabled = false;
      for (final action in BroadcastControlActions.all) {
        await router.handle(action);
      }
      expect(calls, isEmpty);
      expect(logs.where((line) => line.contains('off')), hasLength(4));
    });

    test('开后四动作各路由到对应实现', () async {
      await router.handle(BroadcastControlActions.proxyStart);
      await router.handle(BroadcastControlActions.proxyStop);
      await router.handle(BroadcastControlActions.proxyToggle);
      await router.handle(BroadcastControlActions.subscriptionUpdate);
      expect(calls, ['start', 'stop', 'toggle', 'update']);
    });

    test('未知动作忽略且不触发任何实现', () async {
      await router.handle('FLY_TO_MOON');
      expect(calls, isEmpty);
      expect(logs.single, contains('unknown action'));
    });

    test('订阅更新运行中重复到达被合并，完成后可再触发', () async {
      updateGate = Completer<void>();
      final first = router.handle(BroadcastControlActions.subscriptionUpdate);
      // The first call is now parked inside the update.
      expect(router.updateInFlight, isTrue);
      await router.handle(BroadcastControlActions.subscriptionUpdate);
      expect(calls.where((call) => call == 'update'), hasLength(1));
      expect(logs.where((line) => line.contains('coalesced')), hasLength(1));
      updateGate!.complete();
      await first;
      expect(router.updateInFlight, isFalse);
      updateGate = null;
      await router.handle(BroadcastControlActions.subscriptionUpdate);
      expect(calls.where((call) => call == 'update'), hasLength(2));
    });

    test('启停不合并：连续两条 PROXY_START 都送达', () async {
      await router.handle(BroadcastControlActions.proxyStart);
      await router.handle(BroadcastControlActions.proxyStart);
      expect(calls, ['start', 'start']);
    });
  });

  group('T438 设置模型', () {
    test('广播控制默认关，存量 JSON 无此键时仍为关', () {
      expect(const AppSettingProps().broadcastControl, isFalse);
      expect(AppSettingProps.fromJson(const {}).broadcastControl, isFalse);
      expect(
        AppSettingProps.fromJson(const {
          'broadcastControl': true,
        }).broadcastControl,
        isTrue,
      );
      expect(
        const AppSettingProps().copyWith(broadcastControl: true).toJson(),
        containsPair('broadcastControl', true),
      );
    });
  });
}
