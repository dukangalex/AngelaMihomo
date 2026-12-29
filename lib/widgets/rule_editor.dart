import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:material_ui/material_ui.dart';

import 'scaffold.dart' show commonAppBar;
import 'sliding_segmented.dart';
import 'text.dart';
import 'a11y.dart';

/// Shared rule editor (Bettbox form, user video 2026-12-23;
/// one-page sheet, user screenshots 2026-12-24): category
/// segmented row 域名/IP/进程/其他， compact subtype chips,
/// a plain description of the selected type, the content
/// field, a target field opening a full-screen
/// single-select list, the 源 IP / 不解析 IP flags and the
/// confirm action — all visible on one page, no scrolling
/// at phone size. Used by both the connection-detail entry
/// and the override page so the two never drift. Only the
/// form is borrowed — colours and logic stay 星辰大海/existing.
class RuleEditorController extends ChangeNotifier {
  RuleAction _action;
  final RuleContentStore contents;
  String target;
  String ruleProvider;
  String subRule;
  bool noResolve;
  bool src;
  String? errorText;

  RuleEditorController({
    required RuleAction action,
    Map<RuleAction, String>? initialContents,
    required this.target,
    this.ruleProvider = '',
    this.subRule = '',
    this.noResolve = false,
    this.src = false,
  }) : _action = action,
       contents = RuleContentStore(initialContents);

  RuleAction get action => _action;

  String get content => contents.of(_action);

  /// Switching type keeps every type's own text: the old
  /// type's text is stored, the new type shows only its own
  /// (prefilled or previously typed), never a carry-over.
  void setAction(RuleAction next) {
    if (next == _action) return;
    _action = next;
    errorText = null;
    notifyListeners();
  }

  void setContent(String text) {
    contents.save(_action, text);
    if (errorText != null) {
      errorText = null;
      notifyListeners();
    }
  }

  void setTarget(String value) {
    target = value;
    errorText = null;
    notifyListeners();
  }

  void setRuleProvider(String value) {
    ruleProvider = value;
    errorText = null;
    notifyListeners();
  }

  void setSubRule(String value) {
    subRule = value;
    errorText = null;
    notifyListeners();
  }

  void setFlags({bool? noResolve, bool? src}) {
    if (noResolve != null) this.noResolve = noResolve;
    if (src != null) this.src = src;
    notifyListeners();
  }

  /// The rule as it would be written, or null while a
  /// required part is still empty.
  ParsedRule? get parsedRule {
    final text = content.trim();
    if (_action == RuleAction.RULE_SET && ruleProvider.trim().isEmpty) {
      return null;
    }
    if (_action != RuleAction.RULE_SET &&
        _action != RuleAction.MATCH &&
        text.isEmpty) {
      return null;
    }
    if (_action == RuleAction.SUB_RULE && subRule.trim().isEmpty) return null;
    if (_action != RuleAction.SUB_RULE && target.trim().isEmpty) return null;
    return ParsedRule(
      ruleAction: _action,
      content: text,
      ruleProvider: ruleProvider.trim(),
      ruleTarget: target.trim(),
      subRule: subRule.trim(),
      noResolve: noResolve,
      src: src,
    );
  }

  /// Validates for submit; on failure [errorText] names the
  /// empty part in plain words.
  bool validate() {
    final l10n = appLocalizations;
    String? error;
    if (_action == RuleAction.RULE_SET && ruleProvider.trim().isEmpty) {
      error = l10n.emptyTip(l10n.ruleProviders);
    } else if (_action != RuleAction.RULE_SET &&
        _action != RuleAction.MATCH &&
        content.trim().isEmpty) {
      error = l10n.emptyTip(l10n.content);
    } else if (_action == RuleAction.SUB_RULE && subRule.trim().isEmpty) {
      error = l10n.emptyTip(l10n.subRule);
    } else if (_action != RuleAction.SUB_RULE && target.trim().isEmpty) {
      error = l10n.emptyTip(l10n.ruleTarget);
    }
    errorText = error;
    notifyListeners();
    return error == null;
  }
}

