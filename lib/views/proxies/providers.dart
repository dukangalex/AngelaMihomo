import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/models/profile.dart';
import 'package:angelamihomo/pages/editor.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef UpdatingMap = Map<String, bool>;

/// T626: outcome of a batch provider update. Every manual tap must
/// end in a visible result — before this, an empty list returned
/// silently and a full success said nothing, and since T609 seeded
/// rule providers reload from local files near-instantly, so the
/// rule-section refresh icon looked dead ("点更新规则无反应").
class ProvidersUpdateOutcome {
  /// Items whose content actually changed (new bytes loaded).
  final int changedCount;

  /// Items verified already current — seeded rule sets check
  /// against the bundled ledger locally, HTTP providers may
  /// answer 304 or identical bytes. T644: these must not be
  /// reported as "updated"; an instant "40 updated" for a
  /// millisecond local verification read as fake.
  final int verifiedCount;
  final List<String> failureLines;

  /// Explicit failure total when one cause (a failed signed
  /// bundle refresh) fails many items with a single dialog
  /// line. Null means one line per failure.
  final int? failedCount;

  const ProvidersUpdateOutcome(
    this.changedCount,
    this.verifiedCount,
    this.failureLines, [
    this.failedCount,
  ]);

  int get successCount => changedCount + verifiedCount;
  int get failureCount => failedCount ?? failureLines.length;
}

/// Core outcome markers for a successful manual update
/// (core/hub.go handleUpdateExternalProvider). The Go side pins
/// the same strings as constants; tools/
/// test_provider_update_contract.py fails if either side drifts.
const providerUpdateChanged = 'changed';
const providerUpdateUnchanged = 'unchanged';

/// T647: typed manual-update outcome. The core answers with one
/// of the two markers above or an error message; anything else —
/// including the empty string, which used to be silently counted
/// as "changed" for cores predating the markers — is a contract
/// violation and counts as a failure, never as an update. An
/// empty answer carries no evidence anything was fetched or
/// verified, so claiming an update for it would be fake feedback.
sealed class ProviderUpdateResult {
  const ProviderUpdateResult();

  factory ProviderUpdateResult.parse(String message) => switch (message) {
    providerUpdateChanged => const ProviderUpdateChanged(),
    providerUpdateUnchanged => const ProviderUpdateUnchanged(),
    '' => const ProviderUpdateFailed(
      'core returned an empty manual-update result',
    ),
    _ => ProviderUpdateFailed(message),
  };
}

final class ProviderUpdateChanged extends ProviderUpdateResult {
  const ProviderUpdateChanged();
}

final class ProviderUpdateUnchanged extends ProviderUpdateResult {
  const ProviderUpdateUnchanged();
}

final class ProviderUpdateFailed extends ProviderUpdateResult {
  final String message;
  const ProviderUpdateFailed(this.message);
}

/// Runs [providers] through [update] in parallel, isolating each
/// failure (T348: a throw — bridge error with the core down, decode
/// error — must not leave isUpdating stuck or take down the batch;
/// it joins the failure summary instead). Manual updates are never
/// gated here: no backoff, no silent skip.
Future<ProvidersUpdateOutcome> runProvidersUpdate(
  List<ExternalProvider> providers, {
  required Future<String> Function(String name) update,
  required Future<ExternalProvider?> Function(String name) fetch,
  required void Function(ExternalProvider? provider) setProvider,
}) async {
  var changedCount = 0;
  var verifiedCount = 0;
  final failureLines = <String>[];
  await Future.wait(
    providers.map<Future>((provider) async {
      setProvider(provider.copyWith(isUpdating: true));
      try {
        final result = ProviderUpdateResult.parse(await update(provider.name));
        switch (result) {
          case ProviderUpdateChanged():
            changedCount++;
          case ProviderUpdateUnchanged():
            verifiedCount++;
          case ProviderUpdateFailed(:final message):
            failureLines.add(
              '${provider.name}: ${failureNoticeOf(message)} \n',
            );
        }
        setProvider(await fetch(provider.name));
      } on Object catch (e) {
        failureLines.add('${provider.name}: ${failureNoticeOf(e)} \n');
        setProvider(provider.copyWith(isUpdating: false));
      }
    }),
  );
  return ProvidersUpdateOutcome(changedCount, verifiedCount, failureLines);
}

