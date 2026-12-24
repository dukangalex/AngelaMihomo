// P0-4 (chain.36 audit, spare device): the first start after
// the combined8 upgrade appeared to fail twice, then succeeded
// with no configuration change. The exported log held only the
// apply start line — no completion, no failure, no start-abort
// reason — and a power tap during init/apply was silently
// dropped. These contracts keep that class diagnosable: every
// apply records how it ended and how long it took, every
// fast-start abort records its reason in the app event log
// (which persists at every log level), and a busy power tap
// says it is starting instead of doing nothing.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final controller = File('lib/controller.dart').readAsStringSync();
  final blockHome = File(
    'lib/views/dashboard/widgets/block_home.dart',
  ).readAsStringSync();

  test('apply records completion, non-configured and failure', () {
    expect(controller, contains('apply profile done (reason:'));
    expect(controller, contains('apply profile not configured (reason:'));
    expect(controller, contains('apply profile failed (reason:'));
    expect(controller, contains('applyWatch.elapsedMilliseconds'));
  });

  test('fast-start aborts record their reason in the event log', () {
    expect(
      controller,
      contains(
        "appEventLog.record('service', 'start aborted: no active profile')",
      ),
    );
    expect(
      controller,
      contains(
        "appEventLog.record('service', 'start aborted: setup config failed')",
      ),
    );
  });

  test('busy power tap is not silently dropped', () {
    expect(blockHome, contains('showNotifier(appLocalizations.startVpn)'));
    expect(blockHome, isNot(contains(': () {},\n      onPowerLongPress')));
  });
}
