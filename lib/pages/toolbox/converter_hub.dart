import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common.dart';
import 'converter_guide.dart';

/// The subscription converter's hub. The local card
/// (T562) is the zero-config base: paste subscription
/// sources (or pick an existing subscription), convert
/// on this device and import the result as a
/// subscription whose updates re-run the same local
/// conversion — no account, no token, no server.
///
/// The hosted card (T567) is the optional tier beside
/// it: one tap deploys the converter bundled with the
/// app into the user's OWN Cloudflare account (OAuth
/// in the system browser, token only in secure
/// storage — converter_oauth.dart / converter_deploy
/// .dart), and the resulting address comes back here
/// automatically as an import endpoint. The project
/// owner's services are never a default or a fallback:
/// there is no endpoint until the user deploys their
/// own.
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

  // T567 hosted tier state.
  final _oauth = ConverterOAuthService();
  final _deploy = ConverterDeployService();
  final _hostedSourcesController = TextEditingController();
  final _hostedNameController = TextEditingController();
  final _hostedEntryController = TextEditingController();
  final _hostedExitController = TextEditingController();

  ConverterDeployment? _deployment;
  bool _hostedLoaded = false;
  bool _deploying = false;
  bool _hostedImporting = false;
  bool _hostedChain = false;
  String? _hostedError;
  String? _remoteVersion;
  ConverterDeployStep? _deployStep;

  @override
  void initState() {
    super.initState();
    _loadHosted();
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
    _hostedSourcesController.dispose();
    _hostedNameController.dispose();
    _hostedEntryController.dispose();
    _hostedExitController.dispose();
    super.dispose();
  }

  // ---- T567 hosted tier ------------------------------------------------

  Future<void> _loadHosted() async {
    final record = await _deploy.readRecord();
    if (!mounted) return;
    setState(() {
      _deployment = record;
      _hostedLoaded = true;
    });
    if (record != null) {
      final remote = await _deploy.fetchRemoteVersion(record.workerUrl);
      if (!mounted) return;
      setState(() => _remoteVersion = remote);
    }
  }

  String _hostedErrorText(Object error) {
    final l10n = appLocalizations;
    if (error is ConverterOAuthException) {
      return switch (error.kind) {
        ConverterOAuthErrorKind.notConfigured => l10n.converterHostedNotOpen,
        ConverterOAuthErrorKind.authRequired => l10n.converterErrAuthNeeded,
        ConverterOAuthErrorKind.cancelled ||
        ConverterOAuthErrorKind.consentDenied ||
        ConverterOAuthErrorKind.stateMismatch ||
        ConverterOAuthErrorKind.missingCode => l10n.converterErrConsent,
        ConverterOAuthErrorKind.network => l10n.converterErrNetwork,
        _ => l10n.converterErrGeneric,
      };
    }
    if (error is ConverterDeployException) {
      return switch (error.kind) {
        ConverterDeployErrorKind.tokenInvalid =>
          l10n.converterErrTokenInvalid,
        ConverterDeployErrorKind.permissionDenied =>
          l10n.converterErrPermission,
        ConverterDeployErrorKind.quotaExceeded => l10n.converterErrQuota,
        ConverterDeployErrorKind.bundleCorrupt => l10n.converterErrBundle,
        ConverterDeployErrorKind.network => l10n.converterErrNetwork,
        ConverterDeployErrorKind.api => l10n.converterErrGeneric,
      };
    }
    return l10n.converterErrGeneric;
  }

  /// A usable access token: the stored grant while it
  /// is fresh, or one full authorize round in the
  /// system browser (Android: the app's own deep link
  /// brings the consent back; desktop: a one-shot
  /// loopback server on 127.0.0.1 does).
  Future<String> _ensureAccessToken() async {
    try {
      return await _oauth.validAccessToken();
    } on ConverterOAuthException catch (e) {
      if (e.kind != ConverterOAuthErrorKind.authRequired) rethrow;
    }
    if (mounted) {
      context.showSnackBar(appLocalizations.converterAuthorizeHint);
    }
    if (Platform.isAndroid) {
      await _oauth.authorize(
        redirectUri: ConverterOAuthConfig.schemeRedirectUri,
        openBrowser: (url) async {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        },
        waitForRedirect: () => _oauth.waitForSchemeRedirect(),
      );
    } else {
      final server = LoopbackOAuthServer();
      await server.start();
      try {
        await _oauth.authorize(
          redirectUri: ConverterOAuthConfig.loopbackRedirectUri,
          openBrowser: (url) async {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          },
          waitForRedirect: () => server.redirect.timeout(
            const Duration(minutes: 5),
            onTimeout: () => throw const ConverterOAuthException(
              ConverterOAuthErrorKind.cancelled,
              'loopback redirect timed out',
            ),
          ),
        );
      } finally {
        await server.close();
      }
    }
    return _oauth.validAccessToken();
  }

  Future<void> _runDeploy({required bool isUpdate}) async {
    setState(() {
      _deploying = true;
      _hostedError = null;
      _deployStep = null;
    });
    try {
      final token = await _ensureAccessToken();
      final record = await _deploy.deploy(
        accessToken: token,
        accountId: _deployment?.accountId,
        onStep: (step) {
          if (mounted) setState(() => _deployStep = step);
        },
      );
      if (!mounted) return;
      setState(() {
        _deployment = record;
        _remoteVersion = record.version;
      });
      context.showSnackBar(
        isUpdate
            ? appLocalizations.converterUpdateDone
            : appLocalizations.converterDeployDone,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _hostedError = _hostedErrorText(e));
    } finally {
      if (mounted) {
        setState(() {
          _deploying = false;
          _deployStep = null;
        });
      }
    }
  }

  Future<void> _disconnect() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Text(appLocalizations.converterGuideHostedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(appLocalizations.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(appLocalizations.converterDisconnectButton),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    await _oauth.revoke();
    await _deploy.clearRecord();
    if (!mounted) return;
    setState(() {
      _deployment = null;
      _remoteVersion = null;
      _hostedError = null;
    });
  }

  Future<void> _hostedImport() async {
    final deployment = _deployment;
    if (deployment == null) return;
    final l10n = appLocalizations;
    final name = _hostedNameController.text.trim();
    final String url;
    if (_hostedChain) {
      final entry = _hostedEntryController.text.trim();
      final exitNode = _hostedExitController.text.trim();
      if (entry.isEmpty || exitNode.isEmpty) {
        setState(() => _hostedError = l10n.converterErrChainRequired);
        return;
      }
      url = buildConverterImportUrl(
        base: deployment.workerUrl,
        chain: true,
        entry: entry,
        exitNode: exitNode,
        name: name,
      );
    } else {
      final items = _hostedSourcesController.text
          .split('\n')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (items.isEmpty) {
        setState(() => _hostedError = l10n.converterErrSourcesRequired);
        return;
      }
      url = buildConverterImportUrl(
        base: deployment.workerUrl,
        chain: false,
        sources: items,
        name: name,
      );
    }
    setState(() {
      _hostedImporting = true;
      _hostedError = null;
    });
    try {
      final profile = Profile.normal(
        label: name.isEmpty ? null : name,
        url: url,
      );
      final updated = await profile.update();
      await globalState.appController.addProfile(updated);
      if (!mounted) return;
      context.showSnackBar(l10n.converterImportDone);
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.popUntil((route) => route.isFirst);
      globalState.appController.toProfiles();
    } catch (e) {
      if (!mounted) return;
      setState(() => _hostedError = e.formatError);
    } finally {
      if (mounted) setState(() => _hostedImporting = false);
    }
  }

  String _stepLabel(ConverterDeployStep step) {
    final l10n = appLocalizations;
    return switch (step) {
      ConverterDeployStep.verifyToken => l10n.converterStepVerify,
      ConverterDeployStep.account => l10n.converterStepAccount,
      ConverterDeployStep.subdomain => l10n.converterStepSubdomain,
      ConverterDeployStep.storage => l10n.converterStepStorage,
      ConverterDeployStep.loadBundle => l10n.converterStepBundle,
      ConverterDeployStep.upload => l10n.converterStepUpload,
      ConverterDeployStep.cron => l10n.converterStepCron,
      ConverterDeployStep.route => l10n.converterStepRoute,
      ConverterDeployStep.smoke => l10n.converterStepSmoke,
    };
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: context.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _hostedCard() {
    final l10n = appLocalizations;
    final deployment = _deployment;
    final configured = ConverterOAuthConfig.isConfigured;
    final updateAvailable =
        deployment != null &&
        _remoteVersion != null &&
        compareConverterVersions(_remoteVersion!, ConverterBundle.version) <
            0;
    return ToolSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(
            l10n.converterHostedSection,
            ConverterGuideSection.hosted,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.converterHostedIntro,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (!_hostedLoaded)
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (!configured)
            Text(
              l10n.converterHostedNotOpen,
              style: context.textTheme.bodyMedium,
            )
          else if (deployment == null) ...[
            FilledButton.icon(
              onPressed: _deploying
                  ? null
                  : () => _runDeploy(isUpdate: false),
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: Text(l10n.converterDeployButton),
            ),
          ] else ...[
            _kvRow(l10n.converterFieldAccount, deployment.accountName),
            _kvRow(l10n.converterFieldAddress, deployment.workerUrl),
            _kvRow(
              l10n.converterDeployedVersion,
              _remoteVersion ?? deployment.version,
            ),
            _kvRow(
              l10n.converterBundledVersion,
              ConverterBundle.version,
            ),
            _kvRow(
              l10n.converterFieldStorage,
              deployment.storageFull
                  ? l10n.converterStorageFull
                  : l10n.converterStorageBasic,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _deploying
                        ? null
                        : () => _runDeploy(isUpdate: true),
                    icon: const Icon(Icons.update_rounded, size: 18),
                    label: Text(
                      updateAvailable
                          ? l10n.converterUpdateButton
                          : l10n.converterRedeployButton,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  onPressed: _deploying ? null : _disconnect,
                  child: Text(l10n.converterDisconnectButton),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              l10n.converterHostedImportTitle,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.converterModePlain),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.converterModeChain),
                ),
              ],
              selected: {_hostedChain},
              onSelectionChanged: _hostedImporting
                  ? null
                  : (selection) =>
                        setState(() => _hostedChain = selection.first),
            ),
            const SizedBox(height: 10),
            if (_hostedChain) ...[
              _field(
                _hostedEntryController,
                label: l10n.converterEntryLabel,
                minLines: 2,
                maxLines: 4,
              ),
              const SizedBox(height: 10),
              _field(
                _hostedExitController,
                label: l10n.converterExitLabel,
                minLines: 2,
                maxLines: 4,
              ),
            ] else
              _field(
                _hostedSourcesController,
                label: l10n.converterSourcesLabel,
                hint: l10n.converterSourcesHint,
                minLines: 3,
                maxLines: 6,
                keyboardType: TextInputType.url,
              ),
            const SizedBox(height: 10),
            _field(_hostedNameController, label: l10n.converterNameLabel),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _hostedImporting ? null : _hostedImport,
              icon: _hostedImporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(l10n.converterHostedImportButton),
            ),
          ],
          if (_deploying) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                Text(
                  _deployStep == null
                      ? l10n.converterDeployButton
                      : _stepLabel(_deployStep!),
                  style: context.textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: _deployStep == null
                  ? null
                  : (_deployStep!.index + 1) /
                        ConverterDeployStep.values.length,
            ),
          ],
          if (_hostedError != null) ...[
            const SizedBox(height: 12),
            Text(
              _hostedError!,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openGuide(ConverterGuideSection section) {
    BaseNavigator.push(context, ConverterGuidePage(initialSection: section));
  }

  String _localizedError(String message) {
    final l10n = appLocalizations;
    if (message.contains('打不开')) return l10n.converterErrFetchFailed;
    if (message.contains('没有可用节点')) return l10n.converterErrNoNodes;
    return message;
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
                    subtitle: Text(
                      profile.url,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
      setState(
        () => _error = appLocalizations.converterErrSourcesRequired,
      );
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

      final name = _nameController.text.trim();
      final profile = Profile.normal(
        label: name.isEmpty ? null : name,
      ).copyWith(
        converterItems: items,
        converterTraffic: optional(_trafficController),
        converterUsed: optional(_usedController),
        converterExpire: optional(_expireController),
      );
      final updated = await profile.update();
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
        _error = _localizedError(e.message);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _converting = false;
        _error = e.formatError;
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
              Expanded(child: _field(_trafficController, label: l10n.converterTrafficLabel)),
              const SizedBox(width: 10),
              Expanded(child: _field(_usedController, label: l10n.converterUsedLabel)),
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
              _converting ? l10n.converterConverting : l10n.converterImportButton,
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
      ConverterGuideSection.hosted: l10n.converterGuideHostedTitle,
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
        children: [
          _importCard(),
          const SizedBox(height: 12),
          _hostedCard(),
          const SizedBox(height: 12),
          _guideCard(),
        ],
      ),
    );
  }
}
