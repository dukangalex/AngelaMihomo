import 'dart:math' as math;

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/l10n/l10n.dart' show AppLocalizations;
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/explicit_policy.dart'
    show defaultProxyGroup;
import 'package:angelamihomo/models/models.dart'
    show Group, GroupExt, GroupsExt, MediaUnlockStatus;
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'proxies_guide.dart';

String _sensitivityLabel(AppLocalizations l10n, String value) {
  return switch (value) {
    'lazy' => l10n.smartSensitivityLazy,
    'active' => l10n.smartSensitivityActive,
    _ => l10n.smartSensitivityBalanced,
  };
}

String _sensitivityDesc(AppLocalizations l10n, String value) {
  return switch (value) {
    'lazy' => l10n.smartSensitivityLazyDesc,
    'active' => l10n.smartSensitivityActiveDesc,
    _ => l10n.smartSensitivityBalancedDesc,
  };
}

/// Historical node health page: 7-day delay history, health
/// score, smart takeover of auto groups and switch
/// sensitivity. Recording is off by default and its switch
/// lives here; takeover and per-network separation need
/// recording on. Samples are recorded in the core from every
/// delay test; this page's list reads the local Dart store.
Future<void> showDelayHealth(BuildContext context) {
  return showExtend(
    context,
    builder: (_, type) {
      return AdaptiveSheetScaffold(
        type: type,
        body: const DelayHealthView(),
        title: appLocalizations.historyHealth,
        actions: const [
          ProxiesGuideInfoButton(ProxiesGuideSection.historyHealth),
        ],
      );
    },
  );
}

const _warnColor = Color(0xFFC57F0A);

Color _scoreColor(int score, ColorScheme colorScheme) {
  if (score < 0) return colorScheme.onSurfaceVariant;
  if (score >= 85) return Colors.green;
  if (score >= 70) return colorScheme.primary;
  if (score >= 50) return _warnColor;
  return colorScheme.error;
}

class DelayHealthView extends ConsumerStatefulWidget {
  const DelayHealthView({super.key});

  @override
  ConsumerState<DelayHealthView> createState() => _DelayHealthViewState();
}

class _DelayHealthViewState extends ConsumerState<DelayHealthView> {
  List<DelayHealthStats> _stats = const [];
  bool _loading = true;
  String? _selectedGroup;
  bool _chipsExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = DelayHistoryStore.instance;
    final stats = await store.allStats();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  String _gradeWord(AppLocalizations l10n, int score) {
    if (score >= 85) return l10n.healthExcellent;
    if (score >= 50) return l10n.healthFair;
    return l10n.healthPoor;
  }

  /// Resolve a member to the node it currently lands on:
  /// a member that is itself a group resolves through its
  /// own selection (chain landing -> node), depth-capped.
  String _resolveNode(
    String name,
    List<Group> allGroups,
    Map<String, String> selectedMap, [
    int depth = 0,
  ]) {
    if (depth > 4) return name;
    final group = allGroups.getGroup(name);
    if (group == null) return name;
    final now = group.getCurrentSelectedName(selectedMap[name] ?? '');
    if (now.isEmpty || now == name) return name;
    return _resolveNode(now, allGroups, selectedMap, depth + 1);
  }

