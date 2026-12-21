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

/// Bypass entries that keep tailnet traffic out of the system
/// proxy. The core rules already direct ts.net / 100.64.0.0/10;
/// the OS-level bypass must agree or browsers hand tailnet
/// names to the proxy port first.
bool bypassCoversTailnet(List<String> bypassDomains) {
  bool covers(String needle) => bypassDomains.any((entry) {
    final value = entry.trim().toLowerCase();
    return value == needle ||
        value == '*.$needle' ||
        value == '.$needle' ||
        value.endsWith('.$needle');
  });
  final nameOk = covers('ts.net');
  final rangeOk = bypassDomains.any((entry) {
    final value = entry.trim();
    return value.startsWith('100.64.') ||
        value.startsWith('100.') && value.contains('*');
  });
  return nameOk && rangeOk;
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
      inputs.bypassDomains.join(', '),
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
