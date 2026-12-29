// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../autonomous_routing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AutonomousRule {

 String get id; bool get enabled; String get type; String get value; String get target; String get options; String get note;
/// Create a copy of AutonomousRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutonomousRuleCopyWith<AutonomousRule> get copyWith => _$AutonomousRuleCopyWithImpl<AutonomousRule>(this as AutonomousRule, _$identity);

  /// Serializes this AutonomousRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutonomousRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutonomousRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.options, _this.options) || other.options == _this.options)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutonomousRule;
  return Object.hash(runtimeType,_this.id,_this.enabled,_this.type,_this.value,_this.target,_this.options,_this.note);
}

@override
String toString() {
  final _this = this as AutonomousRule;
  return 'AutonomousRule(id: ${_this.id}, enabled: ${_this.enabled}, type: ${_this.type}, value: ${_this.value}, target: ${_this.target}, options: ${_this.options}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $AutonomousRuleCopyWith<$Res>  {
  factory $AutonomousRuleCopyWith(AutonomousRule value, $Res Function(AutonomousRule) _then) = _$AutonomousRuleCopyWithImpl;
@useResult
$Res call({
 String id, bool enabled, String type, String value, String target, String options, String note
});




}
/// @nodoc
class _$AutonomousRuleCopyWithImpl<$Res>
    implements $AutonomousRuleCopyWith<$Res> {
  _$AutonomousRuleCopyWithImpl(this._self, this._then);

  final AutonomousRule _self;
  final $Res Function(AutonomousRule) _then;

/// Create a copy of AutonomousRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? enabled = null,Object? type = null,Object? value = null,Object? target = null,Object? options = null,Object? note = null,}) {
  return _then(AutonomousRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AutonomousRule].
extension AutonomousRulePatterns on AutonomousRule {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutonomousRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutonomousRule() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutonomousRule value)  $default,){
final _that = this;
switch (_that) {
case _AutonomousRule():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutonomousRule value)?  $default,){
final _that = this;
switch (_that) {
case _AutonomousRule() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  bool enabled,  String type,  String value,  String target,  String options,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutonomousRule() when $default != null:
return $default(_that.id,_that.enabled,_that.type,_that.value,_that.target,_that.options,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  bool enabled,  String type,  String value,  String target,  String options,  String note)  $default,) {final _that = this;
switch (_that) {
case _AutonomousRule():
return $default(_that.id,_that.enabled,_that.type,_that.value,_that.target,_that.options,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  bool enabled,  String type,  String value,  String target,  String options,  String note)?  $default,) {final _that = this;
switch (_that) {
case _AutonomousRule() when $default != null:
return $default(_that.id,_that.enabled,_that.type,_that.value,_that.target,_that.options,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutonomousRule implements AutonomousRule {
  const _AutonomousRule({required this.id, this.enabled = true, required this.type, this.value = '', required this.target, this.options = '', this.note = ''});
  factory _AutonomousRule.fromJson(Map<String, dynamic> json) => _$AutonomousRuleFromJson(json);

@override final  String id;
@override@JsonKey() final  bool enabled;
@override final  String type;
@override@JsonKey() final  String value;
@override final  String target;
@override@JsonKey() final  String options;
@override@JsonKey() final  String note;

/// Create a copy of AutonomousRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutonomousRuleCopyWith<_AutonomousRule> get copyWith => __$AutonomousRuleCopyWithImpl<_AutonomousRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutonomousRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutonomousRule&&(identical(other.id, id) || other.id == id)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.type, type) || other.type == type)&&(identical(other.value, value) || other.value == value)&&(identical(other.target, target) || other.target == target)&&(identical(other.options, options) || other.options == options)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,enabled,type,value,target,options,note);
}

@override
String toString() {
    return 'AutonomousRule(id: $id, enabled: $enabled, type: $type, value: $value, target: $target, options: $options, note: $note)';
}


}

/// @nodoc
abstract mixin class _$AutonomousRuleCopyWith<$Res> implements $AutonomousRuleCopyWith<$Res> {
  factory _$AutonomousRuleCopyWith(_AutonomousRule value, $Res Function(_AutonomousRule) _then) = __$AutonomousRuleCopyWithImpl;
@override @useResult
$Res call({
 String id, bool enabled, String type, String value, String target, String options, String note
});




}
/// @nodoc
class __$AutonomousRuleCopyWithImpl<$Res>
    implements _$AutonomousRuleCopyWith<$Res> {
  __$AutonomousRuleCopyWithImpl(this._self, this._then);

  final _AutonomousRule _self;
  final $Res Function(_AutonomousRule) _then;

/// Create a copy of AutonomousRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? enabled = null,Object? type = null,Object? value = null,Object? target = null,Object? options = null,Object? note = null,}) {
  return _then(_AutonomousRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AutonomousRoutingHistoryEntry {

 int get atMs; String get summary; String get snapshotJson;
/// Create a copy of AutonomousRoutingHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutonomousRoutingHistoryEntryCopyWith<AutonomousRoutingHistoryEntry> get copyWith => _$AutonomousRoutingHistoryEntryCopyWithImpl<AutonomousRoutingHistoryEntry>(this as AutonomousRoutingHistoryEntry, _$identity);

  /// Serializes this AutonomousRoutingHistoryEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutonomousRoutingHistoryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutonomousRoutingHistoryEntry&&(identical(other.atMs, _this.atMs) || other.atMs == _this.atMs)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.snapshotJson, _this.snapshotJson) || other.snapshotJson == _this.snapshotJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutonomousRoutingHistoryEntry;
  return Object.hash(runtimeType,_this.atMs,_this.summary,_this.snapshotJson);
}

@override
String toString() {
  final _this = this as AutonomousRoutingHistoryEntry;
  return 'AutonomousRoutingHistoryEntry(atMs: ${_this.atMs}, summary: ${_this.summary}, snapshotJson: ${_this.snapshotJson})';
}


}

/// @nodoc
abstract mixin class $AutonomousRoutingHistoryEntryCopyWith<$Res>  {
  factory $AutonomousRoutingHistoryEntryCopyWith(AutonomousRoutingHistoryEntry value, $Res Function(AutonomousRoutingHistoryEntry) _then) = _$AutonomousRoutingHistoryEntryCopyWithImpl;
@useResult
$Res call({
 int atMs, String summary, String snapshotJson
});




}
/// @nodoc
class _$AutonomousRoutingHistoryEntryCopyWithImpl<$Res>
    implements $AutonomousRoutingHistoryEntryCopyWith<$Res> {
  _$AutonomousRoutingHistoryEntryCopyWithImpl(this._self, this._then);

  final AutonomousRoutingHistoryEntry _self;
  final $Res Function(AutonomousRoutingHistoryEntry) _then;

/// Create a copy of AutonomousRoutingHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? atMs = null,Object? summary = null,Object? snapshotJson = null,}) {
  return _then(AutonomousRoutingHistoryEntry(
atMs: null == atMs ? _self.atMs : atMs // ignore: cast_nullable_to_non_nullable
as int,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,snapshotJson: null == snapshotJson ? _self.snapshotJson : snapshotJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AutonomousRoutingHistoryEntry].
extension AutonomousRoutingHistoryEntryPatterns on AutonomousRoutingHistoryEntry {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutonomousRoutingHistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutonomousRoutingHistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutonomousRoutingHistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int atMs,  String summary,  String snapshotJson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry() when $default != null:
return $default(_that.atMs,_that.summary,_that.snapshotJson);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int atMs,  String summary,  String snapshotJson)  $default,) {final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry():
return $default(_that.atMs,_that.summary,_that.snapshotJson);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int atMs,  String summary,  String snapshotJson)?  $default,) {final _that = this;
switch (_that) {
case _AutonomousRoutingHistoryEntry() when $default != null:
return $default(_that.atMs,_that.summary,_that.snapshotJson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutonomousRoutingHistoryEntry implements AutonomousRoutingHistoryEntry {
  const _AutonomousRoutingHistoryEntry({required this.atMs, this.summary = '', required this.snapshotJson});
  factory _AutonomousRoutingHistoryEntry.fromJson(Map<String, dynamic> json) => _$AutonomousRoutingHistoryEntryFromJson(json);

@override final  int atMs;
@override@JsonKey() final  String summary;
@override final  String snapshotJson;

/// Create a copy of AutonomousRoutingHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutonomousRoutingHistoryEntryCopyWith<_AutonomousRoutingHistoryEntry> get copyWith => __$AutonomousRoutingHistoryEntryCopyWithImpl<_AutonomousRoutingHistoryEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutonomousRoutingHistoryEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutonomousRoutingHistoryEntry&&(identical(other.atMs, atMs) || other.atMs == atMs)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.snapshotJson, snapshotJson) || other.snapshotJson == snapshotJson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,atMs,summary,snapshotJson);
}

@override
String toString() {
    return 'AutonomousRoutingHistoryEntry(atMs: $atMs, summary: $summary, snapshotJson: $snapshotJson)';
}


}

/// @nodoc
abstract mixin class _$AutonomousRoutingHistoryEntryCopyWith<$Res> implements $AutonomousRoutingHistoryEntryCopyWith<$Res> {
  factory _$AutonomousRoutingHistoryEntryCopyWith(_AutonomousRoutingHistoryEntry value, $Res Function(_AutonomousRoutingHistoryEntry) _then) = __$AutonomousRoutingHistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 int atMs, String summary, String snapshotJson
});




}
/// @nodoc
class __$AutonomousRoutingHistoryEntryCopyWithImpl<$Res>
    implements _$AutonomousRoutingHistoryEntryCopyWith<$Res> {
  __$AutonomousRoutingHistoryEntryCopyWithImpl(this._self, this._then);

  final _AutonomousRoutingHistoryEntry _self;
  final $Res Function(_AutonomousRoutingHistoryEntry) _then;

/// Create a copy of AutonomousRoutingHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? atMs = null,Object? summary = null,Object? snapshotJson = null,}) {
  return _then(_AutonomousRoutingHistoryEntry(
atMs: null == atMs ? _self.atMs : atMs // ignore: cast_nullable_to_non_nullable
as int,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,snapshotJson: null == snapshotJson ? _self.snapshotJson : snapshotJson // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$AutonomousRouting {

 AutonomousRoutingMode get mode;/// Base under custom rules: original or managed.
 AutonomousRoutingMode get baseMode; List<AutonomousRule> get rules;/// Remind (never auto-fix) when foreign traffic may go
/// direct under the current choice.
 bool get leakReminder; List<AutonomousRoutingHistoryEntry> get history;/// Per-profile layer: run the subscription's own rules.
/// Default true; turning it off drops every
/// subscription-authored rule in the core patch (the
/// user's own layer and the app safety block stay).
/// Independent of [mode]: it applies in original,
/// managed and custom alike. Ignored on the global
/// layer, which uses [disableSubscriptionRules].
 bool get enableSubscriptionRules;/// Global layer: disable subscription rules for every
/// profile. Default false. A profile cannot re-enable
/// what the global layer disabled; effective state is
/// `profile.enableSubscriptionRules &&
/// !global.disableSubscriptionRules`.
 bool get disableSubscriptionRules;/// Subscription rules the user switched off one by one,
/// by content fingerprint (see
/// [DisabledSubscriptionRule]). Applies in every mode,
/// merged from both layers.
 List<DisabledSubscriptionRule> get disabledSubscriptionRules;/// SSID / cellular scene rules (see [SceneRule]).
/// Device-local: SSIDs never leave this device and are
/// stripped from exports. Merged profile-first.
 List<SceneRule> get sceneRules;/// Inbound per-app (Android package) routing for this
/// layer; layers over the existing AccessControl
/// setting, never replaces its storage.
 InboundPackageRouting get inboundPackages;/// Diversion groups stored on this layer (the
/// user-facing unit). Compile only in custom mode,
/// dormant otherwise, never deleted by a mode switch.
 List<DiversionGroup> get diversionGroups;/// Override packages stored on this layer. A package
/// applies only when its scope matches this layer
/// (global packages on the global layer, profile
/// packages on the profile). Compile only in custom
/// mode, like groups and plain rules.
 List<OverridePackage> get overridePackages;
/// Create a copy of AutonomousRouting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutonomousRoutingCopyWith<AutonomousRouting> get copyWith => _$AutonomousRoutingCopyWithImpl<AutonomousRouting>(this as AutonomousRouting, _$identity);

  /// Serializes this AutonomousRouting to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutonomousRouting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutonomousRouting&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.baseMode, _this.baseMode) || other.baseMode == _this.baseMode)&&const DeepCollectionEquality().equals(other.rules, _this.rules)&&(identical(other.leakReminder, _this.leakReminder) || other.leakReminder == _this.leakReminder)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.enableSubscriptionRules, _this.enableSubscriptionRules) || other.enableSubscriptionRules == _this.enableSubscriptionRules)&&(identical(other.disableSubscriptionRules, _this.disableSubscriptionRules) || other.disableSubscriptionRules == _this.disableSubscriptionRules)&&const DeepCollectionEquality().equals(other.disabledSubscriptionRules, _this.disabledSubscriptionRules)&&const DeepCollectionEquality().equals(other.sceneRules, _this.sceneRules)&&(identical(other.inboundPackages, _this.inboundPackages) || other.inboundPackages == _this.inboundPackages)&&const DeepCollectionEquality().equals(other.diversionGroups, _this.diversionGroups)&&const DeepCollectionEquality().equals(other.overridePackages, _this.overridePackages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutonomousRouting;
  return Object.hash(runtimeType,_this.mode,_this.baseMode,const DeepCollectionEquality().hash(_this.rules),_this.leakReminder,const DeepCollectionEquality().hash(_this.history),_this.enableSubscriptionRules,_this.disableSubscriptionRules,const DeepCollectionEquality().hash(_this.disabledSubscriptionRules),const DeepCollectionEquality().hash(_this.sceneRules),_this.inboundPackages,const DeepCollectionEquality().hash(_this.diversionGroups),const DeepCollectionEquality().hash(_this.overridePackages));
}

@override
String toString() {
  final _this = this as AutonomousRouting;
  return 'AutonomousRouting(mode: ${_this.mode}, baseMode: ${_this.baseMode}, rules: ${_this.rules}, leakReminder: ${_this.leakReminder}, history: ${_this.history}, enableSubscriptionRules: ${_this.enableSubscriptionRules}, disableSubscriptionRules: ${_this.disableSubscriptionRules}, disabledSubscriptionRules: ${_this.disabledSubscriptionRules}, sceneRules: ${_this.sceneRules}, inboundPackages: ${_this.inboundPackages}, diversionGroups: ${_this.diversionGroups}, overridePackages: ${_this.overridePackages})';
}


}

/// @nodoc
abstract mixin class $AutonomousRoutingCopyWith<$Res>  {
  factory $AutonomousRoutingCopyWith(AutonomousRouting value, $Res Function(AutonomousRouting) _then) = _$AutonomousRoutingCopyWithImpl;
@useResult
$Res call({
 AutonomousRoutingMode mode, AutonomousRoutingMode baseMode, List<AutonomousRule> rules, bool leakReminder, List<AutonomousRoutingHistoryEntry> history, bool enableSubscriptionRules, bool disableSubscriptionRules, List<DisabledSubscriptionRule> disabledSubscriptionRules, List<SceneRule> sceneRules, InboundPackageRouting inboundPackages, List<DiversionGroup> diversionGroups, List<OverridePackage> overridePackages
});




}
/// @nodoc
class _$AutonomousRoutingCopyWithImpl<$Res>
    implements $AutonomousRoutingCopyWith<$Res> {
  _$AutonomousRoutingCopyWithImpl(this._self, this._then);

  final AutonomousRouting _self;
  final $Res Function(AutonomousRouting) _then;

/// Create a copy of AutonomousRouting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? baseMode = null,Object? rules = null,Object? leakReminder = null,Object? history = null,Object? enableSubscriptionRules = null,Object? disableSubscriptionRules = null,Object? disabledSubscriptionRules = null,Object? sceneRules = null,Object? inboundPackages = null,Object? diversionGroups = null,Object? overridePackages = null,}) {
  return _then(AutonomousRouting(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AutonomousRoutingMode,baseMode: null == baseMode ? _self.baseMode : baseMode // ignore: cast_nullable_to_non_nullable
as AutonomousRoutingMode,rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<AutonomousRule>,leakReminder: null == leakReminder ? _self.leakReminder : leakReminder // ignore: cast_nullable_to_non_nullable
as bool,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<AutonomousRoutingHistoryEntry>,enableSubscriptionRules: null == enableSubscriptionRules ? _self.enableSubscriptionRules : enableSubscriptionRules // ignore: cast_nullable_to_non_nullable
as bool,disableSubscriptionRules: null == disableSubscriptionRules ? _self.disableSubscriptionRules : disableSubscriptionRules // ignore: cast_nullable_to_non_nullable
as bool,disabledSubscriptionRules: null == disabledSubscriptionRules ? _self.disabledSubscriptionRules : disabledSubscriptionRules // ignore: cast_nullable_to_non_nullable
as List<DisabledSubscriptionRule>,sceneRules: null == sceneRules ? _self.sceneRules : sceneRules // ignore: cast_nullable_to_non_nullable
as List<SceneRule>,inboundPackages: null == inboundPackages ? _self.inboundPackages : inboundPackages // ignore: cast_nullable_to_non_nullable
as InboundPackageRouting,diversionGroups: null == diversionGroups ? _self.diversionGroups : diversionGroups // ignore: cast_nullable_to_non_nullable
as List<DiversionGroup>,overridePackages: null == overridePackages ? _self.overridePackages : overridePackages // ignore: cast_nullable_to_non_nullable
as List<OverridePackage>,
  ));
}

}


/// Adds pattern-matching-related methods to [AutonomousRouting].
extension AutonomousRoutingPatterns on AutonomousRouting {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutonomousRouting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutonomousRouting() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutonomousRouting value)  $default,){
final _that = this;
switch (_that) {
case _AutonomousRouting():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutonomousRouting value)?  $default,){
final _that = this;
switch (_that) {
case _AutonomousRouting() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AutonomousRoutingMode mode,  AutonomousRoutingMode baseMode,  List<AutonomousRule> rules,  bool leakReminder,  List<AutonomousRoutingHistoryEntry> history,  bool enableSubscriptionRules,  bool disableSubscriptionRules,  List<DisabledSubscriptionRule> disabledSubscriptionRules,  List<SceneRule> sceneRules,  InboundPackageRouting inboundPackages,  List<DiversionGroup> diversionGroups,  List<OverridePackage> overridePackages)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutonomousRouting() when $default != null:
return $default(_that.mode,_that.baseMode,_that.rules,_that.leakReminder,_that.history,_that.enableSubscriptionRules,_that.disableSubscriptionRules,_that.disabledSubscriptionRules,_that.sceneRules,_that.inboundPackages,_that.diversionGroups,_that.overridePackages);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AutonomousRoutingMode mode,  AutonomousRoutingMode baseMode,  List<AutonomousRule> rules,  bool leakReminder,  List<AutonomousRoutingHistoryEntry> history,  bool enableSubscriptionRules,  bool disableSubscriptionRules,  List<DisabledSubscriptionRule> disabledSubscriptionRules,  List<SceneRule> sceneRules,  InboundPackageRouting inboundPackages,  List<DiversionGroup> diversionGroups,  List<OverridePackage> overridePackages)  $default,) {final _that = this;
switch (_that) {
case _AutonomousRouting():
return $default(_that.mode,_that.baseMode,_that.rules,_that.leakReminder,_that.history,_that.enableSubscriptionRules,_that.disableSubscriptionRules,_that.disabledSubscriptionRules,_that.sceneRules,_that.inboundPackages,_that.diversionGroups,_that.overridePackages);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AutonomousRoutingMode mode,  AutonomousRoutingMode baseMode,  List<AutonomousRule> rules,  bool leakReminder,  List<AutonomousRoutingHistoryEntry> history,  bool enableSubscriptionRules,  bool disableSubscriptionRules,  List<DisabledSubscriptionRule> disabledSubscriptionRules,  List<SceneRule> sceneRules,  InboundPackageRouting inboundPackages,  List<DiversionGroup> diversionGroups,  List<OverridePackage> overridePackages)?  $default,) {final _that = this;
switch (_that) {
case _AutonomousRouting() when $default != null:
return $default(_that.mode,_that.baseMode,_that.rules,_that.leakReminder,_that.history,_that.enableSubscriptionRules,_that.disableSubscriptionRules,_that.disabledSubscriptionRules,_that.sceneRules,_that.inboundPackages,_that.diversionGroups,_that.overridePackages);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutonomousRouting implements AutonomousRouting {
  const _AutonomousRouting({this.mode = AutonomousRoutingMode.followGlobal, this.baseMode = AutonomousRoutingMode.original,  List<AutonomousRule> rules = const [], this.leakReminder = false,  List<AutonomousRoutingHistoryEntry> history = const [], this.enableSubscriptionRules = true, this.disableSubscriptionRules = false,  List<DisabledSubscriptionRule> disabledSubscriptionRules = const [],  List<SceneRule> sceneRules = const [], this.inboundPackages = const InboundPackageRouting(),  List<DiversionGroup> diversionGroups = const [],  List<OverridePackage> overridePackages = const []}): _rules = rules,_history = history,_disabledSubscriptionRules = disabledSubscriptionRules,_sceneRules = sceneRules,_diversionGroups = diversionGroups,_overridePackages = overridePackages;
  factory _AutonomousRouting.fromJson(Map<String, dynamic> json) => _$AutonomousRoutingFromJson(json);

@override@JsonKey() final  AutonomousRoutingMode mode;
/// Base under custom rules: original or managed.
@override@JsonKey() final  AutonomousRoutingMode baseMode;
 final  List<AutonomousRule> _rules;
@override@JsonKey() List<AutonomousRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}

/// Remind (never auto-fix) when foreign traffic may go
/// direct under the current choice.
@override@JsonKey() final  bool leakReminder;
 final  List<AutonomousRoutingHistoryEntry> _history;
@override@JsonKey() List<AutonomousRoutingHistoryEntry> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

/// Per-profile layer: run the subscription's own rules.
/// Default true; turning it off drops every
/// subscription-authored rule in the core patch (the
/// user's own layer and the app safety block stay).
/// Independent of [mode]: it applies in original,
/// managed and custom alike. Ignored on the global
/// layer, which uses [disableSubscriptionRules].
@override@JsonKey() final  bool enableSubscriptionRules;
/// Global layer: disable subscription rules for every
/// profile. Default false. A profile cannot re-enable
/// what the global layer disabled; effective state is
/// `profile.enableSubscriptionRules &&
/// !global.disableSubscriptionRules`.
@override@JsonKey() final  bool disableSubscriptionRules;
/// Subscription rules the user switched off one by one,
/// by content fingerprint (see
/// [DisabledSubscriptionRule]). Applies in every mode,
/// merged from both layers.
 final  List<DisabledSubscriptionRule> _disabledSubscriptionRules;
/// Subscription rules the user switched off one by one,
/// by content fingerprint (see
/// [DisabledSubscriptionRule]). Applies in every mode,
/// merged from both layers.
@override@JsonKey() List<DisabledSubscriptionRule> get disabledSubscriptionRules {
  if (_disabledSubscriptionRules is EqualUnmodifiableListView) return _disabledSubscriptionRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_disabledSubscriptionRules);
}

/// SSID / cellular scene rules (see [SceneRule]).
/// Device-local: SSIDs never leave this device and are
/// stripped from exports. Merged profile-first.
 final  List<SceneRule> _sceneRules;
/// SSID / cellular scene rules (see [SceneRule]).
/// Device-local: SSIDs never leave this device and are
/// stripped from exports. Merged profile-first.
@override@JsonKey() List<SceneRule> get sceneRules {
  if (_sceneRules is EqualUnmodifiableListView) return _sceneRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sceneRules);
}

/// Inbound per-app (Android package) routing for this
/// layer; layers over the existing AccessControl
/// setting, never replaces its storage.
@override@JsonKey() final  InboundPackageRouting inboundPackages;
/// Diversion groups stored on this layer (the
/// user-facing unit). Compile only in custom mode,
/// dormant otherwise, never deleted by a mode switch.
 final  List<DiversionGroup> _diversionGroups;
/// Diversion groups stored on this layer (the
/// user-facing unit). Compile only in custom mode,
/// dormant otherwise, never deleted by a mode switch.
@override@JsonKey() List<DiversionGroup> get diversionGroups {
  if (_diversionGroups is EqualUnmodifiableListView) return _diversionGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_diversionGroups);
}

/// Override packages stored on this layer. A package
/// applies only when its scope matches this layer
/// (global packages on the global layer, profile
/// packages on the profile). Compile only in custom
/// mode, like groups and plain rules.
 final  List<OverridePackage> _overridePackages;
/// Override packages stored on this layer. A package
/// applies only when its scope matches this layer
/// (global packages on the global layer, profile
/// packages on the profile). Compile only in custom
/// mode, like groups and plain rules.
@override@JsonKey() List<OverridePackage> get overridePackages {
  if (_overridePackages is EqualUnmodifiableListView) return _overridePackages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_overridePackages);
}


/// Create a copy of AutonomousRouting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutonomousRoutingCopyWith<_AutonomousRouting> get copyWith => __$AutonomousRoutingCopyWithImpl<_AutonomousRouting>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutonomousRoutingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutonomousRouting&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.baseMode, baseMode) || other.baseMode == baseMode)&&const DeepCollectionEquality().equals(other.rules, _rules)&&(identical(other.leakReminder, leakReminder) || other.leakReminder == leakReminder)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.enableSubscriptionRules, enableSubscriptionRules) || other.enableSubscriptionRules == enableSubscriptionRules)&&(identical(other.disableSubscriptionRules, disableSubscriptionRules) || other.disableSubscriptionRules == disableSubscriptionRules)&&const DeepCollectionEquality().equals(other.disabledSubscriptionRules, _disabledSubscriptionRules)&&const DeepCollectionEquality().equals(other.sceneRules, _sceneRules)&&(identical(other.inboundPackages, inboundPackages) || other.inboundPackages == inboundPackages)&&const DeepCollectionEquality().equals(other.diversionGroups, _diversionGroups)&&const DeepCollectionEquality().equals(other.overridePackages, _overridePackages));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,mode,baseMode,const DeepCollectionEquality().hash(_rules),leakReminder,const DeepCollectionEquality().hash(_history),enableSubscriptionRules,disableSubscriptionRules,const DeepCollectionEquality().hash(_disabledSubscriptionRules),const DeepCollectionEquality().hash(_sceneRules),inboundPackages,const DeepCollectionEquality().hash(_diversionGroups),const DeepCollectionEquality().hash(_overridePackages));
}