/// Plain-words description per rule type (l10n).
String ruleActionDesc(RuleAction action) {
  final l10n = appLocalizations;
  return switch (action) {
    RuleAction.DOMAIN => l10n.ruleDescDomain,
    RuleAction.DOMAIN_SUFFIX => l10n.ruleDescDomainSuffix,
    RuleAction.DOMAIN_KEYWORD => l10n.ruleDescDomainKeyword,
    RuleAction.DOMAIN_REGEX => l10n.ruleDescDomainRegex,
    RuleAction.GEOSITE => l10n.ruleDescGeosite,
    RuleAction.IP_CIDR => l10n.ruleDescIpCidr,
    RuleAction.IP_CIDR6 => l10n.ruleDescIpCidr6,
    RuleAction.IP_SUFFIX => l10n.ruleDescIpSuffix,
    RuleAction.IP_ASN => l10n.ruleDescIpAsn,
    RuleAction.GEOIP => l10n.ruleDescGeoip,
    RuleAction.SRC_GEOIP => l10n.ruleDescSrcGeoip,
    RuleAction.SRC_IP_ASN => l10n.ruleDescSrcIpAsn,
    RuleAction.SRC_IP_CIDR => l10n.ruleDescSrcIpCidr,
    RuleAction.SRC_IP_SUFFIX => l10n.ruleDescSrcIpSuffix,
    RuleAction.DST_PORT => l10n.ruleDescDstPort,
    RuleAction.SRC_PORT => l10n.ruleDescSrcPort,
    RuleAction.IN_PORT => l10n.ruleDescInPort,
    RuleAction.IN_TYPE => l10n.ruleDescInType,
    RuleAction.IN_USER => l10n.ruleDescInUser,
    RuleAction.IN_NAME => l10n.ruleDescInName,
    RuleAction.PROCESS_PATH => l10n.ruleDescProcessPath,
    RuleAction.PROCESS_PATH_REGEX => l10n.ruleDescProcessPathRegex,
    RuleAction.PROCESS_NAME => l10n.ruleDescProcessName,
    RuleAction.PROCESS_NAME_REGEX => l10n.ruleDescProcessNameRegex,
    RuleAction.UID => l10n.ruleDescUid,
    RuleAction.NETWORK => l10n.ruleDescNetwork,
    RuleAction.DSCP => l10n.ruleDescDscp,
    RuleAction.RULE_SET => l10n.ruleDescRuleSet,
    RuleAction.AND => l10n.ruleDescAnd,
    RuleAction.OR => l10n.ruleDescOr,
    RuleAction.NOT => l10n.ruleDescNot,
    RuleAction.SUB_RULE => l10n.ruleDescSubRule,
    RuleAction.MATCH => l10n.ruleDescMatch,
  };
}

