import 'package:angelamihomo/models/clash_config.dart';
import 'package:flutter_test/flutter_test.dart';

// T633: intranet (tailnet) space is a standing direct exception,
// same class as LAN/private. It must never be pulled into the TUN
// route set: desktop route-exclude always unions it, and the
// Android route-into-VPN list always has it carved out.
void main() {
  group('subtractRoutePrefix', () {
    test('carves 100.64.0.0/10 out of the everything route', () {
      final routes = subtractRoutePrefix(['0.0.0.0/0'], '100.64.0.0/10');
      // No surviving prefix may cover a tailnet address, and the
      // pieces around the carve-out must still be present.
      expect(routes, contains('100.0.0.0/10'));
      expect(routes, contains('100.128.0.0/9'));
      expect(routes, isNot(contains('96.0.0.0/4')));
      for (final route in routes) {
        expect(subtractRoutePrefix([route], '100.64.0.0/10'), [
          route,
        ], reason: '$route still overlaps the intranet range');
      }
    });

    test('carves the tailnet ULA out of ::/0', () {
      final routes = subtractRoutePrefix(['::/0'], 'fd7a:115c:a1e0::/48');
      for (final route in routes) {
        expect(subtractRoutePrefix([route], 'fd7a:115c:a1e0::/48'), [
          route,
        ], reason: '$route still overlaps the tailnet ULA');
      }
      expect(routes, contains('::/1'));
    });

    test('non-overlapping and unparseable entries pass through', () {
      expect(subtractRoutePrefix(['192.168.0.0/16'], '100.64.0.0/10'), [
        '192.168.0.0/16',
      ]);
      expect(subtractRoutePrefix(['bogus'], '100.64.0.0/10'), ['bogus']);
      expect(subtractRoutePrefix(['100.100.0.0/16'], '100.64.0.0/10'), [
        // Fully inside the excluded range: dropped entirely.
      ]);
    });
  });

  test('Android default bypass list excludes the intranet range', () {
    expect(defaultBypassPrivateRouteAddress, isNot(contains('96.0.0.0/4')));
    for (final route in defaultBypassPrivateRouteAddress) {
      expect(subtractRoutePrefix([route], '100.64.0.0/10'), [
        route,
      ], reason: '$route pulls tailnet space into the VPN');
    }
  });

  test('desktop default bypass list names the intranet range', () {
    expect(
      defaultDesktopBypassPrivateRouteAddress,
      containsAll(intranetRouteExcludeAddress),
    );
  });

  test('getRealTun always route-excludes intranet on desktop', () {
    const tun = Tun(enable: true);
    // Bypass on with a custom list that omits intranet space.
    final custom = tun.getRealTun(
      true,
      bypassPrivateRouteAddress: const ['192.168.0.0/16'],
    );
    expect(
      custom.routeExcludeAddress,
      containsAll(['192.168.0.0/16', ...intranetRouteExcludeAddress]),
    );
    // Bypass off: intranet exclusion still applies.
    final off = tun.getRealTun(false);
    expect(off.routeExcludeAddress, containsAll(intranetRouteExcludeAddress));
  });
}
