import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/config/tailscale_common.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The built-in Tailscale entry's guide sections. Follows the
/// app-wide guide entry rule: the info icon beside a settings
/// item jumps to the matching section — every one of the ten
/// settings items has its own chapter (enable lands on
/// [what], status on [status], front proxy on [frontProxy],
/// device name on [hostname], ephemeral on [ephemeral],
/// accept-routes on [acceptRoutes], LAN access on
/// [exitNodeAllowLan], control server on [controlServer],
/// auth key on [createKey], log out on [logout]). The
/// remaining chapters ([paste], [uses], [exitNode],
/// [magicDns], [trouble]) are read in flow. [uses] covers
/// everyday playbook uses (local AI models, file sharing,
/// remote desktop, home LAN devices, preferring a nearby
/// exit node). Each item chapter covers
/// what it is, the default, how to operate it, what
/// changing it does, and common issues.
enum TailscaleGuideSection {
  what,
  paste,
  uses,
  status,
  frontProxy,
  hostname,
  ephemeral,
  acceptRoutes,
  exitNodeAllowLan,
  exitNode,
  magicDns,
  controlServer,
  selfHost,
  createKey,
  logout,
  trouble,
}

/// Plain-language, step-by-step guide: what the entry does,
/// how to create an auth key (reusable / ephemeral / expiry /
/// tags advice), where to paste it, how to enable an exit
/// node in the admin console, MagicDNS, and troubleshooting.
///
/// Layout (user-approved sample 2026-12-19): an overview
/// card and a chapter-chip directory on top, then one
/// floating card per chapter with breathing room. The
/// five-part chapters render each part label as its own
/// pill row, the default part as a highlighted bar, and
/// numbered instructions as circled steps. The long
/// everyday-uses chapter collapses its numbered sub-items
/// into tappable rows. The chapter the info icon jumped to
/// lands directly (no scroll animation over the route
/// transition) and is outlined. Body copy is unchanged —
/// the stored strings are only split and re-laid-out, so
/// every language gets the same layout.
class TailscaleGuidePage extends StatefulWidget {
  final TailscaleGuideSection initialSection;

  /// This device's effective name, filled into the copyable
  /// exit-node grant so the user pastes it as-is.
  final String deviceName;

  const TailscaleGuidePage({
    super.key,
    this.initialSection = TailscaleGuideSection.what,
    this.deviceName = '',
  });

  @override
  State<TailscaleGuidePage> createState() => _TailscaleGuidePageState();
}

class _TailscaleGuidePageState extends State<TailscaleGuidePage> {
  final _scrollController = ScrollController();
  final _keys = {
    for (final section in TailscaleGuideSection.values) section: GlobalKey(),
  };

  /// The chapter currently outlined: the one the info icon
  /// jumped to, then whichever directory chip was tapped.
  late TailscaleGuideSection _highlighted = widget.initialSection;

