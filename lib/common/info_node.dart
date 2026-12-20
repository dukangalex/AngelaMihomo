import 'converter/converter_data.g.dart';

/// Subscription info nodes: entries a provider injects into the
/// node list to carry account notices ("剩余流量：…", "套餐到期：…",
/// "官网：…") instead of a dialable server. The local converter
/// already drops them while converting (its strong-info tier in
/// local_converter.dart); a raw, unconverted profile keeps them
/// as ordinary group members, so the runtime surfaces — current
/// selection display and delay tests — must recognise the same
/// entries with the same pattern, never a second hand-rolled
/// list that would drift from the converter's.
///
/// Only the converter's strong tier is used here. Its broad
/// exclude filter also matches words real nodes carry （备用，
/// 更新， 选择…), and the converter only applies that tier to
/// names with no region match; at runtime a false positive
/// would hide or skip a working node, so the strong tier —
/// names that are notices on their face — is the safe line.
final _infoNodePattern = RegExp(
  kConverterStrongInfoPattern,
  caseSensitive: false,
  unicode: true,
);

/// Whether [name] is a subscription info node (account notice),
/// not a dialable proxy. Callers that know the entry's type must
/// still exempt group entries themselves: a group is a container,
/// never an info node, whatever it is named.
bool isInfoNodeName(String name) =>
    name.isNotEmpty && _infoNodePattern.hasMatch(name);

/// Core group type names, as they arrive in member lists.
const _groupTypeNames = {'Selector', 'URLTest', 'Fallback', 'LoadBalance'};

/// Whether the member ([name], [type]) is an info node: a notice
/// name on a leaf entry. Group entries are exempt.
bool isInfoNode(String name, String type) =>
    !_groupTypeNames.contains(type) && isInfoNodeName(name);
