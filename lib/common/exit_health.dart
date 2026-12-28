// Native exit health check (combined38): IPv6 leak verdict and
// exit-consistency verdict, judged locally from trace-echo probes.
//
// The checklist shape is borrowed from public IP-checkup sites
// (see the ipinfo.cv research note), but no third-party checkup
// API is called and no exit IP is sent anywhere for judgement:
// the probes are the same Cloudflare / ip.sb trace echoes the
// exit-IP detection already uses (registered in DATA-FLOW.md
// §7), ASN/country enrichment is the core's local GeoIP/ASN
// database, and every verdict below is a pure function of the
// four probe results. Probes run only when the user taps the
// check button on the IP lookup page — never automatically.

/// One trace-echo probe result, reduced to what the verdicts
/// need. [asn] is kept as reported (e.g. `AS13335`); comparison
/// goes through [normalizeAsn].
class ExitProbe {
  final String ip;
  final String countryCode;
  final String? asn;
  final String? asName;

  const ExitProbe({
    required this.ip,
    required this.countryCode,
    this.asn,
    this.asName,
  });

  bool get isIpv6 => ip.contains(':');
  bool get isIpv4 => !isIpv6 && ip.contains('.');

  /// Evidence label for the UI: country code and ASN, never the
  /// address itself (the health card adds no new plaintext IP
  /// surface beyond the exit cards above it).
  String get evidence {
    final parts = <String>[
      if (countryCode.trim().isNotEmpty) countryCode.trim().toUpperCase(),
      if (normalizeAsn(asn) != null) 'AS${normalizeAsn(asn)}',
      if ((asName ?? '').trim().isNotEmpty) asName!.trim(),
    ];
    return parts.join(' · ');
  }
}

/// Normalizes an ASN for comparison: strips an `AS` prefix in
/// any case, surrounding whitespace and leading zeros. Returns
/// null when there is nothing comparable (empty, or a bare
/// prefix with no digits) so callers judge `unknown` instead of
/// guessing.
String? normalizeAsn(String? asn) {
  if (asn == null) return null;
  var text = asn.trim().toUpperCase();
  if (text.startsWith('AS')) text = text.substring(2).trim();
  if (text.isEmpty) return null;
  if (RegExp(r'^\d+$').hasMatch(text)) {
    final stripped = text.replaceFirst(RegExp(r'^0+'), '');
    return stripped.isEmpty ? '0' : stripped;
  }
  return text;
}

String? _normalizeCountry(String? countryCode) {
  final text = (countryCode ?? '').trim().toUpperCase();
  return text.isEmpty ? null : text;
}

/// IPv6 leak verdict from the forced-family probes.
enum Ipv6LeakVerdict {
  /// v4 and v6 exits sit in the same ASN: the v6 path leaves
  /// through the same operator as the v4 path, so it is not a
  /// leak around the proxy.
  noLeakSameAsn,

  /// Different ASN and different country: the v6 exit is a
  /// different network in a different place — a confirmed leak
  /// around the selected exit.
  leakConfirmed,

  /// Different ASN, same country: could be a leak to the local
  /// ISP, could be the provider's separate v6 range. Suspicious,
  /// not confirmed.
  suspicious,

  /// No IPv6 exit answered: nothing to leak through.
  noIpv6,

  /// No IPv4 exit answered, so there is no baseline to compare.
  noIpv4,

  /// ASN or country missing on either side: no verdict rather
  /// than a guessed one.
  unknown,
}

/// Exit-consistency verdict from two independent trace sources.
enum ExitConsistencyVerdict {
  /// Same IP, or same ASN in the same country.
  consistent,

  /// Different ASN, same country: an exit pool or anycast set
  /// can look like this; worth a look, not proof of a problem.
  suspicious,

  /// Different countries from the two sources: the exit is not
  /// presenting one identity.
  inconsistent,

  /// A source did not answer, or ASN/country is missing.
  unknown,
}

/// Judges the IPv6 leak question. [v4] is the forced-IPv4 probe
/// result, [v6] the forced-IPv6 one; either may be null when
/// that family did not answer. A probe that answered in the
/// wrong family counts as that family not answering.
Ipv6LeakVerdict judgeIpv6Leak({ExitProbe? v4, ExitProbe? v6}) {
  if (v4 == null || !v4.isIpv4) return Ipv6LeakVerdict.noIpv4;
  if (v6 == null || !v6.isIpv6) return Ipv6LeakVerdict.noIpv6;
  final asn4 = normalizeAsn(v4.asn);
  final asn6 = normalizeAsn(v6.asn);
  final country4 = _normalizeCountry(v4.countryCode);
  final country6 = _normalizeCountry(v6.countryCode);
  if (asn4 == null || asn6 == null || country4 == null || country6 == null) {
    return Ipv6LeakVerdict.unknown;
  }
  if (asn4 == asn6) return Ipv6LeakVerdict.noLeakSameAsn;
  if (country4 != country6) return Ipv6LeakVerdict.leakConfirmed;
  return Ipv6LeakVerdict.suspicious;
}

/// Judges whether two independent trace sources see the same
/// exit identity.
ExitConsistencyVerdict judgeExitConsistency({
  ExitProbe? first,
  ExitProbe? second,
}) {
  if (first == null || second == null) {
    return ExitConsistencyVerdict.unknown;
  }
  if (first.ip.isNotEmpty && first.ip == second.ip) {
    return ExitConsistencyVerdict.consistent;
  }
  final asnA = normalizeAsn(first.asn);
  final asnB = normalizeAsn(second.asn);
  final countryA = _normalizeCountry(first.countryCode);
  final countryB = _normalizeCountry(second.countryCode);
  if (asnA == null || asnB == null || countryA == null || countryB == null) {
    return ExitConsistencyVerdict.unknown;
  }
  if (countryA != countryB) return ExitConsistencyVerdict.inconsistent;
  if (asnA != asnB) return ExitConsistencyVerdict.suspicious;
  return ExitConsistencyVerdict.consistent;
}

/// The four probe results plus both verdicts, as one report for
/// the UI. Any probe may be null (that endpoint/family did not
/// answer); the verdicts already account for that.
class ExitHealthReport {
  final ExitProbe? ipv4;
  final ExitProbe? ipv6;
  final ExitProbe? cloudflare;
  final ExitProbe? ipSb;

  const ExitHealthReport({this.ipv4, this.ipv6, this.cloudflare, this.ipSb});

  Ipv6LeakVerdict get ipv6Leak => judgeIpv6Leak(v4: ipv4, v6: ipv6);

  ExitConsistencyVerdict get consistency =>
      judgeExitConsistency(first: cloudflare, second: ipSb);

  bool get anyProbeAnswered =>
      ipv4 != null || ipv6 != null || cloudflare != null || ipSb != null;
}
