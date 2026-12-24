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

  // Every settings item's info icon lands on its own guide
  // chapter; all ten chapters (plus the flow chapters) must
  // carry real text in every locale, and the item chapters
  // must keep the what/default/how/what-changes/issues
  // structure in the authored languages.
  test('tailscale guide chapters cover every settings item', () async {
    for (final locale in locales) {
      final l10n = await AppLocalizations.load(locale);
      final chapters = [
        l10n.tailscaleGuideWhatBody,
        l10n.tailscaleGuideStatusBody,
        l10n.tailscaleGuideFrontProxyBody,
        l10n.tailscaleGuideHostnameBody,
        l10n.tailscaleGuideEphemeralBody,
        l10n.tailscaleGuideAcceptRoutesBody,
        l10n.tailscaleGuideExitNodeAllowLanBody,
        l10n.tailscaleGuideControlServerBody,
        l10n.tailscaleGuideCreateKeyBody,
        l10n.tailscaleGuideLogoutBody,
        l10n.tailscaleGuidePasteBody,
        l10n.tailscaleGuideExitNodeBody,
        l10n.tailscaleGuideMagicDnsBody,
        l10n.tailscaleGuideTroubleBody,
      ];
      for (final body in chapters) {
        expect(body.trim().length, greaterThan(40), reason: '$locale');
      }
      expect(l10n.tailscaleFrontProxyDirectFirst.trim(), isNotEmpty);
    }
    final en = await AppLocalizations.load(const Locale('en'));
    for (final marker in [
      'What it is:',
      'Default:',
      'How to use it:',
      'What changes:',
      'Common issues:',
    ]) {
      expect(en.tailscaleGuideFrontProxyBody, contains(marker));
      expect(en.tailscaleGuideStatusBody, contains(marker));
      expect(en.tailscaleGuideLogoutBody, contains(marker));
    }
    final zh = await AppLocalizations.load(const Locale('zh', 'CN'));
    for (final marker in ['是什么：', '默认：', '怎么操作：', '动了会怎样：', '常见问题：']) {
      expect(zh.tailscaleGuideFrontProxyBody, contains(marker));
      expect(zh.tailscaleGuideStatusBody, contains(marker));
      expect(zh.tailscaleGuideLogoutBody, contains(marker));
    }
  });
}
