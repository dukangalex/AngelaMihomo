import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/widgets/setting.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/pages/editor.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/profiles/managed_options.dart';
import 'package:angelamihomo/widgets/card.dart';
import 'package:angelamihomo/widgets/dialog.dart';
import 'package:angelamihomo/widgets/fade_box.dart';
import 'package:angelamihomo/widgets/gesture_hint.dart';
import 'package:angelamihomo/widgets/icon.dart';
import 'package:angelamihomo/widgets/input.dart';
import 'package:angelamihomo/widgets/list.dart';
import 'package:angelamihomo/widgets/load_error.dart';
import 'package:angelamihomo/widgets/null_status.dart';
import 'package:angelamihomo/widgets/pop_scope.dart';
import 'package:angelamihomo/widgets/popup.dart';
import 'package:angelamihomo/widgets/scaffold.dart';
import 'package:angelamihomo/widgets/scroll.dart';
import 'package:angelamihomo/widgets/sheet.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:angelamihomo/widgets/delay_animation_dialog.dart';
import 'package:code_forge/code_forge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:angelamihomo/widgets/a11y.dart';

const _optionIcons = {
  '极简国内外分流模式': Icons.looks_one_outlined,
  '生成地区自动选择组': Icons.auto_mode,
  '隐藏地区手动选择组': Icons.visibility_off,
  '分流组添加所有节点': Icons.playlist_add,
  '生成高低倍率组': Icons.leaderboard_outlined,
  '过滤低倍率节点': Icons.trending_down,
  '过滤高倍率节点': Icons.trending_up,
  '过滤非地区节点': Icons.public_off,
  managedQuicBlockOption: Icons.block,
  managedQuicAllowDirectOption: Icons.block,
  '优先国内DNS加速': Icons.dns_outlined,
  '优先连接IPv6节点': Icons.looks_6_outlined,
};

/// Display name for a built-in script option key.
///
/// The stored/script key itself is a Chinese string and
/// never changes (saved options, managed.js matching);
/// only the painted label localizes. Unknown (user
/// script) keys display as-is.
String scriptOptionDisplayName(String key, [AppLocalizations? l10n]) {
  final s = l10n ?? appLocalizations;
  return switch (key) {
    '手动选择' => s.scriptOptManualSelect,
    '自动选择' => s.scriptOptAutoSelect,
    '负载均衡' => s.scriptOptLoadBalance,
    '故障转移' => s.scriptOptFailover,
    '远控工具' => s.scriptOptRemoteTools,
    '学术科研' => s.scriptOptAcademic,
    '极简模式' => s.scriptOptMinimalMode,
    '生成地区自动选择组' => s.scriptOptRegionAutoGroups,
    '隐藏地区手动选择组' => s.scriptOptHideRegionManualGroups,
    '生成倍率组' => s.scriptOptMultiplierGroups,
    '生成家宽节点组' => s.scriptOptResidentialGroups,
    '分流组添加所有节点' => s.scriptOptAddAllNodes,
    '过滤低倍率节点' => s.scriptOptFilterLowMultiplier,
    '过滤高倍率节点' => s.scriptOptFilterHighMultiplier,
    '过滤非地区节点' => s.scriptOptFilterNonRegion,
    managedQuicBlockOption => s.scriptOptBlockForeignQuic,
    managedQuicAllowDirectOption => s.scriptOptAllowDirectQuic,
    '屏蔽WebRTC' => s.scriptOptBlockWebRtc,
    '强制TUN' => s.scriptOptForceTun,
    '代理IPV4优先' => s.scriptOptProxyIpv4First,
    '代理IPV6优先' => s.scriptOptProxyIpv6First,
    '极简国内外分流模式' => s.scriptOptMinimalCnGlobal,
    '生成高低倍率组' => s.scriptOptHighLowMultiplierGroups,
    '优先国内DNS加速' => s.scriptOptPreferCnDns,
    '优先连接IPv6节点' => s.scriptOptPreferIpv6Nodes,
    _ => key,
  };
}

bool _isValidIconUrl(String? url) {
  if (url == null || url.isEmpty) return false;
  final lower = url.toLowerCase();
  return lower.startsWith('http://') ||
      lower.startsWith('https://') ||
      lower.startsWith('data:image/');
}

({
  Map<String, bool> options,
  Map<String, String> icons,
  Set<String> policyGroupOptions,
})
processScriptOptions(Map<String, dynamic> data, Script script) {
  final rawOptions = data['options'];
  final rawIcons = data['icons'];

  final options = <String, bool>{};
  if (rawOptions is Map) {
    rawOptions.forEach((k, v) {
      options[k.toString()] = v is bool ? v : true;
    });
  }
  if (script.customOptions != null) {
    // Stored legacy QUIC spellings fold onto the script's
    // current keys before matching (managed_script.dart).
    migrateManagedOptions(script.customOptions!).forEach((k, v) {
      if (options.containsKey(k)) {
        options[k] = v;
      }
    });
  }

  final icons = <String, String>{};
  if (rawIcons is Map) {
    rawIcons.forEach((k, v) {
      if (v != null) {
        icons[k.toString()] = v.toString();
      }
    });
  }

  final rawPolicyGroupOptions = data['policyGroupOptions'];
  final policyGroupOptions = <String>{};
  if (rawPolicyGroupOptions is List) {
    for (final item in rawPolicyGroupOptions) {
      if (item != null) {
        policyGroupOptions.add(item.toString());
      }
    }
  }
  return (
    options: options,
    icons: icons,
    policyGroupOptions: policyGroupOptions,
  );
}

