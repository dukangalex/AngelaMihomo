import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:flutter_test/flutter_test.dart';

// Per-provider sync: every rule item syncs on its own.
// Seeded (File) rule sets must refresh the signed bundle
// first and never reload/stamp when that check fails (T644
// honesty); HTTP providers fetch directly in the core.
void main() {
  ExternalProvider provider({
    String type = 'Rule',
    String vehicleType = 'File',
  }) => ExternalProvider(
    name: 'abema',
    type: type,
    count: 21,
    vehicleType: vehicleType,
    updateAt: DateTime(2026, 12, 11),
  );

  test('seeded rule provider refreshes bundle before core reload', () async {
    final calls = <String>[];
    final result = await syncSingleProvider(
      provider(),
      refreshBundle: () async => calls.add('bundle'),
      update: (name) async {
        calls.add('update:$name');
        return providerUpdateUnchanged;
      },
    );
    expect(result, providerUpdateUnchanged);
    expect(calls, ['bundle', 'update:abema']);
  });

  test('bundle refresh failure throws, core never reloads', () async {
    var updated = false;
    await expectLater(
      syncSingleProvider(
        provider(),
        refreshBundle: () async => throw 'offline',
        update: (_) async {
          updated = true;
          return providerUpdateChanged;
        },
      ),
      throwsA('offline'),
    );
    expect(updated, isFalse);
  });

  test('HTTP provider syncs without bundle refresh', () async {
    var bundleCalls = 0;
    final result = await syncSingleProvider(
      provider(vehicleType: 'HTTP'),
      refreshBundle: () async => bundleCalls++,
      update: (_) async => providerUpdateChanged,
    );
    expect(result, providerUpdateChanged);
    expect(bundleCalls, 0);
  });

  test('empty core answer is a failure, never a success', () async {
    await expectLater(
      syncSingleProvider(
        provider(vehicleType: 'HTTP'),
        refreshBundle: () async {},
        update: (_) async => '',
      ),
      throwsA(contains('empty')),
    );
  });
}
