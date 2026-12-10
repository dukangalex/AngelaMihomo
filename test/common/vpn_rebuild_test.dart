import 'package:angelamihomo/common/error_toast_deduper.dart';
import 'package:angelamihomo/common/vpn_rebuild.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('vpnRebuildNeededAfterApply (T628)', () {
    test('unchanged TUN fingerprint keeps the listener', () {
      expect(
        vpnRebuildNeededAfterApply(
          baselineOptions: '{"mtu":9000}',
          currentOptions: '{"mtu":9000}',
        ),
        isFalse,
      );
    });

    test('changed TUN fingerprint rebuilds', () {
      expect(
        vpnRebuildNeededAfterApply(
          baselineOptions: '{"mtu":9000}',
          currentOptions: '{"mtu":1500}',
        ),
        isTrue,
      );
    });

    test('unknown fingerprint rebuilds, never assumes unchanged', () {
      expect(
        vpnRebuildNeededAfterApply(
          baselineOptions: null,
          currentOptions: '{"mtu":9000}',
        ),
        isTrue,
      );
      expect(
        vpnRebuildNeededAfterApply(
          baselineOptions: '{"mtu":9000}',
          currentOptions: '',
        ),
        isTrue,
      );
    });
  });

  group('applyFailureMustStopVpn (T628)', () {
    test('prepare-stage failure keeps the running VPN', () {
      expect(
        applyFailureMustStopVpn(
          const SetupConfigFailure('parse error', applied: false),
        ),
        isFalse,
      );
    });

    test('failure at/after ApplyConfig fails closed', () {
      expect(
        applyFailureMustStopVpn(
          const SetupConfigFailure('panic', applied: true),
        ),
        isTrue,
      );
    });

    test('unclassified errors fail closed', () {
      expect(applyFailureMustStopVpn(StateError('x')), isTrue);
      expect(applyFailureMustStopVpn('raw string'), isTrue);
    });
  });

  group('isSelfRecoveringTransitionError (T628)', () {
    test('transitioning dial failures never toast', () {
      expect(
        isSelfRecoveringTransitionError(
          '(Cloudflare WARP) connect error: tun lifecycle is transitioning',
        ),
        isTrue,
      );
    });

    test('genuine failures still toast', () {
      expect(
        isSelfRecoveringTransitionError('dial tcp: connection refused'),
        isFalse,
      );
    });
  });
}