/// Short plain-words label per rule type for the subtype
/// chips (Bettbox form): IP 段 / IP 后缀 / 源 IP 段 …, so
/// every subtype of a category fits a few compact rows
/// instead of the raw IP-CIDR6/SRC-IP-SUFFIX spellings
/// pushing the target field off the page. The raw type
/// name still leads the description line below the chips.
String ruleActionLabel(RuleAction action) {
  final l10n = appLocalizations;
  return switch (action) {
    RuleAction.DOMAIN => l10n.ruleTypeDomain,
    RuleAction.DOMAIN_SUFFIX => l10n.ruleTypeDomainSuffix,
    RuleAction.DOMAIN_KEYWORD => l10n.ruleTypeDomainKeyword,
    RuleAction.DOMAIN_REGEX => l10n.ruleTypeDomainRegex,
    RuleAction.GEOSITE => l10n.ruleTypeGeosite,
    RuleAction.IP_CIDR => l10n.ruleTypeIpCidr,
    RuleAction.IP_CIDR6 => l10n.ruleTypeIpCidr6,
    RuleAction.IP_SUFFIX => l10n.ruleTypeIpSuffix,
    RuleAction.IP_ASN => l10n.ruleTypeIpAsn,
    RuleAction.GEOIP => l10n.ruleTypeGeoip,
    RuleAction.SRC_GEOIP => l10n.ruleTypeSrcGeoip,
    RuleAction.SRC_IP_ASN => l10n.ruleTypeSrcIpAsn,
    RuleAction.SRC_IP_CIDR => l10n.ruleTypeSrcIpCidr,
    RuleAction.SRC_IP_SUFFIX => l10n.ruleTypeSrcIpSuffix,
    RuleAction.DST_PORT => l10n.ruleTypeDstPort,
    RuleAction.SRC_PORT => l10n.ruleTypeSrcPort,
    RuleAction.IN_PORT => l10n.ruleTypeInPort,
    RuleAction.IN_TYPE => l10n.ruleTypeInType,
    RuleAction.IN_USER => l10n.ruleTypeInUser,
    RuleAction.IN_NAME => l10n.ruleTypeInName,
    RuleAction.PROCESS_PATH => l10n.ruleTypeProcessPath,
    RuleAction.PROCESS_PATH_REGEX => l10n.ruleTypeProcessPathRegex,
    RuleAction.PROCESS_NAME => l10n.ruleTypeProcessName,
    RuleAction.PROCESS_NAME_REGEX => l10n.ruleTypeProcessNameRegex,
    RuleAction.UID => l10n.ruleTypeUid,
    RuleAction.NETWORK => l10n.ruleTypeNetwork,
    RuleAction.DSCP => l10n.ruleTypeDscp,
    RuleAction.RULE_SET => l10n.ruleTypeRuleSet,
    RuleAction.AND => l10n.ruleTypeAnd,
    RuleAction.OR => l10n.ruleTypeOr,
    RuleAction.NOT => l10n.ruleTypeNot,
    RuleAction.SUB_RULE => l10n.ruleTypeSubRule,
    RuleAction.MATCH => l10n.ruleTypeMatch,
  };
}

/// Display label for a target: DIRECT/REJECT localised,
/// group names verbatim.
String ruleTargetLabel(String target) => switch (target) {
  'DIRECT' => appLocalizations.ruleTargetDirect,
  'REJECT' => appLocalizations.ruleTargetReject,
  _ => target,
};

