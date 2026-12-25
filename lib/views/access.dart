import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/plugins/app.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/access_guide.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final _packageNameRegex = RegExp(r'^[a-zA-Z0-9_]+(\.[a-zA-Z0-9_]+)+$');
final _packageSplitRegex = RegExp(r'[\n,\s]+');

final _packageIconCache = <String, Uint8List?>{};
final _packageIconPending = <String, Future<Uint8List?>>{};
const _maxPackageIconCacheSize = 256;

void _cachePackageIcon(String packageName, Uint8List? bytes) {
  _packageIconCache.remove(packageName);
  while (_packageIconCache.length >= _maxPackageIconCacheSize) {
    _packageIconCache.remove(_packageIconCache.keys.first);
  }
  _packageIconCache[packageName] = bytes;
}

Future<Uint8List?> _getPackageIcon(
  String packageName, {
  bool forceRefresh = false,
}) {
  if (forceRefresh) {
    _packageIconCache.remove(packageName);
    _packageIconPending.remove(packageName);
  }
  if (_packageIconCache.containsKey(packageName)) {
    final bytes = _packageIconCache[packageName];
    _cachePackageIcon(packageName, bytes);
    return Future.value(bytes);
  }
  return _packageIconPending.putIfAbsent(packageName, () async {
    try {
      final bytes = await app.getPackageIcon(
        packageName,
        forceRefresh: forceRefresh,
      );
      _cachePackageIcon(packageName, bytes);
      return bytes;
    } finally {
      _packageIconPending.remove(packageName);
    }
  });
}

// Force refresh icon flag
final forceRefreshIconProvider = StateProvider<bool>((ref) => false);

class AccessView extends ConsumerStatefulWidget {
  const AccessView({super.key});

  @override
  ConsumerState<AccessView> createState() => _AccessViewState();
}

