import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/state.dart';
import 'package:angelamihomo/views/icon_sets.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'proxies_guide.dart';

class ProxiesAdvancedSettings extends ConsumerWidget {
  const ProxiesAdvancedSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScrollEdgeRise(
      builder: (_, rise) => ListView(
        padding: EdgeInsets.only(top: 8 + rise, bottom: 20),
        // combined52 classification: speed-test & health
        // together, node filtering & display together.
        children: [
          ...generateSection(
            title: appLocalizations.proxiesSectionHealth,
            items: const [
              _ConcurrencyLimitItem(),
              _HealthCheckTimeoutItem(),
              _TestIntervalItem(),
              _TestToleranceItem(),
              WeakNetworkItem(),
            ],
          ),
          ...generateSection(
            title: appLocalizations.proxiesSectionNodeDisplay,
            items: const [
              _NodeExclusionWithInverseItem(),
              _DelayAnimationItem(),
              _IconConfigItem(),
            ],
          ),
        ],
      ),
    );
  }
}

class _NodeExclusionWithInverseItem extends ConsumerWidget {
  const _NodeExclusionWithInverseItem();

  String? _validateRegex(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    try {
      RegExp(value.trim());
      return null;
    } catch (e) {
      final detail = e is FormatException && e.message.isNotEmpty
          ? e.message
          : null;
      return detail != null
          ? '${appLocalizations.formatError}: $detail'
          : appLocalizations.formatError;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 通过响应式 provider 监听，对话框确认后立即重建
    final nodeExcludeFilter = ref.watch(nodeExcludeFilterProvider);

    return ListItem(
      leading: const Icon(Icons.filter_alt_outlined),
      trailing: const ProxiesGuideInfoButton(ProxiesGuideSection.nodeExclusion),
      title: Text(appLocalizations.nodeExclusion),
      subtitle: Text(appLocalizations.nodeExclusionDesc),
      onTap: () async {
        await context.dismissKeyboard();
        if (!context.mounted) return;
        await globalState.showCommonDialog(
          child: _NodeExclusionDialog(
            currentValue: nodeExcludeFilter,
            validator: _validateRegex,
          ),
        );
      },
    );
  }
}

class _NodeExclusionDialog extends ConsumerStatefulWidget {
  final String currentValue;
  final String? Function(String?)? validator;

  const _NodeExclusionDialog({required this.currentValue, this.validator});

  @override
  ConsumerState<_NodeExclusionDialog> createState() =>
      _NodeExclusionDialogState();
}

class _NodeExclusionDialogState extends ConsumerState<_NodeExclusionDialog>
    with IdleAutofocusMixin {
  final _popGuard = PopOnceGuard();
  late TextEditingController _controller;
  final _formKey = GlobalKey<FormState>();

  @override
  bool get autofocusWhenIdle => true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentValue);
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() == false) return;

    final filter = _controller.text.trim();
    ref.read(nodeExcludeFilterProvider.notifier).value = filter;
    globalState.appController.applyProfileDebounce();
    await _popGuard.popAfter(
      context,
      () => context.dismissKeyboard(),
      rootNavigator: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _popGuard.popAfter(
          context,
          () => context.dismissKeyboard(),
          rootNavigator: true,
        );
      },
      child: CommonDialog(
        title: appLocalizations.nodeExclusion,
        actions: [
          TextButton(
            onPressed: _handleSubmit,
            child: Text(appLocalizations.submit),
          ),
        ],
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                focusNode: autofocusNode,
                controller: _controller,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  labelText: appLocalizations.nodeExclusion,
                  hintText: appLocalizations.nodeExclusionPlaceholder,
                ),
                validator: widget.validator,
                onFieldSubmitted: (_) => _handleSubmit(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConcurrencyLimitItem extends ConsumerWidget {
  const _ConcurrencyLimitItem();

  static const _options = [2, 8, 16, 32, maxDelayTestConcurrency];

  String _getDisplayText(int value, BuildContext context) {
    if (value == maxDelayTestConcurrency) {
      return 'MAX';
    }
    return '$value';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final concurrencyLimit = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.concurrencyLimit),
    );

    return ListItem<int>.options(
      leading: const Icon(Icons.speed),
      trailing: const ProxiesGuideInfoButton(ProxiesGuideSection.concurrency),
      title: Text(appLocalizations.concurrencyLimit),
      subtitle: Text(appLocalizations.concurrencyLimitDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.concurrencyLimit,
        options: _options,
        value: concurrencyLimit,
        textBuilder: (value) => _getDisplayText(value, context),
        onChanged: (value) {
          if (value != null) {
            ref
                .read(proxiesStyleSettingProvider.notifier)
                .updateState(
                  (state) => state.copyWith(concurrencyLimit: value),
                );
          }
        },
      ),
    );
  }
}