/// Full-screen single-select list for the rule target:
/// DIRECT/REJECT plus every group (GLOBAL in the list,
/// never preselected by callers). Long names wrap in full,
/// never truncated; privacy masking applies to the labels.
Future<String?> pickRuleTarget(
  BuildContext context, {
  required List<String> options,
  required String value,
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (routeContext) => Scaffold(
        appBar: commonAppBar(title: Text(appLocalizations.ruleTarget)),
        body: ListView(
          children: [
            for (final option in options)
              ListTile(
                leading: Icon(
                  option == value
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: option == value
                      ? routeContext.colorScheme.primary
                      : routeContext.colorScheme.onSurfaceVariant,
                ),
                title: MaskedText(
                  ruleTargetLabel(option),
                  style: routeContext.textTheme.bodyLarge?.copyWith(
                    fontWeight: option == value
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                selected: option == value,
                onTap: () => Navigator.of(routeContext).pop(option),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Full-screen single-select list for rule providers /
/// sub-rules, same full-wrap口径 as the target list.
Future<String?> pickRuleOption(
  BuildContext context, {
  required String title,
  required List<String> options,
  required String value,
}) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (routeContext) => Scaffold(
        appBar: commonAppBar(title: Text(title)),
        body: options.isEmpty
            ? Center(child: Text(appLocalizations.noData))
            : ListView(
                children: [
                  for (final option in options)
                    ListTile(
                      leading: Icon(
                        option == value
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: option == value
                            ? routeContext.colorScheme.primary
                            : routeContext.colorScheme.onSurfaceVariant,
                      ),
                      title: MaskedText(
                        option,
                        style: routeContext.textTheme.bodyLarge?.copyWith(
                          fontWeight: option == value
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                      selected: option == value,
                      onTap: () => Navigator.of(routeContext).pop(option),
                    ),
                ],
              ),
      ),
    ),
  );
}

class RuleEditorForm extends StatefulWidget {
  final RuleEditorController controller;

  /// DIRECT/REJECT + every group, GLOBAL last.
  final List<String> targets;
  final List<String> ruleProviders;
  final List<String> subRules;

  /// Android package picker for PROCESS-NAME, when offered.
  final VoidCallback? onPickPackage;

  const RuleEditorForm({
    super.key,
    required this.controller,
    required this.targets,
    this.ruleProviders = const [],
    this.subRules = const [],
    this.onPickPackage,
  });

  @override
  State<RuleEditorForm> createState() => _RuleEditorFormState();
}

class _RuleEditorFormState extends State<RuleEditorForm> {
  final _contentController = TextEditingController();
  late RuleCategory _category;

  /// Last subtype used per category, so returning to a tab
  /// lands back on the type the user left there.
  final Map<RuleCategory, RuleAction> _lastOfCategory = {};

  RuleEditorController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _category = _c.action.category;
    _contentController.text = _c.content;
    _c.addListener(_sync);
  }

  @override
  void didUpdateWidget(RuleEditorForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_sync);
      _c.addListener(_sync);
      _category = _c.action.category;
      _contentController.text = _c.content;
    }
  }

  @override
  void dispose() {
    _c.removeListener(_sync);
    _contentController.dispose();
    super.dispose();
  }

  /// Keeps the text field on the current type's own text
  /// after a type switch or an outside change (package
  /// picker), without fighting the user's typing.
  void _sync() {
    if (_contentController.text != _c.content) {
      _contentController.value = TextEditingValue(
        text: _c.content,
        selection: TextSelection.collapsed(offset: _c.content.length),
      );
    }
    if (mounted) setState(() {});
  }

  String _categoryLabel(RuleCategory category) => switch (category) {
    RuleCategory.domain => appLocalizations.domain,
    RuleCategory.ip => 'IP',
    RuleCategory.process => appLocalizations.process,
    RuleCategory.other => appLocalizations.other,
  };

  void _selectCategory(RuleCategory category) {
    _lastOfCategory[_c.action.category] = _c.action;
    setState(() => _category = category);
    // Opening a category selects the subtype last used
    // there (else its first) only when the current type is
    // not already in it; each subtype's text is retained
    // either way.
    if (_c.action.category != category) {
      _c.setAction(_lastOfCategory[category] ?? ruleActionsOf(category).first);
    }
  }

  Widget _pickerField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          contentPadding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        ),
        // Full wrap: a long group name is shown whole.
        child: MaskedText(value, style: context.textTheme.bodyLarge),
      ),
    );
  }

  /// Compact pill chip (subtype / flag): no checkmark icon
  /// eating width, 40 high, selected = secondary container
  /// with an outline so the state reads at a glance.
  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = context.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected
                    ? scheme.secondaryContainer
                    : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
                border: selected
                    ? Border.all(color: scheme.primary, width: 1.2)
                    : null,
              ),
              // widthFactor keeps the pill at its intrinsic
              // width inside the Wrap (a plain centred
              // Container would stretch to the full row).
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurfaceVariant,
                  ),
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
    final l10n = appLocalizations;
    final action = _c.action;
    final descStyle = context.textTheme.bodySmall?.copyWith(
      fontSize: 13,
      height: 1.4,
      color: context.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 分类：一行四等分分段，永不换行。
        SlidingSegmentedControl(
          height: SegmentMetrics.primaryHeight,
          selectedIndex: RuleCategory.values.indexOf(_category),
          onChanged: (index) => _selectCategory(RuleCategory.values[index]),
          segments: [
            for (final category in RuleCategory.values)
              SlidingSegment(label: _categoryLabel(category)),
          ],
        ),
        const SizedBox(height: 10),
        // 子类型：短标签紧凑 pill，IP 九项三行内全显。
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final subtype in ruleActionsOf(_category))
              _pill(
                label: ruleActionLabel(subtype),
                selected: action == subtype,
                onTap: () => _c.setAction(subtype),
              ),
          ],
        ),
        const SizedBox(height: 10),
        // 说明：ⓘ + 原始类型名 · 白话说明，全文换行。
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                Icons.info_outline,
                size: 16,
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${action.value} · ${ruleActionDesc(action)}',
                style: descStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (action == RuleAction.RULE_SET)
          _pickerField(
            label: l10n.ruleProviders,
            value: _c.ruleProvider,
            onTap: () async {
              final selected = await pickRuleOption(
                context,
                title: l10n.ruleProviders,
                options: widget.ruleProviders,
                value: _c.ruleProvider,
              );
              if (selected != null) _c.setRuleProvider(selected);
            },
          )
        else if (action != RuleAction.MATCH)
          TextField(
            controller: _contentController,
            maxLines: 1,
            textInputAction: TextInputAction.next,
            onChanged: _c.setContent,
            decoration: InputDecoration(
              labelText: l10n.content,
              contentPadding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              suffixIcon:
                  widget.onPickPackage != null &&
                      action == RuleAction.PROCESS_NAME
                  ? IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: widget.onPickPackage,
                    )
                  : null,
            ),
          ),
        const SizedBox(height: 12),
        if (action == RuleAction.SUB_RULE)
          _pickerField(
            label: l10n.subRule,
            value: _c.subRule,
            onTap: () async {
              final selected = await pickRuleOption(
                context,
                title: l10n.subRule,
                options: widget.subRules,
                value: _c.subRule,
              );
              if (selected != null) _c.setSubRule(selected);
            },
          )
        else
          _pickerField(
            label: l10n.ruleTarget,
            value: ruleTargetLabel(_c.target),
            onTap: () async {
              final selected = await pickRuleTarget(
                context,
                options: widget.targets,
                value: _c.target,
              );
              if (selected != null) _c.setTarget(selected);
            },
          ),
        if (action.hasParams) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                label: l10n.sourceIp,
                selected: _c.src,
                onTap: () => _c.setFlags(src: !_c.src),
              ),
              _pill(
                label: l10n.noResolve,
                selected: _c.noResolve,
                onTap: () => _c.setFlags(noResolve: !_c.noResolve),
              ),
            ],
          ),
        ],
        if (_c.errorText != null) ...[
          const SizedBox(height: 10),
          Text(
            _c.errorText!,
            style: descStyle?.copyWith(color: context.colorScheme.error),
          ),
        ],
      ],
    );
  }
}

