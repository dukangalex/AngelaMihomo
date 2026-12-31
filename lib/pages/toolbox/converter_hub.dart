import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'converter_guide.dart';

/// The subscription converter's hub (T562): paste
/// subscription sources (or pick an existing
/// subscription), convert on this device and import
/// the result as a subscription whose updates re-run
/// the same local conversion — no account, no token,
/// no server.
///
/// The hosted tier that used to sit beside it (deploy
/// the converter into the user's own Cloudflare
/// account) was removed by the user's 2026-12-08
/// ruling (T586): local conversion is the only path.
class ConverterHubPage extends StatefulWidget {
  /// Opened from the add-profile sheet's converter
  /// entry: land on the import card.
  final bool focusImport;

  const ConverterHubPage({super.key, this.focusImport = false});

  @override
  State<ConverterHubPage> createState() => _ConverterHubPageState();
}

class _ConverterHubPageState extends State<ConverterHubPage> {
  final _sourcesController = TextEditingController();
  final _nameController = TextEditingController();
  final _trafficController = TextEditingController();
  final _usedController = TextEditingController();
  final _expireController = TextEditingController();
  final _importKey = GlobalKey();

  bool _converting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.focusImport) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _importKey.currentContext;
        if (target != null && mounted) {
          Scrollable.ensureVisible(
            target,
            duration: context.motionDuration(const Duration(milliseconds: 300)),
            curve: AppCurves.standard,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _sourcesController.dispose();
    _nameController.dispose();
    _trafficController.dispose();
    _usedController.dispose();
    _expireController.dispose();
    super.dispose();
  }

  void _openGuide(ConverterGuideSection section) {
    BaseNavigator.push(context, ConverterGuidePage(initialSection: section));
  }

  /// T587: local-conversion failures localize by the
  /// engine's error kind, so every failure mode — no
  /// nodes, unrecognized format, oversize, fetch failure —
  /// surfaces its own plain-language reason.
  String _localizedConverterError(ConverterException error) {
    final l10n = appLocalizations;
    return switch (error.kind) {
      ConverterErrorKind.noNodes => l10n.converterErrNoNodes,
      ConverterErrorKind.unrecognizedFormat => l10n.converterErrUnrecognized,
      ConverterErrorKind.fetchFailed => l10n.converterErrFetchFailed,
      ConverterErrorKind.sourceTooBig ||
      ConverterErrorKind.itemsTooBig => l10n.converterErrTooBig,
      ConverterErrorKind.tooManyNodes => l10n.converterErrTooManyNodes,
    };
  }

  /// T587 result preview: what the conversion produced —
  /// node count and the proxy-group summary — before the
  /// result becomes a subscription.
  Future<bool?> _showConvertPreview(ConverterResult result) {
    final l10n = appLocalizations;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.converterPreviewTitle),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.converterPreviewNodesLabel}: ${result.nodeCount}',
                    style: context.textTheme.bodyMedium,
                  ),
                  // Batch B: nodes the kernel would have rejected
                  // the whole config over are dropped and counted
                  // here, never silently swallowed.
                  if (result.droppedNodeCount > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.converterPreviewDroppedLabel}: '
                      '${result.droppedNodeCount}',
                      style: context.textTheme.bodyMedium,
                    ),
                    // Scheme/transport + reason per dropped
                    // node (T712-1); never the refused line.
                    for (final reason in result.droppedReasons)
                      Text(reason, style: context.textTheme.bodySmall),
                  ],
                  // Chained nodes whose entry vanished are
                  // blocked (REJECT), never silently direct —
                  // say so before the result is imported.
                  if (result.failClosedDialerCount > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.converterPreviewFailClosedDialerLabel}: '
                      '${result.failClosedDialerCount}',
                      style: context.textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.converterPreviewGroupsLabel}: '
                    '${result.groupNames.join(', ')}',
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  // Pre-enable readiness self-check (T694):
                  // dangling references and friends are named
                  // here, before import, instead of surfacing
                  // as a kernel rejection afterwards.
                  Text(
                    result.readinessIssues.isEmpty
                        ? l10n.converterReadinessOk
                        : '${l10n.converterReadinessIssues}'
                              '${result.readinessIssues.map((issue) => switch (issue) {
                                ReadinessIssue.noProxies => l10n.converterReadinessNoProxies,
                                ReadinessIssue.duplicateProxyName => l10n.converterReadinessDuplicate,
                                ReadinessIssue.emptyGroup => l10n.converterReadinessEmptyGroup,
                                ReadinessIssue.danglingGroupMember => l10n.converterReadinessDanglingMember,
                                ReadinessIssue.danglingRuleTarget => l10n.converterReadinessDanglingTarget,
                                ReadinessIssue.danglingRuleProvider => l10n.converterReadinessDanglingProvider,
                                ReadinessIssue.missingMatch => l10n.converterReadinessMissingMatch,
                              }).join('、')}',
                    style: context.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.converterImportButton),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickExisting() async {
    final profiles = globalState.config.profiles
        .where((p) => p.url.isNotEmpty)
        .toList();
    if (profiles.isEmpty) {
      context.showSnackBar(appLocalizations.converterErrSourcesRequired);
      return;
    }
    final picked = await showDialog<Profile>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(appLocalizations.converterPickExisting),
          content: SizedBox(
            width: 420,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final profile in profiles)
                  ListTile(
                    title: Text(profile.label ?? profile.id),
                    subtitle: Text(profile.url),
                    onTap: () => Navigator.of(dialogContext).pop(profile),
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      final current = _sourcesController.text.trim();
      _sourcesController.text = current.isEmpty
          ? picked.url
          : '$current\n${picked.url}';
      if (_nameController.text.trim().isEmpty && picked.label != null) {
        _nameController.text = picked.label!;
      }
      _error = null;
    });
  }

  Future<void> _convert() async {
    final items = _sourcesController.text.trim();
    if (items.isEmpty) {
      setState(() => _error = appLocalizations.converterErrSourcesRequired);
      return;
    }
    setState(() {
      _converting = true;
      _error = null;
    });
    try {
      String? optional(TextEditingController controller) {
        final value = controller.text.trim();
        return value.isEmpty ? null : value;
      }

      // T587: convert first and show the result preview;
      // the profile is only created once the user confirms
      // what the conversion produced.
      final result = await LocalConverterService.convert(
        items,
        traffic: optional(_trafficController),
        used: optional(_usedController),
        expire: optional(_expireController),
      );
      if (!mounted) return;
      final confirmed = await _showConvertPreview(result);
      if (confirmed != true || !mounted) {
        setState(() => _converting = false);
        return;
      }
      final name = _nameController.text.trim();
      final profile = Profile.normal(label: name.isEmpty ? null : name)
          .copyWith(
            converterItems: items,
            converterRevision: kLocalConverterRevision,
            converterTraffic: optional(_trafficController),
            converterUsed: optional(_usedController),
            converterExpire: optional(_expireController),
          );
      final usage = result.usage;
      final withInfo = profile.copyWith(
        subscriptionInfo: usage == null
            ? const SubscriptionInfo()
            : SubscriptionInfo(
                upload: usage.upload,
                download: usage.download,
                total: usage.total,
                expire: usage.expire,
              ),
      );
      final updated = await withInfo.saveFileWithString(result.yaml);
      await globalState.appController.addProfile(updated);
      if (!mounted) return;
      context.showSnackBar(appLocalizations.converterImportDone);
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.popUntil((route) => route.isFirst);
      globalState.appController.toProfiles();
    } on ConverterException catch (e) {
      if (!mounted) return;
      setState(() {
        _converting = false;
        _error = _localizedConverterError(e);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _converting = false;
        _error = failureNoticeOf(e);
      });
    }
  }

  Widget _infoButton(ConverterGuideSection section) {
    return IconButton(
      icon: const Icon(Icons.info_outline, size: 20),
      tooltip: appLocalizations.converterGuideTitle,
      onPressed: () => _openGuide(section),
    );
  }

  Widget _sectionHeader(String title, ConverterGuideSection section) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _infoButton(section),
      ],
    );
  }

  Widget _field(
    TextEditingController controller, {
    required String label,
    String? hint,
    int minLines = 1,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      autocorrect: false,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }

  Widget _importCard() {
    final l10n = appLocalizations;
    return ToolSurface(
      key: _importKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(l10n.converterImport, ConverterGuideSection.import),
          const SizedBox(height: 4),
          _field(
            _sourcesController,
            label: l10n.converterSourcesLabel,
            hint: l10n.converterSourcesHint,
            minLines: 3,
            maxLines: 6,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _converting ? null : _pickExisting,
              icon: const Icon(Icons.library_books_rounded, size: 18),
              label: Text(l10n.converterPickExisting),
            ),
          ),
          const SizedBox(height: 10),
          _field(_nameController, label: l10n.converterNameLabel),
          const SizedBox(height: 14),
          _sectionHeader(
            l10n.converterGuideUsageTitle,
            ConverterGuideSection.usage,
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field(
                  _trafficController,
                  label: l10n.converterTrafficLabel,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(_usedController, label: l10n.converterUsedLabel),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _field(_expireController, label: l10n.converterExpireLabel),
          const SizedBox(height: 6),
          Text(
            l10n.converterUsageHint,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _converting ? null : _convert,
            icon: _converting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.swap_horiz_rounded, size: 18),
            label: Text(
              _converting
                  ? l10n.converterConverting
                  : l10n.converterImportButton,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_rounded,
                size: 16,
                color: context.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.converterLocalNote,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _guideCard() {
    final l10n = appLocalizations;
    final titles = {
      ConverterGuideSection.what: l10n.converterGuideWhatTitle,
      ConverterGuideSection.import: l10n.converterGuideImportTitle,
      ConverterGuideSection.usage: l10n.converterGuideUsageTitle,
      ConverterGuideSection.chain: l10n.converterGuideChainTitle,
      ConverterGuideSection.errors: l10n.converterGuideErrorsTitle,
      ConverterGuideSection.data: l10n.converterGuideDataTitle,
      ConverterGuideSection.removed: l10n.converterGuideRemovedTitle,
    };
    return ToolSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(l10n.converterGuideTitle, ConverterGuideSection.what),
          for (final section in ConverterGuideSection.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline, size: 20),
              title: Text(titles[section]!),
              trailing: const Icon(Icons.chevron_right_rounded, size: 20),
              onTap: () => _openGuide(section),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.converterTitle,
      body: ToolPageBody(
        intro: appLocalizations.converterDesc,
        children: [_importCard(), const SizedBox(height: 12), _guideCard()],
      ),
    );
  }
}
