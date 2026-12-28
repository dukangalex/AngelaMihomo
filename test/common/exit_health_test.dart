import 'package:angelamihomo/common/exit_health.dart';
import 'package:flutter_test/flutter_test.dart';

// combined38: the exit-health verdict tables. Example data is
// synthetic (documentation ranges / invented ASNs).
void main() {
  ExitProbe v4({String country = 'JP', String? asn = 'AS64500'}) =>
      ExitProbe(ip: '203.0.113.10', countryCode: country, asn: asn);
  ExitProbe v6({String country = 'JP', String? asn = 'AS64500'}) =>
      ExitProbe(ip: '2001:db8::10', countryCode: country, asn: asn);

  group('normalizeAsn', () {
    test('strips prefix in any case, whitespace and leading zeros', () {
      expect(normalizeAsn('AS64500'), '64500');
      expect(normalizeAsn('as64500'), '64500');
      expect(normalizeAsn(' 64500 '), '64500');
      expect(normalizeAsn('AS064500'), '64500');
      expect(normalizeAsn('as 64500'), '64500');
    });

    test('nothing comparable is null, never a guess', () {
      expect(normalizeAsn(null), isNull);
      expect(normalizeAsn(''), isNull);
      expect(normalizeAsn('  '), isNull);
      expect(normalizeAsn('AS'), isNull);
    });
  });

  group('judgeIpv6Leak', () {
    test('same ASN is not a leak, even across countries', () {
      expect(judgeIpv6Leak(v4: v4(), v6: v6()), Ipv6LeakVerdict.noLeakSameAsn);
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: v6(country: 'US'),
        ),
        Ipv6LeakVerdict.noLeakSameAsn,
      );
    });

    test('ASN spelling differences do not fake a leak', () {
      expect(
        judgeIpv6Leak(
          v4: v4(asn: 'as64500'),
          v6: v6(asn: '64500'),
        ),
        Ipv6LeakVerdict.noLeakSameAsn,
      );
    });

    test('different ASN and different country is a confirmed leak', () {
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: v6(country: 'CN', asn: 'AS64501'),
        ),
        Ipv6LeakVerdict.leakConfirmed,
      );
    });

    test('different ASN, same country is suspicious', () {
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: v6(asn: 'AS64501'),
        ),
        Ipv6LeakVerdict.suspicious,
      );
    });

    test('no IPv6 answer means nothing to leak through', () {
      expect(judgeIpv6Leak(v4: v4(), v6: null), Ipv6LeakVerdict.noIpv6);
      // Answered in the wrong family counts as not answering.
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: const ExitProbe(ip: '203.0.113.99', countryCode: 'CN'),
        ),
        Ipv6LeakVerdict.noIpv6,
      );
    });

    test('no IPv4 baseline means no comparison', () {
      expect(judgeIpv6Leak(v4: null, v6: v6()), Ipv6LeakVerdict.noIpv4);
      expect(judgeIpv6Leak(v4: null, v6: null), Ipv6LeakVerdict.noIpv4);
    });

    test('missing ASN or country is unknown, never guessed', () {
      expect(
        judgeIpv6Leak(v4: v4(asn: null), v6: v6()),
        Ipv6LeakVerdict.unknown,
      );
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: v6(asn: ''),
        ),
        Ipv6LeakVerdict.unknown,
      );
      expect(
        judgeIpv6Leak(
          v4: v4(country: ''),
          v6: v6(country: 'CN'),
        ),
        Ipv6LeakVerdict.unknown,
      );
      expect(
        judgeIpv6Leak(
          v4: v4(),
          v6: v6(country: ''),
        ),
        Ipv6LeakVerdict.unknown,
      );
    });
  });

  group('judgeExitConsistency', () {
    ExitProbe source({
      String ip = '203.0.113.10',
      String country = 'JP',
      String? asn = 'AS64500',
    }) => ExitProbe(ip: ip, countryCode: country, asn: asn);

    test('same IP is consistent even without ASN data', () {
      expect(
        judgeExitConsistency(
          first: source(asn: null),
          second: source(asn: null),
        ),
        ExitConsistencyVerdict.consistent,
      );
    });

    test('same ASN and country with different IPs is consistent', () {
      expect(
        judgeExitConsistency(
          first: source(),
          second: source(ip: '203.0.113.11'),
        ),
        ExitConsistencyVerdict.consistent,
      );
    });

    test('different ASN, same country is suspicious (pool/anycast)', () {
      expect(
        judgeExitConsistency(
          first: source(),
          second: source(ip: '203.0.113.11', asn: 'AS64501'),
        ),
        ExitConsistencyVerdict.suspicious,
      );
    });

    test('different countries are inconsistent', () {
      expect(
        judgeExitConsistency(
          first: source(),
          second: source(ip: '198.51.100.7', country: 'US', asn: 'AS64501'),
        ),
        ExitConsistencyVerdict.inconsistent,
      );
      // Even inside one ASN: the exit presents two countries.
      expect(
        judgeExitConsistency(
          first: source(),
          second: source(ip: '198.51.100.7', country: 'US'),
        ),
        ExitConsistencyVerdict.inconsistent,
      );
    });

    test('missing source or data is unknown', () {
      expect(
        judgeExitConsistency(first: source(), second: null),
        ExitConsistencyVerdict.unknown,
      );
      expect(
        judgeExitConsistency(first: null, second: null),
        ExitConsistencyVerdict.unknown,
      );
      expect(
        judgeExitConsistency(
          first: source(asn: null),
          second: source(ip: '203.0.113.11'),
        ),
        ExitConsistencyVerdict.unknown,
      );
      expect(
        judgeExitConsistency(
          first: source(country: ''),
          second: source(ip: '203.0.113.11', country: 'US'),
        ),
        ExitConsistencyVerdict.unknown,
      );
    });
  });

  group('ExitHealthReport', () {
    test('verdicts derive from the four probes', () {
      final report = ExitHealthReport(
        ipv4: v4(),
        ipv6: v6(country: 'CN', asn: 'AS64501'),
        cloudflare: v4(),
        ipSb: v4(),
      );
      expect(report.ipv6Leak, Ipv6LeakVerdict.leakConfirmed);
      expect(report.consistency, ExitConsistencyVerdict.consistent);
      expect(report.anyProbeAnswered, isTrue);
    });

    test('empty report answers nothing and judges nothing', () {
      const report = ExitHealthReport();
      expect(report.anyProbeAnswered, isFalse);
      expect(report.ipv6Leak, Ipv6LeakVerdict.noIpv4);
      expect(report.consistency, ExitConsistencyVerdict.unknown);
    });

    test('evidence carries country and ASN, never the address', () {
      final probe = v4();
      expect(probe.evidence, 'JP · AS64500');
      expect(probe.evidence.contains(probe.ip), isFalse);
    });
  });
}
