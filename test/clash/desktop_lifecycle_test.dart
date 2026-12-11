import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// T647 batch 3c (desktop/helper lifecycle) regression pins.
// The socket handshake and helper concurrency have no Dart-side
// harness (they span the Go core and the Rust helper), so these
// pin the invariants at the source level, matching the batch 3a
// approach.
void main() {
  String read(String path) => File(path).readAsStringSync();

  test('core socket requires per-start token authentication', () {
    final service = read('lib/clash/service.dart');
    expect(service, contains('_mintSocketToken'));
    expect(service, contains('coreSocketAuth'));
    expect(service, contains('Rejected unauthenticated core socket'));
    expect(service, contains("environment['CORE_SOCKET_TOKEN']"));
    // Token never travels in argv.
    expect(service, isNot(contains('arg: socketToken')));
    final go = read('core/server_impl.go');
    expect(go, contains('CORE_SOCKET_TOKEN'));
    expect(go, contains('coreSocketAuth'));
  });

  test('kill waits for actual exit, teardown is unified', () {
    final service = read('lib/clash/service.dart');
    expect(service, contains('_killProcessAndWait'));
    expect(service, contains('ProcessSignal.sigkill'));
    expect(service, contains('Future<void> _teardownCore()'));
    // Both destroy and shutdown go through the one teardown.
    expect('await _teardownCore()'.allMatches(service).length, 2);
  });

  test('bind failure releases waiters instead of hanging', () {
    final service = read('lib/clash/service.dart');
    expect(service, contains('serverCompleter.completeError'));
    expect(service, contains('Core socket server unavailable'));
  });

  test('helper start is serialised and job failure fails start', () {
    final ops = read('services/helper/src/ops.rs');
    expect(ops, contains('stop_core_locked(&mut process)'));
    expect(ops, contains('Failed to bind core to job object'));
    expect(ops, isNot(contains('CoreJob::bind(&child).ok()')));
    expect(ops, contains('CORE_SOCKET_TOKEN'));
  });

  test('core death runs the bounded auto-restart supervisor', () {
    final service = read('lib/clash/service.dart');
    expect(service, contains('CoreRestartIncident'));
    expect(service, contains('_autoRestartLoop'));
    expect(service, contains('core auto-restart budget exhausted'));
    // The old single-attempt/one-minute-deferral gate is gone.
    expect(service, isNot(contains('_lastAutoRestartAt')));
    expect(service, isNot(contains('_pendingAutoRestart')));
  });

  test('helper health checks the registered binary path', () {
    final system = read('lib/common/system.dart');
    expect(system, contains('helperServiceBinaryPathIsCurrent'));
    expect(system, contains("['qc', appHelperService]"));
  });

  test('auto-launch register verifies definition, not existence', () {
    final system = read('lib/common/system.dart');
    expect(system, contains('_waitForTaskDefinitionCurrent'));
    final launch = read('lib/common/launch.dart');
    expect(launch, contains('reconcile'));
  });

  test('helper auth binds request id and rejects replays', () {
    final rpc = read('services/helper/src/rpc.rs');
    expect(rpc, contains('claim_request_id'));
    expect(rpc, contains('Rejected replayed helper request id'));
    final dart = read('lib/helper/helper.dart');
    expect(
      dart,
      contains(r"'$helperProtocolVersion:$id:$method:$bodyPayload'"),
    );
  });
}
