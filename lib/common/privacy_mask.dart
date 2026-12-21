import 'package:flutter/foundation.dart';

/// Global privacy mode (T669): one switch masks sensitive
/// identifiers everywhere they are displayed — subscription,
/// node and group names, domains, IP addresses, exit city and
/// account identifiers — so a screenshot or screen-share does
/// not leak them. Display only: the connection, the stored
/// configuration and local diagnostics are untouched, and
/// turning it off restores the exact original text.
///
/// How coverage works: surfaces register the literal sensitive
/// strings they know (profile labels, group/node names, exit
/// city/IP, tailnet names) via [PrivacyMask.register]; the
/// shared text widgets (EmojiText, TooltipText, ListItem) run
/// every string through [PrivacyMask.mask], which replaces
/// registered literals plus anything that looks like a domain,
/// an IP address or an email. A plain Text that shows a
/// sensitive value must use EmojiText or call mask itself —
/// the audit list lives in the T669 test.
class PrivacyMask {
  PrivacyMask._();

  /// Session-only on purpose: a screenshot mode that silently
  /// survives restarts reads as "my data disappeared". The
  /// banner stays visible while it is on.
  static final PrivacyNotifier enabled = PrivacyNotifier();

  static void _notifyRegistryChanged() => enabled.poke();

  static final Set<String> _literals = {};

  /// Literals shorter than this are too generic to mask safely
  /// (a node named "US" would blank half the UI).
  static const minLiteralLength = 3;

  static const maskGlyph = '•••';

  /// Replaces the registered literal set. Callers pass the
  /// full current set (profiles + groups + nodes + exit +
  /// tailnet); stale names from a removed profile must not
  /// keep masking unrelated text.
  static void register(Iterable<String> literals) {
    final next = <String>{
      for (final raw in literals)
        if (raw.trim().length >= minLiteralLength) raw.trim(),
    };
    if (next.length == _literals.length && next.containsAll(_literals)) {
      return;
    }
    _literals
      ..clear()
      ..addAll(next);
    // Force listeners (the shared text widgets) to repaint
    // with the new set even though the switch did not move.
    if (enabled.value) _notifyRegistryChanged();
  }

  static final _email = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  static final _ipv4 = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b');
  static final _ipv6 = RegExp(
    r'\b(?:[0-9A-Fa-f]{0,4}:){2,7}[0-9A-Fa-f]{0,4}\b',
  );
  // A dotted host name with a plausible TLD. Deliberately
  // requires a letter in the last label so version numbers
  // (1.19.7) and delays survive.
  static final _domain = RegExp(r'\b(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}\b');
  // The homepage intranet tile's sanctioned half-display
  // ('192.16…' / 'fe80:…') still identifies the LAN segment;
  // in privacy mode it collapses like a full address.
  static final _halfIp = RegExp(r'\b(?:\d{1,3}\.\d{1,3}|[0-9A-Fa-f]{2,4}:)…');

  /// Masks [text] when privacy mode is on; identity otherwise.
  static String mask(String text) {
    if (!enabled.value || text.isEmpty) return text;
    var out = text;
    // Longest first so a node name containing a group name
    // collapses to one glyph run, not nested fragments.
    final sorted = _literals.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final literal in sorted) {
      if (out.contains(literal)) {
        out = out.replaceAll(literal, maskGlyph);
      }
    }
    out = out.replaceAll(_email, maskGlyph);
    out = out.replaceAll(_ipv4, maskGlyph);
    out = out.replaceAllMapped(_ipv6, (m) {
      // Times (12:30:45) and ratios match the loose IPv6 shape;
      // a real address carries a hex letter or a :: run.
      final value = m.group(0)!;
      final looksAddress =
          value.contains('::') || RegExp(r'[A-Fa-f]').hasMatch(value);
      return looksAddress ? maskGlyph : value;
    });
    out = out.replaceAll(_domain, maskGlyph);
    out = out.replaceAll(_halfIp, maskGlyph);
    return out;
  }

  /// Masks a value that is sensitive as a whole (current node /
  /// group / subscription name, exit location, intranet
  /// address): the entire string — flag emoji included —
  /// collapses to the glyph, without depending on the literal
  /// registry holding this exact display form (the homepage
  /// node line, for one, shows a flag-deduped transform of the
  /// registered name). Empty stays empty so no-profile /
  /// no-reading layouts are unchanged; identity when off.
  static String maskWhole(String text) {
    if (!enabled.value || text.trim().isEmpty) return text;
    return maskGlyph;
  }

  /// Test seam.
  static void resetForTest() {
    _literals.clear();
    enabled.value = false;
  }
}

class PrivacyNotifier extends ValueNotifier<bool> {
  PrivacyNotifier() : super(false);

  void poke() => notifyListeners();
}