Future<void> showScriptCustomOptions(
  BuildContext context, {
  required Script script,
  Future<void> Function(Map<String, bool> options)? onSave,
}) async {
  await showExtend(
    context,
    builder: (_, type) {
      return _ScriptCustomOptionsSheet(
        type: type,
        script: script,
        onSave: onSave,
      );
    },
  );
}

Future<void> showScriptOtherOptions(
  BuildContext context, {
  required Map<String, bool> values,
  required Map<String, String> icons,
  required Future<void> Function(Map<String, bool> values) onSave,
}) async {
  await showSheet(
    context: context,
    builder: (_, type) {
      return _ScriptOtherOptionsSheet(
        type: type,
        values: values,
        icons: icons,
        onSave: onSave,
      );
    },
  );
}

class ScriptsView extends ConsumerStatefulWidget {
  const ScriptsView({super.key});

  @override
  ConsumerState<ScriptsView> createState() => _ScriptsViewState();
}

class _ScriptsViewState extends ConsumerState<ScriptsView> {
  final _managedMenuOpen = ValueNotifier(false);

  @override
  void dispose() {
    _managedMenuOpen.dispose();
    super.dispose();
  }

  Future<void> _handleDelScript(Script script) async {
    final res = await globalState.showMessage(
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.script),
      ),
    );
    if (res != true) {
      return;
    }
    // Delete by id, not label: labels are display text and an
    // unnamed/duplicate entry must still be removable (fix6
    // item 9 left an unnamed script undeletable from the GUI).
    final id = script.id;
    ref.read(scriptStateProvider.notifier).delById(id);
    final profiles = ref.read(profilesProvider.notifier);
    for (final profile in ref.read(profilesProvider)) {
      if (profile.scriptId != id) continue;
      profiles.updateProfile(profile.id, (p) => p.copyWith(scriptId: null));
    }
  }

  Future<void> _handleSyncScript(String id) async {
    await globalState.appController.safeRun(silence: false, () async {
      final changed = await ref
          .read(scriptStateProvider.notifier)
          .syncScript(id);
      globalState.showNotifier(
        changed
            ? appLocalizations.success
            : appLocalizations.providerVerifiedLatest(appLocalizations.script),
        kind: ToastKind.success,
      );
    });
  }

  Future<void> _handleCustomOptions(Script script) async {
    await showScriptCustomOptions(context, script: script);
  }

  Future<void> _handleExportFile(Script script) async {
    final res = await globalState.appController.safeRun<bool>(
      () async {
        final rawName = script.label.trim();
        final fileName = rawName.endsWith('.js') ? rawName : '$rawName.js';
        final value = await picker.saveFile(
          fileName,
          utf8.encode(await script.readContent()),
          allowedExtensions: ['js'],
        );
        if (value == null) return false;
        return true;
      },
      needLoading: true,
      title: appLocalizations.tip,
    );
    if (res == true && mounted) {
      context.showNotifier(appLocalizations.exportSuccess);
    }
  }

  void _handleShowScriptSettings() {
    showSheet(
      context: context,
      builder: (_, type) {
        return _ScriptSettingsSheet(type: type);
      },
    );
  }

  Widget _buildScriptTag({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: context.colorScheme.primary.opacity12,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: context.colorScheme.primary),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.primary,
                height: 1.1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Script?> _loadManaged() {
    final props = ref.read(managedSettingProvider);
    return globalState.appController.safeRun(
      () => ManagedScript.script(props),
      needLoading: true,
      title: appLocalizations.tip,
    );
  }

  Future<void> _handleExportManaged() async {
    final script = await _loadManaged();
    if (script == null || !mounted) return;
    await _handleExportFile(
      script.copyWith(label: appLocalizations.managedMode),
    );
  }

  Future<void> _handleViewManaged() async {
    final script = await _loadManaged();
    if (script == null || !mounted) return;
    BaseNavigator.push(
      context,
      EditorPage(
        title: appLocalizations.managedMode,
        content: script.content,
        languages: const [Language.javaScript],
        readOnly: true,
      ),
      maintainState: false,
    );
  }

  Future<bool> _handleManagedEditorSave(
    BuildContext editorContext,
    String content,
  ) async {
    final props = ref.read(managedSettingProvider);
    final res = await globalState.appController
        .safeRun<({String? syncedVersion})>(
          () async {
            final candidate = await ManagedScript.script(props, raw: content);
            await globalState.validateScript(candidate, managed: true);
            return (syncedVersion: await ManagedScript.save(content));
          },
          needLoading: true,
          silence: false,
        );
    if (res == null || !mounted) return false;
    globalState.appController.updateManagedSetting(
      (state) => state.copyWith(syncedVersion: res.syncedVersion),
    );
    if (editorContext.mounted) {
      Navigator.of(editorContext).pop();
    }
    return true;
  }

  Future<void> _handleEditManaged() async {
    final props = ref.read(managedSettingProvider);
    final data = await globalState.appController
        .safeRun<({String raw, String bundled})>(
          () async {
            final (raw, bundled) = await (
              ManagedScript.read(props),
              ManagedScript.readBundled(),
            ).wait;
            return (raw: raw, bundled: bundled);
          },
          needLoading: true,
          title: appLocalizations.tip,
        );
    if (data == null || !mounted) return;
    var savedContent = CodeForgeController.normalizeLineBreaks(data.raw);
    final bundledContent = CodeForgeController.normalizeLineBreaks(
      data.bundled,
    );
    BaseNavigator.push(
      context,
      EditorPage(
        title: appLocalizations.managedMode,
        content: savedContent,
        defaultContent: bundledContent,
        languages: const [Language.javaScript],
        onReset: (_) async {
          final res = await globalState.showMessage(
            title: appLocalizations.restoreBundled,
            message: TextSpan(text: appLocalizations.resetTip),
          );
          if (res != true || !mounted) return false;
          final restored = await globalState.appController.safeRun<bool>(
            () async {
              await ManagedScript.restore();
              return true;
            },
            silence: false,
          );
          if (restored != true || !mounted) return false;
          savedContent = bundledContent;
          if (ref.read(managedSettingProvider).syncedVersion != null) {
            globalState.appController.updateManagedSetting(
              (state) => state.copyWith(syncedVersion: null),
            );
          }
          globalState.showNotifier(appLocalizations.success);
          return true;
        },
        onSave: (editorContext, _, content) {
          _handleManagedEditorSave(editorContext, content);
        },
        onPop: (editorContext, _, content) async {
          if (content == savedContent) {
            return true;
          }
          final res = await globalState.showMessage(
            message: TextSpan(text: appLocalizations.saveChanges),
          );
          if (res == true && editorContext.mounted) {
            await _handleManagedEditorSave(editorContext, content);
          } else {
            return true;
          }
          return false;
        },
      ),
      maintainState: false,
    );
  }

  Widget _buildManagedCard({required bool inUse}) {
    return GestureHintTooltip(
      message: appLocalizations.gestureHintEdit,
      child: CommonCard(
        key: const ValueKey(managedScriptId),
        elevated: false,
        radius: 16,
        type: CommonCardType.filled,
        onPressed: () => showManagedOptions(context),
        onLongPress: _handleEditManaged,
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                height: 40,
                child: Icon(
                  Icons.auto_awesome_outlined,
                  size: 28,
                  color: context.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appLocalizations.managedMode,
                      style: context.textTheme.titleMedium,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (inUse)
                            _buildScriptTag(
                              icon: Icons.check_circle_outline,
                              label: appLocalizations.inUse,
                            ),
                          _buildScriptTag(
                            icon: Icons.inventory_2_outlined,
                            label: appLocalizations.builtInScript,
                          ),
                          _buildScriptTag(
                            icon: Icons.tune,
                            label: appLocalizations.custom,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ExpandedHitArea(
                child: CommonPopupBox(
                  targetBuilder: (open) => IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () async {
                      _managedMenuOpen.value = true;
                      await open();
                      if (!mounted) return;
                      _managedMenuOpen.value = false;
                    },
                    tooltip: appLocalizations.more,
                    icon: ValueListenableBuilder<bool>(
                      valueListenable: _managedMenuOpen,
                      builder: (_, isOpen, _) =>
                          ShortcutGridIcon(isOpen: isOpen),
                    ),
                  ),
                  popup: CommonPopupMenu(
                    items: [
                      PopupMenuItemData(
                        icon: Icons.visibility_outlined,
                        label: appLocalizations.view,
                        onPressed: _handleViewManaged,
                      ),
                      PopupMenuItemData(
                        icon: Icons.tune,
                        label: appLocalizations.custom,
                        onPressed: () => showManagedOptions(context),
                      ),
                      PopupMenuItemData(
                        icon: Icons.file_copy_outlined,
                        label: appLocalizations.exportFile,
                        onPressed: _handleExportManaged,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Consumer(
      builder: (_, ref, _) {
        final scripts = ref.watch(
          scriptStateProvider.select((state) => state.scripts),
        );
        // Managed-ness is the autonomous-routing authority
        // resolved against the global default, not the legacy
        // flag alone: a profile managed through the global
        // default or an explicit custom-on-managed choice is
        // in use here too.
        final globalRouting = ref.watch(autonomousRoutingSettingProvider);
        final managedInUse =
            ref
                .watch(currentProfileProvider)
                ?.effectiveRouting(globalRouting)
                .isManaged ??
            false;
        final inUseId = ref.watch(
          currentProfileScriptProvider.select((script) => script?.id),
        );
        return ScrollEdgeRise(
          builder: (_, rise) => CommonScrollBar(
            controller: null,
            child: ListView.separated(
              padding: const EdgeInsets.all(
                16,
              ).copyWith(top: 16 + rise, bottom: 16 + 64),
              itemCount: scripts.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildManagedCard(inUse: managedInUse);
                }
                final script = scripts[index - 1];
                final inUse = script.id == inUseId;
                final hasRemote = script.url?.isNotEmpty ?? false;
                final hasCustom = script.compatible;
                final hasTags = inUse || hasRemote || hasCustom;
                return CommonCard(
                  key: ValueKey(script.id),
                  elevated: false,
                  radius: 16,
                  type: CommonCardType.filled,
                  onPressed: () => _handleToEditor(script: script),
                  onLongPress: () => _handleDelScript(script),
                  child: Container(
                    constraints: BoxConstraints(minHeight: hasTags ? 68 : 60),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 36,
                          height: 40,
                          child: Icon(
                            Icons.terminal_outlined,
                            size: 28,
                            color: context.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EmojiText(
                                // T492: script names wrap in full.
                                script.label,
                                style: context.textTheme.titleMedium,
                              ),
                              if (hasTags)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (inUse)
                                        _buildScriptTag(
                                          icon: Icons.check_circle_outline,
                                          label: appLocalizations.inUse,
                                        ),
                                      if (hasRemote)
                                        _buildScriptTag(
                                          icon: Icons.sync,
                                          label: appLocalizations.remote,
                                        ),
                                      if (hasCustom)
                                        _buildScriptTag(
                                          icon: Icons.tune,
                                          label: appLocalizations.custom,
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        ExpandedHitArea(
                          child: IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                            onPressed: () => _handleDelScript(script),
                            tooltip: appLocalizations.delete,
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ),
                        CommonPopupBox(
                          targetBuilder: (open) {
                            return ExpandedHitArea(
                              child: IconButton(
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 40,
                                  minHeight: 40,
                                ),
                                onPressed: () {
                                  open();
                                },
                                tooltip: appLocalizations.more,
                                icon: const Icon(Icons.more_vert, size: 20),
                              ),
                            );
                          },
                          popup: CommonPopupMenu(
                            items: [
                              PopupMenuItemData(
                                icon: Icons.edit,
                                label: appLocalizations.edit,
                                onPressed: () {
                                  _handleToEditor(script: script);
                                },
                              ),
                              if (script.compatible)
                                PopupMenuItemData(
                                  icon: Icons.tune,
                                  label: appLocalizations.custom,
                                  onPressed: () {
                                    _handleCustomOptions(script);
                                  },
                                ),
                              if (script.url?.isNotEmpty ?? false)
                                PopupMenuItemData(
                                  icon: Icons.sync,
                                  label: appLocalizations.sync,
                                  onPressed: () {
                                    _handleSyncScript(script.id);
                                  },
                                ),
                              PopupMenuItemData(
                                icon: Icons.file_copy_outlined,
                                label: appLocalizations.exportFile,
                                onPressed: () {
                                  _handleExportFile(script);
                                },
                              ),
                              PopupMenuItemData(
                                icon: Icons.delete,
                                label: appLocalizations.delete,
                                onPressed: () {
                                  _handleDelScript(script);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleEditorSave(
    BuildContext _,
    String title,
    String content, {
    Script? script,
    String? url,
  }) async {
    var finalLabel = title.trim();
    if (finalLabel.isEmpty) {
      finalLabel = ref
          .read(scriptStateProvider.notifier)
          .getAvailableLabel(appLocalizations.unnamed);
    }
    final draft =
        script?.copyWith(label: finalLabel, url: url) ??
        Script.create(label: finalLabel, url: url);
    if (draft.label != script?.label) {
      final isExits = ref
          .read(scriptStateProvider.notifier)
          .isExits(draft.label);
      if (isExits) {
        globalState.showMessage(
          message: TextSpan(
            text: appLocalizations.existsTip(appLocalizations.name),
          ),
          cancelable: false,
        );
        return;
      }
    }
    final newScript = await globalState.appController.safeRun(
      needLoading: true,
      silence: false,
      () async {
        await globalState.validateScript(
          draft.copyWith(
            content: content,
            digest: content.toMd5(),
            volatile: volatileScriptPattern.hasMatch(content),
          ),
          managed: false,
        );
        return draft.writeContent(content);
      },
    );
    if (newScript == null || !mounted) return;
    ref.read(scriptStateProvider.notifier).setScript(newScript);
    Navigator.of(context).pop();
  }

  Future<bool> _handleEditorPop(
    BuildContext _,
    String title,
    String content,
    String raw, {
    Script? script,
  }) async {
    if (content == raw) {
      return true;
    }
    final res = await globalState.showMessage(
      message: TextSpan(text: appLocalizations.saveChanges),
    );
    if (res == true && mounted) {
      _handleEditorSave(
        context,
        title,
        content,
        script: script,
        url: script?.url,
      );
    } else {
      return true;
    }
    return false;
  }

  Future<void> _handleToEditor({
    Script? script,
    String? initialContent,
    String? url,
    bool delayedFocus = false,
  }) async {
    final title = script?.label ?? '';
    final raw = initialContent ?? await script?.readContent() ?? scriptTemplate;
    if (!mounted) return;
    String? importedUrl = url ?? script?.url;
    BaseNavigator.push(
      context,
      EditorPage(
        titleEditable: true,
        title: title,
        supportRemoteDownload: true,
        delayedFocus: delayedFocus,
        onUrlImport: (downloadedUrl) {
          importedUrl = downloadedUrl;
        },
        onSave: (context, title, content) {
          final scriptToSave = script != null
              ? script.copyWith(url: importedUrl)
              : null;
          _handleEditorSave(
            context,
            title,
            content,
            script: scriptToSave,
            url: importedUrl,
          );
        },
        onPop: (context, title, content) {
          return _handleEditorPop(context, title, content, raw, script: script);
        },
        languages: const [Language.javaScript],
        content: raw,
      ),
    );
  }

  Future<void> _handleImport() async {
    final option = await globalState.showAdaptiveSheet<ImportOption>(
      child: const _ScriptImportOptionsDialog(),
    );
    if (option == null) {
      return;
    }

    switch (option) {
      case ImportOption.code:
        _handleToEditor(delayedFocus: true);
      case ImportOption.url:
        await _handleUrlImport();
      case ImportOption.file:
        await _handleFileImport();
    }
  }

  Future<void> _handleUrlImport() async {
    final url = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.importUrl,
        value: '',
        labelText: appLocalizations.url,
        delayedFocus: true,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(appLocalizations.value);
          }
          if (!value.isUrl) {
            return appLocalizations.urlTip(appLocalizations.value);
          }
          return null;
        },
      ),
    );
    if (url == null || url.isEmpty) {
      return;
    }

    try {
      final res = await request.getTextResponseForUrl(url);
      if (mounted) {
        _handleToEditor(initialContent: res.data, url: url);
      }
    } catch (e) {
      final parts = profileImportFailurePartsOf(e);
      globalState.showMessage(
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      );
    }
  }

  Future<void> _handleFileImport() async {
    final file = await picker.pickerFile();
    if (file == null) {
      return;
    }
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      // T647: an empty script file used to return silently,
      // indistinguishable from cancelling the picker.
      globalState.showNotifier(
        appLocalizations.scriptFileEmpty,
        kind: ToastKind.error,
      );
      return;
    }
    final String content;
    try {
      content = utf8.decode(bytes);
    } catch (e) {
      final parts = profileImportFailurePartsOf(e);
      globalState.showMessage(
        message: TextSpan(text: parts.summary),
        detail: parts.detail,
        cancelable: false,
      );
      return;
    }
    if (content.trim().isEmpty) {
      globalState.showNotifier(
        appLocalizations.scriptFileEmpty,
        kind: ToastKind.error,
      );
      return;
    }
    if (mounted) {
      _handleToEditor(initialContent: content);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: appLocalizations.import,
        onPressed: () {
          _handleImport();
        },
        child: Icon(Icons.add),
      ),
      actions: [
        IconButton(
          onPressed: _handleShowScriptSettings,
          tooltip: appLocalizations.settings,
          icon: Icon(Icons.settings),
        ),
      ],
      body: _buildContent(),
      title: appLocalizations.script,
    );
  }
}

const _noScript = '.none';

class _ScriptSettingsSheet extends ConsumerWidget {
  final SheetType type;

  const _ScriptSettingsSheet({required this.type});

  String _valueOf(
    Profile profile,
    ScriptProps props,
    AutonomousRouting global,
  ) {
    // T406: bundles choose a custom script like any other
    // profile; their managed routing is baked in. Every other
    // profile shows the managed script exactly when the
    // autonomous-routing authority (explicit choice, legacy
    // binding or global default) makes it managed — the same
    // verdict the runtime uses.
    if (profile.bundle == null && profile.effectiveRouting(global).isManaged) {
      return managedScriptId;
    }
    return props.findScript(profile.scriptId)?.id ?? _noScript;
  }

  String _labelOf(String value, ScriptProps props) => switch (value) {
    _noScript => appLocalizations.none,
    managedScriptId => appLocalizations.managedMode,
    _ => props.findScript(value)?.label ?? value,
  };

  void _handleChanged(WidgetRef ref, Profile profile, String? value) {
    if (value == null) return;
    final global = ref.read(autonomousRoutingSettingProvider);
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          profile.id,
          (p) => profileWithScriptChoice(
            p,
            value == _noScript ? null : value,
            global: global,
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    final props = ref.watch(scriptStateProvider);
    final globalRouting = ref.watch(autonomousRoutingSettingProvider);
    final options = [
      managedScriptId,
      for (final script in props.scripts) script.id,
      _noScript,
    ];
    return AdaptiveSheetScaffold(
      type: type,
      body: profiles.isEmpty
          ? NullStatus(label: appLocalizations.nullProfileDesc)
          : Column(
              children: [
                // Permission statement (Alma mechanism
                // 3, combined31): what an assigned
                // script can and cannot do, stated
                // where the assignment happens — the
                // sandbox facts (config in/out only,
                // no network/file globals) in plain
                // words, with the default-off truth.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    appLocalizations.scriptPermissionDesc,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ),
                Expanded(
                  child: ScrollEdgeRise(
                    builder: (_, rise) => ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        12,
                        16 + rise,
                        12,
                        16 + MediaQuery.paddingOf(context).bottom,
                      ),
                      itemCount: profiles.length,
                      itemBuilder: (_, index) {
                        final profile = profiles[index];
                        final label = profile.label ?? profile.id;
                        final value = _valueOf(profile, props, globalRouting);
                        // Subtitle wraps whole (combined31
                        // a11y): no line cap that could clip
                        // a long translated option name.
                        final subtitle = Text(_labelOf(value, props));
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: CommonCard(
                            elevated: false,
                            type: CommonCardType.filled,
                            child: profile.bundle != null
                                ? ListItem(
                                    title: EmojiText(label),
                                    subtitle: subtitle,
                                  )
                                : ListItem<String>.options(
                                    title: EmojiText(label),
                                    subtitle: subtitle,
                                    trailing: const Icon(Icons.expand_more),
                                    delegate: OptionsDelegate(
                                      title: label,
                                      options: options,
                                      value: value,
                                      textBuilder: (value) =>
                                          _labelOf(value, props),
                                      onChanged: (value) =>
                                          _handleChanged(ref, profile, value),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
      title: appLocalizations.useGlobalScriptOverride,
    );
  }
}

class _ScriptImportOptionsDialog extends StatelessWidget {
  const _ScriptImportOptionsDialog();

  @override
  Widget build(BuildContext context) {
    return CommonDialog(
      title: appLocalizations.import,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Wrap(
        children: [
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.code);
            },
            leading: const Icon(Icons.code),
            title: Text(appLocalizations.importFromCode),
          ),
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.url);
            },
            leading: const Icon(Icons.link),
            title: Text(appLocalizations.importUrl),
          ),
          ListItem(
            onTap: () {
              Navigator.of(context).pop(ImportOption.file);
            },
            leading: const Icon(Icons.file_open),
            title: Text(appLocalizations.importFile),
          ),
        ],
      ),
    );
  }
}

class _ScriptCustomOptionsSheet extends ConsumerStatefulWidget {
  final SheetType type;
  final Script script;
  final Future<void> Function(Map<String, bool> options)? onSave;

  const _ScriptCustomOptionsSheet({
    required this.type,
    required this.script,
    this.onSave,
  });

  @override
  ConsumerState<_ScriptCustomOptionsSheet> createState() =>
      __ScriptCustomOptionsSheetState();
}

class __ScriptCustomOptionsSheetState
    extends ConsumerState<_ScriptCustomOptionsSheet> {
  Map<String, bool> _options = {};
  Map<String, String> _icons = {};
  Set<String> _policyGroupOptions = {};
  bool _isLoading = true;
  Object? _loadError;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final cached = JavaScriptRuntimeManager.getCachedOptions(widget.script);
    if (cached != null) {
      _applyData(cached);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  void _applyData(Map<String, dynamic> data) {
    final (:options, :icons, :policyGroupOptions) = processScriptOptions(
      data,
      widget.script,
    );
    _options = options;
    _icons = icons;
    _policyGroupOptions = policyGroupOptions;
    _isLoading = false;
  }

  Future<void> _load() async {
    if (!mounted) return;
    // T647 C2: timeout + in-place error/retry; the sheet no
    // longer spins forever or vanishes after a failure dialog.
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final data = await JavaScriptRuntimeManager.extractScriptOptions(
        widget.script,
      );
      if (!mounted) return;
      setState(() => _applyData(data));
    } on Object catch (e) {
      commonPrint.error('script options load failed: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = e;
        });
      }
    }
  }

  bool get _hasUnsavedChanges => _dirty;

  Future<void> _handleSave({bool popSheet = true}) async {
    if (_isSaving) return;
    final onSave = widget.onSave;
    if (onSave == null) {
      final scripts = ref.read(scriptStateProvider).scripts;
      final index = scripts.indexWhere((item) => item.id == widget.script.id);
      if (index == -1) {
        _dirty = false;
        if (mounted) setState(() {});
        return;
      }
      final updatedScript = scripts[index].copyWith(
        customOptions: Map<String, bool>.from(_options),
      );
      ref.read(scriptStateProvider.notifier).setScript(updatedScript);
    }
    if (mounted) setState(() => _isSaving = true);
    var applied = false;
    try {
      // T647 M11: no artificial minimum loading — the spinner
      // lasts exactly as long as the apply. A failed apply
      // keeps the sheet open with the edits still dirty
      // instead of closing as if saved.
      if (onSave != null) {
        await onSave(Map<String, bool>.from(_options));
      } else if (ref.read(currentProfileScriptProvider)?.id ==
          widget.script.id) {
        await globalState.appController.applyProfile(silence: true);
      }
      applied = true;
      _dirty = false;
    } on Object catch (_) {
      _dirty = true;
    } finally {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        setState(() => _isSaving = false);
        if (applied && popSheet) {
          Navigator.of(context).pop();
        }
      }
    }
  }

  Future<void> _handleSaveOtherOptions(Map<String, bool> values) async {
    setState(() {
      _options.addAll(values);
      _dirty = true;
    });
    await _handleSave(popSheet: false);
  }

  Future<void> _handleOpenOtherOptions(List<String> keys) async {
    await showScriptOtherOptions(
      context,
      values: {for (final key in keys) key: _options[key] ?? true},
      icons: _icons,
      onSave: _handleSaveOtherOptions,
    );
  }

  void _onOptionChanged(String key, bool value) {
    setState(() {
      _options[key] = value;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_hasUnsavedChanges) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  ({List<String> groups, List<String> others, bool split}) _splitOptions() {
    final groups = <String>[];
    final others = <String>[];
    for (final key in _options.keys) {
      if (_policyGroupOptions.contains(key)) {
        groups.add(key);
      } else {
        others.add(key);
      }
    }
    return (
      groups: groups,
      others: others,
      split: groups.isNotEmpty && others.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    final (:groups, :others, :split) = _splitOptions();
    final displayKeys = split ? groups : keys;
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.customScriptOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const Icon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: FadeBox(
                  alignment: Alignment.center,
                  child: _loadError != null
                      ? LoadErrorView(error: _loadError, onRetry: _load)
                      : _isLoading
                      ? const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : keys.isEmpty
                      ? NullStatus(label: appLocalizations.noStatusAvailable)
                      : RepaintBoundary(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                            itemCount: displayKeys.length + (split ? 1 : 0),
                            itemBuilder: (_, index) {
                              if (split && index == displayKeys.length) {
                                return RepaintBoundary(
                                  child: _ScriptNavTile(
                                    label: appLocalizations.scriptOtherOptions,
                                    assetIcon: 'assets/images/settings.svg',
                                    onTap: () {
                                      _handleOpenOtherOptions(others);
                                    },
                                  ),
                                );
                              }
                              final key = displayKeys[index];
                              return RepaintBoundary(
                                child: _ScriptOptionTile(
                                  label: key,
                                  value: _options[key] ?? true,
                                  iconUrl: _icons[key],
                                  onChanged: (v) {
                                    _onOptionChanged(key, v);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptOtherOptionsSheet extends StatefulWidget {
  final SheetType type;
  final Map<String, bool> values;
  final Map<String, String> icons;
  final Future<void> Function(Map<String, bool> values) onSave;

  const _ScriptOtherOptionsSheet({
    required this.type,
    required this.values,
    required this.icons,
    required this.onSave,
  });

  @override
  State<_ScriptOtherOptionsSheet> createState() =>
      _ScriptOtherOptionsSheetState();
}

class _ScriptOtherOptionsSheetState extends State<_ScriptOtherOptionsSheet> {
  late Map<String, bool> _options;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _options = Map<String, bool>.from(widget.values);
  }

  Future<void> _handleSave() async {
    if (_isSaving || !_dirty) return;
    setState(() => _isSaving = true);
    try {
      await widget.onSave(Map<String, bool>.from(_options));
      _dirty = false;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
        Navigator.of(context).pop();
      }
    }
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_dirty) return true;
    return showSaveChangesDialog(onSave: _handleSave);
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.scriptOtherOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const Icon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: keys.isEmpty
                    ? NullStatus(label: appLocalizations.noStatusAvailable)
                    : RepaintBoundary(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 16,
                          ),
                          itemCount: keys.length,
                          itemBuilder: (_, index) {
                            final key = keys[index];
                            return RepaintBoundary(
                              child: _ScriptOptionTile(
                                label: key,
                                value: _options[key] ?? true,
                                iconUrl: widget.icons[key],
                                onChanged: (v) {
                                  setState(() {
                                    _options[key] = v;
                                    _dirty = true;
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScriptOptionTile extends StatelessWidget {
  final String label;
  final bool value;
  final String? iconUrl;
  final ValueChanged<bool> onChanged;

  const _ScriptOptionTile({
    required this.label,
    required this.value,
    required this.onChanged,
    this.iconUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 16),
          leading: _isValidIconUrl(iconUrl)
              ? CommonTargetIcon(src: iconUrl!, size: 24)
              : Icon(_optionIcons[label] ?? Icons.alt_route),
          title: EmojiText(scriptOptionDisplayName(label)),
          trailing: CommonSwitch(value: value, onChanged: onChanged),
        ),
      ),
    );
  }
}

class _ScriptNavTile extends StatelessWidget {
  final String label;
  final String assetIcon;
  final VoidCallback onTap;

  const _ScriptNavTile({
    required this.label,
    required this.assetIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: CommonCard(
        type: CommonCardType.filled,
        child: ListTile(
          contentPadding: const EdgeInsets.only(left: 16, right: 16),
          leading: SvgPicture.asset(
            assetIcon,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              context.colorScheme.onSurfaceVariant,
              BlendMode.srcIn,
            ),
          ),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}

Future<bool> showSaveChangesDialog({
  required Future<void> Function() onSave,
}) async {
  final res = await globalState.showCommonDialog<bool>(
    child: CommonDialog(
      title: appLocalizations.saveChanges,
      actions: [
        TextButton(
          onPressed: () => globalState.navigatorKey.currentState?.pop(false),
          child: Text(appLocalizations.cancel),
        ),
        FilledButton(
          onPressed: () => globalState.navigatorKey.currentState?.pop(true),
          child: Text(appLocalizations.save),
        ),
      ],
    ),
  );
  if (res == true) {
    await onSave();
    return false;
  }
  return res == false;
}

Future<void> showGroupSwitchOptions(
  BuildContext context, {
  required String profileId,
}) async {
  await showExtend(
    context,
    builder: (_, type) {
      return _GroupSwitchOptionsSheet(type: type, profileId: profileId);
    },
  );
}

class _GroupSwitchOptionsSheet extends ConsumerStatefulWidget {
  final SheetType type;
  final String profileId;

  const _GroupSwitchOptionsSheet({required this.type, required this.profileId});

  @override
  ConsumerState<_GroupSwitchOptionsSheet> createState() =>
      _GroupSwitchOptionsSheetState();
}

class _GroupSwitchOptionsSheetState
    extends ConsumerState<_GroupSwitchOptionsSheet> {
  late final Mode _mode;
  List<String> _groupNames = [];
  String? _matchTarget;
  Map<String, bool> _options = {};
  Map<String, bool> _originalOptions = {};
  Set<String> _lockedGroups = {};
  bool _isLoading = true;
  Object? _loadError;
  bool _dirty = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _mode = ref.read(patchClashConfigProvider).mode;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(_load);
    });
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final Map<String, dynamic> rawConfig;
    try {
      rawConfig = await globalState
          .getProfileSnippet(widget.profileId)
          .withUiTimeout('getProfileSnippet');
    } on Object catch (e) {
      commonPrint.error('group options load failed: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _loadError = e;
        });
      }
      return;
    }
    if (!mounted) return;
    final rules = rawConfig['rules'] as List? ?? [];
    final proxyGroups = rawConfig['proxy-groups'] as List? ?? [];
    String? matchTarget;
    for (final rule in rules) {
      if (rule is! String) continue;
      final parsed = ParsedRule.parseString(rule);
      final target = parsed.ruleTarget;
      if (parsed.ruleAction == RuleAction.MATCH &&
          target != null &&
          target.isNotEmpty) {
        matchTarget = target;
        break;
      }
    }
    final groupSwitches = ref.read(currentProfileProvider)?.groupSwitches ?? {};
    final isGlobalMode = _mode == Mode.global;
    setState(() {
      _groupNames = [
        for (final g in proxyGroups)
          if (g is Map && g['name'] is String) g['name'] as String,
      ];
      _matchTarget = matchTarget;
      _options = {
        for (final name in _groupNames)
          if (isGlobalMode || name != 'GLOBAL')
            name: groupSwitches[name] ?? true,
      };
      _originalOptions = Map<String, bool>.from(_options);
      _lockedGroups = _computeLockedGroups();
      _isLoading = false;
    });
  }

  Set<String> _computeLockedGroups() {
    final locked = <String>{};
    final firstNonGlobal = _options.keys.firstWhere(
      (k) => k != 'GLOBAL',
      orElse: () => '',
    );
    if (firstNonGlobal.isNotEmpty) {
      locked.add(firstNonGlobal);
    }
    if (_mode == Mode.global && _options.containsKey('GLOBAL')) {
      locked.add('GLOBAL');
    }
    final matchTarget = _matchTarget;
    if (matchTarget != null && matchTarget.isNotEmpty) {
      locked.add(matchTarget);
    }
    return locked;
  }

  bool get _hasUnsavedChanges => _dirty;

  void _onOptionChanged(String key, bool value) {
    setState(() {
      _options[key] = value;
      _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return false;
    if (!_hasUnsavedChanges) return true;
    final res = await globalState.showCommonDialog<bool>(
      child: CommonDialog(
        title: appLocalizations.saveChanges,
        actions: [
          TextButton(
            onPressed: () => globalState.navigatorKey.currentState?.pop(false),
            child: Text(appLocalizations.cancel),
          ),
          FilledButton(
            onPressed: () => globalState.navigatorKey.currentState?.pop(true),
            child: Text(appLocalizations.save),
          ),
        ],
      ),
    );
    if (res == true) {
      await _handleSave();
      return false;
    }
    return res == false;
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    if (widget.profileId != ref.read(currentProfileIdProvider)) {
      _dirty = false;
      if (mounted) setState(() {});
      return;
    }

    if (mounted) setState(() => _isSaving = true);

    try {
      final validOptions = {
        for (final name in _groupNames) name: _options[name] ?? true,
      };

      ref
          .read(profilesProvider.notifier)
          .updateProfile(
            widget.profileId,
            (state) => state.copyWith(groupSwitches: validOptions),
          );

      final patchConfig = ref.read(patchClashConfigProvider);
      final message = await globalState.validatePatchedConfig(
        patchConfig: patchConfig,
      );

      if (message.isNotEmpty) {
        ref
            .read(profilesProvider.notifier)
            .updateProfile(
              widget.profileId,
              (state) => state.copyWith(groupSwitches: _originalOptions),
            );
        if (mounted) {
          await globalState.showMessage(
            message: TextSpan(
              text: '${appLocalizations.profileParseErrorDesc}: $message',
            ),
            cancelable: false,
          );
          setState(() => _isSaving = false);
        }
        return;
      }

      await globalState.appController.applyProfile(silence: true);

      _dirty = false;
      _originalOptions = Map<String, bool>.from(validOptions);
      if (mounted) {
        setState(() => _isSaving = false);
        Navigator.of(context).pop();
      }
    } on Object catch (_) {
      // T647 M11: apply failed (already notified) — restore the
      // original switches and keep the sheet open.
      ref
          .read(profilesProvider.notifier)
          .updateProfile(
            widget.profileId,
            (state) => state.copyWith(groupSwitches: _originalOptions),
          );
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keys = _options.keys.toList();
    return CommonPopScope(
      onPop: _confirmDiscard,
      child: AbsorbPointer(
        absorbing: _isSaving,
        child: AdaptiveSheetScaffold(
          type: widget.type,
          title: appLocalizations.customScriptOptions,
          actions: [
            IconButton(
              onPressed: (_dirty && !_isSaving) ? _handleSave : null,
              icon: const Icon(Icons.save),
              tooltip: appLocalizations.save,
            ),
          ],
          body: Column(
            children: [
              if (_isSaving)
                LinearProgressIndicator(
                  minHeight: 2,
                  color: context.colorScheme.primary,
                ),
              Expanded(
                child: FadeBox(
                  alignment: Alignment.center,
                  child: _loadError != null
                      ? LoadErrorView(error: _loadError, onRetry: _load)
                      : _isLoading
                      ? const Center(
                          child: SyncedLoading(
                            size: 40,
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : keys.isEmpty
                      ? NullStatus(label: appLocalizations.noStatusAvailable)
                      : RepaintBoundary(
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                            itemCount: keys.length,
                            itemBuilder: (_, index) {
                              final key = keys[index];
                              final val = _options[key] ?? true;
                              final locked = _lockedGroups.contains(key);
                              return RepaintBoundary(
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: CommonCard(
                                    type: CommonCardType.filled,
                                    child: ListTile(
                                      contentPadding: const EdgeInsets.only(
                                        left: 16,
                                        right: 16,
                                      ),
                                      leading: const Icon(Icons.alt_route),
                                      title: EmojiText(key),
                                      trailing: CommonSwitch(
                                        value: val,
                                        onChanged: locked
                                            ? null
                                            : (v) {
                                                _onOptionChanged(key, v);
                                              },
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
