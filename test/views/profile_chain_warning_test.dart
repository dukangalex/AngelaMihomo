import 'package:angelamihomo/views/profile_chain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The chain combination notice (front does not support UDP /
/// Cloudflare self-built front + WireGuard exit unsupported)
/// is stated in red at normal size, Bettbox-style — never
/// small print or grey hint text (user定版 2026-12-23).
void main() {
  testWidgets('chain combo warning text is theme error red, normal size', (
    tester,
  ) async {
    const errorColor = Color(0xFFB3261E);
    final theme = ThemeData(
      colorScheme: const ColorScheme.dark(error: errorColor),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(
          body: ChainComboWarningText('不支持：Cloudflare 自建类前置'),
        ),
      ),
    );
    final text = tester.widget<Text>(find.byType(Text));
    expect(text.style?.color, errorColor);
    // No explicit small size: the surrounding list subtitle
    // supplies the normal size, and nothing here shrinks it.
    expect(text.style?.fontSize, isNull);
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
  });
}
