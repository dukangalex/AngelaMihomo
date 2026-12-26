import 'dart:async';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/geo_data.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/app.dart';
import 'package:angelamihomo/providers/config.dart';
import 'package:angelamihomo/views/proxies/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:path/path.dart' hide context;

final geoUpdatingKeysProvider = StateProvider.autoDispose<Set<String>>(
  (ref) => {},
);

@immutable
class GeoItem {
  final String label;
  final String key;
  final String fileName;

  const GeoItem({
    required this.label,
    required this.key,
    required this.fileName,
  });
}

class ResourcesView extends ConsumerStatefulWidget {
  const ResourcesView({super.key});

  @override
  ConsumerState<ResourcesView> createState() => _ResourcesViewState();
}

class _ResourcesViewState extends ConsumerState<ResourcesView> {
  bool? _showProviders;

  static const geoItems = <GeoItem>[
    GeoItem(label: 'GeoSite', fileName: geoSiteFileName, key: 'geosite'),
    GeoItem(label: 'MMDB', fileName: mmdbFileName, key: 'mmdb'),
    GeoItem(label: 'ASN', fileName: asnFileName, key: 'asn'),
    GeoItem(label: 'MRS', fileName: bundleMRSFileName, key: 'mrs'),
  ];

  Future<SyncActionState?> _handleSyncAll() async {
    final updatingKeysNotifier = ref.read(geoUpdatingKeysProvider.notifier);
    if (updatingKeysNotifier.state.isNotEmpty) return null;

    // T647 M1: "sync all" now really is all — GeoSite/MMDB/ASN,
    // the MRS signed bundle, and the city database — and the
    // summary separates changed from verified-unchanged. Before,
    // MRS was excluded while the toast claimed everything synced,
    // a cancelled city sync still read as full success, and a
    // byte-identical geo download reported "updated".
    final syncItems = geoItems
        .where((geoItem) => geoItem.key != 'mrs')
        .toList();
    updatingKeysNotifier.state = {
      ...syncItems.map((e) => e.key),
      'mrs',
      'city',
    };

    final errors = <String>[];
    var changedCount = 0;
    var verifiedCount = 0;
    void removeKey(String key) {
      if (mounted) {
        updatingKeysNotifier.update((s) => Set.of(s)..remove(key));
      }
    }

    try {
      await Future.wait([
        ...syncItems.map((geoItem) async {
          try {
            final message = await clashCore.updateGeoData(
              UpdateGeoDataParams(
                geoName: geoItem.fileName,
                geoType: geoItem.label,
              ),
            );
            switch (coreUpdateOutcomeOf(message)) {
              case CoreUpdateOutcome.changed:
              case CoreUpdateOutcome.legacySuccess:
                changedCount++;
              case CoreUpdateOutcome.unchanged:
                verifiedCount++;
              case CoreUpdateOutcome.error:
                errors.add('${geoItem.label}: $message');
            }
          } catch (e) {
            errors.add('${geoItem.label}: $e');
          } finally {
            removeKey(geoItem.key);
          }
        }),
        () async {
          try {
            final outcome = await DataIntegrityService().refreshBundleMRS();
            if (outcome == BundleRefreshOutcome.updated) {
              changedCount++;
              // New bundle generation: re-apply so seeded rule
              // sets reload from it now, not at the next switch.
              await globalState.appController.setupClashConfig();
            } else {
              verifiedCount++;
            }
          } catch (e) {
            errors.add('MRS: ${failureNoticeOf(e)}');
          } finally {
            removeKey('mrs');
          }
        }(),
      ]);
      try {
        final outcome = await globalState.appController.updateGeoData();
        switch (outcome) {
          case GeoUpdateOutcome.updated:
            changedCount++;
          case GeoUpdateOutcome.alreadyLatest:
            verifiedCount++;
          case GeoUpdateOutcome.cancelled:
            errors.add(appLocalizations.geoSyncCancelled);
          case GeoUpdateOutcome.failed:
          case GeoUpdateOutcome.verifyFailed:
            errors.add(
              '${appLocalizations.geoData}: ${appLocalizations.geoDataUpdateFailed}',
            );
        }
      } catch (e) {
        errors.add('${appLocalizations.geoData}: $e');
      } finally {
        removeKey('city');
      }
      if (errors.isEmpty) {
        if (mounted) {
          context.showNotifier(
            appLocalizations.updatePartialSummaryDetailed(
              changedCount,
              verifiedCount,
              0,
            ),
            kind: ToastKind.success,
          );
        }
      } else {
        // T614: this dialog reports geo-data / external-resource
        // sync failures — never the WebDAV syncFailed copy, which
        // sent users checking their WebDAV credentials for what was
        // actually a geo-data download failure. The title names the
        // failed operation, the per-item lines name each cause, and
        // the remedy line says what to do next.
        globalState.showMessage(
          title: appLocalizations.geoSyncFailed,
          message: TextSpan(
            text:
                '${appLocalizations.updatePartialSummaryDetailed(changedCount, verifiedCount, errors.length)}\n'
                '${errors.join('\n')}\n${appLocalizations.geoSyncFailedRemedy}',
          ),
          cancelable: false,
        );
      }
    } finally {
      if (mounted) {
        updatingKeysNotifier.state = {};
      }
    }
    return errors.isEmpty ? SyncActionState.success : SyncActionState.failure;
  }

