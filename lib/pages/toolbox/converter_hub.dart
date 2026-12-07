import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/profiles/add_profile.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'common.dart';
import 'converter_guide.dart';

/// T558: the subscription converter's hub — the one
/// place that owns the feature: deployment status,
/// the one-tap deploy into the user's OWN Cloudflare
/// account, the update (redeploy), and conversion
/// imports. An undeployed user sees only the deploy
/// guide; no other user's instance address ever
/// appears here, because there is no shared instance:
/// the converter each user imports through is the one
/// in their own account.
class ConverterHubPage extends StatefulWidget {
  /// Opened from the add-profile sheet's converter
  /// entry: land on the import card when a deployment
  /// already exists.
  final bool focusImport;

  const ConverterHubPage({super.key, this.focusImport = false});

  @override
  State<ConverterHubPage> createState() => _ConverterHubPageState();
}

class _ConverterHubPageState extends State<ConverterHubPage> {
  final _service = ConverterDeployService();
  final _tokenController = TextEditingController();
  final _sourcesController = TextEditingController();
  final _entryController = TextEditingController();
  final _exitController = TextEditingController();
  final _nameController = TextEditingController();
  final _importKey = GlobalKey();

  ConverterDeployment? _record;
  bool _hasToken = false;
  bool _loading = true;
  bool _deploying = false;
  bool _chainMode = false;
  ConverterDeployStep? _activeStep;
  final Set<ConverterDeployStep> _doneSteps = {};
  String? _deployError;
  bool _editingToken = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _sourcesController.dispose();
    _entryController.dispose();
    _exitController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final record = await _service.readRecord();
    final token = await _service.readToken();
    if (!mounted) return;
    setState(() {
      _record = record;
      _hasToken = token != null && token.isNotEmpty;
      _loading = false;
    });
    if (widget.focusImport && record != null) {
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

  void _openGuide(ConverterGuideSection section) {
    BaseNavigator.push(context, ConverterGuidePage(initialSection: section));
  }

  String _errorText(ConverterDeployErrorKind kind) {
    final l10n = appLocalizations;
    return switch (kind) {
      ConverterDeployErrorKind.tokenInvalid => l10n.converterErrTokenInvalid,
      ConverterDeployErrorKind.permissionDenied => l10n.converterErrPermission,
      ConverterDeployErrorKind.quotaExceeded => l10n.converterErrQuota,
      ConverterDeployErrorKind.fetchFailed => l10n.converterErrFetch,
      ConverterDeployErrorKind.versionMismatch => l10n.converterErrVersion,
      ConverterDeployErrorKind.network => l10n.converterErrNetwork,
      ConverterDeployErrorKind.api => l10n.converterErrGeneric,
    };
  }

  String _stepLabel(ConverterDeployStep step) {
    final l10n = appLocalizations;
    return switch (step) {
      ConverterDeployStep.verifyToken => l10n.converterStepVerify,
      ConverterDeployStep.account => l10n.converterStepAccount,
      ConverterDeployStep.subdomain => l10n.converterStepSubdomain,
      ConverterDeployStep.storage => l10n.converterStepStorage,
      ConverterDeployStep.fetchBundle => l10n.converterStepFetch,
      ConverterDeployStep.upload => l10n.converterStepUpload,
      ConverterDeployStep.cron => l10n.converterStepCron,
      ConverterDeployStep.route => l10n.converterStepRoute,
      ConverterDeployStep.smoke => l10n.converterStepSmoke,
    };
  }

  Future<void> _deploy() async {
    final typed = _tokenController.text.trim();
    final token = typed.isNotEmpty ? typed : await _service.readToken();
    if (token == null || token.isEmpty) {
      setState(() => _deployError = appLocalizations.converterTokenRequired);
      return;
    }
    setState(() {
      _deploying = true;
      _deployError = null;
      _doneSteps.clear();
      _activeStep = null;
    });
    try {
      final record = await _service.deploy(
        token: token,
        onStep: (step) {
          if (!mounted) return;
          setState(() {
            if (_activeStep != null) _doneSteps.add(_activeStep!);
            _activeStep = step;
          });
        },
      );
      if (!mounted) return;
      setState(() {
        _record = record;
        _hasToken = true;
        _deploying = false;
        _activeStep = null;
        _editingToken = false;
        _tokenController.clear();
      });
      context.showSnackBar(appLocalizations.converterDeployDone);
    } on ConverterDeployException catch (e) {
      if (!mounted) return;
      setState(() {
        _deploying = false;
        _deployError = _errorText(e.kind);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deploying = false;
        _deployError = appLocalizations.converterErrGeneric;
      });
    }
  }

  Future<void> _clearLocal() async {
    await _service.clearRecord();
    await _service.clearToken();
    if (!mounted) return;
    setState(() {
      _record = null;
      _hasToken = false;
      _deployError = null;
    });
  }

  void _import() {
    final record = _record;
    if (record == null) return;
    final sources = _sourcesController.text
        .split(RegExp(r'[\n|]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (_chainMode) {
      if (_entryController.text.trim().isEmpty ||
          _exitController.text.trim().isEmpty) {
        context.showSnackBar(appLocalizations.converterErrChainRequired);
        return;
      }
    } else if (sources.isEmpty) {
      context.showSnackBar(appLocalizations.converterErrSourcesRequired);
      return;
    }
    final url = buildConverterImportUrl(
      base: record.workerUrl,
      chain: _chainMode,
      sources: sources,
      entry: _entryController.text,
      exitNode: _exitController.text,
      name: _nameController.text,
    );
    showAddProfileUrlForm(context, url);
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

  Widget _deployCard() {
    final l10n = appLocalizations;
    final record = _record;
    return ToolSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(
            l10n.converterDeploySection,
            ConverterGuideSection.deploy,
          ),
          const SizedBox(height: 4),
          if (_deploying) ...[
            for (final step in ConverterDeployStep.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    if (_doneSteps.contains(step))
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: Colors.green,
                      )
                    else if (step == _activeStep)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(
                        Icons.circle_outlined,
                        size: 18,
                        color: Colors.grey,
                      ),
                    const SizedBox(width: 10),
                    Text(_stepLabel(step)),
                  ],
                ),
              ),
          ] else if (record != null) ...[
            _kvRow(l10n.converterStatusDeployed, record.accountName),
            _kvRow(l10n.converterVersion, record.version),
            _kvRow(l10n.converterAddress, record.workerUrl),
            _kvRow(
              l10n.converterStorage,
              record.storageFull
                  ? l10n.converterStorageFull
                  : l10n.converterStorageBasic,
            ),
            const SizedBox(height: 10),
            if (_hasToken || _editingToken) ...[
              if (_editingToken) ...[_tokenField(), const SizedBox(height: 10)],
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _deploy,
                      icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                      label: Text(l10n.converterRedeploy),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () =>
                        setState(() => _editingToken = !_editingToken),
                    child: Text(l10n.converterChangeToken),
                  ),
                ],
              ),
            ] else ...[
              _tokenField(),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _deploy,
                icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                label: Text(l10n.converterRedeploy),
              ),
            ],
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _clearLocal,
                child: Text(l10n.converterClearLocal),
              ),
            ),
          ] else ...[
            Text(l10n.converterNotDeployedHint),
            const SizedBox(height: 12),
            if (_hasToken && !_editingToken) ...[
              Row(
                children: [
                  const Icon(Icons.key_rounded, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(l10n.converterTokenSaved)),
                  TextButton(
                    onPressed: () => setState(() => _editingToken = true),
                    child: Text(l10n.converterChangeToken),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ] else ...[
              _tokenField(),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              onPressed: _deploy,
              icon: const Icon(Icons.rocket_launch_rounded, size: 18),
              label: Text(l10n.converterDeploy),
            ),
          ],
          if (_deployError != null) ...[
            const SizedBox(height: 10),
            Text(
              _deployError!,
              style: TextStyle(color: context.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tokenField() {
    final l10n = appLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _tokenController,
          obscureText: true,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            isDense: true,
            labelText: l10n.converterTokenLabel,
            hintText: l10n.converterTokenHint,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(ConverterContract.tokenCreateUrl),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: Text(l10n.converterOpenTokenPage),
          ),
        ),
      ],
    );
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
              style: TextStyle(color: context.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(child: SelectableText(value)),
        ],
      ),
    );
  }

  Widget _importCard() {
    final l10n = appLocalizations;
    final record = _record;
    return ToolSurface(
      key: _importKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeader(l10n.converterImport, ConverterGuideSection.import),
          const SizedBox(height: 4),
          if (record == null)
            Text(l10n.converterNeedDeployFirst)
          else ...[
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.converterModeNormal),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.converterModeChain),
                  icon: const Icon(Icons.link_rounded, size: 18),
                ),
              ],
              selected: {_chainMode},
              onSelectionChanged: (values) =>
                  setState(() => _chainMode = values.first),
            ),
            const SizedBox(height: 12),
            if (_chainMode) ...[
              TextField(
                controller: _entryController,
                autocorrect: false,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.converterEntryLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _exitController,
                autocorrect: false,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.converterExitLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ] else
              TextField(
                controller: _sourcesController,
                autocorrect: false,
                keyboardType: TextInputType.url,
                minLines: 2,
                maxLines: 4,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: l10n.converterSourcesLabel,
                  hintText: l10n.converterSourcesHint,
                  border: const OutlineInputBorder(),
                ),
              ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              autocorrect: false,
              decoration: InputDecoration(
                isDense: true,
                labelText: l10n.converterNameLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _import,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(l10n.converterImportButton),
            ),
          ],
        ],
      ),
    );
  }

  Widget _guideCard() {
    final l10n = appLocalizations;
    final titles = {
      ConverterGuideSection.what: l10n.converterGuideWhatTitle,
      ConverterGuideSection.register: l10n.converterGuideRegisterTitle,
      ConverterGuideSection.token: l10n.converterGuideTokenTitle,
      ConverterGuideSection.deploy: l10n.converterGuideDeployTitle,
      ConverterGuideSection.import: l10n.converterGuideImportTitle,
      ConverterGuideSection.errors: l10n.converterGuideErrorsTitle,
      ConverterGuideSection.data: l10n.converterGuideDataTitle,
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ToolPageBody(
              intro: appLocalizations.converterDesc,
              children: [
                _deployCard(),
                const SizedBox(height: 12),
                _importCard(),
                const SizedBox(height: 12),
                _guideCard(),
              ],
            ),
    );
  }
}
