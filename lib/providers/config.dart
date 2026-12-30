import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/config.g.dart';

@riverpod
class AppSetting extends _$AppSetting with AutoDisposeNotifierMixin {
  @override
  AppSettingProps build() {
    return globalState.config.appSetting;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(appSetting: value);
  }

  void updateState(AppSettingProps Function(AppSettingProps state) builder) {
    state = builder(state).copyWith(minimizeOnExit: true);
  }
}

@riverpod
class WindowSetting extends _$WindowSetting with AutoDisposeNotifierMixin {
  @override
  WindowProps build() {
    return globalState.config.windowProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(windowProps: value);
  }

  void updateState(WindowProps Function(WindowProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class VpnSetting extends _$VpnSetting with AutoDisposeNotifierMixin {
  @override
  VpnProps build() {
    return globalState.config.vpnProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(vpnProps: value);
  }

  void updateState(VpnProps Function(VpnProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class NetworkSetting extends _$NetworkSetting with AutoDisposeNotifierMixin {
  @override
  NetworkProps build() {
    return globalState.config.networkProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(networkProps: value);
  }

  void updateState(NetworkProps Function(NetworkProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class ThemeSetting extends _$ThemeSetting with AutoDisposeNotifierMixin {
  @override
  ThemeProps build() {
    return globalState.config.themeProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(themeProps: value);
  }

  void updateState(ThemeProps Function(ThemeProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class Profiles extends _$Profiles with AutoDisposeNotifierMixin {
  @override
  List<Profile> build() {
    return globalState.config.profiles;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(profiles: value);
  }

  String? _getLabel(String? label, String id) {
    final realLabel = label ?? id;
    final hasDup =
        state.indexWhere(
          (element) => element.label == realLabel && element.id != id,
        ) !=
        -1;
    if (hasDup) {
      return _getLabel(utils.getOverwriteLabel(realLabel), id);
    } else {
      return label;
    }
  }

  void setProfile(Profile profile) {
    final List<Profile> profilesTemp = List.from(state);
    final index = profilesTemp.indexWhere(
      (element) => element.id == profile.id,
    );
    final updateProfile = profile.copyWith(
      label: _getLabel(profile.label, profile.id),
    );
    if (index == -1) {
      profilesTemp.add(updateProfile);
    } else {
      profilesTemp[index] = updateProfile;
    }
    state = profilesTemp;
  }

  void updateProfile(
    String profileId,
    Profile Function(Profile profile) builder,
  ) {
    final List<Profile> profilesTemp = List.from(state);
    final index = profilesTemp.indexWhere((element) => element.id == profileId);
    if (index != -1) {
      profilesTemp[index] = builder(profilesTemp[index]);
    }
    state = profilesTemp;
  }

  void deleteProfileById(String id) {
    state = state.where((element) => element.id != id).toList();
  }
}

@riverpod
class CurrentProfileId extends _$CurrentProfileId
    with AutoDisposeNotifierMixin {
  @override
  String? build() {
    return globalState.config.currentProfileId;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(currentProfileId: value);
  }
}

@riverpod
class AppDAVSetting extends _$AppDAVSetting with AutoDisposeNotifierMixin {
  @override
  DAV? build() {
    return globalState.config.dav;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(dav: value);
  }

  void updateState(DAV? Function(DAV? state) builder) {
    state = builder(state);
  }
}

@riverpod
class OverrideDns extends _$OverrideDns with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideDns;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideDns: value);
  }
}

@riverpod
class OverrideNtp extends _$OverrideNtp with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideNtp;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideNtp: value);
  }
}

@riverpod
class OverrideSniffer extends _$OverrideSniffer with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideSniffer;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideSniffer: value);
  }
}

@riverpod
class OverrideTunnel extends _$OverrideTunnel with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideTunnel;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(overrideTunnel: value);
  }
}

@riverpod
class OverrideExperimental extends _$OverrideExperimental
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.overrideExperimental;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      overrideExperimental: value,
    );
  }
}

@riverpod
class HotKeyActions extends _$HotKeyActions with AutoDisposeNotifierMixin {
  @override
  List<HotKeyAction> build() {
    return globalState.config.hotKeyActions;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(hotKeyActions: value);
  }
}

@riverpod
class ProxiesStyleSetting extends _$ProxiesStyleSetting
    with AutoDisposeNotifierMixin {
  @override
  ProxiesStyle build() {
    return globalState.config.proxiesStyle;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(proxiesStyle: value);
  }

  void updateState(ProxiesStyle Function(ProxiesStyle state) builder) {
    state = builder(state);
  }
}

@riverpod
class TrafficStatsSetting extends _$TrafficStatsSetting
    with AutoDisposeNotifierMixin {
  @override
  TrafficStatsProps build() {
    return globalState.config.trafficStatsProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(trafficStatsProps: value);
  }

  void updateState(
    TrafficStatsProps Function(TrafficStatsProps state) builder,
  ) {
    state = builder(state);
  }
}

@riverpod
class ScriptState extends _$ScriptState with AutoDisposeNotifierMixin {
  @override
  ScriptProps build() {
    return globalState.config.scriptProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(scriptProps: value);
  }

  void setScript(Script script) {
    final list = List<Script>.from(state.scripts);
    final index = list.indexWhere((item) => item.id == script.id);
    if (index != -1) {
      list[index] = script;
    } else {
      list.add(script);
    }
    state = state.copyWith(scripts: list);
  }