class _HealthCheckTimeoutItem extends ConsumerWidget {
  const _HealthCheckTimeoutItem();

  static const _options = [1000, 2000, 3000, 5000, 8000];

  String _getDisplayText(int value) {
    return '${value ~/ 1000}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeout = ref.watch(healthCheckTimeoutProvider);

    return ListItem<int>.options(
      leading: const Icon(Icons.timer_outlined),
      trailing: const ProxiesGuideInfoButton(ProxiesGuideSection.timeout),
      title: Text(appLocalizations.healthCheckTimeout),
      subtitle: Text(appLocalizations.healthCheckTimeoutDesc),
      delegate: OptionsDelegate(
        title: appLocalizations.healthCheckTimeout,
        options: _options,
        value: timeout,
        textBuilder: _getDisplayText,
        onChanged: (value) {
          if (value != null) {
            ref
                .read(healthCheckTimeoutProvider.notifier)
                .updateState((_) => value);
            globalState.appController.applyProfileDebounce();
          }
        },
      ),
    );
  }
}

class _TestIntervalItem extends ConsumerWidget {
  const _TestIntervalItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GroupTestItem(
      icon: Icons.update,
      section: ProxiesGuideSection.interval,
      title: appLocalizations.testInterval,
      subtitle: appLocalizations.testIntervalDesc,
      value: ref.watch(testIntervalProvider),
      presets: const [60, 180, 300, 600],
      min: 1,
      max: 60,
      unit: 60,
      suffixText: appLocalizations.minutes(60),
      textBuilder: (value) =>
          '${value ~/ 60} ${appLocalizations.minutes(value ~/ 60)}',
      onChanged: (value) =>
          ref.read(testIntervalProvider.notifier).value = value,
    );
  }
}

class _TestToleranceItem extends ConsumerWidget {
  const _TestToleranceItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GroupTestItem(
      icon: Icons.compare_arrows,
      section: ProxiesGuideSection.tolerance,
      title: appLocalizations.testTolerance,
      subtitle: appLocalizations.testToleranceDesc,
      value: ref.watch(testToleranceProvider),
      // 200 is the standing generated-group default; it stays
      // one tap away and "Default" leaves groups untouched.
      presets: const [50, 100, 200, 300],
      min: 0,
      max: 1000,
      suffixText: 'ms',
      textBuilder: (value) => '${value}ms',
      onChanged: (value) =>
          ref.read(testToleranceProvider.notifier).value = value,
    );
  }
}

/// Weak-link adaptation switch with the live tier shown
/// under it: normal / weak, plus the UDP-restricted hint
/// when UDP nodes all fail while TCP nodes work. Toggling
/// re-applies the profile so the core parameters follow at
/// once; off also restores legacy switch handling.
///
/// One shared row, two homes: the proxies advanced-settings
/// sheet (beside timeout / interval / tolerance, where it
/// shipped) and the settings page's network section.
/// Combined11 dual check searched the whole interface and
/// never found the sheet-only entry — buried behind the
/// proxies overflow menu it read as logic without a UI —
/// so the settings page carries the same row explicitly.
/// Both render this widget, so switch, tier text and ⓘ
/// guide jump can never drift apart.
class WeakNetworkItem extends ConsumerWidget {
  const WeakNetworkItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(weakNetworkEnabledProvider);
    final l10n = appLocalizations;
    return ValueListenableBuilder<WeakNetworkAssessment>(
      valueListenable: WeakNetworkMonitor.instance.assessment,
      builder: (context, assessment, _) {
        final tierText = !enabled
            ? l10n.weakNetworkDesc
            : assessment.isWeak
            ? l10n.weakNetworkTierWeak
            : l10n.weakNetworkTierNormal;
        return ListItem.switchItem(
          leading: const Icon(Icons.signal_cellular_alt_outlined),
          trailing: const ProxiesGuideInfoButton(
            ProxiesGuideSection.weakNetwork,
          ),
          title: Text(l10n.weakNetwork),
          subtitle: Text(
            [
              if (enabled && assessment.score >= 0)
                '$tierText · ${assessment.score}/100'
              else
                tierText,
              if (assessment.udpRestricted && enabled)
                l10n.weakNetworkUdpRestricted,
            ].join('\n'),
          ),
          delegate: SwitchDelegate(
            value: enabled,
            onChanged: (value) {
              AppHaptics.toggle();
              ref.read(weakNetworkEnabledProvider.notifier).value = value;
              globalState.appController.applyProfileDebounce(
                silence: true,
                reason: 'weak-network-toggle',
              );
            },
          ),
        );
      },
    );
  }
}

