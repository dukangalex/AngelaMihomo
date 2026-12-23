import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/emergency_pool_service.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';

/// T692 emergency entry pool settings. One page, everything the
/// spec requires visible: explicit opt-in behind the risk notice,
/// pool status that never pretends (empty is empty, errors say
/// why), user-supplied sources, and the risk notice.
class EmergencyPoolView extends StatefulWidget {
  const EmergencyPoolView({super.key});

  @override
  State<EmergencyPoolView> createState() => _EmergencyPoolViewState();
}

class _EmergencyPoolViewState extends State<EmergencyPoolView> {
  @override
  void initState() {
    super.initState();
    unawaited(EmergencyPoolStore.instance.ensureLoaded());
  }

  Future<void> _toggle(bool value) async {
    AppHaptics.toggle();
    if (!value) {
      await EmergencyPoolStore.instance.setEnabled(false);
      return;
    }
    final l10n = appLocalizations;
    final confirmed = await globalState.showCommonDialog<bool>(
      child: CommonDialog(
        title: l10n.emergencyPoolRiskTitle,
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context, rootNavigator: true).pop(true),
            child: Text(l10n.emergencyPoolEnable),
          ),
        ],
        child: Text(l10n.emergencyPoolRiskBody),
      ),
    );
    if (confirmed != true) return;
    await EmergencyPoolStore.instance.setEnabled(true);
    // First fetch rides the explicit enable, so the user sees
    // the pool fill (or honestly stay empty) right away.
    unawaited(EmergencyPoolService.refresh(force: true));
  }

  Future<void> _addSource() async {
    final url = await globalState.showCommonDialog<String>(
      child: const _AddSourceDialog(),
    );
    if (url == null || url.isEmpty) return;
    final store = EmergencyPoolStore.instance;
    await store.setSources([...store.state.value.sources, url]);
    if (store.state.value.enabled) {
      unawaited(EmergencyPoolService.refresh(force: true));
    }
  }

  String _statusText(EmergencyPoolState pool) {
    final l10n = appLocalizations;
    if (!pool.enabled) return l10n.emergencyPoolStatusOff;
    if (pool.refreshing) return l10n.emergencyPoolStatusRefreshing;
    final lines = <String>[
      pool.isEmpty
          ? l10n.emergencyPoolStatusEmpty
          : l10n.emergencyPoolStatusCount(pool.nodes.length),
      if (pool.lastError != null) _errorText(pool.lastError!),
      if (pool.lastRefreshAt != null)
        l10n.emergencyPoolLastRefresh(_formatTime(pool.lastRefreshAt!)),
    ];
    return lines.join('\n');
  }

  String _errorText(String code) {
    final l10n = appLocalizations;
    return switch (code) {
      'no-sources' => l10n.emergencyPoolErrorNoSources,
      'sources-unreachable' => l10n.emergencyPoolErrorSourcesUnreachable,
      'no-candidates' => l10n.emergencyPoolErrorNoCandidates,
      _ => l10n.emergencyPoolErrorNoneValidated,
    };
  }

  String _formatTime(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return ValueListenableBuilder<EmergencyPoolState>(
      valueListenable: EmergencyPoolStore.instance.state,
      builder: (context, pool, _) {
        return ScrollEdgeRise(
          builder: (_, rise) => ListView(
            padding: EdgeInsets.only(top: 8 + rise, bottom: 20),
            children: generateSection(
              items: [
                ListItem.switchItem(
                  leading: const Icon(Icons.emergency_outlined),
                  title: Text(l10n.emergencyPool),
                  subtitle: Text(_statusText(pool)),
                  delegate: SwitchDelegate(
                    value: pool.enabled,
                    onChanged: (value) => unawaited(_toggle(value)),
                  ),
                ),
                ListItem(
                  leading: const Icon(Icons.rss_feed_outlined),
                  title: Text(l10n.emergencyPoolSources),
                  subtitle: Text(l10n.emergencyPoolSourcesDesc),
                  trailing: IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: l10n.emergencyPoolAddSource,
                    onPressed:
                        pool.sources.length >= EmergencyPoolLimits.sourceCap
                        ? null
                        : () => unawaited(_addSource()),
                  ),
                ),
                for (final source in pool.sources)
                  ListItem(
                    leading: const Icon(Icons.link_outlined),
                    title: Text(Uri.tryParse(source)?.host ?? source),
                    subtitle: Text(source),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.delete,
                      onPressed: () => unawaited(
                        EmergencyPoolStore.instance.setSources([
                          for (final item in pool.sources)
                            if (item != source) item,
                        ]),
                      ),
                    ),
                  ),
                ListItem(
                  leading: const Icon(Icons.refresh_outlined),
                  title: Text(l10n.emergencyPoolRefreshNow),
                  subtitle: Text(l10n.emergencyPoolDesc),
                  onTap: pool.enabled && !pool.refreshing
                      ? () =>
                            unawaited(EmergencyPoolService.refresh(force: true))
                      : null,
                ),
                for (var i = 0; i < pool.nodes.length; i++)
                  ListItem(
                    leading: const Icon(Icons.bolt_outlined),
                    title: Text(emergencyPoolNodeName(pool.nodes[i].grade, i)),
                    subtitle: Text(
                      l10n.emergencyPoolNodeLine(
                        emergencyPoolNodeName(pool.nodes[i].grade, i),
                        pool.nodes[i].type.toUpperCase(),
                        pool.nodes[i].delayMs,
                        pool.nodes[i].sourceHost,
                      ),
                    ),
                  ),
                ListItem(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.emergencyPoolRiskTitle),
                  subtitle: Text(
                    l10n.emergencyPoolRiskBody,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddSourceDialog extends StatefulWidget {
  const _AddSourceDialog();

  @override
  State<_AddSourceDialog> createState() => _AddSourceDialogState();
}

class _AddSourceDialogState extends State<_AddSourceDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() == false) return;
    Navigator.of(context, rootNavigator: true).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return CommonDialog(
      title: l10n.emergencyPoolAddSource,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(onPressed: _submit, child: Text(l10n.add)),
      ],
      child: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: l10n.emergencyPoolSourceHint,
          ),
          validator: (value) => emergencyPoolSourceError(value ?? '') == null
              ? null
              : l10n.emergencyPoolSourceInvalid,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
    );
  }
}
