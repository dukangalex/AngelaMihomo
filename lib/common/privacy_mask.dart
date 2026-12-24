import 'dart:async';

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

  /// Literals fed by surfaces whose sensitive names do not
  /// live in provider state (the tailnet: device names,
  /// MagicDNS suffix, account, peer addresses). Additive for
  /// the session on purpose: a name learned while connected
  /// must keep masking after the status read that carried it
  /// is gone, and masking a departed peer's name elsewhere
  /// is harmless next to leaking it.
  static final Set<String> _extraLiterals = {};
  static var _extraPokeScheduled = false;

  /// Sorted-literal cache (c24 optimize): mask() runs per
  /// text widget per rebuild and used to union + sort the
  /// whole registry (thousands of node names) on every call.
  /// Invalidated whenever either registry actually changes.
  static List<String>? _sortedCache;

  static void registerExtra(Iterable<String> literals) {
    var changed = false;
    for (final raw in literals) {
      final value = raw.trim();
      if (value.length >= minLiteralLength && _extraLiterals.add(value)) {
        changed = true;
      }
    }
    if (changed) _sortedCache = null;
    if (!changed || !enabled.value || _extraPokeScheduled) return;
    _extraPokeScheduled = true;
    // Callers may register during build; poking listeners
    // synchronously there can mark built widgets dirty
    // mid-frame. A microtask lands after the build.
    scheduleMicrotask(() {
      _extraPokeScheduled = false;
      if (enabled.value) _notifyRegistryChanged();
    });
  }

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
    _sortedCache = null;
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
  // Bypass-list forms (combined14 batch E): wildcard ranges
  // (100.64.*) and CIDR ranges (100.64.0.0/10,
  // fd7a:115c:a1e0::/48) identify the tailnet segment as
  // surely as a full address, so they collapse whole,
  // prefix length included.
  static final _wildcardIp = RegExp(r'\b\d{1,3}(?:\.\d{1,3}){0,2}\.\*');
  static final _cidr = RegExp(
    r'\b(?:\d{1,3}\.){3}\d{1,3}/\d{1,2}\b'
    r'|\b[0-9A-Fa-f]{1,4}(?::[0-9A-Fa-f]{0,4}){1,7}/\d{1,3}\b',
  );

  /// Masks [text] when privacy mode is on; identity otherwise.
  static String mask(String text) {
    if (!enabled.value || text.isEmpty) return text;
    var out = text;
    // Longest first so a node name containing a group name
    // collapses to one glyph run, not nested fragments.
    final sorted = _sortedCache ??= ({..._literals, ..._extraLiterals}.toList()
      ..sort((a, b) => b.length.compareTo(a.length)));
    for (final literal in sorted) {
      if (out.contains(literal)) {
        out = out.replaceAll(literal, maskGlyph);
      }
    }
    out = out.replaceAll(_email, maskGlyph);
    out = out.replaceAll(_cidr, maskGlyph);
    out = out.replaceAll(_wildcardIp, maskGlyph);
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

  /// The value a copy action may put on the clipboard:
  /// privacy mode copies the mask glyph, never the plain
  /// sensitive value — the clipboard is a display surface
  /// the moment it is pasted into a screenshot.
  static String copyValue(String value) => enabled.value ? maskGlyph : value;

  /// Test seam.
  static void resetForTest() {
    _literals.clear();
    _extraLiterals.clear();
    _sortedCache = null;
    enabled.value = false;
  }
}

class PrivacyNotifier extends ValueNotifier<bool> {
  PrivacyNotifier() : super(false);

  void poke() => notifyListeners();
}
