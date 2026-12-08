import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter/services.dart';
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
/// The hosted card is the optional tier beside it:
/// one tap opens Cloudflare's token page with the
/// name and the exact permissions pre-filled (T580 —
/// the T567 OAuth entry was replaced by the user's
/// ruling that a user-facing entry must not sit dead
/// waiting for a publisher-side registration); the
/// user creates the token there, pastes it back once,
/// and the app deploys the bundled converter into the
/// user's OWN Cloudflare account (token only in
/// secure storage — converter_token.dart /
/// converter_deploy.dart). The resulting address
/// comes back here automatically as an import
/// endpoint. The project owner's services are never a
/// default or a fallback: there is no endpoint until
/// the user deploys their own.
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

  // Hosted tier state (T567 engine, T580 token entry).
  final _token = ConverterTokenService();
  final _deploy = ConverterDeployService();
  final _tokenController = TextEditingController();
  final _hostedSourcesController = TextEditingController();
  final _hostedNameController = TextEditingController();
  final _hostedEntryController = TextEditingController();
  final _hostedExitController = TextEditingController();

  ConverterDeployment? _deployment;
  bool _hostedLoaded = false;
  bool _awaitingToken = false;
  bool _deploying = false;
  bool _rechecking = false;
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
    _tokenController.dispose();
    _hostedSourcesController.dispose();
    _hostedNameController.dispose();
    _hostedEntryController.dispose();
    _hostedExitController.dispose();
    super.dispose();
  }

  // ---- hosted tier (T567 engine, T580 token entry) ----------------------

  Future<void> _loadHosted() async {
    final record = await _deploy.readRecord();
    if (!mounted) return;
    setState(() {
      _deployment = record;
      _hostedLoaded = true;
    });
    // A pending deployment's address is by definition
    // not answering yet — don't probe it for a version.
    if (record != null && !record.smokePending) {
      final remote = await _deploy.fetchRemoteVersion(record.workerUrl);
      if (!mounted) return;
      setState(() => _remoteVersion = remote);
    }
  }

  String _hostedErrorText(Object error) {
    final l10n = appLocalizations;
    if (error is ConverterTokenException) {
      return switch (error.kind) {
        ConverterTokenErrorKind.empty => l10n.converterErrTokenEmpty,
        ConverterTokenErrorKind.invalid => l10n.converterErrTokenInvalid,
        ConverterTokenErrorKind.network => l10n.converterErrNetwork,
      };
    }
    if (error is ConverterDeployException) {
      return switch (error.kind) {
        ConverterDeployErrorKind.tokenInvalid => l10n.converterErrTokenInvalid,
        ConverterDeployErrorKind.permissionDenied =>
          l10n.converterErrPermission,
        ConverterDeployErrorKind.quotaExceeded => l10n.converterErrQuota,
        ConverterDeployErrorKind.bundleCorrupt => l10n.converterErrBundle,
        ConverterDeployErrorKind.network => l10n.converterErrNetwork,
        // T581: the plain-language lead-in plus the
        // concrete underlying failure the smoke poll
        // last saw (HTTP status, or the connection
        // error) — never the bare lead-in alone.
        ConverterDeployErrorKind.smokeTimeout =>
          '${l10n.converterErrSmokeTimeout}\n${error.detail}',
        ConverterDeployErrorKind.api => l10n.converterErrGeneric,
      };
    }
    return l10n.converterErrGeneric;
  }

  /// Step one of the entry: open Cloudflare's token
  /// page from the official template URL — name and
  /// the exact permission set are already filled in,
  /// so on that page the user only taps Continue →
  /// Create Token → Copy. The card then waits for the
  /// paste.
  Future<void> _startDeploy() async {
    setState(() {
      _awaitingToken = true;
      _hostedError = null;
    });
    await launchUrl(
      ConverterTokenConfig.templateUri(),
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;
    context.showSnackBar(appLocalizations.converterTokenOpenHint);
  }

  /// The paste button: read the clipboard into the
  /// token field. The field itself stays the fallback
  /// for platforms where clipboard reads are limited
  /// (and for users who copied the token elsewhere).
  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (text.isEmpty) {
      setState(() => _hostedError = appLocalizations.converterErrTokenEmpty);
      return;
    }
    setState(() {
      _tokenController.text = text;
      _hostedError = null;
    });
  }

  /// Step two: verify the pasted token, find the
  /// account (asking when the token sees several),
  /// then hand the token to the deploy engine.
  Future<void> _submitToken() async {
    final l10n = appLocalizations;
    setState(() {
      _deploying = true;
      _hostedError = null;
      _deployStep = ConverterDeployStep.verifyToken;
    });
    try {
      final token = await _token.acceptToken(_tokenController.text);
      final accounts = await _token.listAccounts(token);
      if (!mounted) return;
      if (accounts.isEmpty) {
        setState(() {
          _deploying = false;
          _deployStep = null;
          _hostedError = l10n.converterErrNoAccount;
        });
        return;
      }
      var accountId = accounts.first.id;
      if (accounts.length > 1) {
        final picked = await showDialog<({String id, String name})>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(l10n.converterFieldAccount),
              content: SizedBox(
                width: 420,
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final account in accounts)
                      ListTile(
                        title: Text(account.name),
                        subtitle: Text(
                          account.id,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(dialogContext).pop(account),
                      ),
                  ],
                ),
              ),
            );
          },
        );
        if (!mounted) return;
        if (picked == null) {
          // Backed out of the picker: stay in the
          // awaiting state so the paste can be retried
          // or a different token used.
          setState(() {
            _deploying = false;
            _deployStep = null;
          });
          return;
        }
        accountId = picked.id;
      }
      await _deployWithToken(
        token,
        accountId: accountId,
        isUpdate: _deployment != null,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deploying = false;
        _deployStep = null;
        _hostedError = _hostedErrorText(e);
      });
    }
  }

  /// Runs the engine with [token]. A token Cloudflare
  /// refuses mid-deploy is forgotten again, so the
  /// card returns to the paste step instead of
  /// retrying a dead credential forever.
  Future<void> _deployWithToken(
    String token, {
    String? accountId,
    required bool isUpdate,
  }) async {
    setState(() {
      _deploying = true;
      _hostedError = null;
      _deployStep = null;
    });
    try {
      final record = await _deploy.deploy(
        accessToken: token,
        accountId: accountId ?? _deployment?.accountId,
        onStep: (step) {
          if (mounted) setState(() => _deployStep = step);
        },
      );
      if (!mounted) return;
      setState(() {
        _deployment = record;
        _remoteVersion = record.version;
        _awaitingToken = false;
        _tokenController.clear();
      });
      context.showSnackBar(
        record.smokePending
            ? appLocalizations.converterDeployPending
            : isUpdate
            ? appLocalizations.converterUpdateDone
            : appLocalizations.converterDeployDone,
      );
    } catch (e) {
      if (e is ConverterDeployException &&
          e.kind == ConverterDeployErrorKind.tokenInvalid) {
        await _token.clearToken();
        if (!mounted) return;
        setState(() => _awaitingToken = true);
      }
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

  /// Redeploy/update from the deployed state: the
  /// stored token drives it directly; when none is
  /// stored anymore (secure storage was cleared), the
  /// card goes back to the paste step with the reason
  /// shown.
  Future<void> _runDeploy({required bool isUpdate}) async {
    final token = await _token.readToken();
    if (!mounted) return;
    if (token == null) {
      setState(() {
        _awaitingToken = true;
        _hostedError = appLocalizations.converterErrAuthNeeded;
      });
      return;
    }
    await _deployWithToken(token, isUpdate: isUpdate);
  }

  /// T581: the pending state's re-check — smoke only,
  /// against the saved address, no token involved.
  /// Success flips the record to fully deployed;
  /// failure reloads the record (the service saved
  /// the freshest failure detail) and shows the
  /// concrete reason under the card.
  Future<void> _recheckSmoke() async {
    final deployment = _deployment;
    if (deployment == null) return;
    setState(() {
      _rechecking = true;
      _hostedError = null;
    });
    try {
      final updated = await _deploy.recheckSmoke(deployment);
      if (!mounted) return;
      setState(() {
        _deployment = updated;
        _remoteVersion = updated.version;
      });
      context.showSnackBar(appLocalizations.converterDeployDone);
    } catch (e) {
      final fresh = await _deploy.readRecord();
      if (!mounted) return;
      setState(() {
        if (fresh != null) _deployment = fresh;
        _hostedError = _hostedErrorText(e);
      });
    } finally {
      if (mounted) setState(() => _rechecking = false);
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
    await _token.clearToken();
    await _deploy.clearRecord();
    if (!mounted) return;
    setState(() {
      _deployment = null;
      _remoteVersion = null;
      _hostedError = null;
      _awaitingToken = false;
      _tokenController.clear();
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
          Expanded(child: Text(value, style: context.textTheme.bodyMedium)),
        ],
      ),
    );
  }

  /// The awaiting state: the template page is open in
  /// the browser; here the user pastes the token they
  /// copied there. The paste button fills the field
  /// from the clipboard; the field itself is the
  /// fallback (long-press paste, or a token copied
  /// somewhere else).
  List<Widget> _tokenEntry() {
    final l10n = appLocalizations;
    return [
      Text(l10n.converterTokenAwaiting, style: context.textTheme.bodyMedium),
      const SizedBox(height: 10),
      _field(_tokenController, label: l10n.converterTokenFieldLabel),
      const SizedBox(height: 10),
      Row(
        children: [
          OutlinedButton.icon(
            onPressed: _deploying ? null : _pasteFromClipboard,
            icon: const Icon(Icons.content_paste_rounded, size: 18),
            label: Text(l10n.paste),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: _deploying ? null : _submitToken,
              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
              label: Text(l10n.converterDeployButton),
            ),
          ),
        ],
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: _deploying
              ? null
              : () => setState(() {
                  _awaitingToken = false;
                  _hostedError = null;
                }),
          child: Text(l10n.cancel),
        ),
      ),
    ];
  }

  Widget _hostedCard() {
    final l10n = appLocalizations;
    final deployment = _deployment;
    final updateAvailable =
        deployment != null &&
        _remoteVersion != null &&
        compareConverterVersions(_remoteVersion!, ConverterBundle.version) < 0;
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
          else if (_awaitingToken)
            ..._tokenEntry()
          else if (deployment == null) ...[
            FilledButton.icon(
              onPressed: _deploying ? null : _startDeploy,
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
            _kvRow(l10n.converterBundledVersion, ConverterBundle.version),
            _kvRow(
              l10n.converterFieldStorage,
              deployment.storageFull
                  ? l10n.converterStorageFull
                  : l10n.converterStorageBasic,
            ),
            const SizedBox(height: 10),
            if (deployment.smokePending) ...[
              // T581 pending state: deployed, but the
              // smoke check has not confirmed the
              // address yet. Show why, the concrete
              // last failure, and the re-check that
              // flips the state — the import section
              // waits until the instance answers.
              Text(
                l10n.converterPendingNote,
                style: context.textTheme.bodyMedium,
              ),
              if (deployment.smokeDetail.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  deployment.smokeDetail,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (_deploying || _rechecking)
                          ? null
                          : _recheckSmoke,
                      icon: _rechecking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.fact_check_rounded, size: 18),
                      label: Text(l10n.converterRecheckButton),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(
                    onPressed: (_deploying || _rechecking) ? null : _disconnect,
                    child: Text(l10n.converterDisconnectButton),
                  ),
                ],
              ),
            ] else ...[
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

      final name = _nameController.text.trim();
      final profile = Profile.normal(label: name.isEmpty ? null : name)
          .copyWith(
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
