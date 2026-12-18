import 'dart:ui';

import 'package:angelamihomo/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';

// Regression: the two-layer Tailscale strings shipped with escaped
// placeholders (\${count}), so the status page rendered the literal
// text "在线 ${count}". Every parameterized Tailscale string must
// interpolate in every locale.
void main() {
  const locales = [
    Locale('en'),
    Locale('fa'),
    Locale('ja'),
    Locale('ko'),
    Locale('ru'),
    Locale('zh', 'CN'),
    Locale('zh', 'TC'),
  ];

  test('tailscale parameterized strings interpolate', () async {
    for (final locale in locales) {
      final l10n = await AppLocalizations.load(locale);
      final rendered = [
        l10n.tailscaleOnlineCount(4),
        l10n.tailscaleOfflineCount(3),
        l10n.tailscaleSubnetRoutesCount(2),
        l10n.tailscaleLogoutFailed('boom'),
        l10n.tailscalePingDirect('12'),
        l10n.tailscalePingDerp('iad', '34'),
        l10n.tailscalePingPeerRelay('56'),
        l10n.tailscaleExitActiveDesc('exit-a'),
      ];
      for (final text in rendered) {
        expect(text, isNot(contains(r'${')), reason: '$locale: $text');
        expect(text, isNot(contains(r'\$')), reason: '$locale: $text');
      }
      expect(l10n.tailscaleOnlineCount(4), contains('4'));
      expect(l10n.tailscaleOfflineCount(3), contains('3'));
      expect(l10n.tailscaleExitActiveDesc('exit-a'), contains('exit-a'));
    }
  });
}