  void _showSettings() {
    showSheet<void>(
      context: context,
      props: const SheetProps(maxWidth: 480, initialFraction: 0.72),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: appLocalizations.healthSettings,
        body: _HealthSettingsView(onHistoryChanged: _load),
      ),
    );
  }

  Widget _groupChip(Group group, bool selected) {
    final colorScheme = context.colorScheme;
    return Semantics(
      button: true,
      label: PrivacyMask.mask(group.name),
      onTap: () {
        AppHaptics.selection();
        setState(() => _selectedGroup = group.name);
      },
      selected: selected,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: () {
              AppHaptics.selection();
              setState(() => _selectedGroup = group.name);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? colorScheme.primaryContainer
                    : colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.55,
                      ),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                PrivacyMask.mask(group.name),
                maxLines: 1,
                style: context.textTheme.labelLarge?.copyWith(
                  color: selected
                      ? colorScheme.onPrimaryContainer
                      : colorScheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.15,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(delayHistoryEnabledProvider);
    final l10n = appLocalizations;
    final groups = ref.watch(currentGroupsStateProvider).value;
    final allGroups = ref.watch(groupsProvider);
    final selectedMap = ref.watch(selectedMapProvider);
    final statsByName = {for (final st in _stats) st.name: st};
    Group? group;
    for (final g in groups) {
      if (g.name == _selectedGroup) group = g;
    }
    group ??= groups.where((g) => g.name == defaultProxyGroup).firstOrNull;
    group ??= groups.firstOrNull;
    final members = group == null
        ? const []
        : [
            for (final proxy in group.all)
              if (!isInfoNode(proxy.name, proxy.type)) proxy,
          ];
    final currentMember = group?.getCurrentSelectedName(
      selectedMap[group.name] ?? '',
    );
    var scored = 0;
    final rows = <Widget>[];
    for (var i = 0; i < members.length; i++) {
      final member = members[i];
      final resolved = _resolveNode(member.name, allGroups, selectedMap);
      final stats = statsByName[resolved];
      if (stats != null && stats.score >= 0) scored++;
      rows.add(
        _MemberHealthCard(
          rank: i + 1,
          name: member.name,
          resolved: resolved,
          stats: stats,
          isCurrent: member.name == currentMember,
          gradeWord: stats == null || stats.score < 0
              ? null
              : _gradeWord(l10n, stats.score),
          onTap: stats == null ? null : () => _showTrend(stats),
        ),
      );
    }
    return ValueListenableBuilder(
      valueListenable: PrivacyMask.enabled,
      builder: (context, _, _) => ScrollEdgeRise(
        builder: (_, rise) => ListView(
          padding: EdgeInsets.only(top: 4 + rise, bottom: 20),
          children: [
            // Video logic (2026-12-25): group chips on
            // top (expandable to a wrap), settings behind
            // the gear, then the ranked member cards.
            // Compact row rhythm throughout.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 8, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _chipsExpanded || groups.isEmpty
                        ? Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final g in groups)
                                _groupChip(g, g.name == group?.name),
                            ],
                          )
                        : SizedBox(
                            height: 32,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: groups.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 6),
                              itemBuilder: (_, i) => _groupChip(
                                groups[i],
                                groups[i].name == group?.name,
                              ),
                            ),
                          ),
                  ),
                  if (groups.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        _chipsExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                      ),
                      onPressed: () =>
                          setState(() => _chipsExpanded = !_chipsExpanded),
                    ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.settings_outlined),
                    tooltip: l10n.healthSettings,
                    onPressed: _showSettings,
                  ),
                ],
              ),
            ),
            // Cards render from the groups at once; the
            // history load only enriches them with scores.
            if (!enabled && !_loading && _stats.isEmpty)
              _EmptyState(
                icon: Icons.monitor_heart_outlined,
                title: l10n.delayHistoryOff,
                body: l10n.delayHistoryOffDesc,
                actionLabel: l10n.enableRecording,
                onAction: () {
                  AppHaptics.toggle();
                  ref.read(delayHistoryEnabledProvider.notifier).value = true;
                },
              )
            else if (group == null && _stats.isEmpty)
              _EmptyState(
                icon: Icons.query_stats_outlined,
                title: l10n.historyHealth,
                body: l10n.delayHistoryEmpty,
              )
            else if (group == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Column(
                  children: [
                    for (final stats in _stats) ...[
                      _NodeHealthCard(
                        stats: stats,
                        onTap: () => _showTrend(stats),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                child: Text(
                  l10n.healthScored(scored, members.length),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                    height: 1.2,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (final row in rows) ...[row, const SizedBox(height: 8)],
                  ],
                ),
              ),
            ],
            const _ReachabilityCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                l10n.healthThroughputNote,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTrend(DelayHealthStats stats) {
    showSheet<void>(
      context: context,
      props: const SheetProps(maxWidth: 480, initialFraction: 0.72),
      builder: (_, type) => AdaptiveSheetScaffold(
        type: type,
        title: stats.name,
        body: _TrendView(stats: stats),
      ),
    );
  }
}

/// Health settings sheet (video logic 2026-12-25): the
/// recording / takeover / per-network switches, switch
/// sensitivity and clear-history live behind the gear,
/// not above the ranked list.
class _HealthSettingsView extends ConsumerStatefulWidget {
  final Future<void> Function() onHistoryChanged;

  const _HealthSettingsView({required this.onHistoryChanged});

  @override
  ConsumerState<_HealthSettingsView> createState() =>
      _HealthSettingsViewState();
}

class _HealthSettingsViewState extends ConsumerState<_HealthSettingsView> {
  DelayHistoryUsage _usage = const DelayHistoryUsage();

  @override
  void initState() {
    super.initState();
    _loadUsage();
  }

  Future<void> _loadUsage() async {
    final usage = await DelayHistoryStore.instance.usage();
    if (mounted) setState(() => _usage = usage);
  }

  Future<void> _clear() async {
    AppHaptics.warning();
    final res = await globalState.showMessage(
      title: appLocalizations.clearDelayHistory,
      message: TextSpan(text: appLocalizations.clearDelayHistoryTip),
    );
    if (res != true) return;
    await DelayHistoryStore.instance.clear();
    await clashCore.clearDelayHistory();
    AppHaptics.success();
    await _loadUsage();
    await widget.onHistoryChanged();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(delayHistoryEnabledProvider);
    final l10n = appLocalizations;
    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      children: [
        ...generateSection(
          items: [
            ListItem.switchItem(
              leading: const Icon(Icons.monitor_heart_outlined),
              title: Text(l10n.recordDelayHistory),
              subtitle: Text(l10n.recordDelayHistoryDesc),
              trailing: const ProxiesGuideInfoButton(
                ProxiesGuideSection.recordHealth,
              ),
              delegate: SwitchDelegate(
                value: enabled,
                onChanged: (value) async {
                  AppHaptics.toggle();
                  ref.read(delayHistoryEnabledProvider.notifier).value = value;
                  if (!value) {
                    // Off means no data kept (T669): turning
                    // recording off deletes the history file.
                    await DelayHistoryStore.instance.clear();
                    await _loadUsage();
                    await widget.onHistoryChanged();
                  }
                },
              ),
            ),
            ListItem.switchItem(
              leading: const Icon(Icons.psychology_outlined),
              title: Text(l10n.smartTakeover),
              subtitle: Text(l10n.smartTakeoverDesc),
              delegate: SwitchDelegate(
                value: enabled && ref.watch(smartTakeoverEnabledProvider),
                onChanged: enabled
                    ? (value) {
                        AppHaptics.toggle();
                        ref.read(smartTakeoverEnabledProvider.notifier).value =
                            value;
                      }
                    : null,
              ),
            ),
            ListItem.switchItem(
              leading: const Icon(Icons.wifi_outlined),
              title: Text(l10n.smartNetwork),
              subtitle: Text(l10n.smartNetworkDesc),
              delegate: SwitchDelegate(
                value: enabled && ref.watch(smartNetworkEnabledProvider),
                onChanged: enabled
                    ? (value) {
                        AppHaptics.toggle();
                        ref.read(smartNetworkEnabledProvider.notifier).value =
                            value;
                      }
                    : null,
              ),
            ),
            ListItem.options(
              leading: const Icon(Icons.tune_outlined),
              title: Text(l10n.smartSensitivity),
              subtitle: Text(
                _sensitivityLabel(l10n, ref.watch(smartSensitivityProvider)),
              ),
              delegate: OptionsDelegate<String>(
                value: ref.watch(smartSensitivityProvider),
                options: const ['lazy', 'balanced', 'active'],
                textBuilder: (value) => _sensitivityLabel(l10n, value),
                subtitleBuilder: (value) => _sensitivityDesc(l10n, value),
                onChanged: (value) {
                  if (value == null || !enabled) return;
                  AppHaptics.toggle();
                  ref.read(smartSensitivityProvider.notifier).value = value;
                },
                title: l10n.smartSensitivity,
              ),
            ),
            ListItem(
              leading: const Icon(Icons.delete_outline),
              title: Text(l10n.clearDelayHistory),
              subtitle: Text(
                l10n.delayHistoryUsage(
                  delayHistorySizeText(_usage.bytes),
                  _usage.sampleCount,
                  _usage.nodeCount,
                ),
              ),
              trailing: const ProxiesGuideInfoButton(
                ProxiesGuideSection.clearHealth,
              ),
              onTap: _usage.sampleCount == 0 ? null : _clear,
            ),
          ],
        ),
      ],
    );
  }
}

