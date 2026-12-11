import 'dart:async';
import 'dart:io';

import 'package:angelamihomo/plugins/method_channel_timeout.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// T647 batch 3 (lifecycle) regression coverage. Behavioural tests
// for the channel timeout; source-shape pins for the native/Dart
// lifecycle invariants that have no Dart-side harness (Kotlin
// gate, service-isolate serialisation, bounded IPC wait).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('t647-test-channel');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('a handler that never replies times out instead of hanging', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => Completer<Object?>().future,
    );
    await expectLater(
      invokeMethodTimed<bool>(
        channel,
        'neverReplies',
        null,
        const Duration(milliseconds: 50),
      ),
      throwsA(isA<TimeoutException>()),
    );
  });

  test('a replying handler returns its value', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => true);
    expect(await invokeMethodTimed<bool>(channel, 'ok'), isTrue);
  });

  test('confirmed transition timeout outlives native start+cleanup', () {
    // Native: 45s start timeout + 15s cleanup stop.
    expect(
      confirmedTransitionTimeout,
      greaterThan(const Duration(seconds: 60)),
    );
  });

  group('lifecycle source invariants', () {
    String read(String path) => File(path).readAsStringSync();

    test('IPC wait is bounded and preload surfaces failure', () {
      final lib = read('lib/clash/lib.dart');
      expect(lib, contains('ipcWaitTimeout'));
      expect(lib, contains('throw TimeoutException'));
      expect(
        lib,
        isNot(
          contains('for (var attempt = 1; ; attempt++) {\n      if (sendPort'),
        ),
      );
    });

    test('service isolate start/stop serialised with generation', () {
      final main = read('lib/main.dart');
      expect(main, contains('serviceLifecycleLock'));
      expect(main, contains('generation != serviceGeneration'));
      expect(main, contains('listenerStarted != true'));
    });

    test('confirmed lifecycle catches Error, not only Exception', () {
      final kt = read(
        'android/app/src/main/kotlin/app/angelamihomo/plugins/ConfirmedVpnLifecycle.kt',
      );
      expect(kt, contains('catch (_: Throwable)'));
      expect(kt, contains('CancellationException'));
    });

    test('stop callback is not suppressed by request serial', () {
      final kt = read(
        'android/app/src/main/kotlin/app/angelamihomo/plugins/VpnPlugin.kt',
      );
      expect(
        kt,
        contains('val resumeAfterStop = { onStopped?.invoke(); Unit }'),
      );
    });

    test('onDestroy always completes destruction confirmation', () {
      for (final path in [
        'android/app/src/main/kotlin/app/angelamihomo/services/AngelaMihomoVpnService.kt',
        'android/app/src/main/kotlin/app/angelamihomo/services/AngelaMihomoService.kt',
      ]) {
        final kt = read(path);
        expect(
          kt,
          contains(
            '} finally {\n            destructionComplete.complete(Unit)',
          ),
          reason: path,
        );
      }
    });

    test('PENDING timeout outlives the confirmed lifecycle', () {
      final kt = read(
        'android/app/src/main/kotlin/app/angelamihomo/GlobalState.kt',
      );
      expect(kt, contains('PENDING_TIMEOUT_MS = 65_000L'));
    });

    test('apply coalescing runs the trailing round after failure', () {
      final dart = read('lib/controller.dart');
      expect(dart, contains('queued trailing apply must run even'));
    });

    test('encryption migration is compare-and-swap', () {
      final dart = read('lib/common/profile_file.dart');
      expect(dart, contains('_migratePlaintextInPlace'));
      expect(dart, contains('if (current != stored)'));
    });

    test('data auto-update first run is cancellable and single-flight', () {
      final dart = read('lib/application.dart');
      expect(dart, contains('_autoUpdateDataFirstRunTimer'));
      expect(dart, contains('_dataAutoUpdateInFlight'));
      expect(
        dart,
        isNot(contains('Future.delayed(\n      const Duration(seconds: 30)')),
      );
    });
  });
}