/// One-page host for the rule editor (Bettbox sheet form,
/// user screenshots 2026-12-24): on a phone a full-width
/// bottom sheet, on a wide window a centred 560-wide
/// dialog — either way 分类 / 子类型 / 说明 / 内容 / 目标 /
/// 源 IP / 不解析 IP / 确定 are all on the page at once.
/// The confirm row is pinned below the form, so it stays
/// visible even when the keyboard or a short window makes
/// the form itself scroll. The previous narrow AlertDialog
/// (width − 96, raw subtype spellings) pushed the target
/// field below the fold — that is the bug this replaces.
class RuleEditorSheet extends StatelessWidget {
  final String title;
  final Widget? titleTrailing;
  final Widget child;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  const RuleEditorSheet({
    super.key,
    required this.title,
    this.titleTrailing,
    required this.child,
    required this.onCancel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final isSheet = size.width < 600;
    final scheme = context.colorScheme;
    final radius = isSheet
        ? const BorderRadius.vertical(top: Radius.circular(28))
        : BorderRadius.circular(28);
    return Align(
      alignment: isSheet ? Alignment.bottomCenter : Alignment.center,
      child: Padding(
        padding: EdgeInsets.only(bottom: viewInsets.bottom),
        child: Material(
          color: scheme.surfaceContainerLow,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isSheet ? size.width : 560,
              maxHeight: size.height * 0.92 - viewInsets.bottom,
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isSheet)
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, isSheet ? 10 : 20, 12, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            textAlign: isSheet
                                ? TextAlign.center
                                : TextAlign.start,
                            style: context.textTheme.titleLarge?.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        ?titleTrailing,
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                      child: child,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: onCancel,
                          child: Text(appLocalizations.cancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: onConfirm,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 12,
                            ),
                          ),
                          child: Text(appLocalizations.confirm),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
