import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:material_ui/material_ui.dart';

import 'text.dart';

/// Shared rule editor (Bettbox form, user video 2026-12-23):
/// category tabs 域名/IP/进程/其他， subtype chips, a plain
/// description of the selected type, the content field and
/// a target field opening a full-screen single-select list.
/// Used by both the connection-detail entry and the
/// override page so the two never drift. Only the form is
/// borrowed — colours and logic stay 星辰大海/existing.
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
        appBar: AppBar(title: Text(appLocalizations.ruleTarget)),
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
                        ? FontWeight.w700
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
        appBar: AppBar(title: Text(title)),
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
                              ? FontWeight.w700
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
          suffixIcon: const Icon(Icons.arrow_drop_down),
        ),
        // Full wrap: a long group name is shown whole.
        child: MaskedText(value, style: context.textTheme.bodyLarge),
      ),
    );
  }

  Widget _flag(String label, bool value, ValueChanged<bool> onChanged) {
    return ChoiceChip(
      label: Text(label),
      selected: value,
      onSelected: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appLocalizations;
    final action = _c.action;
    final descStyle = context.textTheme.bodySmall?.copyWith(
      fontSize: 12.5,
      height: 1.45,
      color: context.colorScheme.onSurfaceVariant,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in RuleCategory.values)
              ChoiceChip(
                label: Text(_categoryLabel(category)),
                selected: _category == category,
                onSelected: (_) => _selectCategory(category),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final subtype in ruleActionsOf(_category))
              ChoiceChip(
                label: Text(subtype.value),
                selected: action == subtype,
                onSelected: (_) => _c.setAction(subtype),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(ruleActionDesc(action), style: descStyle),
        const SizedBox(height: 16),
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
        const SizedBox(height: 16),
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _flag(l10n.sourceIp, _c.src, (value) => _c.setFlags(src: value)),
              _flag(
                l10n.noResolve,
                _c.noResolve,
                (value) => _c.setFlags(noResolve: value),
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
