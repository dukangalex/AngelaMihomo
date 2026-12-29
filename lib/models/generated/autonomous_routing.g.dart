// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../autonomous_routing.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AutonomousRule _$AutonomousRuleFromJson(Map<String, dynamic> json) =>
    _AutonomousRule(
      id: json['id'] as String,
      enabled: json['enabled'] as bool? ?? true,
      type: json['type'] as String,
      value: json['value'] as String? ?? '',
      target: json['target'] as String,
      options: json['options'] as String? ?? '',
      note: json['note'] as String? ?? '',
    );

Map<String, dynamic> _$AutonomousRuleToJson(_AutonomousRule instance) =>
    <String, dynamic>{
      'id': instance.id,
      'enabled': instance.enabled,
      'type': instance.type,
      'value': instance.value,
      'target': instance.target,
      'options': instance.options,
      'note': instance.note,
    };

_AutonomousRoutingHistoryEntry _$AutonomousRoutingHistoryEntryFromJson(
  Map<String, dynamic> json,
) => _AutonomousRoutingHistoryEntry(
  atMs: (json['atMs'] as num).toInt(),
  summary: json['summary'] as String? ?? '',
  snapshotJson: json['snapshotJson'] as String,
);

Map<String, dynamic> _$AutonomousRoutingHistoryEntryToJson(
  _AutonomousRoutingHistoryEntry instance,
) => <String, dynamic>{
  'atMs': instance.atMs,
  'summary': instance.summary,
  'snapshotJson': instance.snapshotJson,
};

_AutonomousRouting _$AutonomousRoutingFromJson(
  Map<String, dynamic> json,
) => _AutonomousRouting(
  mode:
      $enumDecodeNullable(_$AutonomousRoutingModeEnumMap, json['mode']) ??
      AutonomousRoutingMode.followGlobal,
  baseMode:
      $enumDecodeNullable(_$AutonomousRoutingModeEnumMap, json['baseMode']) ??
      AutonomousRoutingMode.original,
  rules:
      (json['rules'] as List<dynamic>?)
          ?.map((e) => AutonomousRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  leakReminder: json['leakReminder'] as bool? ?? false,
  history:
      (json['history'] as List<dynamic>?)
          ?.map(
            (e) => AutonomousRoutingHistoryEntry.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList() ??
      const [],
  enableSubscriptionRules: json['enableSubscriptionRules'] as bool? ?? true,
  disableSubscriptionRules: json['disableSubscriptionRules'] as bool? ?? false,
  disabledSubscriptionRules:
      (json['disabledSubscriptionRules'] as List<dynamic>?)
          ?.map(
            (e) => DisabledSubscriptionRule.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  sceneRules:
      (json['sceneRules'] as List<dynamic>?)
          ?.map((e) => SceneRule.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  inboundPackages: json['inboundPackages'] == null
      ? const InboundPackageRouting()
      : InboundPackageRouting.fromJson(
          json['inboundPackages'] as Map<String, dynamic>,
        ),
  diversionGroups:
      (json['diversionGroups'] as List<dynamic>?)
          ?.map((e) => DiversionGroup.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  overridePackages:
      (json['overridePackages'] as List<dynamic>?)
          ?.map((e) => OverridePackage.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$AutonomousRoutingToJson(_AutonomousRouting instance) =>
    <String, dynamic>{
      'mode': _$AutonomousRoutingModeEnumMap[instance.mode]!,
      'baseMode': _$AutonomousRoutingModeEnumMap[instance.baseMode]!,
      'rules': instance.rules,
      'leakReminder': instance.leakReminder,
      'history': instance.history,
      'enableSubscriptionRules': instance.enableSubscriptionRules,
      'disableSubscriptionRules': instance.disableSubscriptionRules,
      'disabledSubscriptionRules': instance.disabledSubscriptionRules,
      'sceneRules': instance.sceneRules,
      'inboundPackages': instance.inboundPackages,
      'diversionGroups': instance.diversionGroups,
      'overridePackages': instance.overridePackages,
    };

const _$AutonomousRoutingModeEnumMap = {
  AutonomousRoutingMode.followGlobal: 'followGlobal',
  AutonomousRoutingMode.original: 'original',
  AutonomousRoutingMode.managed: 'managed',
  AutonomousRoutingMode.custom: 'custom',
};