/// Toast copy for the empty-list tap, worded per section type.
String providersNoneToUpdateText(String? type) => switch (type) {
  'Rule' => appLocalizations.providersNoneToUpdateRule,
  'Proxy' => appLocalizations.providersNoneToUpdateProxy,
  _ => appLocalizations.providersNoneToUpdate,
};

/// Toast copy for a full-success batch, naming what updated.
String providersUpdatedText(String? type, int count) => switch (type) {
  'Rule' => appLocalizations.providersUpdatedRule(count),
  'Proxy' => appLocalizations.providersUpdatedProxy(count),
  _ => appLocalizations.providersUpdated(count),
};

/// T644: honest full-success copy. All verified-current says
/// so; a mix names both numbers; only real changes claim an
/// update. No artificial delay — the copy carries the truth
/// that a local verification is legitimately instant.
String providersUpdateOutcomeText(
  String? type,
  ProvidersUpdateOutcome outcome,
) {
  if (outcome.changedCount == 0) {
    return switch (type) {
      'Rule' => appLocalizations.providersVerifiedRule(outcome.verifiedCount),
      'Proxy' => appLocalizations.providersVerifiedProxy(outcome.verifiedCount),
      _ => appLocalizations.providersVerified(outcome.verifiedCount),
    };
  }
  if (outcome.verifiedCount == 0) {
    return providersUpdatedText(type, outcome.changedCount);
  }
  return switch (type) {
    'Rule' => appLocalizations.providersUpdatedVerifiedRule(
      outcome.changedCount,
      outcome.verifiedCount,
    ),
    'Proxy' => appLocalizations.providersUpdatedVerifiedProxy(
      outcome.changedCount,
      outcome.verifiedCount,
    ),
    _ => appLocalizations.providersUpdatedVerified(
      outcome.changedCount,
      outcome.verifiedCount,
    ),
  };
}

/// Returns the batch outcome (null when nothing ran) so sync
/// buttons can morph to their true result (2026-12-12).
Future<ProvidersUpdateOutcome?> updateExternalProviders(
  WidgetRef ref,
  BuildContext context, {
  String? type,
}) async {
  final allProviders = ref.read(providersProvider);
  final providers = type == null
      ? allProviders
      : allProviders.where((p) => p.type == type).toList();

  if (providers.isEmpty) {
    context.showNotifier(providersNoneToUpdateText(type));
    return null;
  }

  final appController = globalState.appController;
  final titleMedium = context.textTheme.titleMedium;
  // T644: seeded rule sets are local file providers pinned to
  // the shipped bundle (T609), so before reloading them fetch
  // genuine freshness from the signed core-bundle channel.
  // Failure is explicit and keeps the old bundle; the local
  // reload still runs and the partial dialog names the cause.
  String? bundleFailure;
  var runnable = providers;
  var skippedSeeded = 0;
  if (providers.any((p) => p.type == 'Rule')) {
    try {
      await DataIntegrityService().refreshBundleMRS();
    } on Object catch (e) {
      bundleFailure = 'BundleMRS.7z: ${failureNoticeOf(e)} \n';
      // The freshness check failed, so seeded sets must not
      // reload-and-stamp as if checked (T644: ages move only
      // on a real successful check). They count as failed;
      // genuinely fetchable providers still run.
      runnable = providers
          .where((p) => !(p.type == 'Rule' && p.vehicleType == 'File'))
          .toList();
      skippedSeeded = providers.length - runnable.length;
    }
  }
  final batch = await runProvidersUpdate(
    runnable,
    update: (name) => clashCore.updateExternalProvider(providerName: name),
    fetch: clashCore.getExternalProvider,
    setProvider: appController.setProvider,
  );
  final outcome = bundleFailure == null
      ? batch
      : ProvidersUpdateOutcome(batch.changedCount, batch.verifiedCount, [
          bundleFailure,
          ...batch.failureLines,
        ], skippedSeeded + batch.failureCount);
  globalState.appController.updateGroupsDebounce();
  // T628: no profile re-apply after a provider update. The
  // core's provider Update swaps the rule strategy in place
  // (and re-verifies bundle-seeded files first), so the old
  // unconditional apply only rebuilt the whole VPN — on
  // Android a ~2 s stop/start with a transitioning error
  // burst — to change nothing. T626 feedback below stays.
  if (outcome.failureLines.isEmpty) {
    if (context.mounted) {
      context.showNotifier(
        providersUpdateOutcomeText(type, outcome),
        kind: ToastKind.success,
      );
    }
  } else {
    globalState.showMessage(
      title: appLocalizations.tip,
      message: TextSpan(
        children: [
          TextSpan(
            text:
                '${appLocalizations.updatePartialSummaryDetailed(outcome.changedCount, outcome.verifiedCount, outcome.failureCount)}\n',
            style: titleMedium,
          ),
          for (final message in outcome.failureLines)
            TextSpan(text: message, style: titleMedium),
        ],
      ),
      cancelable: false,
    );
  }
  return outcome;
}