class _AccessViewState extends ConsumerState<AccessView>
    with WidgetsBindingObserver {
  List<String> acceptList = [];
  List<String> rejectList = [];
  late ScrollController _controller;
  Completer<void> _completer = Completer<void>();
  // T647 C2/M1: memoized timeout-wrapped load future; a hung
  // permission/package channel becomes a retryable error view.
  Future<void>? _loadFuture;
  Future<void> get _loading =>
      _loadFuture ??= _completer.future.withUiTimeout('loadPackages');
  bool _requestedPackageListPermission = false;
  bool _notifiedPackageListPermissionDenied = false;
  bool _isCheckingPermissionOrLoading = false;
  bool _packageListPermissionDenied = false;

  // Pending-reconnect baseline: the effective access-control
  // fields (switch / mode / lists — sort and filters never need
  // a reconnect) the running tunnel was built with, persisted
  // across page entries (Preferences access baseline) and
  // advanced only by a tunnel (re)start. Edits still land in
  // config instantly; while the tunnel runs with a different
  // baseline, the page says so and offers one-tap reconnect
  // instead of pretending the change is already live in the
  // VpnService builder — leaving and re-entering the page no
  // longer washes the warning away.
  AccessControl? _appliedAccessControl;
  bool _reconnecting = false;

  void _advanceBaseline() {
    final current = globalState.config.vpnProps.accessControl;
    _appliedAccessControl = current;
    preferences.setAccessBaseline(current);
  }

  Future<void> _loadBaseline() async {
    final persisted = await preferences.getAccessBaseline();
    if (!mounted || _appliedAccessControl != null) return;
    setState(() {
      // No persisted baseline yet (first run / upgrade):
      // assume the current config is what any running
      // tunnel was built with, and record it.
      _appliedAccessControl =
          persisted ?? globalState.config.vpnProps.accessControl;
    });
    if (persisted == null) {
      preferences.setAccessBaseline(_appliedAccessControl!);
    }
  }

  Future<void> _reconnectForAccessChange() async {
    if (_reconnecting) return;
    setState(() => _reconnecting = true);
    try {
      await globalState.appController.restartCore();
      if (!mounted) return;
      setState(_advanceBaseline);
    } catch (_) {
      // restartCore already surfaces the failure; the pending
      // bar stays because the baseline was not advanced.
    } finally {
      if (mounted) setState(() => _reconnecting = false);
    }
  }

  Widget _buildPendingReconnectBar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: CommonCard(
        type: CommonCardType.filled,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Icon(
                Icons.sync_problem_outlined,
                size: 20,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  appLocalizations.accessPendingReconnect,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              TextButton(
                onPressed: _reconnecting ? null : _reconnectForAccessChange,
                child: Text(appLocalizations.accessReconnectNow),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _updateInitList();
    _loadBaseline();
    _controller = ScrollController();
    WidgetsBinding.instance.addObserver(this);
    _prefetchPackages();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() {
        if (!mounted) return;
        _checkPermissionAndLoadPackages(interactive: true);
      });
    });
  }

  Future<void> _prefetchPackages() async {
    if (ref.read(packagesProvider).isNotEmpty) return;
    try {
      if (!await app.hasPackageListPermission().withUiTimeout(
        'hasPackageListPermission',
      )) {
        return;
      }
      await app.getPackages().withUiTimeout('getPackages');
    } catch (e) {
      // Background prefetch may stay silent on screen, never in logs.
      commonPrint.warn('package prefetch failed: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (!mounted) return;
    if (ref.read(packagesProvider).isNotEmpty &&
        !_packageListPermissionDenied) {
      return;
    }
    _checkPermissionAndLoadPackages(interactive: false);
  }

  // T602 (F-11): the guide entry rule (apple-fusion-spec §5,
  // same pattern as converter_hub.dart): the info icon beside
  // the App Access Control item jumps to the per-app routing
  // guide's matching section — here the section explaining
  // the QUERY_ALL_PACKAGES capability behind the app list.
  void _openGuide(AccessGuideSection section) {
    BaseNavigator.push(context, AccessGuidePage(initialSection: section));
  }

  Widget _infoButton(AccessGuideSection section) {
    return IconButton(
      icon: const Icon(Icons.info_outline, size: 20),
      tooltip: appLocalizations.accessGuideTitle,
      onPressed: () => _openGuide(section),
    );
  }

  void _completeLoadingIfNeeded() {
    if (_completer.isCompleted) return;
    _completer.complete();
  }

  Widget _buildPackageListPermissionDeniedView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.apps_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              appLocalizations.packageListPermissionDenied,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              appLocalizations.packageListPermissionRequired,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () async {
                    _requestedPackageListPermission = true;
                    await app.requestPackageListPermission();
                  },
                  icon: const Icon(Icons.settings),
                  label: Text(appLocalizations.openSettings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkPermissionAndLoadPackages({
    required bool interactive,
    bool forceReload = false,
    bool openSettingsFallback = false,
  }) async {
    if (_isCheckingPermissionOrLoading) return;
    _isCheckingPermissionOrLoading = true;
    try {
      final hasPermission = await app.hasPackageListPermission().withUiTimeout(
        'hasPackageListPermission',
      );
      if (!mounted) return;

      if (!hasPermission) {
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          if (openSettingsFallback) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          } else {
            final res = await globalState.showMessage(
              title: appLocalizations.tip,
              message: TextSpan(
                text: appLocalizations.packageListPermissionRequired,
              ),
              confirmText: appLocalizations.openSettings,
            );
            if (!mounted) return;
            if (res == true) {
              _requestedPackageListPermission = true;
              await app.requestPackageListPermission();
            } else if (!_notifiedPackageListPermissionDenied) {
              _notifiedPackageListPermissionDenied = true;
              globalState.showNotifier(
                appLocalizations.packageListPermissionDenied,
              );
            }
          }
        } else if (_requestedPackageListPermission &&
            !_notifiedPackageListPermissionDenied) {
          _notifiedPackageListPermissionDenied = true;
          globalState.showNotifier(
            appLocalizations.packageListPermissionDenied,
          );
        }
        _completeLoadingIfNeeded();
        return;
      }

      if (_packageListPermissionDenied) {
        setState(() {
          _packageListPermissionDenied = false;
        });
      }
      await globalState.appController
          .getPackages(forceRefresh: forceReload)
          .withUiTimeout('getPackages');
      if (!mounted) return;
      if (system.isAndroid && ref.read(packagesProvider).isEmpty) {
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          final res = await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(
              text: appLocalizations.packageListPermissionRequired,
            ),
            confirmText: appLocalizations.openSettings,
          );
          if (!mounted) return;
          if (res == true) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          }
        }
        _completeLoadingIfNeeded();
        return;
      }
      _completeLoadingIfNeeded();
    } catch (e) {
      _completeLoadingIfNeeded();
      if (e is PlatformException && e.code == 'PACKAGE_LIST_PERMISSION') {
        if (!mounted) return;
        if (!_packageListPermissionDenied) {
          setState(() {
            _packageListPermissionDenied = true;
          });
        }
        if (interactive) {
          if (openSettingsFallback) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
            return;
          }
          final res = await globalState.showMessage(
            title: appLocalizations.tip,
            message: TextSpan(
              text: appLocalizations.packageListPermissionRequired,
            ),
            confirmText: appLocalizations.openSettings,
          );
          if (!mounted) return;
          if (res == true) {
            _requestedPackageListPermission = true;
            await app.requestPackageListPermission();
          } else if (!_notifiedPackageListPermissionDenied) {
            _notifiedPackageListPermissionDenied = true;
            globalState.showNotifier(
              appLocalizations.packageListPermissionDenied,
            );
          }
          return;
        }
        if (_requestedPackageListPermission &&
            !_notifiedPackageListPermissionDenied) {
          _notifiedPackageListPermissionDenied = true;
          globalState.showNotifier(
            appLocalizations.packageListPermissionDenied,
          );
          return;
        }
      }
      globalState.showNotifier(failureNoticeOf(e), kind: ToastKind.error);
    } finally {
      _isCheckingPermissionOrLoading = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  void _updateInitList() {
    acceptList = globalState.config.vpnProps.accessControl.acceptList;
    rejectList = globalState.config.vpnProps.accessControl.rejectList;
  }

  Widget _buildSearchButton() {
    return IconButton(
      tooltip: appLocalizations.search,
      onPressed: () {
        showSearch(
          context: context,
          delegate: AccessControlSearchDelegate(
            acceptList: acceptList,
            rejectList: rejectList,
          ),
        ).then((_) {
          if (mounted) {
            setState(() {
              _updateInitList();
            });
          }
        });
      },
      icon: const Icon(Icons.search),
    );
  }

  Widget _buildRefreshButton() {
    return IconButton(
      tooltip: appLocalizations.refreshAppList,
      onPressed: () async {
        final res = await globalState.showMessage(
          title: appLocalizations.tip,
          message: TextSpan(text: appLocalizations.refreshAppListConfirm),
        );
        if (res != true) return;

        // Reload app list (auto-checks and requests permissions)
        await globalState.appController.safeRun(() async {
          // Clear cache, force reload
          _packageIconCache.clear();
          _packageIconPending.clear();
          // Mark as force refresh mode
          ref.read(forceRefreshIconProvider.notifier).state = true;
          await _checkPermissionAndLoadPackages(
            interactive: true,
            forceReload: true,
          );
          // Reset force refresh flag
          if (mounted) {
            ref.read(forceRefreshIconProvider.notifier).state = false;
          }
        }, needLoading: true);

        if (mounted) {
          setState(() {
            _updateInitList();
          });
        }
      },
      icon: const Icon(Icons.sync),
    );
  }

  Widget _buildSelectedAllButton({
    required bool isSelectedAll,
    required List<String> allValueList,
  }) {
    final tooltip = isSelectedAll
        ? appLocalizations.cancelSelectAll
        : appLocalizations.selectAll;
    return IconButton(
      tooltip: tooltip,
      onPressed: () {
        ref.read(vpnSettingProvider.notifier).updateState((state) {
          final isAccept =
              state.accessControl.mode == AccessControlMode.acceptSelected;
          if (isSelectedAll) {
            return switch (isAccept) {
              true => state.copyWith.accessControl(acceptList: []),
              false => state.copyWith.accessControl(rejectList: []),
            };
          } else {
            return switch (isAccept) {
              true => state.copyWith.accessControl(acceptList: allValueList),
              false => state.copyWith.accessControl(rejectList: allValueList),
            };
          }
        });
      },
      icon: isSelectedAll
          ? const Icon(Icons.deselect)
          : const Icon(Icons.select_all),
    );
  }

  Future<void> _intelligentSelected() async {
    final commonScaffoldState = context.commonScaffoldState;
    if (commonScaffoldState?.mounted != true) return;
    final chinaPackageNames = await globalState.appController
        .safeRun<List<String>>(needLoading: true, () async {
          return await app.getChinaPackageNames();
        });
    if (chinaPackageNames == null || !mounted) return;
    final china = chinaPackageNames.toSet();
    final visible = ref
        .read(packageListSelectorStateProvider)
        .list
        .map((item) => item.packageName)
        .toSet();
    List<String> withVisible(List<String> list, bool Function(String) test) => [
      ...list.where((item) => !visible.contains(item)),
      ...visible.where(test),
    ];
    ref
        .read(vpnSettingProvider.notifier)
        .updateState(
          (state) => state.copyWith.accessControl(
            acceptList: withVisible(
              state.accessControl.acceptList,
              (item) => !china.contains(item),
            ),
            rejectList: withVisible(
              state.accessControl.rejectList,
              china.contains,
            ),
          ),
        );
  }

  Widget _buildSettingButton() {
    return IconButton(
      tooltip: appLocalizations.proxiesSetting,
      onPressed: () async {
        final res = await showSheet<int>(
          context: context,
          props: SheetProps(isScrollControlled: true),
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: AccessControlPanel(),
              title: appLocalizations.proxiesSetting,
            );
          },
        );
        if (res == 1) {
          _intelligentSelected();
        }
      },
      icon: const Icon(Icons.tune),
    );
  }

  void _handleSelected(Set<String> selectedSet, Package package, bool? value) {
    final newSelectedSet = Set<String>.of(selectedSet);
    if (value == true) {
      newSelectedSet.add(package.packageName);
    } else {
      newSelectedSet.remove(package.packageName);
    }
    final valueList = newSelectedSet.toList();
    ref.read(vpnSettingProvider.notifier).updateState((state) {
      final currentManualList = state.accessControl.manualList;
      final newManualList =
          value == false && currentManualList.contains(package.packageName)
          ? currentManualList.where((e) => e != package.packageName).toList()
          : currentManualList;
      return switch (state.accessControl.mode ==
          AccessControlMode.acceptSelected) {
        true => state.copyWith.accessControl(
          acceptList: valueList,
          manualList: newManualList,
        ),
        false => state.copyWith.accessControl(
          rejectList: valueList,
          manualList: newManualList,
        ),
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    // A tunnel (re)start applies whatever config holds at that
    // moment, so it also advances the pending-reconnect baseline.
    ref.listen(runTimeProvider, (prev, next) {
      if (prev == null && next != null) {
        _advanceBaseline();
      }
    });
    final isRunning = ref.watch(
      runTimeProvider.select((state) => state != null),
    );
    final state = ref.watch(packageListSelectorStateProvider);
    final accessControl = state.accessControl;
    final accessControlMode = accessControl.mode;
    final showPendingReconnect =
        isRunning &&
        _appliedAccessControl != null &&
        !sameEffectiveAccess(_appliedAccessControl!, accessControl);
    // Selected-first ordering uses the snapshot taken on page
    // entry (acceptList / rejectList above), so ticking apps
    // never makes rows jump; leaving and re-entering refreshes
    // the pinned set. Checkbox state itself stays live.
    final packages = state.getSortList(
      accessControlMode == AccessControlMode.acceptSelected
          ? acceptList
          : rejectList,
    );
    final currentList = accessControl.currentList;
    final currentSet = currentList.toSet();
    final selectedSet = <String>{};
    for (final package in packages) {
      if (currentSet.contains(package.packageName)) {
        selectedSet.add(package.packageName);
      }
    }
    final describe = accessControlMode == AccessControlMode.acceptSelected
        ? '${appLocalizations.accessControlAllowDesc} (${appLocalizations.whitelistMode})'
        : '${appLocalizations.accessControlNotAllowDesc} (${appLocalizations.blacklistMode})';

    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Flexible(
          flex: 0,
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, top: 12),
            child: CommonCard(
              type: CommonCardType.filled,
              child: Row(
                children: [
                  Expanded(
                    child: ListItem.switchItem(
                      title: Text(appLocalizations.appAccessControl),
                      subtitle: Text(appLocalizations.appAccessControlDesc),
                      trailing: accessControl.enable
                          ? _buildRefreshButton()
                          : null,
                      delegate: SwitchDelegate(
                        value: accessControl.enable,
                        onChanged: (enable) {
                          ref
                              .read(vpnSettingProvider.notifier)
                              .updateState(
                                (state) => state.copyWith.accessControl(
                                  enable: enable,
                                ),
                              );
                        },
                      ),
                    ),
                  ),
                  _infoButton(AccessGuideSection.appList),
                ],
              ),
            ),
          ),
        ),
        if (showPendingReconnect) _buildPendingReconnectBar(),
        const SizedBox(height: 12),
        Flexible(
          child: DisabledMask(
            status: !accessControl.enable,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: CommonCard(
                    type: CommonCardType.filled,
                    child: ActivateBox(
                      active: accessControl.enable,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 4,
                          bottom: 4,
                          left: 16,
                          right: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: IntrinsicHeight(
                                child: Column(
                                  mainAxisSize: MainAxisSize.max,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              appLocalizations.selected,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                            ),
                                          ),
                                          const Flexible(
                                            child: SizedBox(width: 8),
                                          ),
                                          Flexible(
                                            child: Text(
                                              '${selectedSet.length}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Flexible(child: Text(describe)),
                                  ],
                                ),
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Flexible(child: _buildSearchButton()),
                                Flexible(
                                  child: _buildSelectedAllButton(
                                    isSelectedAll:
                                        selectedSet.length == packages.length,
                                    allValueList: packages
                                        .map((e) => e.packageName)
                                        .toList(),
                                  ),
                                ),
                                Flexible(child: _buildSettingButton()),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: FutureBuilder(
                    future: _loading,
                    builder: (_, snapshot) {
                      if (snapshot.hasError) {
                        return LoadErrorView(
                          error: snapshot.error,
                          onRetry: () {
                            setState(() {
                              _completer = Completer<void>();
                              _loadFuture = null;
                            });
                            _checkPermissionAndLoadPackages(
                              interactive: true,
                              forceReload: true,
                            );
                          },
                        );
                      }
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        );
                      }
                      if (_packageListPermissionDenied) {
                        return _buildPackageListPermissionDeniedView();
                      }
                      return packages.isEmpty
                          ? NullStatus(label: appLocalizations.noData)
                          : CommonScrollBar(
                              controller: _controller,
                              child: ListView.separated(
                                controller: _controller,
                                itemCount: packages.length,
                                padding: const EdgeInsets.only(
                                  bottom: 24,
                                  top: 4,
                                ),
                                itemBuilder: (_, index) {
                                  final package = packages[index];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: PackageListItem(
                                      key: Key(package.packageName),
                                      package: package,
                                      value: selectedSet.contains(
                                        package.packageName,
                                      ),
                                      isActive: accessControl.enable,
                                      onChanged: (value) {
                                        _handleSelected(
                                          selectedSet,
                                          package,
                                          value,
                                        );
                                      },
                                    ),
                                  );
                                },
                                separatorBuilder: (context, _) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: context.colorScheme.outlineVariant
                                        .withValues(
                                          alpha:
                                              context.colorScheme.brightness ==
                                                  Brightness.light
                                              ? 0.3
                                              : 0.2,
                                        ),
                                  ),
                                ),
                              ),
                            );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PackageListItem extends StatelessWidget {
  final Package package;
  final bool value;
  final bool isActive;
  final void Function(bool?) onChanged;

  const PackageListItem({
    super.key,
    required this.package,
    required this.value,
    required this.isActive,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ActivateBox(
      active: isActive,
      child: ListItem.checkbox(
        leading: PackageIcon(packageName: package.packageName),
        title: TooltipText(
          text: EmojiText(
            package.label,
            style: const TextStyle(overflow: TextOverflow.ellipsis),
            maxLines: 1,
          ),
        ),
        subtitle: TooltipText(
          text: Text(
            package.packageName,
            style: const TextStyle(overflow: TextOverflow.ellipsis),
            maxLines: 1,
          ),
        ),
        delegate: CheckboxDelegate(value: value, onChanged: onChanged),
      ),
    );
  }
}

class PackageIcon extends ConsumerWidget {
  final String packageName;

  const PackageIcon({super.key, required this.packageName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forceRefresh = ref.watch(forceRefreshIconProvider);
    return SizedBox(
      width: 48,
      height: 48,
      child: FutureBuilder<Uint8List?>(
        initialData: _packageIconCache[packageName],
        future: _getPackageIcon(packageName, forceRefresh: forceRefresh),
        builder: (context, snapshot) {
          final data = snapshot.data;
          if (snapshot.hasError || data == null) {
            return _buildDefaultIcon(context);
          }
          final cacheSize = (48 * MediaQuery.devicePixelRatioOf(context))
              .ceil();
          return Image.memory(
            data,
            gaplessPlayback: true,
            width: 48,
            height: 48,
            cacheWidth: cacheSize,
            cacheHeight: cacheSize,
            errorBuilder: (_, _, _) => _buildDefaultIcon(context),
          );
        },
      ),
    );
  }

  Widget _buildDefaultIcon(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.apps,
        size: 24,
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

Future<String?> showPackagePicker(BuildContext context) async {
  await context.dismissKeyboard();
  if (!context.mounted) return null;
  return showSheet<String>(
    context: context,
    props: const SheetProps(isScrollControlled: true),
    builder: (_, type) => AdaptiveSheetScaffold(
      type: type,
      title: appLocalizations.appAccessControl,
      body: const PackagePickerPanel(),
    ),
  );
}

class PackagePickerPanel extends ConsumerStatefulWidget {
  const PackagePickerPanel({super.key});

  @override
  ConsumerState<PackagePickerPanel> createState() => _PackagePickerPanelState();
}

class _PackagePickerPanelState extends ConsumerState<PackagePickerPanel> {
  bool _ready = false;
  bool _denied = false;
  String _query = '';
  final _queryController = TextEditingController();
  // Pinned selected set from panel entry: selected-first
  // ordering must not reshuffle while the panel is open.
  late final List<String> _pinnedAcceptList;
  late final List<String> _pinnedRejectList;

  @override
  void initState() {
    super.initState();
    final accessControl = globalState.config.vpnProps.accessControl;
    _pinnedAcceptList = accessControl.acceptList;
    _pinnedRejectList = accessControl.rejectList;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Object? _loadError;

  Future<void> _load() async {
    var denied = false;
    Object? error;
    try {
      if (await app.hasPackageListPermission().withUiTimeout(
        'hasPackageListPermission',
      )) {
        await globalState.appController.getPackages().withUiTimeout(
          'getPackages',
        );
      } else {
        denied = true;
      }
    } on Object catch (e) {
      // T647: timeout/failure is not 'permission denied' — show
      // the real failure with retry instead of the wrong remedy.
      commonPrint.warn('package picker load failed: $e');
      error = e;
    }
    if (mounted) _loadError = error;
    if (!mounted) return;
    setState(() {
      _denied = denied || ref.read(packagesProvider).isEmpty;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const SizedBox(
        height: 240,
        child: Center(
          child: SyncedLoading(size: 40, child: CircularProgressIndicator()),
        ),
      );
    }
    if (_loadError != null) {
      return SizedBox(
        height: 240,
        child: LoadErrorView(
          error: _loadError,
          onRetry: () {
            setState(() {
              _ready = false;
              _loadError = null;
            });
            _load();
          },
        ),
      );
    }
    if (_denied) {
      return SizedBox(
        height: 240,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Text(
                  appLocalizations.packageListPermissionRequired,
                  textAlign: TextAlign.center,
                ),
                FilledButton.tonalIcon(
                  onPressed: app.requestPackageListPermission,
                  icon: const Icon(Icons.settings),
                  label: Text(appLocalizations.openSettings),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final state = ref.watch(packageListSelectorStateProvider);
    final accessControl = state.accessControl;
    final isAccept = accessControl.mode == AccessControlMode.acceptSelected;
    final active = accessControl.enable;
    final currentList = accessControl.currentList;
    final currentSet = currentList.toSet();
    final pinnedList = isAccept ? _pinnedAcceptList : _pinnedRejectList;
    final all = state.getSortList(active ? pinnedList : const []);
    final query = _query.trim().toLowerCase();
    final packages = query.isEmpty
        ? all
        : all
              .where(
                (item) =>
                    item.label.toLowerCase().contains(query) ||
                    item.packageName.toLowerCase().contains(query),
              )
              .toList();
    final colorScheme = context.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await context.dismissKeyboard();
        if (!context.mounted) return;
        Navigator.of(context).pop();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _queryController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: appLocalizations.search,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: appLocalizations.clear,
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _queryController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          if (active)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Icon(
                    isAccept ? Icons.adjust_outlined : Icons.block_outlined,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${isAccept ? appLocalizations.whitelistMode : appLocalizations.blacklistMode} · ${appLocalizations.selected} ${currentSet.length}',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: packages.isEmpty
                ? NullStatus(label: appLocalizations.noData)
                : ListView.builder(
                    itemCount: packages.length,
                    // Full-display audit: two text lines must
                    // follow the system text scale, a fixed
                    // 72 clipped them at large scales.
                    itemExtent:
                        28 +
                        44 *
                            MediaQuery.textScalerOf(
                              context,
                            ).scale(1).clamp(1.0, 1.6),
                    padding: const EdgeInsets.only(bottom: 24),
                    itemBuilder: (context, index) {
                      final package = packages[index];
                      final inList =
                          active && currentSet.contains(package.packageName);
                      return RepaintBoundary(
                        key: Key(package.packageName),
                        child: ListItem(
                          leading: PackageIcon(
                            packageName: package.packageName,
                          ),
                          // Full-display audit: long-press
                          // reveals the full label/package,
                          // matching the checkbox list above.
                          title: TooltipText(
                            text: EmojiText(
                              package.label,
                              style: const TextStyle(
                                overflow: TextOverflow.ellipsis,
                              ),
                              maxLines: 1,
                            ),
                          ),
                          subtitle: TooltipText(
                            text: Text(
                              package.packageName,
                              style: const TextStyle(
                                overflow: TextOverflow.ellipsis,
                              ),
                              maxLines: 1,
                            ),
                          ),
                          trailing: inList
                              ? Icon(
                                  isAccept
                                      ? Icons.adjust_outlined
                                      : Icons.block_outlined,
                                  color: colorScheme.primary,
                                )
                              : null,
                          onTap: () async {
                            await context.dismissKeyboard();
                            if (!context.mounted) return;
                            Navigator.of(context).pop(package.packageName);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AccessControlSearchDelegate extends SearchDelegate {
  List<String> acceptList = [];
  List<String> rejectList = [];

  AccessControlSearchDelegate({
    required this.acceptList,
    required this.rejectList,
  });

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        tooltip: appLocalizations.clear,
        onPressed: () {
          if (query.isEmpty) {
            close(context, null);
            return;
          }
          query = '';
        },
        icon: const Icon(Icons.clear),
      ),
      const SizedBox(width: 8),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      tooltip: appLocalizations.back,
      onPressed: () {
        close(context, null);
      },
      icon: const Icon(Icons.arrow_back),
    );
  }

  void _handleSelected(
    WidgetRef ref,
    Set<String> selectedSet,
    Package package,
    bool? value,
  ) {
    final newSelectedSet = Set<String>.of(selectedSet);
    if (value == true) {
      newSelectedSet.add(package.packageName);
    } else {
      newSelectedSet.remove(package.packageName);
    }
    final valueList = newSelectedSet.toList();
    ref.read(vpnSettingProvider.notifier).updateState((state) {
      final currentManualList = state.accessControl.manualList;
      final newManualList =
          value == false && currentManualList.contains(package.packageName)
          ? currentManualList.where((e) => e != package.packageName).toList()
          : currentManualList;
      return switch (state.accessControl.mode ==
          AccessControlMode.acceptSelected) {
        true => state.copyWith.accessControl(
          acceptList: valueList,
          manualList: newManualList,
        ),
        false => state.copyWith.accessControl(
          rejectList: valueList,
          manualList: newManualList,
        ),
      };
    });
  }

  Widget _packageList() {
    final lowQuery = query.toLowerCase();
    return Consumer(
      builder: (context, ref, _) {
        final (packages, isAccessControl, currentList) = ref.watch(
          packageListSelectorStateProvider.select(
            (state) => (
              state.getSortList(
                state.accessControl.mode == AccessControlMode.acceptSelected
                    ? acceptList
                    : rejectList,
              ),
              state.accessControl.enable,
              state.accessControl.currentList,
            ),
          ),
        );

        // Search filter (inside Consumer, auto-responds to query changes)
        final queryPackages = query.isEmpty
            ? packages
            : packages
                  .where(
                    (package) =>
                        package.label.toLowerCase().contains(lowQuery) ||
                        package.packageName.contains(lowQuery),
                  )
                  .toList();

        final currentSet = currentList.toSet();
        final selectedSet = <String>{};
        for (final package in packages) {
          if (currentSet.contains(package.packageName)) {
            selectedSet.add(package.packageName);
          }
        }

        // No match (or no packages at all) must say so, not
        // render a blank search page.
        if (queryPackages.isEmpty) {
          return NullStatus(
            icon: Icons.search_off_outlined,
            label: appLocalizations.noData,
          );
        }
        return DisabledMask(
          status: !isAccessControl,
          child: ListView.builder(
            itemCount: queryPackages.length,
            itemExtent:
                28 +
                44 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
            itemBuilder: (_, index) {
              final package = queryPackages[index];
              return PackageListItem(
                key: Key(package.packageName),
                package: package,
                value: selectedSet.contains(package.packageName),
                isActive: isAccessControl,
                onChanged: (value) {
                  _handleSelected(ref, selectedSet, package, value);
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _packageList();
  }
}

class AccessControlPanel extends ConsumerStatefulWidget {
  const AccessControlPanel({super.key});

  @override
  ConsumerState createState() => _AccessControlPanelState();
}

class _AccessControlPanelState extends ConsumerState<AccessControlPanel> {
  IconData _getIconWithAccessControlMode(AccessControlMode mode) {
    return switch (mode) {
      AccessControlMode.acceptSelected => Icons.adjust_outlined,
      AccessControlMode.rejectSelected => Icons.block_outlined,
    };
  }

  String _getTextWithAccessControlMode(AccessControlMode mode) {
    return switch (mode) {
      AccessControlMode.acceptSelected => appLocalizations.whitelistMode,
      AccessControlMode.rejectSelected => appLocalizations.blacklistMode,
    };
  }

  String _getTextWithAccessSortType(AccessSortType type) {
    return switch (type) {
      AccessSortType.none => appLocalizations.defaultText,
      AccessSortType.installTime => appLocalizations.installTime,
      AccessSortType.updateTime => appLocalizations.updateTime,
    };
  }

  IconData _getIconWithProxiesSortType(AccessSortType type) {
    return switch (type) {
      AccessSortType.none => Icons.sort,
      AccessSortType.installTime => Icons.install_mobile,
      AccessSortType.updateTime => Icons.update,
    };
  }

  List<Widget> _buildModeSetting() {
    return generateSection(
      plain: true,
      isFirst: true,
      title: appLocalizations.mode,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final accessControlMode = ref.watch(
                vpnSettingProvider.select((state) => state.accessControl.mode),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in AccessControlMode.values)
                    SettingInfoCard(
                      Info(
                        label: _getTextWithAccessControlMode(item),
                        iconData: _getIconWithAccessControlMode(item),
                      ),
                      isSelected: accessControlMode == item,
                      onPressed: () {
                        ref
                            .read(vpnSettingProvider.notifier)
                            .updateState(
                              (state) =>
                                  state.copyWith.accessControl(mode: item),
                            );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSortSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.sort,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final accessSortType = ref.watch(
                vpnSettingProvider.select((state) => state.accessControl.sort),
              );
              return Wrap(
                spacing: 16,
                children: [
                  for (final item in AccessSortType.values)
                    SettingInfoCard(
                      Info(
                        label: _getTextWithAccessSortType(item),
                        iconData: _getIconWithProxiesSortType(item),
                      ),
                      isSelected: accessSortType == item,
                      onPressed: () {
                        ref
                            .read(vpnSettingProvider.notifier)
                            .updateState(
                              (state) =>
                                  state.copyWith.accessControl(sort: item),
                            );
                      },
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _buildSourceSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.source,
      items: [
        SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          child: Consumer(
            builder: (_, ref, _) {
              final (isFilterSystemApp, isFilterNonInternetApp) = ref.watch(
                vpnSettingProvider.select(
                  (state) => (
                    state.accessControl.isFilterSystemApp,
                    state.accessControl.isFilterNonInternetApp,
                  ),
                ),
              );
              return Wrap(
                spacing: 16,
                children: [
                  SettingTextCard(
                    appLocalizations.systemApp,
                    isSelected: isFilterSystemApp == false,
                    onPressed: () {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith.accessControl(
                              isFilterSystemApp: !isFilterSystemApp,
                            ),
                          );
                    },
                  ),
                  SettingTextCard(
                    appLocalizations.noNetworkApp,
                    isSelected: isFilterNonInternetApp == false,
                    onPressed: () {
                      ref
                          .read(vpnSettingProvider.notifier)
                          .updateState(
                            (state) => state.copyWith.accessControl(
                              isFilterNonInternetApp: !isFilterNonInternetApp,
                            ),
                          );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _copyToClipboard() async {
    final ok = await globalState.appController.safeRun(() async {
      final data = globalState.config.vpnProps.accessControl.toJson();
      await Clipboard.setData(ClipboardData(text: json.encode(data)));
      return true;
    });
    if (!mounted) return;
    Navigator.of(context).pop();
    if (ok == true) {
      globalState.showNotifier(
        appLocalizations.copiedToClipboard,
        kind: ToastKind.success,
      );
    }
  }

  Future<void> _pasteToClipboard() async {
    await globalState.appController.safeRun(() async {
      final data = await Clipboard.getData('text/plain');
      final text = data?.text;
      if (text == null) return;

      AccessControl newAccessControl;
      try {
        newAccessControl = AccessControl.fromJson(json.decode(text));
      } catch (_) {
        final packages = text
            .split(_packageSplitRegex)
            .map((e) => e.trim())
            .where((e) => _packageNameRegex.hasMatch(e))
            .toList();

        final currentState = ref.read(vpnSettingProvider).accessControl;
        final isAccept = currentState.mode == AccessControlMode.acceptSelected;
        final currentList = isAccept
            ? currentState.acceptList
            : currentState.rejectList;
        final newList = {...currentList, ...packages}.toList();
        final newManualList = {
          ...currentState.manualList,
          ...packages,
        }.toList();

        newAccessControl = currentState.copyWith(
          acceptList: isAccept ? newList : currentState.acceptList,
          rejectList: !isAccept ? newList : currentState.rejectList,
          manualList: newManualList,
        );
      }

      ref
          .read(vpnSettingProvider.notifier)
          .updateState(
            (state) => state.copyWith(accessControl: newAccessControl),
          );
    });
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  List<Widget> _buildActionSetting() {
    return generateSection(
      plain: true,
      title: appLocalizations.action,
      items: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            runSpacing: 16,
            spacing: 16,
            children: [
              CommonChip(
                avatar: const Icon(Icons.auto_awesome),
                label: appLocalizations.intelligentSelected,
                onPressed: () {
                  Navigator.of(context).pop(1);
                },
              ),
              CommonChip(
                avatar: const Icon(Icons.paste),
                label: appLocalizations.clipboardImport,
                onPressed: _pasteToClipboard,
              ),
              CommonChip(
                avatar: const Icon(Icons.content_copy),
                label: appLocalizations.clipboardExport,
                onPressed: _copyToClipboard,
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScrollEdgeRise(
      builder: (_, rise) => SingleChildScrollView(
        padding: EdgeInsets.only(top: 8 + rise),
        child: Padding(
          padding: EdgeInsets.only(
            bottom: 32 + MediaQuery.paddingOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ..._buildModeSetting(),
              ..._buildSortSetting(),
              ..._buildSourceSetting(),
              ..._buildActionSetting(),
            ],
          ),
        ),
      ),
    );
  }
}