/// One auto-group test parameter (interval / tolerance),
/// absorbed from upstream Bettbox v1.20.5's advanced
/// settings: Default (null — each group keeps its own
/// value), presets, or a custom number. Applying goes
/// through the normal profile re-apply, and the core patch
/// writes the value into every url-test / fallback /
/// load-balance group (chain-hop floors still win).
class _GroupTestItem extends StatelessWidget {
  final IconData icon;
  final ProxiesGuideSection section;
  final String title;
  final String subtitle;
  final int? value;
  final List<int> presets;
  final int min;
  final int max;
  final int unit;
  final String suffixText;
  final String Function(int value) textBuilder;
  final void Function(int? value) onChanged;

  const _GroupTestItem({
    required this.icon,
    required this.section,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.presets,
    required this.min,
    required this.max,
    this.unit = 1,
    required this.suffixText,
    required this.textBuilder,
    required this.onChanged,
  });

  static const _defaultOption = -1;
  static const _customOption = -2;

  void _apply(int? next) {
    if (next == value) return;
    AppHaptics.selection();
    onChanged(next);
    globalState.appController.applyProfileDebounce();
  }

  Future<void> _inputCustom(BuildContext context) async {
    final input = await globalState.showCommonDialog<String>(
      child: InputDialog(
        title: title,
        value: switch (value) {
          final value? => '${value ~/ unit}',
          null => '',
        },
        suffixText: suffixText,
        hintText: '$min-$max',
        keyboardType: TextInputType.number,
        validator: (text) {
          final number = int.tryParse(text?.trim() ?? '');
          if (number == null || number < min || number > max) {
            return appLocalizations.numberRangeInvalid(min, max);
          }
          return null;
        },
      ),
    );
    final number = int.tryParse(input?.trim() ?? '');
    if (number == null || !context.mounted) return;
    _apply(number * unit);
  }

  @override
  Widget build(BuildContext context) {
    final current = value;
    final selected = current == null
        ? _defaultOption
        : presets.contains(current)
        ? current
        : _customOption;
    return ListItem<int>.options(
      leading: Icon(icon),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            current == null
                ? appLocalizations.defaultText
                : textBuilder(current),
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          ProxiesGuideInfoButton(section),
        ],
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      delegate: OptionsDelegate(
        title: title,
        options: [_defaultOption, ...presets, _customOption],
        value: selected,
        textBuilder: (option) => switch (option) {
          _defaultOption => appLocalizations.defaultText,
          _customOption when current != null && selected == _customOption =>
            '${appLocalizations.custom} (${textBuilder(current)})',
          _customOption => '${appLocalizations.custom}...',
          _ => textBuilder(option),
        },
        onChanged: (option) async {
          switch (option) {
            case null:
              return;
            case _defaultOption:
              _apply(null);
            case _customOption:
              await _inputCustom(context);
            default:
              _apply(option);
          }
        },
      ),
    );
  }
}

class _DelayAnimationItem extends ConsumerWidget {
  const _DelayAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (delayAnimation, syncDelayAnimation) = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => (state.delayAnimation, state.syncDelayAnimation),
      ),
    );

    return ListItem(
      leading: const Icon(Icons.animation),
      trailing: const ProxiesGuideInfoButton(
        ProxiesGuideSection.delayAnimation,
      ),
      title: Text(appLocalizations.delayAnimation),
      subtitle: Text(appLocalizations.delayAnimationDesc),
      onTap: () async {
        final value = await globalState
            .showCommonDialog<(DelayAnimationType, bool)>(
              child: DelayAnimationPickerDialog(
                title: appLocalizations.delayAnimation,
                initialValue: delayAnimation,
                initialSync: syncDelayAnimation,
              ),
            );
        if (value == null) return;
        ref
            .read(proxiesStyleSettingProvider.notifier)
            .updateState(
              (state) => state.copyWith(
                delayAnimation: value.$1,
                syncDelayAnimation: value.$2,
              ),
            );
      },
    );
  }
}

class _IconConfigItem extends StatelessWidget {
  const _IconConfigItem();