SyncActionState? syncStateOfOutcome(ProvidersUpdateOutcome? outcome) =>
    outcome == null
    ? null
    : outcome.failureCount == 0
    ? SyncActionState.success
    : SyncActionState.failure;

class ProvidersView extends ConsumerWidget {
  final SheetType type;

  const ProvidersView({super.key, required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RepaintBoundary(
      child: AdaptiveSheetScaffold(
        actions: [
          SyncIconButton(
            onPressed: () async =>
                syncStateOfOutcome(await updateExternalProviders(ref, context)),
            tooltip: appLocalizations.update,
          ),
        ],
        type: type,
        body: const ProvidersBody(),
        title: appLocalizations.providers,
      ),
    );
  }
}

class ProvidersBody extends ConsumerStatefulWidget {
  const ProvidersBody({super.key});

  @override
  ConsumerState<ProvidersBody> createState() => _ProvidersBodyState();
}

class _ProvidersBodyState extends ConsumerState<ProvidersBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(globalState.appController.updateProviders);
    });
  }

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(providersProvider);
    final proxyProviders = providers
        .where((item) => item.type == 'Proxy')
        .toList();
    final ruleProviders = providers
        .where((item) => item.type == 'Rule')
        .toList();
    final sections =
        <
          ({
            String title,
            List<ExternalProvider> providers,
            Future<SyncActionState?> Function() onSync,
          })
        >[
          if (proxyProviders.isNotEmpty)
            (
              title: appLocalizations.proxyProviders,
              providers: proxyProviders,
              onSync: () async => syncStateOfOutcome(
                await updateExternalProviders(ref, context, type: 'Proxy'),
              ),
            ),
          if (ruleProviders.isNotEmpty)
            (
              title: appLocalizations.ruleProviders,
              providers: ruleProviders,
              onSync: () async => syncStateOfOutcome(
                await updateExternalProviders(ref, context, type: 'Rule'),
              ),
            ),
        ];

    if (sections.isEmpty) {
      return Center(child: NullStatus(label: appLocalizations.noData));
    }
    return Builder(
      builder: (context) {
        final bottomPadding = MediaQuery.paddingOf(context).bottom;
        final itemCount = sections.fold<int>(
          0,
          (sum, section) => sum + 1 + section.providers.length,
        );
        return ScrollEdgeRise(
          builder: (_, rise) {
            final slivers = [
              SliverPadding(
                padding: EdgeInsets.only(
                  bottom: 24 + bottomPadding,
                  top: 8 + rise,
                ),
                sliver: SliverList.builder(
                  itemCount: itemCount,
                  itemBuilder: (context, index) {
                    var current = 0;
                    for (final section in sections) {
                      if (index == current) {
                        return ListHeader(
                          title: section.title,
                          padding: current == 0
                              ? const EdgeInsets.only(
                                  left: 16,
                                  right: 8,
                                  top: 4,
                                  bottom: 8,
                                )
                              : null,
                          actions: [
                            SyncIconButton(
                              onPressed: section.onSync,
                              tooltip: appLocalizations.update,
                              iconSize: 20,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        );
                      }
                      current++;
                      if (index < current + section.providers.length) {
                        final providerIndex = index - current;
                        final provider = section.providers[providerIndex];
                        return ContinuousListItem(
                          index: providerIndex,
                          count: section.providers.length,
                          child: ProviderItem(
                            key: ValueKey(provider.name),
                            provider: provider,
                          ),
                        );
                      }
                      current += section.providers.length;
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ];
            return RouteScrollCacheBuilder(
              builder: (_, cacheExtent) => CustomScrollView(
                scrollCacheExtent: cacheExtent,
                slivers: slivers,
              ),
            );
          },
        );
      },
    );
  }
}

/// Per-provider sync (user directive 2026-12-11: every rule
/// provider item syncs on its own, not only sync-all). Seeded
/// rule sets are File providers pinned to the shipped bundle
/// (T609), so their genuine freshness source is the signed
/// core-bundle channel: refresh it first, and only then ask
/// the core to reload. A failed bundle refresh throws before
/// any reload, so the item's age never stamps on an unchecked
/// set (T644). HTTP providers fetch for real in the core;
/// other File providers reload from disk in the core. Returns
/// the core marker; failure throws with the cause.
Future<String> syncSingleProvider(
  ExternalProvider provider, {
  required Future<void> Function() refreshBundle,
  required Future<String> Function(String name) update,
}) async {
  if (provider.type == 'Rule' && provider.vehicleType == 'File') {
    await refreshBundle();
  }
  final message = await update(provider.name);
  if (ProviderUpdateResult.parse(message) case ProviderUpdateFailed(
    :final message,
  )) {
    throw message;
  }
  return message;
}

const _ageArmorHeader = '-----BEGIN AGE ENCRYPTED FILE-----';

class ProviderItem extends StatefulWidget {
  final ExternalProvider provider;

  const ProviderItem({super.key, required this.provider});

  @override
  State<ProviderItem> createState() => _ProviderItemState();
}

class _ProviderItemState extends State<ProviderItem> {
  ExternalProvider get provider => widget.provider;

  /// Transient result morph for the sync chip (2026-12-12):
  /// success check / failure mark on the true outcome, then
  /// back to idle. Running comes from provider.isUpdating, so
  /// externally started syncs rotate too.
  SyncActionState _result = SyncActionState.idle;
  Timer? _resultTimer;

  @override
  void dispose() {
    _resultTimer?.cancel();
    super.dispose();
  }

  void _showResult(SyncActionState state) {
    if (!mounted) return;
    _resultTimer?.cancel();
    setState(() => _result = state);
    _resultTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _result = SyncActionState.idle);
    });
  }

  Future<void> _handleUpdateProvider(BuildContext context) async {
    final appController = globalState.appController;
    // T626: success gets a toast like every other manual update;
    // failure keeps the safeRun dialog (localised summary, detail
    // attached — T625 direction). The refresh fetch is guarded: with
    // the core down it used to throw uncaught after the dialog.
    // Every provider syncs individually: seeded rule sets go
    // through the signed bundle refresh first (syncSingleProvider).
    final ok = await globalState.appController.safeRun<String>(() async {
      appController.setProvider(provider.copyWith(isUpdating: true));
      return syncSingleProvider(
        provider,
        refreshBundle: () async {
          await DataIntegrityService().refreshBundleMRS();
        },
        update: (name) => clashCore.updateExternalProvider(providerName: name),
      );
    }, silence: false);
    try {
      appController.setProvider(
        await clashCore.getExternalProvider(provider.name),
      );
    } on Object {
      appController.setProvider(provider.copyWith(isUpdating: false));
    }
    globalState.appController.updateGroupsDebounce();
    // T628: rule updates take effect in the core directly;
    // see updateExternalProviders. No re-apply.
    _showResult(ok != null ? SyncActionState.success : SyncActionState.failure);
    if (ok != null && context.mounted) {
      context.showNotifier(
        ok == providerUpdateUnchanged
            ? appLocalizations.providerVerifiedLatest(provider.name)
            : appLocalizations.providerUpdated(provider.name),
        kind: ToastKind.success,
      );
    }
  }

  Future<void> _handleSideLoadProvider(BuildContext context) async {
    // T647 M2: the upload used to be written to the provider
    // file before the core validated it (a rejected upload left
    // a bad file on disk), seeded rule sets silently restored
    // the signed copy over it, and success / restored / empty /
    // cancelled all looked the same. Now the core validates and
    // persists (SideUpdate), and each outcome says what it is.
    final outcome = await globalState.appController.safeRun<String?>(() async {
      final platformFile = await picker.pickerFile();
      if (platformFile == null) return null;
      final bytes = await platformFile.readAsBytes();
      if (bytes.isEmpty) {
        throw appLocalizations.providerSideLoadEmpty;
      }
      final message = await clashCore.sideLoadExternalProvider(
        providerName: provider.name,
        data: utf8.decode(bytes),
      );
      if (sideLoadOutcomeOf(message) == SideLoadOutcome.error) {
        throw message;
      }
      try {
        globalState.appController.setProvider(
          await clashCore.getExternalProvider(provider.name),
        );
      } on Object {
        // Refresh is best-effort; the load itself already landed.
      }
      return message;
    }, silence: false);
    globalState.appController.updateGroupsDebounce();
    if (outcome == null || !context.mounted) return;
    context.showNotifier(
      sideLoadOutcomeOf(outcome) == SideLoadOutcome.seededRestored
          ? appLocalizations.providerSideLoadSeeded(provider.name)
          : appLocalizations.providerSideLoaded(provider.name),
      kind: ToastKind.success,
    );
  }

  Future<void> _handleViewProviderContent(BuildContext context) async {
    await globalState.appController.safeRun(
      () async {
        final path = provider.path;
        String content = '';
        if (path != null && path.isNotEmpty && !path.endsWith('.mrs')) {
          final file = File(path);
          if (await file.exists()) {
            try {
              content = await file.readAsString();
            } on Object catch (e) {
              commonPrint.warn('provider file read failed, asking core: $e');
            }
          }
        }
        if (content.isEmpty) {
          content = await clashCore.parseExternalProviderContent(provider.name);
        }
        final ageSecretKey = globalState.config.currentProfile?.ageSecretKey;
        if (ageSecretKey != null &&
            ageSecretKey.isNotEmpty &&
            content.trimLeft().startsWith(_ageArmorHeader)) {
          final decrypted = await clashCore.decryptAgeConfig(
            content.trim(),
            ageSecretKey,
          );
          if (decrypted.isNotEmpty) content = decrypted;
        }
        if (!context.mounted) return;
        BaseNavigator.push(
          context,
          EditorPage(
            title: '${appLocalizations.view} - ${provider.name}',
            content: content,
            readOnly: true,
            simple: provider.type == 'Rule',
          ),
          maintainState: false,
        );
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Widget _buildTitleRow(BuildContext context) {
    final subtitleText = provider.subscriptionInfo?.expireDesc;

    // Small-print sweep screenshot (2026-12-23): at
    // titleLarge the name and the expiry reading shared
    // one row and squeezed each other into mid-word
    // wraps. Stack them: name in full on its own line,
    // expiry under it at body size — both full display,
    // neither shrunk.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmojiText(
          // T492: provider names wrap in full instead of
          // ellipsizing on one line.
          provider.name,
          style: context.textTheme.titleLarge,
        ),
        if (subtitleText != null && subtitleText.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(subtitleText, style: context.textTheme.bodyMedium),
        ],
      ],
    );
  }

  String _buildProviderDesc() {
    final updateTimeText = provider.updateAt.lastUpdateTimeDesc;
    final subInfo = provider.subscriptionInfo;
    final trafficText = _buildTrafficInfoText(subInfo);
    final count = provider.count;
    final countText = count == 0 ? null : '$count${appLocalizations.entries}';

    final parts = [
      if (trafficText != null && trafficText.isNotEmpty) trafficText,
      updateTimeText,
      ?countText,
    ];

    return parts.join(' · ');
  }

  String? _buildTrafficInfoText(SubscriptionInfo? subscriptionInfo) {
    if (subscriptionInfo == null) {
      return null;
    }
    final use = subscriptionInfo.upload + subscriptionInfo.download;
    final total = subscriptionInfo.total;
    if (use == 0 && total == 0) {
      return null;
    }
    if (total == 0) {
      final useShow = TrafficValue(value: use).show;
      return '$useShow / Unlimited';
    }
    final useShow = TrafficValue(value: use).show;
    final totalShow = TrafficValue(value: total).show;
    return '$useShow / $totalShow';
  }

  @override
  Widget build(BuildContext context) {
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: _buildTitleRow(context),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(_buildProviderDesc()),
          const SizedBox(height: 8),
          Wrap(
            runSpacing: 6,
            spacing: 12,
            runAlignment: WrapAlignment.center,
            children: [
              CommonChip(
                avatar: const Icon(Icons.upload),
                label: appLocalizations.upload,
                onPressed: () => _handleSideLoadProvider(context),
              ),
              CommonChip(
                avatar: const Icon(Icons.visibility),
                label: appLocalizations.view,
                onPressed: () => _handleViewProviderContent(context),
              ),
              SyncChip(
                label: appLocalizations.sync,
                state: provider.isUpdating ? SyncActionState.running : _result,
                onPressed: () => _handleUpdateProvider(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