@override
String toString() {
    return 'AutonomousRouting(mode: $mode, baseMode: $baseMode, rules: $rules, leakReminder: $leakReminder, history: $history, enableSubscriptionRules: $enableSubscriptionRules, disableSubscriptionRules: $disableSubscriptionRules, disabledSubscriptionRules: $disabledSubscriptionRules, sceneRules: $sceneRules, inboundPackages: $inboundPackages, diversionGroups: $diversionGroups, overridePackages: $overridePackages)';
}


}

/// @nodoc
abstract mixin class _$AutonomousRoutingCopyWith<$Res> implements $AutonomousRoutingCopyWith<$Res> {
  factory _$AutonomousRoutingCopyWith(_AutonomousRouting value, $Res Function(_AutonomousRouting) _then) = __$AutonomousRoutingCopyWithImpl;
@override @useResult
$Res call({
 AutonomousRoutingMode mode, AutonomousRoutingMode baseMode, List<AutonomousRule> rules, bool leakReminder, List<AutonomousRoutingHistoryEntry> history, bool enableSubscriptionRules, bool disableSubscriptionRules, List<DisabledSubscriptionRule> disabledSubscriptionRules, List<SceneRule> sceneRules, InboundPackageRouting inboundPackages, List<DiversionGroup> diversionGroups, List<OverridePackage> overridePackages
});




}
/// @nodoc
class __$AutonomousRoutingCopyWithImpl<$Res>
    implements _$AutonomousRoutingCopyWith<$Res> {
  __$AutonomousRoutingCopyWithImpl(this._self, this._then);

  final _AutonomousRouting _self;
  final $Res Function(_AutonomousRouting) _then;

/// Create a copy of AutonomousRouting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? baseMode = null,Object? rules = null,Object? leakReminder = null,Object? history = null,Object? enableSubscriptionRules = null,Object? disableSubscriptionRules = null,Object? disabledSubscriptionRules = null,Object? sceneRules = null,Object? inboundPackages = null,Object? diversionGroups = null,Object? overridePackages = null,}) {
  return _then(_AutonomousRouting(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AutonomousRoutingMode,baseMode: null == baseMode ? _self.baseMode : baseMode // ignore: cast_nullable_to_non_nullable
as AutonomousRoutingMode,rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<AutonomousRule>,leakReminder: null == leakReminder ? _self.leakReminder : leakReminder // ignore: cast_nullable_to_non_nullable
as bool,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<AutonomousRoutingHistoryEntry>,enableSubscriptionRules: null == enableSubscriptionRules ? _self.enableSubscriptionRules : enableSubscriptionRules // ignore: cast_nullable_to_non_nullable
as bool,disableSubscriptionRules: null == disableSubscriptionRules ? _self.disableSubscriptionRules : disableSubscriptionRules // ignore: cast_nullable_to_non_nullable
as bool,disabledSubscriptionRules: null == disabledSubscriptionRules ? _self._disabledSubscriptionRules : disabledSubscriptionRules // ignore: cast_nullable_to_non_nullable
as List<DisabledSubscriptionRule>,sceneRules: null == sceneRules ? _self._sceneRules : sceneRules // ignore: cast_nullable_to_non_nullable
as List<SceneRule>,inboundPackages: null == inboundPackages ? _self.inboundPackages : inboundPackages // ignore: cast_nullable_to_non_nullable
as InboundPackageRouting,diversionGroups: null == diversionGroups ? _self._diversionGroups : diversionGroups // ignore: cast_nullable_to_non_nullable
as List<DiversionGroup>,overridePackages: null == overridePackages ? _self._overridePackages : overridePackages // ignore: cast_nullable_to_non_nullable
as List<OverridePackage>,
  ));
}


}

// dart format on