  Future<void> _handleResetIconCache() async {
    final res = await globalState.showMessage(
      title: appLocalizations.resetIconCache,
      message: TextSpan(text: appLocalizations.resetIconCacheDesc),
    );
    if (res != true) return;
    await globalState.appController.safeRun(() async {
      await CommonTargetIcon.clearCache();
      globalState.showNotifier(appLocalizations.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const Icon(Icons.style_outlined),
      trailing: const ProxiesGuideInfoButton(ProxiesGuideSection.icon),
      title: Text(appLocalizations.iconConfiguration),
      subtitle: Text(appLocalizations.iconConfigurationDesc),
      onTap: () {
        showExtend(
          context,
          builder: (_, type) {
            return AdaptiveSheetScaffold(
              type: type,
              body: const _IconConfigView(),
              title: appLocalizations.iconConfiguration,
              actions: [
                IconButton(
                  onPressed: () => showIconSets(context),
                  tooltip: appLocalizations.iconSets,
                  icon: const Icon(Icons.collections_outlined),
                ),
                IconButton(
                  onPressed: _handleResetIconCache,
                  tooltip: appLocalizations.resetIconCache,
                  icon: const Icon(Icons.cleaning_services_outlined),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _IconConfigView extends ConsumerWidget {
  const _IconConfigView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconMap = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconMap),
    );
    return MapInputPage(
      title: appLocalizations.iconConfiguration,
      map: iconMap,
      keyLabel: appLocalizations.regExp,
      valueLabel: appLocalizations.icon,
      titleBuilder: (item) => EmojiText(item.key),
      leadingBuilder: (item) => Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: CommonTargetIcon(src: item.value, size: 42),
      ),
      // T492: the icon file stem is a path-class string — one
      // line in the list, full text on long-press.
      subtitleBuilder: (item) => TooltipText(
        text: Text(
          iconFileStem(item.value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      editor: (item) => showSheet<MapEntry<String, String>>(
        context: context,
        props: const SheetProps(expandable: false, initialFraction: 0.86),
        builder: (_, type) =>
            _IconRuleSheet(type: type, item: item, keys: iconMap.keys.toSet()),
      ),
      onChange: (value) {
        ref
            .read(proxiesStyleSettingProvider.notifier)
            .updateState((state) => state.copyWith(iconMap: value));
      },
    );
  }
}

class _IconRuleSheet extends StatefulWidget {
  final SheetType type;
  final MapEntry<String, String>? item;
  final Set<String> keys;

  const _IconRuleSheet({
    required this.type,
    required this.item,
    required this.keys,
  });

  @override
  State<_IconRuleSheet> createState() => _IconRuleSheetState();
}

class _IconRuleSheetState extends State<_IconRuleSheet>
    with IdleAutofocusMixin {
  final _popGuard = PopOnceGuard();
  late final _controller = TextEditingController(text: widget.item?.key);
  late String _icon = widget.item?.value ?? '';

  @override
  bool get autofocusWhenIdle => widget.item == null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? get _error {
    final text = _controller.text;
    if (text.isEmpty) return null;
    if (text != widget.item?.key && widget.keys.contains(text)) {
      return appLocalizations.existsTip(appLocalizations.regExp);
    }
    try {
      RegExp(text);
    } catch (_) {
      return appLocalizations.formatError;
    }
    return null;
  }

  Future<void> _handleConfirm() async {
    await _popGuard.popAfter<MapEntry<String, String>>(
      context,
      () => context.dismissKeyboard(),
      result: MapEntry(_controller.text, _icon),
    );
  }

  Future<void> _handleCancel() async {
    await _popGuard.popAfter(context, () => context.dismissKeyboard());
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final valid =
        _controller.text.isNotEmpty && error == null && _icon.isNotEmpty;
    final colorScheme = context.colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _handleCancel();
      },
      child: AdaptiveSheetScaffold(
        type: widget.type,
        title: appLocalizations.iconConfiguration,
        actions: [
          const IconSetsButton(),
          IconButton(
            tooltip: appLocalizations.confirm,
            onPressed: valid ? _handleConfirm : null,
            icon: const Icon(Icons.check),
          ),
        ],
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _icon.isEmpty
                        ? Icon(
                            Icons.image_outlined,
                            color: colorScheme.onSurfaceVariant,
                          )
                        : CommonTargetIcon(
                            key: ValueKey(_icon),
                            src: _icon,
                            size: 36,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      focusNode: autofocusNode,
                      controller: _controller,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: appLocalizations.regExp,
                        hintText: 'YouTube|Netflix',
                        errorText: error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: IconPickerBody(
                selected: _icon.isEmpty ? null : _icon,
                suggest: _controller.text,
                onSelect: (value) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  setState(() => _icon = value ?? '');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
