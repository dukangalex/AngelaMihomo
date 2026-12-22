/// Group-network / proxy coexistence arbitration (T670).
///
/// The built-in Tailscale entry and the proxy share one TUN,
/// one DNS path and one system-proxy setting. The core already
/// arbitrates the data plane (tailnet rules point at the
/// tailscale outbound when the entry is on, DIRECT + TUN
/// exclude + system DNS when it is off — see
/// tailscale_entry.dart); what was missing is the explicit,
/// checkable list: each conflict surface as a diagnostic item
/// with its current state and what to do about it. Pure
/// evaluation over plain inputs so every row is unit-testable;
/// no second group-network backend is added.
///
/// System-proxy bypass (combined14 batch E): while the entry
/// is on, the *effective* OS bypass list is the user's stored
/// list plus [tailnetBypassEntries]; the stored list itself is
/// never rewritten, so turning the entry off restores exactly
/// the user's own list and a manual list is never overwritten.
enum CoexistenceStatus { ok, attention, off }

enum CoexistenceKind { tailnetRoute, magicDns, pacBypass, tunExclude, exitDns }

class CoexistenceItem {
  final CoexistenceKind kind;
  final CoexistenceStatus status;

  /// Machine-readable detail the UI localises around (a bypass
  /// list, a suffix, a mode name). Never a credential.
  final String detail;

  const CoexistenceItem(this.kind, this.status, [this.detail = '']);
}

class CoexistenceInputs {
  /// Built-in entry switched on this session.
  final bool tailscaleEnabled;

  /// Core reports the device on the tailnet.
  final bool tailscaleConnected;

  /// MagicDNS suffix from the core status ('' when unknown).
  final String magicDnsSuffix;

  /// TUN currently enabled in the patch config.
  final bool tunEnabled;

  /// System proxy currently enabled.
  final bool systemProxyEnabled;

  /// System-proxy bypass list as configured.
  final List<String> bypassDomains;

  /// An exit node is chosen for internet traffic.
  final bool exitNodeChosen;

  /// DNS mode name from the patch config (fake-ip / normal...).
  final String dnsMode;

  const CoexistenceInputs({
    required this.tailscaleEnabled,
    required this.tailscaleConnected,
    this.magicDnsSuffix = '',
    required this.tunEnabled,
    required this.systemProxyEnabled,
    this.bypassDomains = const [],
    this.exitNodeChosen = false,
    this.dnsMode = '',
  });
}

/// Tailnet entries added to the effective system-proxy
/// bypass list while the entry is on: the MagicDNS name form,
/// the 100.64.0.0/10 range in both CIDR form (macOS/Linux)
/// and per-/16 wildcard form (Windows/Android host-pattern
/// syntax, which has no CIDR), and the tailnet IPv6 range.
/// Generic forms only — never a user's own tailnet name.
final List<String> tailnetBypassEntries = [
  '*.ts.net',
  '100.64.0.0/10',
  for (var i = 64; i < 128; i++) '100.$i.*',
  'fd7a:115c:a1e0::/48',
];

/// Compact display form of [tailnetBypassEntries] for the
/// arbitration row (the 64 wildcard entries collapse back to
/// the CIDR they decompose).
const tailnetBypassSummary = '*.ts.net, 100.64.0.0/10, fd7a:115c:a1e0::/48';

/// The bypass list actually handed to the OS. Entry on: user
/// entries first, missing tailnet entries appended (deduped
/// case-insensitively). Entry off: the user's list unchanged,
/// so no tailnet residue survives and manual entries are
/// never overwritten either way.
List<String> effectiveBypassDomains(
  List<String> userBypassDomains, {
  required bool tailscaleEnabled,
}) {
  if (!tailscaleEnabled) return List.of(userBypassDomains);
  final seen = {for (final e in userBypassDomains) e.trim().toLowerCase()};
  return [
    ...userBypassDomains,
    for (final entry in tailnetBypassEntries)
      if (!seen.contains(entry)) entry,
  ];
}

/// Bypass entries that keep tailnet traffic out of the system
/// proxy. The core rules already direct ts.net / 100.64.0.0/10;
/// the OS-level bypass must agree or browsers hand tailnet
/// names to the proxy port first. Coverage means all three:
/// the name form, the full IPv4 range (CIDR, the complete
/// wildcard decomposition, or a broader 100.*), and the
/// IPv6 range.
bool bypassCoversTailnet(List<String> bypassDomains) {
  final entries = {for (final e in bypassDomains) e.trim().toLowerCase()};
  final nameOk = entries.any((e) => e == 'ts.net' || e.endsWith('.ts.net'));
  final v4Ok =
      entries.contains('100.64.0.0/10') ||
      entries.contains('100.*') ||
      [for (var i = 64; i < 128; i++) '100.$i.*'].every(entries.contains);
  final v6Ok =
      entries.contains('fd7a:115c:a1e0::/48') ||
      entries.contains('fd7a::/48') ||
      entries.contains('fd7a:*');
  return nameOk && v4Ok && v6Ok;
}

List<CoexistenceItem> evaluateCoexistence(CoexistenceInputs inputs) {
  if (!inputs.tailscaleEnabled) {
    // Entry off: the standing external-Tailscale behaviour
    // (DIRECT + TUN exclude + system DNS) is the arbitration;
    // say so per surface instead of showing alarms.
    return const [
      CoexistenceItem(CoexistenceKind.tailnetRoute, CoexistenceStatus.off),
      CoexistenceItem(CoexistenceKind.magicDns, CoexistenceStatus.off),
      CoexistenceItem(CoexistenceKind.pacBypass, CoexistenceStatus.off),
      CoexistenceItem(CoexistenceKind.tunExclude, CoexistenceStatus.off),
      CoexistenceItem(CoexistenceKind.exitDns, CoexistenceStatus.off),
    ];
  }
  return [
    CoexistenceItem(
      CoexistenceKind.tailnetRoute,
      inputs.tailscaleConnected
          ? CoexistenceStatus.ok
          : CoexistenceStatus.attention,
    ),
    CoexistenceItem(
      CoexistenceKind.magicDns,
      inputs.magicDnsSuffix.isNotEmpty
          ? CoexistenceStatus.ok
          : CoexistenceStatus.attention,
      inputs.magicDnsSuffix,
    ),
    CoexistenceItem(
      CoexistenceKind.pacBypass,
      !inputs.systemProxyEnabled
          ? CoexistenceStatus.off
          : bypassCoversTailnet(inputs.bypassDomains)
          ? CoexistenceStatus.ok
          : CoexistenceStatus.attention,
      bypassCoversTailnet(inputs.bypassDomains)
          ? tailnetBypassSummary
          : inputs.bypassDomains.join(', '),
    ),
    CoexistenceItem(
      CoexistenceKind.tunExclude,
      inputs.tunEnabled ? CoexistenceStatus.ok : CoexistenceStatus.attention,
    ),
    CoexistenceItem(
      CoexistenceKind.exitDns,
      inputs.exitNodeChosen ? CoexistenceStatus.ok : CoexistenceStatus.off,
      inputs.dnsMode,
    ),
  ];
}
