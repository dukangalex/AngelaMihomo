// ignore_for_file: invalid_annotation_target

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/node.freezed.dart';
part 'generated/node.g.dart';

/// Node library model — upstream Bettbox v1.19.9/10's shape
/// (T436 alignment): a node is a global asset; where it takes
/// effect is a separate binding layer, per profile for plain
/// profiles and one shared binding for managed profiles. The
/// core injects bound nodes into the generated config at
/// patch time (core/nodes.go patchNodes), so a stored node
/// needs no export step to be usable, and subscription
/// updates never wash it away.
@freezed
abstract class NodeBinding with _$NodeBinding {
  const factory NodeBinding({
    String? front,
    @Default([]) List<String> groups,
    @Default(false) bool all,
  }) = _NodeBinding;

  factory NodeBinding.fromJson(Map<String, Object?> json) =>
      _$NodeBindingFromJson(json);
}

@freezed
abstract class ProxyNode with _$ProxyNode {
  const factory ProxyNode({
    required String id,
    required Map<String, dynamic> proxy,
    @Default(true) bool enable,
    @JsonKey(unknownEnumValue: NodeRole.landing)
    @Default(NodeRole.landing)
    NodeRole role,
    @Default(true) bool managedEnable,
    @Default(NodeBinding(all: true)) NodeBinding managed,
    @Default({}) Map<String, NodeBinding> bindings,
    String? warpId,
    String? warpToken,
  }) = _ProxyNode;

  factory ProxyNode.fromJson(Map<String, Object?> json) =>
      _$ProxyNodeFromJson(json);
}

extension ProxyNodeExt on ProxyNode {
  // NOTE: `this.` qualifiers below are load-bearing — common.dart
  // exports a top-level `proxy` variable that would otherwise
  // shadow these members inside the extension.
  String get name => this.proxy['name']?.toString() ?? id;

  String get type => this.proxy['type']?.toString() ?? '';

  String get typeLabel => type.toUpperCase();

  /// XHTTP stream modes can stall on long uploads behind a
  /// Cloudflare edge; packet-up does not. Drives a hint only.
  bool get needsXhttpPacketUpHint {
    final network = this.proxy['network']?.toString().toLowerCase();
    if (network != 'xhttp' && network != 'splithttp') return false;
    final opts = this.proxy['xhttp-opts'];
    final mode = opts is Map ? opts['mode']?.toString().toLowerCase() : null;
    return mode == 'stream-up' || mode == 'stream-one';
  }

  bool get isLanding => role == NodeRole.landing;

  NodeBinding? bindingOf(String profileId, {required bool managed}) {
    if (!managed) return bindings[profileId];
    return managedEnable ? this.managed : null;
  }

  bool activeOf(String profileId, {required bool managed}) =>
      enable && bindingOf(profileId, managed: managed) != null;

  Map<String, dynamic>? patchOf(String profileId, {required bool managed}) {
    final binding = bindingOf(profileId, managed: managed);
    if (!enable || binding == null) return null;
    final all = managed && binding.all;
    return {
      'proxy': this.proxy,
      'dialer': isLanding ? binding.front ?? '' : '',
      'groups': all
          ? [managedDefaultGroup, managedManualGroup]
          : binding.groups,
      if (all) 'beside': managedDefaultGroup,
      if (all && !isLanding) 'regions': true,
      if (isLanding) 'landing': true,
    };
  }
}

extension ProxyNodesExt on List<ProxyNode> {
  List<Map<String, dynamic>> patchOf(
    String profileId, {
    required bool managed,
  }) => [for (final node in this) ?node.patchOf(profileId, managed: managed)];

  List<String> get regionNodeNames => [
    for (final node in this)
      if (node.enable &&
          node.managedEnable &&
          node.managed.all &&
          !node.isLanding)
        node.name,
  ];
}