/// One ranked member card: rank, member name, the node it
/// lands on, availability and median delay, score and
/// grade word at the right. The group's current member
/// carries a check and the selected tint.
class _MemberHealthCard extends StatelessWidget {
  final int rank;
  final String name;
  final String resolved;
  final DelayHealthStats? stats;
  final bool isCurrent;
  final String? gradeWord;
  final VoidCallback? onTap;

  const _MemberHealthCard({
    required this.rank,
    required this.name,
    required this.resolved,
    required this.stats,
    required this.isCurrent,
    required this.gradeWord,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final colorScheme = context.colorScheme;
    final score = stats?.score ?? -1;
    final scoreColor = _scoreColor(score, colorScheme);
    final muted = context.textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
      height: 1.25,
    );
    return CommonCard(
      isSelected: isCurrent,
      onPressed: onTap,
      padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
      // Equal-height cards (user ruling 2026-12-25):
      // every ranked card seats the same three compact
      // lines, scored or not.
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '$rank',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isCurrent) ...[
                        Icon(Icons.check, size: 15, color: colorScheme.primary),
                        const SizedBox(width: 3),
                      ],
                      Expanded(
                        child: Text(
                          PrivacyMask.mask(name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '→ ${PrivacyMask.mask(resolved)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  Text(
                    stats == null
                        ? l10n.delayHistoryEmpty
                        : score < 0
                        ? '${l10n.healthInsufficient} · '
                              '${l10n.healthSamples(stats!.total)}'
                        : '${l10n.healthAvailability} '
                              '${(stats!.availability * 100).toStringAsFixed(1)}%'
                              ' · ${l10n.healthMedian} ${stats!.median}ms',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              children: [
                Text(
                  score < 0 ? '—' : '$score',
                  style: context.textTheme.titleLarge?.copyWith(
                    color: scoreColor,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
                if (gradeWord != null)
                  Text(
                    gradeWord!,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: scoreColor,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 32, 24),
      child: Column(
        children: [
          Icon(icon, size: 44, color: context.colorScheme.onSurfaceVariant),
          const SizedBox(height: 14),
          Text(title, style: context.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            FilledButton.tonal(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _NodeHealthCard extends StatelessWidget {
  final DelayHealthStats stats;
  final VoidCallback onTap;

  const _NodeHealthCard({required this.stats, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final colorScheme = context.colorScheme;
    final score = stats.score;
    final scoreColor = _scoreColor(score, colorScheme);
    return CommonCard(
      onPressed: onTap,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Column(
                children: [
                  Text(
                    score < 0 ? '—' : '$score',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: scoreColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    score < 0
                        ? l10n.healthScore
                        : l10n.healthGrade(stats.grade),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: scoreColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stats.name,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    score < 0
                        ? '${l10n.healthInsufficient} · ${l10n.healthSamples(stats.total)}'
                        : '${l10n.healthAvailability} ${(stats.availability * 100).round()}%'
                              ' · ${l10n.healthMedian} ${stats.median}ms'
                              ' · p90 ${stats.p90}ms'
                              ' · ${l10n.healthStability} ${stats.stabilityScore}'
                              ' · ${l10n.healthSamples(stats.total)}',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 26,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _TrendPainter(
                        samples: thinDelaySamples(stats.samples, 60),
                        color: scoreColor,
                        failColor: colorScheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _TrendView extends StatelessWidget {
  final DelayHealthStats stats;

  const _TrendView({required this.stats});

  String _timeText(DateTime time) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(time.month)}-${two(time.day)} ${two(time.hour)}:${two(time.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final colorScheme = context.colorScheme;
    final score = stats.score;
    final first = stats.samples.isEmpty
        ? null
        : DateTime.fromMillisecondsSinceEpoch(stats.samples.first.time * 1000);
    final last = stats.lastTime;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        CommonCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    score < 0 ? '—' : '$score',
                    style: context.textTheme.displaySmall?.copyWith(
                      color: _scoreColor(score, colorScheme),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      score < 0
                          ? l10n.healthInsufficient
                          : '${l10n.healthScore} · ${l10n.healthAvailability} '
                                '${(stats.availability * 100).round()}% · '
                                '${l10n.healthMedian} ${stats.median}ms · '
                                'p90 ${stats.p90}ms · '
                                '${l10n.healthSamples(stats.total)}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 160,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _TrendPainter(
                    samples: thinDelaySamples(stats.samples, 180),
                    color: _scoreColor(score, colorScheme),
                    failColor: colorScheme.error,
                    gridColor: colorScheme.outlineVariant,
                    filled: true,
                  ),
                ),
              ),
              if (score >= 0) ...[
                const SizedBox(height: 12),
                Text(
                  '${l10n.healthGrade(stats.grade)} · '
                  '${l10n.healthStability} ${stats.stabilityScore} · '
                  '${l10n.healthDeductions}',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                for (final deduction in stats.deductions)
                  Text(
                    l10n.healthDeductionLine(switch (deduction.dimension) {
                      HealthDimension.availability => l10n.healthAvailability,
                      HealthDimension.latency => l10n.healthLatencyDim,
                      HealthDimension.stability => l10n.healthStability,
                    }, deduction.points.toStringAsFixed(1)),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
              if (first != null && last != null) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _timeText(first),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _timeText(last),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Delay trend: successful samples as a line (lower is
/// faster), failures as ticks along the bottom.
class _TrendPainter extends CustomPainter {
  final List<DelaySample> samples;
  final Color color;
  final Color failColor;
  final Color? gridColor;
  final bool filled;

  const _TrendPainter({
    required this.samples,
    required this.color,
    required this.failColor,
    this.gridColor,
    this.filled = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty || size.isEmpty) return;
    final okDelays = [
      for (final s in samples)
        if (s.ok) s.delay,
    ];
    final maxDelay = okDelays.isEmpty
        ? 1000.0
        : math.max(200.0, okDelays.reduce(math.max) * 1.15);
    double x(int i) => samples.length == 1
        ? size.width / 2
        : size.width * i / (samples.length - 1);
    double y(int delay) =>
        size.height -
        (delay / maxDelay).clamp(0.0, 1.0) * (size.height - 4) -
        2;

    final grid = gridColor;
    if (grid != null) {
      final gridPaint = Paint()
        ..color = grid.withValues(alpha: 0.5)
        ..strokeWidth = 0.7;
      for (final f in [0.25, 0.5, 0.75]) {
        final gy = size.height * f;
        canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
      }
    }

    final line = Path();
    var started = false;
    for (var i = 0; i < samples.length; i++) {
      final s = samples[i];
      if (!s.ok) {
        started = false;
        continue;
      }
      final point = Offset(x(i), y(s.delay));
      if (!started) {
        line.moveTo(point.dx, point.dy);
        started = true;
      } else {
        line.lineTo(point.dx, point.dy);
      }
    }
    if (filled && okDelays.length > 1) {
      final fill = Path.from(line)
        ..lineTo(x(samples.length - 1), size.height)
        ..lineTo(x(0), size.height)
        ..close();
      canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.14));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final failPaint = Paint()
      ..color = failColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < samples.length; i++) {
      if (samples[i].ok) continue;
      canvas.drawLine(
        Offset(x(i), size.height - 7),
        Offset(x(i), size.height - 1),
        failPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.samples != samples || old.color != color || old.filled != filled;
}

/// Current-exit reachability (unlock suite verdicts) shown
/// beside the per-node history. It describes the exit at check
/// time, never a single node, and it only reads results the
/// suite already produced — opening this page probes nothing.
class _ReachabilityCard extends StatelessWidget {
  const _ReachabilityCard();

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    return ValueListenableBuilder(
      valueListenable: MediaUnlockStateNotifier().state,
      builder: (context, state, _) {
        var unlocked = 0, limited = 0, blocked = 0, failed = 0;
        for (final result in state.results.values) {
          switch (result.status) {
            case MediaUnlockStatus.unlocked:
              unlocked++;
            case MediaUnlockStatus.limited:
            case MediaUnlockStatus.flagged:
              limited++;
            case MediaUnlockStatus.blocked:
              blocked++;
            case MediaUnlockStatus.failed:
              failed++;
            case MediaUnlockStatus.testing:
            case MediaUnlockStatus.unknown:
              break;
          }
        }
        final summary = ReachabilitySummary(
          unlocked: unlocked,
          limited: limited,
          blocked: blocked,
          failed: failed,
          lastChecked: state.lastChecked,
        );
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: CommonCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthReachability,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary.hasEvidence
                      ? l10n.healthReachabilityLine(
                          summary.unlocked,
                          summary.limited,
                          summary.blocked,
                          summary.failed,
                        )
                      : l10n.healthReachabilityNone,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                    height: 1.45,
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
