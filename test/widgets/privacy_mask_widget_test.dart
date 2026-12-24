import 'package:angelamihomo/common/privacy_mask.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T669 leak-surface audit: the shared display widgets must
/// mask registered names, domains and IPs while privacy mode
/// is on, and show the exact original when it is off.
/// Surfaces audited: dashboard/proxies/profiles rows go
/// through EmojiText/TooltipText/ListItem/CommonChip;
/// connections through TooltipText + chips (2026-12-21:
/// TooltipText's plain-Text child itself must mask, not
/// only its tooltip message; MaskedText covers the
/// trajectory log line and chain-path rows); tailscale status
/// account/copy rows through EmojiText; dialogs through
/// ListItem. Plain Text with a sensitive value must use
/// EmojiText or PrivacyMask.mask itself.
void main() {
  tearDown(PrivacyMask.resetForTest);

  testWidgets('EmojiText and ListItem mask, then restore', (tester) async {
    PrivacyMask.register(['My Subscription', 'Tokyo Node 01']);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const EmojiText('Tokyo Node 01'),
              // The exact transform ListItem applies to its
              // title/subtitle.
              privacyMaskedWidget(const Text('My Subscription')),
              privacyMaskedWidget(
                const Text('www.example.com · 93.184.216.34'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.textContaining('Tokyo Node 01'), findsOneWidget);
    expect(find.textContaining('My Subscription'), findsOneWidget);

    PrivacyMask.enabled.value = true;
    await tester.pump();
    expect(find.textContaining('Tokyo'), findsNothing);
    expect(find.textContaining('My Subscription'), findsNothing);
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('93.184'), findsNothing);

    PrivacyMask.enabled.value = false;
    await tester.pump();
    expect(find.textContaining('Tokyo Node 01'), findsOneWidget);
    expect(find.textContaining('My Subscription'), findsOneWidget);
  });

  testWidgets('TooltipText plain-Text child and MaskedText mask', (
    tester,
  ) async {
    PrivacyMask.register(['Tokyo Node 01']);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TooltipText(text: Text('tcp://www.example.com:443')),
              MaskedText('[TCP] www.example.com --> Tokyo Node 01'),
              MaskedText('Example Group', whole: true),
            ],
          ),
        ),
      ),
    );
    expect(find.textContaining('www.example.com'), findsNWidgets(2));

    PrivacyMask.enabled.value = true;
    await tester.pump();
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('Tokyo Node 01'), findsNothing);
    expect(find.textContaining('Example Group'), findsNothing);

    PrivacyMask.enabled.value = false;
    await tester.pump();
    expect(find.textContaining('www.example.com'), findsNWidgets(2));
    expect(find.textContaining('Example Group'), findsOneWidget);
  });
}