  Future<void> _handleResetAll() async {
    final res = await globalState.showMessage(
      title: appLocalizations.reset,
      message: TextSpan(text: appLocalizations.resetTip),
    );
    if (res != true) {
      return;
    }
    ref.read(patchClashConfigProvider.notifier).updateState((state) {
      return state.copyWith(geoXUrl: defaultGeoXUrl);
    });
    // T647 M8: applied to the core by the patch listener; the
    // reset itself now says it happened instead of silence.
    if (mounted) {
      context.showNotifier(appLocalizations.success, kind: ToastKind.success);
    }
  }

  Widget _buildTitleItem(String label, bool showProviders) {
    final isCurrent = _showProviders == showProviders;
    return A11yTapTarget(
      label: label,
      selected: isCurrent,
      expandHitArea: true,
      onTap: () {
        if (isCurrent) return;
        setState(() {
          _showProviders = showProviders;
        });
      },
      child: Text(
        label,
        // Full display (2026-12-23): tab labels wrap at full
        // size instead of ellipsising.
        style: context.textTheme.titleMedium?.copyWith(
          color: isCurrent
              ? null
              : context.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: _buildTitleItem(appLocalizations.providers, true)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            '|',
            style: TextStyle(
              color: context.colorScheme.onSurfaceVariant.withValues(
                alpha: 0.5,
              ),
            ),
          ),
        ),
        Flexible(child: _buildTitleItem(appLocalizations.resources, false)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isUpdating = ref.watch(
      geoUpdatingKeysProvider.select((keys) => keys.isNotEmpty),
    );
    final hasProviders = ref.watch(
      providersProvider.select((state) => state.isNotEmpty),
    );
    final showProviders = hasProviders && (_showProviders ??= true);

    if (showProviders) {
      return CommonScaffold(
        titleWidget: _buildTitle(),
        actions: [
          SyncIconButton(
            onPressed: () async =>
                syncStateOfOutcome(await updateExternalProviders(ref, context)),
            tooltip: appLocalizations.update,
          ),
        ],
        body: const ProvidersBody(),
      );
    }

    return CommonScaffold(
      title: hasProviders ? null : appLocalizations.resources,
      titleWidget: hasProviders ? _buildTitle() : null,
      actions: hasProviders
          ? [
              CommonPopupBox(
                targetBuilder: (open) {
                  return IconButton(
                    onPressed: () {
                      open(offset: const Offset(0, 20));
                    },
                    tooltip: appLocalizations.more,
                    icon: isUpdating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: SyncedLoading(
                              size: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.more_vert),
                  );
                },
                popup: CommonPopupMenu(
                  items: [
                    PopupMenuItemData(
                      icon: Icons.sync,
                      label: appLocalizations.syncAll,
                      onPressed: isUpdating ? null : _handleSyncAll,
                    ),
                    PopupMenuItemData(
                      icon: Icons.replay,
                      label: appLocalizations.reset,
                      onPressed: _handleResetAll,
                    ),
                  ],
                ),
              ),
            ]
          : [
              IconButton(
                icon: const Icon(Icons.replay),
                onPressed: _handleResetAll,
                tooltip: appLocalizations.reset,
              ),
              SyncIconButton(
                onPressed: _handleSyncAll,
                tooltip: appLocalizations.syncAll,
              ),
            ],
      body: ScrollEdgeRise(
        builder: (context, rise) => ListView(
          padding: EdgeInsets.only(
            bottom: 16.0 + MediaQuery.paddingOf(context).bottom,
            top: 8 + rise,
          ),
          children: [
            ListHeader(
              title: appLocalizations.geoBuiltInResources,
              padding: const EdgeInsets.only(
                left: 16,
                right: 8,
                top: 4,
                bottom: 8,
              ),
              actions: [
                if (Theme.of(context).materialTapTargetSize ==
                    MaterialTapTargetSize.padded)
                  const SizedBox(height: kMinInteractiveDimension),
              ],
            ),
            ...generateSection(
              items: [
                ...geoItems.map((geoItem) => GeoDataListItem(geoItem: geoItem)),
                const CityDataListItem(),
              ],
            ),
            ...generateSection(
              items: const [
                DataAutoUpdateListItem(),
                ManagedScriptChannelListItem(),
                DataIntegrityListItem(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class GeoDataListItem extends ConsumerStatefulWidget {
  final GeoItem geoItem;

  const GeoDataListItem({super.key, required this.geoItem});

  @override
  ConsumerState<GeoDataListItem> createState() => _GeoDataListItemState();
}

class _GeoDataListItemState extends ConsumerState<GeoDataListItem> {
  GeoItem get geoItem => widget.geoItem;

  /// Transient sync-chip result morph (2026-12-12).
  SyncActionState _syncResult = SyncActionState.idle;
  Timer? _syncResultTimer;

  @override
  void dispose() {
    _syncResultTimer?.cancel();
    super.dispose();
  }

  void _showSyncResult(SyncActionState state) {
    if (!mounted) return;
    _syncResultTimer?.cancel();
    setState(() => _syncResult = state);
    _syncResultTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _syncResult = SyncActionState.idle);
    });
  }

  Future<void> _updateUrl(String url) async {
    final defaultValue = switch (geoItem.key) {
      'mmdb' => defaultGeoXUrl.mmdb,
      'asn' => defaultGeoXUrl.asn,
      'geosite' => defaultGeoXUrl.geosite,
      _ => null,
    };
    final newUrl = await globalState.showCommonDialog<String>(
      child: UpdateGeoUrlFormDialog(
        title: geoItem.label,
        url: url,
        defaultValue: defaultValue,
      ),
    );
    if (newUrl != null && newUrl != url && mounted) {
      try {
        if (!newUrl.isHttpUrl) {
          throw appLocalizations.invalidUrl;
        }
        ref.read(patchClashConfigProvider.notifier).updateState((state) {
          final geoXUrl = switch (geoItem.key) {
            'mmdb' => state.geoXUrl.copyWith(mmdb: newUrl),
            'asn' => state.geoXUrl.copyWith(asn: newUrl),
            'geosite' => state.geoXUrl.copyWith(geosite: newUrl),
            _ => state.geoXUrl,
          };
          return state.copyWith(geoXUrl: geoXUrl);
        });
        // T647 M8: the patch listener dispatches this change to
        // the core (debounced full setup); no explicit setup.
      } catch (e) {
        final parts = failureNoticePartsOf(e);
        globalState.showMessage(
          title: geoItem.label,
          message: TextSpan(text: parts.summary),
          detail: parts.detail,
          cancelable: false,
        );
      }
    }
  }

  // T647 M1/m6: memoized (not recreated in build) and a missing
  // file is an explicit 'not downloaded' state, not a throw
  // swallowed into a permanently blank subtitle.
  Future<(FileInfo?, GeoReleaseState)>? _geoInfoFuture;

  /// Size plus the data version / last-check state. The file
  /// mtime is deliberately not shown: it records when bytes
  /// were last written, so identical re-downloads look fresh
  /// and verified-unchanged checks look stale. Version +
  /// last check is the honest age signal.
  Future<(FileInfo?, GeoReleaseState)> _getGeoFileInfo(String fileName) async {
    final state = await GeoReleaseResolver().currentState();
    final homePath = await appPath.homeDirPath;
    final file = File(join(homePath, fileName));
    if (!await file.exists()) return (null, state);
    final info = FileInfo(
      size: await file.length(),
      lastModified: await file.lastModified(),
    );
    return (info, state);
  }

  Future<void> _handleUpdateGeoDataItem() async {
    final updatingKeysNotifier = ref.read(geoUpdatingKeysProvider.notifier);
    if (ref.read(geoUpdatingKeysProvider).contains(geoItem.key)) return;

    final outcome = await globalState.appController.safeRun<String>(
      () async {
        updatingKeysNotifier.update((s) => Set.of(s)..add(geoItem.key));
        try {
          final message = await clashCore.updateGeoData(
            UpdateGeoDataParams(
              geoName: geoItem.fileName,
              geoType: geoItem.label,
            ),
          );
          if (coreUpdateOutcomeOf(message) == CoreUpdateOutcome.error) {
            throw message;
          }
          return message;
        } finally {
          if (mounted) {
            updatingKeysNotifier.update((s) => Set.of(s)..remove(geoItem.key));
          }
        }
      },
      silence: false,
      needLoading: false,
    );
    // T626/T647 M1: single-item GEO sync success is visible, and
    // a byte-identical download says "already up to date", not
    // "updated".
    _showSyncResult(
      outcome != null ? SyncActionState.success : SyncActionState.failure,
    );
    if (outcome != null && mounted) {
      context.showNotifier(
        coreUpdateOutcomeOf(outcome) == CoreUpdateOutcome.unchanged
            ? appLocalizations.providerVerifiedLatest(geoItem.label)
            : appLocalizations.geoItemUpdated(geoItem.label),
        kind: ToastKind.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(geoUpdatingKeysProvider.select((s) => s.contains(geoItem.key)), (
      prev,
      next,
    ) {
      if (prev == true && next == false && mounted) {
        setState(() => _geoInfoFuture = null);
      }
    });

    final url = ref.watch(
      patchClashConfigProvider.select(
        (state) => switch (geoItem.key) {
          'mmdb' => state.geoXUrl.mmdb,
          'asn' => state.geoXUrl.asn,
          'geosite' => state.geoXUrl.geosite,
          _ => null,
        },
      ),
    );
    final isSyncing = ref.watch(
      geoUpdatingKeysProvider.select((s) => s.contains(geoItem.key)),
    );
    final isBundleMRS = geoItem.key == 'mrs';

    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(geoItem.label),
      subtitle: (url == null && !isBundleMRS)
          ? const SizedBox()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                FutureBuilder<(FileInfo?, GeoReleaseState)>(
                  future: _geoInfoFuture ??= _getGeoFileInfo(
                    geoItem.fileName,
                  ).withUiTimeout('geoFileInfo'),
                  builder: (_, snapshot) {
                    final height = globalState.measure.bodyMediumHeight;
                    if (snapshot.hasError) {
                      return LoadErrorView(
                        compact: true,
                        error: snapshot.error,
                        onRetry: () => setState(() => _geoInfoFuture = null),
                      );
                    }
                    if (snapshot.connectionState != ConnectionState.done) {
                      return SizedBox(width: height, height: height);
                    }
                    final (info, geoState) = snapshot.data!;
                    final checkedAt =
                        geoState.kernelCheckedAt ?? geoState.checkedAt;
                    // Meta line wraps fully: fixed one-line height
                    // clipped the checked-age on narrow screens.
                    return ConstrainedBox(
                      constraints: BoxConstraints(minHeight: height),
                      child: Text(
                        info == null
                            ? appLocalizations.geoDataNotDownloaded
                            : [
                                TrafficValue(value: info.size).show,
                                if (isBundleMRS)
                                  geoState.coreBundleTag
                                else
                                  projectGeoTagOf(url) ?? geoState.geoDataTag,
                                if (checkedAt != null)
                                  appLocalizations.checkedAgo(
                                    checkedAt.lastUpdateTimeDesc,
                                  ),
                              ].join('  ·  '),
                        style: context.textTheme.bodyMedium,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),
                if (isBundleMRS)
                  FutureBuilder<(FileInfo?, GeoReleaseState)>(
                    future: _geoInfoFuture,
                    builder: (_, snapshot) => Text(
                      geoDataAssetUrl(
                        snapshot.data?.$2.coreBundleTag ??
                            fallbackCoreBundleTag,
                        bundleMRSFileName,
                      ),
                      style: context.textTheme.bodyMedium,
                    ),
                  )
                else
                  Text(
                    url!,
                    // T543: a source URL is data — full ink.
                    style: context.textTheme.bodyMedium,
                  ),
                // T647 slice5-m4: a user-chosen geo source carries
                // no project signature; say so on the row.
                if (!isBundleMRS &&
                    !isProjectGeoDataUrl(url) &&
                    isCustomGeoSource(url, switch (geoItem.key) {
                      'mmdb' => defaultGeoXUrl.mmdb,
                      'asn' => defaultGeoXUrl.asn,
                      'geosite' => defaultGeoXUrl.geosite,
                      _ => null,
                    })) ...[
                  const SizedBox(height: 4),
                  Text(
                    appLocalizations.geoUnsignedCustomSource,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.error,
                    ),
                  ),
                ],
                if (!isBundleMRS) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    runSpacing: 6,
                    spacing: 12,
                    runAlignment: WrapAlignment.center,
                    children: [
                      CommonChip(
                        avatar: const Icon(Icons.edit),
                        label: appLocalizations.edit,
                        onPressed: isSyncing || url == null
                            ? null
                            : () => _updateUrl(url),
                      ),
                      SyncChip(
                        label: appLocalizations.sync,
                        state: isSyncing
                            ? SyncActionState.running
                            : _syncResult,
                        onPressed: _handleUpdateGeoDataItem,
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

/// T194: the city-level geolocation database, listed with the other
/// GEO resources at the user's direction. Unlike the core-managed
/// files above it is pulled by the app itself (see GeoDataService),
/// by default from the project's own data repository. The row
/// mirrors the sibling rows (size · age, source URL, edit and sync
/// chips): the source is editable like theirs (T201, the user's
/// call — users decide their own data source), with the project
/// repository as the default the edit dialog resets to.
class CityDataListItem extends ConsumerStatefulWidget {
  const CityDataListItem({super.key});

  @override
  ConsumerState<CityDataListItem> createState() => _CityDataListItemState();
}

class _CityDataListItemState extends ConsumerState<CityDataListItem> {
  static const _releasesUrl = 'https://github.com/$geoDataRepository/releases';

  // Lucian UX/UI Prompt #004 · MIT License — the sync action carries
  // progress, tap-to-cancel and a done state; since T293 they live
  // inside the sibling rows' CommonChip instead of a filled pill.
  ProgressDownloadPhase _syncPhase = ProgressDownloadPhase.idle;
  final ValueNotifier<double?> _syncProgress = ValueNotifier(null);
  CancelToken? _syncCancelToken;
  Timer? _doneFoldTimer;

  /// T614: the load future is memoized instead of being created in
  /// build(). _load() resolves the latest release over the network
  /// (latestDataAssetUrl → api.github.com) whenever no local copy
  /// exists yet, so recreating it on every rebuild re-issued that
  /// request on each rebuild while the page was open — one of the
  /// re-issue paths behind the release-download retry cadence.
  /// Invalidated when a sync finishes, so the row still refreshes.
  Future<(GeoDataMeta?, FileInfo?, String?, String?, DateTime?)>? _loadFuture;

  @override
  void dispose() {
    _doneFoldTimer?.cancel();
    _syncProgress.dispose();
    super.dispose();
  }

  String _repoAssetUrl(String tag) =>
      'https://github.com/$geoDataRepository/releases/download/$tag/${GeoDataService.assetName}';

  Future<(GeoDataMeta?, FileInfo?, String?, String?, DateTime?)> _load() async {
    final service = GeoDataService();
    final custom = await service.customSourceUrl();
    final meta = await service.currentMeta();
    // Before the first download the row used to show the releases
    // page URL while every sibling row shows its file URL — and the
    // same app in a downloaded state showed the file URL, which read
    // as a platform difference (T216). Resolve the address the pull
    // will actually use, the same way the pull resolves it.
    final latestUrl = meta == null && custom == null
        ? await service.latestDataAssetUrl()
        : null;
    final checkedAt = (await GeoReleaseResolver().currentState()).checkedAt;
    if (meta == null) return (null, null, custom, latestUrl, checkedAt);
    try {
      final homePath = await appPath.homeDirPath;
      final file = File(join(homePath, GeoDataService.dataFileName));
      final info = FileInfo(
        size: await file.length(),
        lastModified: await file.lastModified(),
      );
      return (meta, info, custom, latestUrl, checkedAt);
    } catch (_) {
      return (meta, null, custom, latestUrl, checkedAt);
    }
  }

  /// T201: edit the city database source, mirroring the sibling GEO
  /// rows. The dialog's reset target is the project repository's
  /// releases page; submitting it (or the URL already in effect)
  /// restores the default channel. Any other URL becomes the source
  /// and is synced from immediately, on this page.
  Future<void> _updateUrl() async {
    final service = GeoDataService();
    final custom = await service.customSourceUrl();
    final meta = await service.currentMeta();
    final current =
        custom ??
        meta?.sourceUrl ??
        (meta == null ? _releasesUrl : _repoAssetUrl(meta.tag));
    final newUrl = await globalState.showCommonDialog<String>(
      child: UpdateGeoUrlFormDialog(
        title: appLocalizations.geoData,
        url: current,
        defaultValue: _releasesUrl,
      ),
    );
    if (newUrl == null || !mounted) return;
    try {
      if (newUrl == _releasesUrl || newUrl == current) {
        if (custom != null) {
          await service.setCustomSourceUrl(null);
          if (mounted) await _handleSync();
        }
        return;
      }
      if (!newUrl.isHttpUrl) {
        throw appLocalizations.invalidUrl;
      }
      await service.setCustomSourceUrl(newUrl);
      if (mounted) await _handleSync();
    } catch (e) {
      final parts = failureNoticePartsOf(e);
      globalState.showMessage(
        title: appLocalizations.geoData,
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      );
    }
  }

  Future<void> _handleSync() async {
    final updatingKeysNotifier = ref.read(geoUpdatingKeysProvider.notifier);
    if (ref.read(geoUpdatingKeysProvider).contains('city')) return;
    updatingKeysNotifier.update((s) => Set.of(s)..add('city'));
    _doneFoldTimer?.cancel();
    final cancelToken = CancelToken();
    _syncCancelToken = cancelToken;
    _syncProgress.value = null;
    setState(() => _syncPhase = ProgressDownloadPhase.running);
    try {
      final outcome = await globalState.appController.updateGeoData(
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (total > 0) _syncProgress.value = received / total;
        },
      );
      if (!mounted) return;
      // The outcome also lands on the stacking toast, kind-coded
      // (Lucian #070): success / info / error. A cancel is silent —
      // the button simply folds back to idle.
      switch (outcome) {
        case GeoUpdateOutcome.updated:
          setState(() => _syncPhase = ProgressDownloadPhase.done);
          // T293: the done chip folds back to idle on its own, the
          // way the old progress button settled itself.
          _doneFoldTimer?.cancel();
          _doneFoldTimer = Timer(const Duration(milliseconds: 1600), () {
            if (mounted && _syncPhase == ProgressDownloadPhase.done) {
              setState(() => _syncPhase = ProgressDownloadPhase.idle);
            }
          });
          context.showNotifier(
            appLocalizations.geoDataUpdated,
            kind: ToastKind.success,
          );
        case GeoUpdateOutcome.alreadyLatest:
          setState(() => _syncPhase = ProgressDownloadPhase.idle);
          context.showNotifier(
            appLocalizations.geoDataUpToDate,
            kind: ToastKind.info,
          );
        case GeoUpdateOutcome.verifyFailed:
          setState(() => _syncPhase = ProgressDownloadPhase.idle);
          context.showNotifier(
            appLocalizations.geoDataVerifyFailed,
            kind: ToastKind.error,
          );
        case GeoUpdateOutcome.failed:
          setState(() => _syncPhase = ProgressDownloadPhase.idle);
          context.showNotifier(
            appLocalizations.geoDataUpdateFailed,
            kind: ToastKind.error,
          );
        case GeoUpdateOutcome.cancelled:
          setState(() => _syncPhase = ProgressDownloadPhase.idle);
      }
    } finally {
      _syncCancelToken = null;
      _loadFuture = null;
      if (mounted) {
        updatingKeysNotifier.update((s) => Set.of(s)..remove('city'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(geoUpdatingKeysProvider.select((s) => s.contains('city')), (
      prev,
      next,
    ) {
      if (prev == true && next == false && mounted) {
        setState(() {});
      }
    });
    final isSyncing = ref.watch(
      geoUpdatingKeysProvider.select((s) => s.contains('city')),
    );
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Text(appLocalizations.geoData),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          FutureBuilder<(GeoDataMeta?, FileInfo?, String?, String?, DateTime?)>(
            future: _loadFuture ??= _load().withUiTimeout('cityGeoLoad'),
            builder: (_, snapshot) {
              final height = globalState.measure.bodyMediumHeight;
              final data = snapshot.data;
              if (snapshot.hasError) {
                return LoadErrorView(
                  compact: true,
                  error: snapshot.error,
                  onRetry: () => setState(() => _loadFuture = null),
                );
              }
              if (snapshot.connectionState != ConnectionState.done ||
                  data == null) {
                return SizedBox(width: height, height: height);
              }
              final (meta, info, custom, latestUrl, checkedAt) = data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height),
                    child: Text(
                      meta == null
                          ? appLocalizations.geoDataNotDownloaded
                          : [
                              if (info != null)
                                TrafficValue(value: info.size).show,
                              meta.tag,
                              appLocalizations.checkedAgo(
                                (checkedAt ?? meta.downloadedAt)
                                    .lastUpdateTimeDesc,
                              ),
                            ].join('  ·  '),
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    custom ??
                        (meta == null
                            ? (latestUrl ?? _releasesUrl)
                            : _repoAssetUrl(meta.tag)),
                    // T543: a source URL is data — full ink.
                    style: context.textTheme.bodyMedium,
                  ),
                  // T647 slice5-m4: custom city-data source is
                  // hash-only, never project-signed — label it.
                  if (custom != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      appLocalizations.geoUnsignedCustomSource,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            runSpacing: 6,
            spacing: 12,
            runAlignment: WrapAlignment.center,
            children: [
              CommonChip(
                avatar: const Icon(Icons.edit),
                label: appLocalizations.edit,
                onPressed: isSyncing ? null : _updateUrl,
              ),
              // Lucian UX/UI Prompt #004 · MIT License — progress,
              // cancel and done feedback for the sync action. T293
              // (the user's call: the big filled pill clashed with
              // the sibling rows) keeps those behaviours but folds
              // them into the same CommonChip as the four GEO rows
              // above, so all five rows speak one visual language
              // and no state change moves the layout. A sync started
              // elsewhere (sync-all) shows as an indeterminate run
              // that this row cannot cancel.
              ValueListenableBuilder<double?>(
                valueListenable: _syncProgress,
                builder: (context, progress, _) {
                  final externallyDriven =
                      isSyncing && _syncPhase == ProgressDownloadPhase.idle;
                  if (_syncPhase == ProgressDownloadPhase.done) {
                    return CommonChip(
                      avatar: const SyncActionIcon(
                        state: SyncActionState.success,
                      ),
                      label: appLocalizations.geoDataUpdated,
                      onPressed: null,
                    );
                  }
                  if (_syncPhase == ProgressDownloadPhase.running ||
                      externallyDriven) {
                    final value = externallyDriven ? null : progress;
                    return CommonChip(
                      // Real download progress keeps its ring;
                      // indeterminate runs rotate the sync glyph.
                      avatar: value != null
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                value: value,
                              ),
                            )
                          : const SyncActionIcon(
                              state: SyncActionState.running,
                            ),
                      label: value != null
                          ? '${(value * 100).round().clamp(0, 100)}%'
                          : appLocalizations.sync,
                      onPressed: externallyDriven || _syncCancelToken == null
                          ? null
                          : () => _syncCancelToken?.cancel('user'),
                    );
                  }
                  return SyncChip(
                    label: appLocalizations.sync,
                    state: SyncActionState.idle,
                    onPressed: isSyncing ? null : _handleSync,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class UpdateGeoUrlFormDialog extends StatefulWidget {
  final String title;
  final String url;
  final String? defaultValue;

  const UpdateGeoUrlFormDialog({
    super.key,
    required this.title,
    required this.url,
    this.defaultValue,
  });

  @override
  State<UpdateGeoUrlFormDialog> createState() => _UpdateGeoUrlFormDialogState();
}

class _UpdateGeoUrlFormDialogState extends State<UpdateGeoUrlFormDialog> {
  late TextEditingController urlController;

  @override
  void initState() {
    super.initState();
    urlController = TextEditingController(text: widget.url);
  }

  @override
  void dispose() {
    urlController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (widget.defaultValue == null) {
      return;
    }
    Navigator.of(context).pop<String>(widget.defaultValue);
  }

  Future<void> _handleUpdate() async {
    final url = urlController.value.text;
    if (url.isEmpty) return;
    Navigator.of(context).pop<String>(url);
  }

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: widget.title,
      actions: [
        if (widget.defaultValue != null &&
            urlController.value.text != widget.defaultValue) ...[
          TextButton(
            onPressed: _handleReset,
            child: Text(appLocalizations.reset),
          ),
          const SizedBox(width: 4),
        ],
        TextButton(
          onPressed: _handleUpdate,
          child: Text(appLocalizations.submit),
        ),
      ],
      child: Wrap(
        runSpacing: 16,
        children: [
          TextField(
            maxLines: 5,
            minLines: 1,
            controller: urlController,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ],
      ),
    );
  }
}

/// chain.28 (T199): the single switch for every data-channel auto
/// update — the city database above and the managed script below,
/// plus the core-side geo update interval. Mirrors the
/// AutoCheckUpdateItem pattern from the application settings page.
class DataAutoUpdateListItem extends ConsumerWidget {
  const DataAutoUpdateListItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAutoUpdate = ref.watch(
      appSettingProvider.select((state) => state.dataAutoUpdate),
    );
    return ListItem.switchItem(
      title: Text(appLocalizations.dataAutoUpdate),
      subtitle: Text(appLocalizations.dataAutoUpdateDesc),
      delegate: SwitchDelegate(
        value: dataAutoUpdate,
        onChanged: (bool value) {
          ref
              .read(appSettingProvider.notifier)
              .updateState((state) => state.copyWith(dataAutoUpdate: value));
        },
      ),
    );
  }
}

/// chain.28 (T199/T220): the managed script's data-channel status,
/// listed with the other external resources. Shows the script
/// version actually in effect (the channel copy when it is at least
/// the bundled one, otherwise the bundled asset), when the channel
/// copy last landed, and the last check's outcome — a failure is
/// shown with its recorded reason, never hidden.
class ManagedScriptChannelListItem extends StatefulWidget {
  const ManagedScriptChannelListItem({super.key});

  @override
  State<ManagedScriptChannelListItem> createState() =>
      _ManagedScriptChannelListItemState();
}

class _ManagedScriptChannelListItemState
    extends State<ManagedScriptChannelListItem> {
  Future<
    ({
      ManagedScriptChannelStatus status,
      String? bundledVersion,
      String? effectiveVersion,
    })
  >?
  _loadFuture;

  String? _geoTag;

  Future<
    ({
      ManagedScriptChannelStatus status,
      String? bundledVersion,
      String? effectiveVersion,
    })
  >
  _load() async {
    _geoTag = await GeoReleaseResolver().currentGeoDataTag();
    final bundled = ManagedScript.bundledVersion;
    return ManagedScriptUpdateService().currentStatus(
      bundledVersion: bundled.isEmpty ? null : bundled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: const Text('managed.js'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          FutureBuilder<
            ({
              ManagedScriptChannelStatus status,
              String? bundledVersion,
              String? effectiveVersion,
            })
          >(
            future: _loadFuture ??= _load().withUiTimeout(
              'managedScriptStatus',
            ),
            builder: (_, snapshot) {
              final height = globalState.measure.bodyMediumHeight;
              final data = snapshot.data;
              if (snapshot.hasError) {
                return LoadErrorView(
                  compact: true,
                  error: snapshot.error,
                  onRetry: () => setState(() => _loadFuture = null),
                );
              }
              if (snapshot.connectionState != ConnectionState.done ||
                  data == null) {
                return SizedBox(width: height, height: height);
              }
              final status = data.status;
              final effective = data.effectiveVersion;
              final fromChannel =
                  status.channelVersion != null &&
                  effective == status.channelVersion;
              final failed =
                  status.lastOutcome == 'failed' && status.lastError != null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height),
                    child: Text(
                      [
                        if (effective != null) 'v$effective',
                        fromChannel
                            ? appLocalizations.resourceChannel
                            : appLocalizations.resourceBundled,
                        if (status.updatedAt != null)
                          status.updatedAt!.lastUpdateTimeDesc,
                      ].join('  ·  '),
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    geoDataAssetUrl(
                      _geoTag ?? fallbackGeoDataTag,
                      'managed.js',
                    ),
                    // T543: a source URL is data — full ink.
                    style: context.textTheme.bodyMedium,
                  ),
                  if (failed) ...[
                    const SizedBox(height: 4),
                    // One sentence only: lastError is the recorded
                    // raw exception text (DioException English when
                    // the core was not running) and stays in the
                    // channel meta, never on this status line.
                    Text(
                      recordedFailureSummaryOf(
                        status.lastError!,
                        fallback: appLocalizations.geoDataUpdateFailed,
                      ),
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// T228/T233: the runtime data-integrity anchors, listed with the
/// other data channels. Shows when the bundled core-bundle assets
/// and the downloaded .mrs rule files were last verified against
/// the data repository's signed manifests, and states failures
/// with their recorded reason, never hidden.
class DataIntegrityListItem extends StatefulWidget {
  const DataIntegrityListItem({super.key});

  @override
  State<DataIntegrityListItem> createState() => _DataIntegrityListItemState();
}

class _DataIntegrityListItemState extends State<DataIntegrityListItem> {
  Future<DataIntegrityStatus>? _statusFuture;

  @override
  Widget build(BuildContext context) {
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: const Text('BundleMRS.7z · zash.zip · ruleset'),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          FutureBuilder<DataIntegrityStatus>(
            future: _statusFuture ??= DataIntegrityService()
                .currentStatus()
                .withUiTimeout('dataIntegrityStatus'),
            builder: (_, snapshot) {
              final height = globalState.measure.bodyMediumHeight;
              final status = snapshot.data;
              if (snapshot.hasError) {
                return LoadErrorView(
                  compact: true,
                  error: snapshot.error,
                  onRetry: () => setState(() => _statusFuture = null),
                );
              }
              if (snapshot.connectionState != ConnectionState.done ||
                  status == null) {
                return SizedBox(width: height, height: height);
              }
              final failed =
                  status.bundleOk == false || status.rulesetError != null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: height),
                    child: Text(
                      [
                        if (status.checkedAt != null)
                          status.checkedAt!.lastUpdateTimeDesc,
                        if (status.bundleOk == true)
                          appLocalizations.bundleVerified,
                        if (status.rulesetChecked > 0 ||
                            status.rulesetRemoved > 0)
                          appLocalizations.rulesCheckedCount(
                                status.rulesetChecked,
                              ) +
                              (status.rulesetRemoved > 0
                                  ? ' · ${appLocalizations.rulesRemovedCount(status.rulesetRemoved)}'
                                  : ''),
                      ].join('  ·  '),
                      style: context.textTheme.bodyMedium,
                    ),
                  ),
                  if (failed) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${appLocalizations.geoDataUpdateFailed}: ${status.bundleError ?? status.rulesetError}',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
