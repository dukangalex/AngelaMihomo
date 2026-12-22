import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/views/config/tailscale_status.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Combined14 batch H: privacy mode leaked the Tailscale
/// page — the exit node's full MagicDNS name and device
/// names stayed plain while the banner said masked. Every
/// tailnet surface (exit row + description sentence, account,
/// self/peer names and addresses, MagicDNS, coexistence
/// detail) must mask while on and restore exactly when off,
/// and copy actions must never put the plain value on the
/// clipboard. Fixtures are synthetic.
void main() {
  tearDown(PrivacyMask.resetForTest);

  const exitDns = 'desk-pc-01.example.ts.net';
  const status = TailscaleStatus(
    kind: TailscaleStatusKind.connected,
    account: 'user@example.com',
    selfName: 'phone-01',
    selfDnsName: 'phone-01.example.ts.net',
    selfIps: ['100.64.0.2', 'fd7a:115c:a1e0::2'],
    magicDnsSuffix: 'example.ts.net',
    currentExitNode: exitDns,
    peers: [
      TailscalePeer(
        name: 'desk-pc-01',
        dnsName: exitDns,
        ips: ['100.64.0.3'],
        online: true,
        exitNode: true,
      ),
    ],
  );

  testWidgets('tailscale surfaces mask, then restore', (tester) async {
    tailscaleRegisterPrivacyLiterals(status);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: Scaffold(
          body: ListView(
            children: [
              TailscaleExitNodeRow(
                exitValue: exitDns,
                exitValueSensitive: true,
                description: 'Exit active via desk-pc-01 ($exitDns)',
                alarming: false,
                pending: false,
                showGrantAction: false,
                onTap: () {},
                onInfo: () {},
                onGrantAction: () {},
              ),
              const MaskedText('user@example.com', whole: true),
              const MaskedText('phone-01', whole: true),
              const MaskedText('100.64.0.2', whole: true),
              const MaskedText('fd7a:115c:a1e0::2', whole: true),
              const MaskedText('example.ts.net', whole: true),
              const MaskedText('desk-pc-01', whole: true),
              const MaskedText('100.64.0.3', whole: true),
              // Coexistence detail sentence form.
              const MaskedText('MagicDNS (example.ts.net)'),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    for (final plain in [
      exitDns,
      'user@example.com',
      'phone-01',
      '100.64.0.2',
      'example.ts.net',
      'desk-pc-01',
    ]) {
      expect(find.textContaining(plain), findsWidgets, reason: plain);
    }

    PrivacyMask.enabled.value = true;
    await tester.pump();
    for (final plain in [
      'desk-pc-01',
      'example.ts.net',
      'user@example.com',
      'phone-01',
      '100.64.0.2',
      '100.64.0.3',
      'fd7a:115c',
    ]) {
      expect(find.textContaining(plain), findsNothing, reason: plain);
    }
    expect(find.textContaining(PrivacyMask.maskGlyph), findsWidgets);

    PrivacyMask.enabled.value = false;
    await tester.pump();
    expect(find.textContaining(exitDns), findsWidgets);
    expect(find.textContaining('phone-01'), findsOneWidget);
  });

  test('copy policy: masked glyph while on, original while off', () {
    expect(PrivacyMask.copyValue(exitDns), exitDns);
    PrivacyMask.enabled.value = true;
    expect(PrivacyMask.copyValue(exitDns), PrivacyMask.maskGlyph);
    expect(
      PrivacyMask.copyValue('https://login.example.com/auth/secret'),
      PrivacyMask.maskGlyph,
    );
  });

  test('registered tailnet names mask inside sentences', () {
    tailscaleRegisterPrivacyLiterals(status);
    PrivacyMask.enabled.value = true;
    final masked = PrivacyMask.mask(
      'phone-01 via desk-pc-01.example.ts.net (100.64.0.3)',
    );
    expect(masked, isNot(contains('phone-01')));
    expect(masked, isNot(contains('desk-pc-01')));
    expect(masked, isNot(contains('example.ts.net')));
    expect(masked, isNot(contains('100.64.0.3')));
  });
}
