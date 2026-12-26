import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// The Rust rule engine switch's guide chapter. Follows the
/// app-wide guide entry rule: the ⓘ beside the switch on
/// the Enhanced Tools page lands directly here. One
/// five-part chapter (what / default / how / effect /
/// trouble), same layout language as the Tailscale guide:
/// part labels as pills, the default part as a highlighted
/// bar, numbered instructions as circled steps. Body copy
/// is only split and re-laid-out, so every language gets
/// the same layout.
class RustEngineGuidePage extends StatelessWidget {
  const RustEngineGuidePage({super.key});

  /// Splits a leading `label: rest` / `label：rest` when the
  /// label is short enough to be a part label.
  (String, String)? _splitLabel(String line) {
    var colon = -1;
    for (var i = 0; i < line.length && i <= 24; i++) {
      if (line[i] == ':' || line[i] == '：') {
        colon = i;
        break;
      }
      if ('。．.!！?？'.contains(line[i])) return null;
    }
    if (colon <= 0) return null;
    final label = line.substring(0, colon).trim();
    final rest = line.substring(colon + 1).trim();
    if (label.isEmpty || rest.isEmpty) return null;
    return (label, rest);
  }

  /// Splits `preamble 1. step 2. step …` into the preamble
  /// and the step texts in order.
  (String, List<String>) _splitSteps(String text) {
    final starts = <int>[];
    var expected = 1;
    var from = 0;
    while (true) {
      final marker = '$expected. ';
      final at = text.indexOf(marker, from);
      if (at < 0) break;
      final before = at == 0 ? '' : text[at - 1];
      if (at == 0 || ' 。．：:'.contains(before)) {
        starts.add(at);
        expected++;
        from = at + marker.length;
      } else {
        from = at + 1;
      }
    }
    if (starts.length < 2) return (text, const []);
    final preamble = text.substring(0, starts.first).trim();
    final steps = <String>[];
    for (var i = 0; i < starts.length; i++) {
      final end = i + 1 < starts.length ? starts[i + 1] : text.length;
      steps.add(text.substring(starts[i] + '${i + 1}. '.length, end).trim());
    }
    return (preamble, steps);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final scheme = context.colorScheme;
    final bodyStyle = context.textTheme.bodyMedium?.copyWith(height: 1.6);

    Widget paragraph(String text) => Text(text, style: bodyStyle);

    Widget block(String text) {
      final (preamble, steps) = _splitSteps(text);
      if (steps.isEmpty) return paragraph(text);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (preamble.isNotEmpty) ...[
            paragraph(preamble),
            const SizedBox(height: 10),
          ],
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: paragraph(steps[i])),
              ],
            ),
          ],
        ],
      );
    }

    Widget pill(String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    Widget defaultBar(String label, String text) {
      const mint = Color(0xFF7FE3B0);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$label：',
                style: bodyStyle?.copyWith(
                  color: mint,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(text: text, style: bodyStyle),
            ],
          ),
        ),
      );
    }

    final lines = l10n.rustEngineGuideBody
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final labelled = lines.map(_splitLabel).toList();
    final fivePart =
        lines.length >= 4 && labelled.every((part) => part != null);

    final children = <Widget>[];
    if (fivePart) {
      for (var i = 0; i < lines.length; i++) {
        final (label, text) = labelled[i]!;
        if (i > 0) children.add(const SizedBox(height: 16));
        if (i == 1) {
          children.add(defaultBar(label, text));
        } else {
          children.add(pill(label));
          children.add(const SizedBox(height: 8));
          children.add(block(text));
        }
      }
    } else {
      for (final line in lines) {
        if (children.isNotEmpty) children.add(const SizedBox(height: 12));
        children.add(block(line));
      }
    }

    return CommonScaffold(
      title: l10n.rustEngineGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: CommonCard(
              isSelected: true,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.rustEngineSwitch,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
