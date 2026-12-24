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
///
/// One runtime extension on top of the converter tier: the
/// domain-announcement family （域名发布页 / 最新域名 / 防失联地址…).
/// The converter's broad tier already drops those names when
/// they carry no region word, so converted profiles rarely keep
/// them; a raw profile keeps them, and on the spare device one
/// sat first in its groups, became the core's landing after a
/// restart, and presented as the current node until the core
/// started and health checks moved the group. The extension is
/// deliberately compound-only — 发布 / 最新 / 永久 / 导航 / 本站
/// alone never match, so real nodes carrying those words stay
/// real — and the Go core assembly mirrors this exact pattern
/// (core/info_node.go) so display and landing agree.
const kInfoNodeNoticeExtensionPattern =
    r'发布页|發布頁|域名发布|域名發布|发布地址|發布地址|地址发布|地址發布|'
    r'最新域名|永久域名|备用域名|備用域名|'
    r'防失联(?:域名|地址|页|\s*[:：])|防失聯(?:域名|地址|頁|\s*[:：])|'
    r'导航页|導航頁|本站地址|本站域名|最新地址|永久地址|域名\s*[:：]';

final _infoNodePattern = RegExp(
  '$kConverterStrongInfoPattern|$kInfoNodeNoticeExtensionPattern',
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