  /// Expanded everyday-uses sub-items, by their number.
  final _expandedUses = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _jumpTo(widget.initialSection, animate: false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpTo(TailscaleGuideSection section, {required bool animate}) {
    final target = _keys[section]?.currentContext;
    if (target == null || !mounted) return;
    Scrollable.ensureVisible(
      target,
      // The info-icon landing is direct: no scroll
      // animation overlapping the route transition.
      // In-page directory taps glide instead.
      duration: animate
          ? context.motionDuration(const Duration(milliseconds: 320))
          : Duration.zero,
      curve: AppCurves.standard,
      // Land below the floating frosted top bar, not
      // under its pill (alignment is a viewport fraction).
      alignment:
          (floatingTopBarReserve(context) + 8) /
          MediaQuery.sizeOf(context).height,
    );
  }

  (String, String) _sectionText(TailscaleGuideSection section) {
    final l10n = appLocalizations;
    return switch (section) {
      TailscaleGuideSection.what => (
        l10n.tailscaleGuideWhatTitle,
        l10n.tailscaleGuideWhatBody,
      ),
      TailscaleGuideSection.status => (
        l10n.tailscaleGuideStatusTitle,
        l10n.tailscaleGuideStatusBody,
      ),
      TailscaleGuideSection.frontProxy => (
        l10n.tailscaleGuideFrontProxyTitle,
        l10n.tailscaleGuideFrontProxyBody,
      ),
      TailscaleGuideSection.hostname => (
        l10n.tailscaleGuideHostnameTitle,
        l10n.tailscaleGuideHostnameBody,
      ),
      TailscaleGuideSection.ephemeral => (
        l10n.tailscaleGuideEphemeralTitle,
        l10n.tailscaleGuideEphemeralBody,
      ),
      TailscaleGuideSection.acceptRoutes => (
        l10n.tailscaleGuideAcceptRoutesTitle,
        l10n.tailscaleGuideAcceptRoutesBody,
      ),
      TailscaleGuideSection.exitNodeAllowLan => (
        l10n.tailscaleGuideExitNodeAllowLanTitle,
        l10n.tailscaleGuideExitNodeAllowLanBody,
      ),
      TailscaleGuideSection.controlServer => (
        l10n.tailscaleGuideControlServerTitle,
        l10n.tailscaleGuideControlServerBody,
      ),
      TailscaleGuideSection.selfHost => (
        l10n.tailscaleGuideSelfHostTitle,
        l10n.tailscaleGuideSelfHostBody,
      ),
      TailscaleGuideSection.logout => (
        l10n.tailscaleGuideLogoutTitle,
        l10n.tailscaleGuideLogoutBody,
      ),
      TailscaleGuideSection.createKey => (
        l10n.tailscaleGuideCreateKeyTitle,
        l10n.tailscaleGuideCreateKeyBody,
      ),
      TailscaleGuideSection.paste => (
        l10n.tailscaleGuidePasteTitle,
        l10n.tailscaleGuidePasteBody,
      ),
      TailscaleGuideSection.uses => (
        l10n.tailscaleGuideUsesTitle,
        l10n.tailscaleGuideUsesBody,
      ),
      TailscaleGuideSection.exitNode => (
        l10n.tailscaleGuideExitNodeTitle,
        l10n.tailscaleGuideExitNodeBody,
      ),
      TailscaleGuideSection.magicDns => (
        l10n.tailscaleGuideMagicDnsTitle,
        l10n.tailscaleGuideMagicDnsBody,
      ),
      TailscaleGuideSection.trouble => (
        l10n.tailscaleGuideTroubleTitle,
        l10n.tailscaleGuideTroubleBody,
      ),
    };
  }

  String get _grant {
    final name = widget.deviceName.trim().isEmpty
        ? tailscaleAutoHostname()
        : widget.deviceName.trim();
    // Privacy mode: the displayed (and selectable) grant
    // carries the mask glyph, not this device's name.
    return '{"src": ["${PrivacyMask.maskWhole(name)}"], '
        '"dst": ["autogroup:internet"], "ip": ["*"]}';
  }

  // ---- copy splitting (no wording changes) ----

  /// Splits a leading `label: rest` / `label：rest` when the
  /// label is short enough to be a part label rather than a
  /// sentence. Returns null when there is no such label.
  (String, String)? _splitLabel(String line, {int maxLabel = 24}) {
    var colon = -1;
    for (var i = 0; i < line.length && i <= maxLabel; i++) {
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
  /// (possibly empty) and the step texts in order. Markers
  /// must run 1, 2, 3… and follow a sentence break, so
  /// addresses and decimals in the copy never split.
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
      final step = text.substring(starts[i] + '${i + 1}. '.length, end).trim();
      steps.add(step);
    }
    return (preamble, steps);
  }

  /// A numbered sub-item line of the everyday-uses chapter,
  /// `1. Title: detail…` (Persian digits included). Returns
  /// the number, title, and detail, or null.
  (int, String, String)? _splitUseItem(String line) {
    final match = RegExp(r'^([0-9۰-۹])\.\s+(.*)$').firstMatch(line);
    if (match == null) return null;
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    final digit = match.group(1)!;
    final number = persian.contains(digit)
        ? persian.indexOf(digit)
        : int.parse(digit);
    final rest = match.group(2)!;
    final labelled = _splitLabel(rest, maxLabel: 64);
    if (labelled == null) return (number, rest, '');
    return (number, labelled.$1, labelled.$2);
  }

  // ---- pieces ----

  TextStyle? get _bodyStyle =>
      context.textTheme.bodyMedium?.copyWith(height: 1.6);

  Widget _paragraph(String text) => Text(text, style: _bodyStyle);

  Widget _numberBadge(int number, {double size = 24}) {
    final scheme = context.colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: Text(
        '$number',
        style: context.textTheme.labelMedium?.copyWith(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _steps(List<String> steps) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: _numberBadge(i + 1),
              ),
              const SizedBox(width: 10),
              Expanded(child: _paragraph(steps[i])),
            ],
          ),
        ],
      ],
    );
  }

  /// Paragraph-or-steps rendering for one block of copy.
  Widget _block(String text) {
    final (preamble, steps) = _splitSteps(text);
    if (steps.isEmpty) return _paragraph(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (preamble.isNotEmpty) ...[
          _paragraph(preamble),
          const SizedBox(height: 10),
        ],
        _steps(steps),
      ],
    );
  }

  Widget _pill(String label) {
    final scheme = context.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// The default part of a five-part chapter: a highlighted
  /// bar so "leave it alone" reads at a glance.
  Widget _defaultBar(String label, String text) {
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
              style: _bodyStyle?.copyWith(
                color: mint,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextSpan(text: text, style: _bodyStyle),
          ],
        ),
      ),
    );
  }

  Widget _grantBlock() {
    final scheme = context.colorScheme;
    return ValueListenableBuilder<bool>(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: SelectableText(
                _grant,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                  height: 1.55,
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.tonalIcon(
              onPressed: () async {
                AppHaptics.press();
                await Clipboard.setData(ClipboardData(text: _grant));
                globalState.showNotifier(
                  PrivacyMask.enabled.value
                      ? appLocalizations.privacyCopyMasked
                      : appLocalizations.copiedToClipboard,
                );
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(appLocalizations.copy),
            ),
          ],
        ),
      ),
    );
  }

  /// One collapsible everyday-uses sub-item row.
  Widget _useRow(int number, String title, String detail) {
    final scheme = context.colorScheme;
    final expanded = _expandedUses.contains(number);
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              AppHaptics.selection();
              setState(() {
                expanded
                    ? _expandedUses.remove(number)
                    : _expandedUses.add(number);
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  _numberBadge(number, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0,
                    duration: context.motionDuration(
                      const Duration(milliseconds: 200),
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: context.motionDuration(const Duration(milliseconds: 220)),
            curve: AppCurves.standard,
            alignment: Alignment.topCenter,
            child: expanded && detail.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(52, 0, 16, 14),
                    child: _block(detail),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  /// The chapter body, re-laid-out per chapter kind.
  Widget _chapterBody(TailscaleGuideSection section, String body) {
    final lines = body
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (section == TailscaleGuideSection.uses) {
      final children = <Widget>[];
      for (final line in lines) {
        final item = _splitUseItem(line);
        if (children.isNotEmpty) children.add(const SizedBox(height: 10));
        children.add(
          item != null ? _useRow(item.$1, item.$2, item.$3) : _block(line),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    // Five-part chapters: every line carries a short part
    // label; part two is always the default.
    final labelled = lines.map(_splitLabel).toList();
    final fivePart =
        lines.length >= 4 && labelled.every((part) => part != null);
    if (fivePart) {
      final children = <Widget>[];
      for (var i = 0; i < lines.length; i++) {
        final (label, text) = labelled[i]!;
        if (i > 0) children.add(const SizedBox(height: 16));
        if (i == 1) {
          children.add(_defaultBar(label, text));
        } else {
          children.add(_pill(label));
          children.add(const SizedBox(height: 8));
          children.add(_block(text));
        }
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      );
    }

    final children = <Widget>[];
    for (final line in lines) {
      if (children.isNotEmpty) children.add(const SizedBox(height: 12));
      children.add(_block(line));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  Widget _chapterCard(TailscaleGuideSection section) {
    final (title, body) = _sectionText(section);
    return Padding(
      key: _keys[section],
      padding: const EdgeInsets.only(bottom: 16),
      child: CommonCard(
        isSelected: section == _highlighted,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            _chapterBody(section, body),
            if (section == TailscaleGuideSection.exitNode) ...[
              const SizedBox(height: 14),
              _grantBlock(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _overviewCard() {
    final l10n = appLocalizations;
    final scheme = context.colorScheme;
    return CommonCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Row(
        children: [
          TailscaleMarkIcon(size: 44, color: scheme.onSurface),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tailscaleGuideOverviewTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.tailscaleGuideOverviewSubtitle,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _directory() {
    final scheme = context.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final section in TailscaleGuideSection.values) ...[
            ChoiceChip(
              label: Text(_sectionText(section).$1),
              selected: section == _highlighted,
              showCheckmark: false,
              labelStyle: context.textTheme.labelLarge?.copyWith(
                color: section == _highlighted
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
              selectedColor: scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest.withValues(
                alpha: 0.55,
              ),
              side: BorderSide.none,
              onSelected: (_) {
                AppHaptics.selection();
                setState(() => _highlighted = section);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _jumpTo(section, animate: true);
                });
              },
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.tailscaleGuideTitle,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          // SingleChildScrollView + Column builds every
          // chapter up front; a lazy ListView leaves far
          // chapters unbuilt, so their GlobalKey has no
          // context and the jump silently lands on top.
          child: SingleChildScrollView(
            controller: _scrollController,
            // Floating frosted top bar overlays the body:
            // reserve its height so the first card (and a
            // jump/ensureVisible landing) starts below it
            // instead of under the pill, where taps die.
            padding: EdgeInsets.fromLTRB(
              16,
              16 + floatingTopBarReserve(context),
              16,
              32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _overviewCard(),
                const SizedBox(height: 14),
                _directory(),
                const SizedBox(height: 16),
                for (final section in TailscaleGuideSection.values)
                  _chapterCard(section),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