  void del(String id) {
    final list = List<Script>.from(state.scripts);
    final index = list.indexWhere((item) => item.label == id);
    if (index != -1) {
      unawaited(list.removeAt(index).deleteContent());
    }
    state = state.copyWith(scripts: list);
  }

  /// fix6 item 9: delete by stable id so unnamed or
  /// duplicate-labelled entries are always removable.
  void delById(String id) {
    final list = List<Script>.from(state.scripts);
    final index = list.indexWhere((item) => item.id == id);
    if (index == -1) return;
    unawaited(list.removeAt(index).deleteContent());
    state = state.copyWith(scripts: list);
  }

  bool isExits(String label) {
    return state.scripts.indexWhere((item) => item.label == label) != -1;
  }

  String getAvailableLabel(String baseLabel) {
    if (!isExits(baseLabel)) {
      return baseLabel;
    }
    var i = 1;
    while (isExits('$baseLabel$i')) {
      i++;
    }
    return '$baseLabel$i';
  }

  /// Returns whether the fetched content differed. T647:
  /// a script without a URL throws instead of the caller
  /// reporting success for a sync that never ran.
  Future<bool> syncScript(String id) async {
    final script = state.scripts.firstWhere((item) => item.id == id);
    final url = script.url;
    if (url == null || url.isEmpty) {
      throw StateError('script has no sync URL');
    }
    final res = await request.getTextResponseForUrl(url);
    final before = await script.readContent();
    setScript(await script.writeContent(res.data));
    return before != res.data;
  }
}

@riverpod
class Nodes extends _$Nodes with AutoDisposeNotifierMixin {
  @override
  List<ProxyNode> build() {
    return globalState.config.nodes;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(nodes: value);
  }

  void add(List<ProxyNode> nodes) {
    state = [...state, ...nodes];
  }

  void setNode(ProxyNode node) {
    state = [
      for (final item in state)
        if (item.id == node.id) node else item,
    ];
  }

  void remove(String id) {
    state = [
      for (final item in state)
        if (item.id != id) item,
    ];
  }
}

@riverpod
class ManagedSetting extends _$ManagedSetting with AutoDisposeNotifierMixin {
  @override
  ManagedProps build() {
    return globalState.config.managedProps;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(managedProps: value);
  }

  void updateState(ManagedProps Function(ManagedProps state) builder) {
    state = builder(state);
  }
}

@riverpod
class AutonomousRoutingSetting extends _$AutonomousRoutingSetting
    with AutoDisposeNotifierMixin {
  @override
  AutonomousRouting build() {
    return globalState.config.autonomousRouting;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(autonomousRouting: value);
  }

  void updateState(
    AutonomousRouting Function(AutonomousRouting state) builder,
  ) {
    state = builder(state);
  }
}

@riverpod
class PatchClashConfig extends _$PatchClashConfig
    with AutoDisposeNotifierMixin {
  @override
  ClashConfig build() {
    return globalState.config.patchClashConfig;
  }

  void updateState(ClashConfig? Function(ClashConfig state) builder) {
    final newState = builder(state);
    if (newState == null) {
      return;
    }
    state = newState;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(patchClashConfig: value);
  }
}

@riverpod
class NodeExcludeFilter extends _$NodeExcludeFilter
    with AutoDisposeNotifierMixin {
  @override
  String build() {
    return globalState.config.nodeExcludeFilter;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(nodeExcludeFilter: value);
  }

  void updateState(String Function(String state) builder) {
    state = builder(state);
  }
}

@riverpod
class HealthCheckTimeout extends _$HealthCheckTimeout
    with AutoDisposeNotifierMixin {
  @override
  int build() {
    return globalState.config.healthCheckTimeout;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(healthCheckTimeout: value);
  }

  void updateState(int Function(int state) builder) {
    state = builder(state);
  }
}

@riverpod
class TestInterval extends _$TestInterval with AutoDisposeNotifierMixin {
  @override
  int? build() {
    return globalState.config.testInterval;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(testInterval: value);
  }
}

@riverpod
class TestTolerance extends _$TestTolerance with AutoDisposeNotifierMixin {
  @override
  int? build() {
    return globalState.config.testTolerance;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(testTolerance: value);
  }
}

@riverpod
class WeakNetworkEnabled extends _$WeakNetworkEnabled
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.weakNetworkEnabled;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(weakNetworkEnabled: value);
  }
}

@riverpod
class DelayHistoryEnabled extends _$DelayHistoryEnabled
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.delayHistoryEnabled;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      delayHistoryEnabled: value,
    );
  }
}

@riverpod
class SmartTakeoverEnabled extends _$SmartTakeoverEnabled
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.smartTakeoverEnabled;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      smartTakeoverEnabled: value,
    );
  }
}

@riverpod
class SmartNetworkEnabled extends _$SmartNetworkEnabled
    with AutoDisposeNotifierMixin {
  @override
  bool build() {
    return globalState.config.smartNetworkEnabled;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(
      smartNetworkEnabled: value,
    );
  }
}

@riverpod
class SmartSensitivity extends _$SmartSensitivity
    with AutoDisposeNotifierMixin {
  @override
  String build() {
    return globalState.config.smartSensitivity;
  }

  @override
  onUpdate(value) {
    globalState.config = globalState.config.copyWith(smartSensitivity: value);
  }
}
