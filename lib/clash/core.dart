import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/clash/interface.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:intl/intl.dart';
import 'package:angelamihomo/state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';

@visibleForTesting
List<Group> buildGroups(String proxiesRaw) {
  final decoded = json.decode(proxiesRaw);
  if (decoded is! Map) return [];
  final names = (decoded['names'] as List? ?? const []).cast<String>();
  final types = (decoded['types'] as List? ?? const []).cast<String>();
  final rawGroups = (decoded['groups'] as List? ?? const [])
      .whereType<Map>()
      .toList();
  final nows = <String, String>{
    for (final group in rawGroups)
      if (group['now'] case final String now) group['name'] as String: now,
  };
  final members = <int, Proxy>{};
  return [
    for (final group in rawGroups)
      if (GroupTypeExtension.getGroupType(group['type'] as String? ?? '')
          case final type?)
        Group(
          type: type,
          name: group['name'] as String,
          now: group['now'] as String?,
          hidden: group['hidden'] as bool?,
          testUrl: group['testUrl'] as String?,
          icon: group['icon'] as String? ?? '',
          all: [
            for (final index in (group['all'] as List? ?? const []).cast<int>())
              if (index >= 0 && index < names.length)
                members[index] ??= Proxy(
                  name: names[index],
                  type: types[index],
                  now: nows[names[index]],
                ),
          ],
        ),
  ];
}

class ClashCore {
  static ClashCore? _instance;
  late ClashHandlerInterface clashInterface;

  ClashCore._internal() {
    if (system.isAndroid) {
      clashInterface = clashLib!;
    } else {
      clashInterface = clashService!;
    }
  }

  ClashCore._withHandler(this.clashInterface);

  /// Inject a validation transport without starting a desktop core in tests.
  @visibleForTesting
  static void setHandlerForTesting(ClashHandlerInterface handler) {
    _instance ??= ClashCore._withHandler(handler);
    _instance!.clashInterface = handler;
  }

  /// T441: swap the live core transport. Used by the Android
  /// service isolate when a root run mode is selected: the
  /// core then lives in a root process reached over the
  /// socket transport instead of the in-process FFI library.
  /// Callers must swap before the first core call.
  static void setHandler(ClashHandlerInterface handler) {
    _instance ??= ClashCore._withHandler(handler);
    _instance!.clashInterface = handler;
  }

  factory ClashCore() {
    _instance ??= ClashCore._internal();
    return _instance!;
  }

  Future<bool> preload() {
    return clashInterface.preload();
  }

  static Future<void> initGeo() async {
    final homePath = await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    if (!await homeDir.exists()) {
      await homeDir.create(recursive: true);
    }
    const geoFileNameList = [mmdbFileName, geoSiteFileName, asnFileName];
    try {
      for (final geoFileName in geoFileNameList) {
        final geoFile = File(join(homePath, geoFileName));
        if (await geoFile.exists()) continue;
        final data = await rootBundle.load('assets/data/$geoFileName');
        // Atomic seed: write beside the target and rename, so
        // a kill mid-write cannot leave a truncated geo file
        // that exists() then treats as seeded forever.
        final tempFile = File(
          '${geoFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
        );
        try {
          await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
          await tempFile.rename(geoFile.path);
        } finally {
          if (await tempFile.exists()) {
            try {
              await tempFile.delete();
            } catch (_) {}
          }
        }
      }
      await syncBundleMRS(homePath);
    } catch (e) {
      exit(0);
    }
    try {
      final legacyConfigFile = File(join(homePath, 'config.yaml'));
      if (await legacyConfigFile.exists()) {
        await legacyConfigFile.delete();
      }
    } catch (_) {}
  }

  @visibleForTesting
  static Future<void> syncBundleMRS(String homePath) async {
    final bundleFile = File(join(homePath, bundleMRSFileName));
    final versionFile = File(join(homePath, '$bundleMRSFileName.version'));
    final packageInfo = globalState.packageInfo;
    final version = '${packageInfo.version}+${packageInfo.buildNumber}';
    final exists = await bundleFile.exists();
    if (exists &&
        await versionFile.exists() &&
        await versionFile.readAsString() == version) {
      return;
    }
    final tempFile = File(
      '${bundleFile.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      final data = await rootBundle.load('assets/data/$bundleMRSFileName');
      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await tempFile.rename(bundleFile.path);
      await versionFile.writeAsString(version, flush: true);
    } catch (e) {
      if (!exists) rethrow;
      commonPrint.warn('Failed to refresh $bundleMRSFileName: $e');
    } finally {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  Future<bool> init() async {
    await initGeo();
    final homeDirPath = await appPath.homeDirPath;
    return await clashInterface.init(
      InitParams(homeDir: homeDirPath, version: globalState.appState.version),
    );
  }

  Future<bool> setState(CoreState state) async {
    return await clashInterface.setState(state);
  }

  Future<void> shutdown() async {
    await clashInterface.shutdown();
  }

  FutureOr<bool> get isInit => clashInterface.isInit;

  /// T602 F-13: when a [SetupParams] points at a stored profile
  /// file and no scripted config overrides it, the core must be
  /// handed a plaintext materialization instead of the encrypted
  /// at-rest file (see ProfileFileStore.withCoreProfileFile). A
  /// scripted config makes the core ignore the profile path, so it
  /// is passed through untouched.
  Future<T> _withSetupProfile<T>(
    SetupParams params,
    Future<T> Function(SetupParams params) run,
  ) {
    if (params.scriptedConfig.isNotEmpty || params.profilePath.isEmpty) {
      return run(params);
    }
    return profileFileStore.withCoreProfileFile(
      params.profilePath,
      (corePath) => run(params.copyWith(profilePath: corePath)),
    );
  }

  FutureOr<String> validateConfig(
    String data, {
    String? ageSecretKey,
    SetupParams? setup,
  }) {
    if (setup == null) {
      return clashInterface.validateConfig(data, ageSecretKey: ageSecretKey);
    }
    return _withSetupProfile(
      setup,
      (effective) async => clashInterface.validateConfig(
        data,
        ageSecretKey: ageSecretKey,
        setup: effective,
      ),
    );
  }

  /// combined37: patch-pipeline verdict for any profile —
  /// validation message plus how many of its rules the patch
  /// retargets off DIRECT. Unlike setup, this works for
  /// non-current profiles and does not disturb the prepared
  /// setup cache, so identical converter profiles report the
  /// same count whether or not they were ever made current.
  Future<
    ({
      String message,
      int directRulesRetargeted,
      List<UserRuleNotApplied> userRulesNotApplied,
      int subscriptionRulesDisabled,
    })
  >
  validateConfigReport(SetupParams setup) async {
    final raw = await _withSetupProfile(
      setup,
      (effective) async =>
          clashInterface.validateConfig('', setup: effective, report: true),
    );
    final decoded = json.decode(raw);
    if (decoded is! Map) {
      throw FormatException('validateConfig report: $raw');
    }
    return (
      message: decoded['message']?.toString() ?? '',
      directRulesRetargeted:
          (decoded['direct-rules-retargeted'] as num?)?.toInt() ?? 0,
      userRulesNotApplied: UserRuleNotApplied.listFromJson(
        decoded['user-rules-not-applied'],
      ),
      subscriptionRulesDisabled:
          (decoded['subscription-rules-disabled'] as num?)?.toInt() ?? 0,
    );
  }

  Future<String> importProfile({
    required String source,
    required String output,
    List<String>? encodings,
    required String ageSecretKey,
    required bool validate,
    SetupParams? setup,
  }) async {
    final message = await clashInterface.importProfile(
      json.encode({
        'source': source,
        'output': output,
        'decompress': encodings != null,
        'encodings': encodings ?? const <String>[],
        'age-secret-key': ageSecretKey,
        'validate': validate,
        'setup': ?setup,
      }),
    );
    if (message.isEmpty) {
      // The core writes the imported profile in plaintext; encrypt
      // it in place before it counts as stored (T602 F-13).
      await profileFileStore.protectCoreOutputFile(output);
    }
    return message;
  }

  Future<String> getRuntimeConfig(SetupParams setupParams) async {
    final res = await _withSetupProfile(
      setupParams,
      (effective) => clashInterface.getRuntimeConfig(effective),
    );
    if (res.isError) {
      throw res.message;
    }
    return res.data?.toString() ?? '';
  }

  Future<void> exportConfig(
    String id,
    String output, {
    String? ageSecretKey,
    bool expandProviders = false,
    bool refresh = false,
  }) async {
    final profilePath = await appPath.getProfilePath(id);
    final providersPath = expandProviders
        ? await appPath.getProvidersDirPath(id)
        : null;
    final res = await profileFileStore.withCoreProfileFile(
      profilePath,
      (corePath) => clashInterface.exportConfig(
        corePath,
        output,
        ageSecretKey: ageSecretKey,
        providersPath: providersPath,
        refresh: refresh,
      ),
    );
    if (res.isError) {
      throw res.message;
    }
  }

  Future<BundleReport> mergeProfiles({
    required String output,
    required List<({String prefix, String path})> members,
    SetupParams? setup,
  }) async {
    final res = await clashInterface.mergeProfiles(
      json.encode({
        'output': output,
        'members': [
          for (final member in members)
            {'prefix': member.prefix, 'path': member.path},
        ],
        'setup': ?setup,
      }),
    );
    if (res.isError) {
      throw res.message;
    }
    // The core writes the merged profile in plaintext; encrypt it
    // in place before it counts as stored (T602 F-13). The setup
    // params need no materialization here: the core validates the
    // merged output through its own temp file, not the output path.
    await profileFileStore.protectCoreOutputFile(output);
    return BundleReport.fromJson(json.decode(res.data as String));
  }

  FutureOr<String> decryptAgeConfig(String data, String ageSecretKey) {
    return clashInterface.decryptAgeConfig(data, ageSecretKey);
  }

  Future<String> updateConfig(UpdateParams updateParams) async {
    return await clashInterface.updateConfig(updateParams);
  }

  Future<SetupResult> setupConfig(SetupParams setupParams) async {
    return _withSetupProfile(
      setupParams,
      (effective) => clashInterface.setupConfig(effective),
    );
  }

  /// Raw Android VPN options fingerprint (T628); empty when the
  /// transport cannot provide it (desktop, unconfigured core).
  Future<String> getAndroidVpnOptionsRaw() async {
    final handler = clashInterface;
    if (handler is AndroidClashInterface) {
      try {
        return await (handler as AndroidClashInterface)
            .getAndroidVpnOptionsRaw();
      } catch (_) {
        return '';
      }
    }
    return '';
  }

  Future<List<Group>> getProxiesGroups() async {
    final proxiesRaw = await clashInterface.getProxies();
    if (proxiesRaw.isEmpty) return [];
    return Isolate.run<List<Group>>(() => buildGroups(proxiesRaw));
  }

  FutureOr<String> changeProxy(ChangeProxyParams changeProxyParams) async {
    return await clashInterface.changeProxy(changeProxyParams);
  }

  Future<Mode> getMode() async {
    final modeStr = await clashInterface.getMode();
    return Mode.values.firstWhere(
      (m) => m.name == modeStr.toLowerCase(),
      orElse: () => Mode.rule,
    );
  }

  Future<List<TrackerInfo>> getConnections() async {
    final res = await clashInterface.getConnections();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<TrackerInfo>>(() {
        final connectionsRaw = json.decode(res) as List? ?? [];
        return connectionsRaw.map((e) => TrackerInfo.fromJson(e)).toList();
      });
    } catch (e) {
      commonPrint.warn('Failed to parse connections: $e');
      return [];
    }
  }

  ConnectionsSummary _connectionsSummary = const ConnectionsSummary();
  DateTime? _connectionsSummaryAt;

  Future<ConnectionsSummary> getConnectionsSummary({Duration? maxAge}) async {
    final at = _connectionsSummaryAt;
    if (maxAge != null &&
        at != null &&
        DateTime.now().difference(at) < maxAge) {
      return _connectionsSummary;
    }
    final res = await clashInterface.getConnectionsSummary();
    var summary = const ConnectionsSummary();
    if (res.isNotEmpty) {
      final decoded = json.decode(res);
      if (decoded is Map) {
        summary = ConnectionsSummary.fromJson(
          Map<String, Object?>.from(decoded),
        );
      }
    }
    _connectionsSummary = summary;
    _connectionsSummaryAt = DateTime.now();
    return summary;
  }

  void _forget(FutureOr<Object?> request, String name) {
    Future.value(request).then<void>(
      (_) {},
      onError: (Object e) => commonPrint.debug('$name ignored: $e'),
    );
  }

  void setForeground(bool value) {
    _forget(clashInterface.setForeground(value), 'setForeground');
  }

  // T647 M6: close/clear/flush return the core's bool so the
  // UI can tell a real close from a refused one instead of
  // fire-and-forget.
  Future<bool> closeConnection(String id) async {
    return await clashInterface.closeConnection(id);
  }

  Future<bool> closeConnections() async {
    return await clashInterface.closeConnections();
  }

  Future<bool> clearDelayHistory() async {
    try {
      return await clashInterface.clearDelayHistory();
    } catch (_) {
      return false;
    }
  }

  Future<void> closeGroupConnections(String groupName) async {
    await clashInterface.closeGroupConnections(groupName);
  }

  Future<List<String>> getDialerDependents(String groupName) async =>
      await clashInterface.getDialerDependents(groupName);

  Future<bool> checkDialerUdp(String name) async =>
      await clashInterface.checkDialerUdp(name);

  void resetConnections() {
    _forget(clashInterface.resetConnections(), 'resetConnections');
  }

  Future<List<ExternalProvider>> getExternalProviders() async {
    final externalProvidersRawString = await clashInterface
        .getExternalProviders();
    if (externalProvidersRawString.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<ExternalProvider>>(() {
        final externalProviders =
            (json.decode(externalProvidersRawString) as List<dynamic>)
                .map((item) => ExternalProvider.fromJson(item))
                .toList();
        return externalProviders;
      });
    } catch (e) {
      commonPrint.warn('Failed to parse external providers: $e');
      return [];
    }
  }

  Future<ExternalProvider?> getExternalProvider(
    String externalProviderName,
  ) async {
    final externalProvidersRawString = await clashInterface.getExternalProvider(
      externalProviderName,
    );
    if (externalProvidersRawString.isEmpty) {
      return null;
    }
    try {
      return ExternalProvider.fromJson(json.decode(externalProvidersRawString));
    } catch (e) {
      commonPrint.warn('Failed to parse external provider: $e');
      return null;
    }
  }

  Future<String> updateGeoData(UpdateGeoDataParams params) {
    return clashInterface.updateGeoData(params);
  }

  Future<String> sideLoadExternalProvider({
    required String providerName,
    required String data,
  }) {
    return clashInterface.sideLoadExternalProvider(
      providerName: providerName,
      data: data,
    );
  }

  Future<String> updateExternalProvider({required String providerName}) async {
    return clashInterface.updateExternalProvider(providerName);
  }

  Future<String> parseExternalProviderContent(String providerName) {
    return clashInterface.parseExternalProviderContent(providerName);
  }

  Future<void> startListener() async {
    if (!await clashInterface.startListener()) {
      throw StateError(
        'Proxy listener failed to start; check the configured ports.',
      );
    }
  }

  Future<void> stopListener() async {
    await clashInterface.stopListener();
  }

  Future<Delay> getDelay(String url, String proxyName) async {
    final data = await clashInterface.asyncTestDelay(url, proxyName);
    if (data.isEmpty) {
      throw Exception('Empty delay response');
    }
    try {
      return Delay.fromJson(json.decode(data));
    } catch (e) {
      commonPrint.warn('Failed to parse delay: $e');
      rethrow;
    }
  }

  Future<List<Delay>> getDelays(
    List<({String name, String url})> targets, {
    required int concurrency,
  }) async {
    if (targets.isEmpty) return const [];
    final effective = concurrency.clamp(1, maxDelayTestConcurrency);
    final rounds = (targets.length / effective).ceil();
    final data = await clashInterface.asyncTestDelays(
      json.encode({
        'targets': [
          for (final target in targets)
            {'name': target.name, 'url': target.url},
        ],
        'timeout': httpTimeoutDuration.inMilliseconds,
        'concurrency': effective,
      }),
      (httpTimeoutDuration + const Duration(seconds: 1)) * rounds +
          const Duration(seconds: 10),
    );
    if (data.isEmpty) return const [];
    final decoded = json.decode(data);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map) Delay.fromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<Map<String, dynamic>> getConfig(
    String id, {
    String? ageSecretKey,
    List<String> disabledGroups = const [],
    bool snippet = false,
  }) async {
    final profilePath = await appPath.getProfilePath(id);
    final res = await profileFileStore.withCoreProfileFile(
      profilePath,
      (corePath) => clashInterface.getConfig(
        corePath,
        ageSecretKey: ageSecretKey,
        disabledGroups: disabledGroups,
        snippet: snippet,
      ),
    );
    if (res.isSuccess) {
      final data = res.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      return <String, dynamic>{};
    } else {
      throw res.message;
    }
  }

  Future<Traffic> getTraffic() async {
    final trafficString = await clashInterface.getTraffic();
    if (trafficString.isEmpty) {
      return Traffic();
    }
    try {
      return Traffic.fromMap(json.decode(trafficString));
    } catch (e) {
      commonPrint.warn('Failed to parse traffic: $e');
      return Traffic();
    }
  }

  Future<IpInfo?> getCountryCode(String ip) async {
    final countryCode = await clashInterface.getCountryCode(ip);
    if (countryCode.isEmpty) {
      return null;
    }
    return IpInfo(ip: ip, countryCode: countryCode);
  }

  // AngelaMihomo (chain.26, T100): local GeoIP/ASN enrichment served
  // by the core from its bundled databases. Returns null when the core
  // has nothing for this IP; never performs a network request.
  Future<IpInfo?> getIpGeo(String ip) async {
    final raw = await clashInterface.getIpGeo(ip);
    if (raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final countryCode = decoded['countryCode']?.toString() ?? '';
      if (countryCode.isEmpty) return null;
      final asnNumber = decoded['asn']?.toString() ?? '';
      final org = decoded['org']?.toString() ?? '';
      // T194: region/city from the project-hosted city database; the
      // core only sends them when its country agrees with the kernel
      // country database, so they are safe to surface as-is.
      final region = decoded['region']?.toString() ?? '';
      final city = decoded['city']?.toString() ?? '';
      return IpInfo(
        ip: ip,
        countryCode: countryCode,
        province: region.isEmpty ? null : region,
        city: city.isEmpty ? null : city,
        asn: asnNumber.isEmpty ? null : 'AS$asnNumber',
        asName: org.isEmpty ? null : org,
        isp: org.isEmpty ? null : org,
      );
    } catch (_) {
      return null;
    }
  }

  Future<({Traffic now, Traffic total})> getTrafficSnapshot() async {
    final value = await clashInterface.getTrafficSnapshot();
    if (value.isNotEmpty) {
      try {
        final decoded = json.decode(value) as Map<String, dynamic>;
        return (
          now: Traffic.fromMap(decoded['now'] as Map<String, dynamic>),
          total: Traffic.fromMap(decoded['total'] as Map<String, dynamic>),
        );
      } catch (e) {
        commonPrint.warn('Failed to parse traffic snapshot: $e');
      }
    }
    return (now: Traffic(), total: Traffic());
  }

  Future<int> getMemory() async {
    final value = await clashInterface.getMemory();
    if (value.isEmpty) {
      return 0;
    }
    return int.parse(value);
  }

  Future<CoreStatus?> getCoreStatus() async {
    final value = await clashInterface.getCoreStatus();
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return CoreStatus.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<List<CoreInterface>> getInterfaces() async {
    final value = await clashInterface.getInterfaces();
    if (value.isEmpty) {
      return [];
    }
    final decoded = json.decode(value);
    if (decoded is! List) {
      return [];
    }
    return [
      for (final item in decoded)
        if (item is Map)
          CoreInterface.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  SpeedTestState? _decodeSpeedTestState(String value) {
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return SpeedTestState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<SpeedTestState?> startSpeedTest({
    required SpeedTestSettings settings,
    required String proxy,
  }) async {
    final value = await clashInterface.startSpeedTest(
      json.encode(settings.toParams(proxy)),
    );
    return _decodeSpeedTestState(value);
  }

  Future<SpeedTestState?> probeSpeedTest({
    required SpeedTestSettings settings,
    required String proxy,
  }) async {
    final isZh = Intl.getCurrentLocale().toLowerCase().startsWith('zh');
    final value = await clashInterface.probeSpeedTest(
      json.encode({...settings.toParams(proxy), 'lang': isZh ? 'zh-CN' : ''}),
    );
    return _decodeSpeedTestState(value);
  }

  Future<List<SpeedTestNode>> getSpeedTestServers({
    required String proxy,
    String search = '',
  }) async {
    final value = await clashInterface.getSpeedTestServers(
      json.encode({'proxy': proxy, 'search': search}),
    );
    if (value.isEmpty) return const [];
    final decoded = json.decode(value);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map)
          SpeedTestNode.fromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<void> cancelSpeedTest() async {
    await clashInterface.cancelSpeedTest();
  }

  Future<StunTestState?> startStunTest({
    required String server,
    required String proxy,
  }) async {
    final value = await clashInterface.startStunTest(
      json.encode({'server': server, 'proxy': proxy}),
    );
    if (value.isEmpty) {
      return null;
    }
    final decoded = json.decode(value);
    if (decoded is! Map) {
      return null;
    }
    return StunTestState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelStunTest() async {
    await clashInterface.cancelStunTest();
  }

  Future<IperfServerInfo> startIperfServer(int port) async {
    final value = await clashInterface.startIperfServer(
      json.encode({'port': port}),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return const IperfServerInfo(error: 'listen');
    return IperfServerInfo.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> stopIperfServer() async {
    await clashInterface.stopIperfServer();
  }

  Future<IperfState?> startIperfClient({
    required List<String> hosts,
    required int port,
    required IperfOptions options,
  }) async {
    final value = await clashInterface.startIperfClient(
      json.encode({
        'hosts': hosts,
        'port': port,
        'protocol': options.protocol.name,
        'direction': options.direction.name,
        'parallel': options.parallel,
        'duration': options.duration,
        'bandwidth': options.protocol == IperfProtocol.udp
            ? options.bandwidth * 1e6
            : 0,
      }),
      Duration(seconds: options.duration + 45),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return null;
    return IperfState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelIperfClient() async {
    await clashInterface.cancelIperfClient();
  }

  Future<LocalPingState?> startLocalPing({
    required String target,
    required LocalPingOptions options,
  }) async {
    final value = await clashInterface.startLocalPing(
      json.encode({
        'target': target,
        'protocol': options.protocol.name,
        'port': options.port,
        'count': options.count,
        'interval': options.interval,
        'size': options.size,
      }),
      Duration(milliseconds: options.count * options.interval) +
          const Duration(seconds: 30),
    );
    final decoded = value.isEmpty ? null : json.decode(value);
    if (decoded is! Map) return null;
    return LocalPingState.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> cancelLocalPing() async {
    await clashInterface.cancelLocalPing();
  }

  Future<Map<String, Object?>> _toolboxJson(
    ActionMethod method, {
    String data = '',
  }) async {
    final value = await clashInterface.toolboxInvoke(method, data: data);
    if (value.isEmpty) return {};
    final decoded = json.decode(value);
    return decoded is Map ? Map<String, Object?>.from(decoded) : {};
  }

  Future<Map<String, Object?>> parseNodes(String text) =>
      _toolboxJson(ActionMethod.parseNodes, data: text);

  Future<Map<String, Object?>> testNode(
    Map<String, dynamic> proxy, {
    String? dialer,
  }) => _toolboxJson(
    ActionMethod.testNode,
    data: json.encode({'proxy': proxy, 'dialer': ?dialer}),
  );

  Future<Map<String, Object?>> registerWarp() =>
      _toolboxJson(ActionMethod.registerWarp);

  /// Register this device's WARP MASQUE relay credential (the
  /// chain's automatic middle hop). Returns {proxy, id, token} or
  /// {error}; the credential is stored encrypted on-device only.
  /// [via] is the chain entry proxy/group name: registration rides
  /// the entry node itself (core falls back to DIRECT), never the
  /// rules-selected unassembled chain — that hop is the broken
  /// ws-entry -> WireGuard-exit path and deadlocks registration
  /// on a TLS handshake (combined19).
  Future<Map<String, Object?>> registerWarpMasque({String? via}) =>
      _toolboxJson(
        ActionMethod.registerWarpMasque,
        data: json.encode({'via': ?via}),
      );

  /// Built-in Tailscale entry status (core/tailscale_status.go).
  /// The core bounds the wait itself (first login included);
  /// the toolbox timeout above it is only a backstop.
  Future<Map<String, Object?>> getTailscaleStatus() =>
      _toolboxJson(ActionMethod.getTailscaleStatus);

  /// Log this device out of the tailnet (core bridge).
  /// Returns `{ok, error}`; the caller re-reads status after.
  Future<Map<String, Object?>> logoutTailscale() =>
      _toolboxJson(ActionMethod.logoutTailscale);

  /// Ping one tailnet peer by address. Returns
  /// `{ok, latency-ms, endpoint, derp-region, peer-relay, error}`
  /// with fields possibly absent.
  Future<Map<String, Object?>> pingTailscalePeer(String ip) => _toolboxJson(
    ActionMethod.pingTailscalePeer,
    data: json.encode({'ip': ip}),
  );

  Future<RouteTraceResult> routeTrace({
    required String target,
    required String network,
    required int port,
  }) async => RouteTraceResult.fromJson(
    await _toolboxJson(
      ActionMethod.routeTrace,
      data: json.encode({'target': target, 'network': network, 'port': port}),
    ),
  );

  Future<DnsQueryResult> dnsQuery({
    required String domain,
    required String type,
    required String mode,
    String server = '',
  }) async => DnsQueryResult.fromJson(
    await _toolboxJson(
      ActionMethod.dnsQuery,
      data: json.encode({
        'domain': domain,
        'type': type,
        'mode': mode,
        'server': server,
      }),
    ),
  );

  Future<MrsPrepareResult> mrsPrepare() async =>
      MrsPrepareResult.fromJson(await _toolboxJson(ActionMethod.mrsPrepare));

  Future<MrsLookupResult> mrsLookup(
    String target, {
    bool resolve = true,
  }) async => MrsLookupResult.fromJson(
    await _toolboxJson(
      ActionMethod.mrsLookup,
      data: json.encode({'target': target, 'resolve': resolve}),
    ),
  );

  Future<String> mrsDump(String file) =>
      clashInterface.toolboxInvoke(ActionMethod.mrsDump, data: file);

  Future<void> cancelMrsLookup() async {
    await clashInterface.toolboxInvoke(ActionMethod.cancelMrsLookup);
  }

  Future<TrafficStatsResult> getTrafficStats({
    required String start,
    required String end,
    int top = 50,
    String host = '',
  }) async => TrafficStatsResult.fromJson(
    await _toolboxJson(
      ActionMethod.getTrafficStats,
      data: json.encode({'start': start, 'end': end, 'top': top, 'host': host}),
    ),
  );

  Future<void> clearTrafficStats() async {
    await clashInterface.toolboxInvoke(ActionMethod.clearTrafficStats);
  }

  Future<String> storeGet(StoreSpace space, String key) =>
      clashInterface.toolboxInvoke(
        ActionMethod.storeGet,
        data: json.encode({'ns': space.name, 'key': key}),
      );

  Future<bool> storeSet(
    StoreSpace space,
    String key,
    Object data, {
    int? time,
  }) async =>
      await clashInterface.toolboxInvoke(
        ActionMethod.storeSet,
        data: json.encode({
          'ns': space.name,
          'key': key,
          'data': data,
          'time': ?time,
        }),
      ) ==
      'true';

  Future<String> storeList(StoreSpace space) =>
      clashInterface.toolboxInvoke(ActionMethod.storeList, data: space.name);

  Future<void> storeClear(StoreSpace space) async {
    await clashInterface.toolboxInvoke(
      ActionMethod.storeClear,
      data: space.name,
    );
  }

  int _toolProxyUsers = 0;

  Future<int> startToolProxy({bool acquire = true}) async {
    if (acquire) _toolProxyUsers++;
    final value = await clashInterface.toolboxInvoke(
      ActionMethod.startToolProxy,
    );
    return int.tryParse(value) ?? 0;
  }

  String toolProxyRoute(String proxyName, int port) {
    final user = utf8
        .encode(proxyName)
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return 'PROXY $user:x@127.0.0.1:$port';
  }

  Future<void> stopToolProxy() async {
    if (_toolProxyUsers > 0) _toolProxyUsers--;
    if (_toolProxyUsers > 0) return;
    await clashInterface.toolboxInvoke(ActionMethod.stopToolProxy);
  }

  Future<AgeCryptResult> ageCrypt({
    required bool encrypt,
    required String data,
    required List<String> keys,
  }) async => AgeCryptResult.fromJson(
    await _toolboxJson(
      ActionMethod.ageCrypt,
      data: json.encode({
        'mode': encrypt ? 'encrypt' : 'decrypt',
        'data': data,
        'keys': keys,
      }),
    ),
  );

  void resetTraffic() {
    clashInterface.resetTraffic();
  }

  void startLog() {
    clashInterface.startLog();
  }

  void stopLog() {
    clashInterface.stopLog();
  }

  Future<List<Log>> getLogs() async {
    final res = await clashInterface.getLogs();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<Log>>(() {
        final logsRaw = json.decode(res) as List? ?? [];
        return logsRaw.map((e) => Log.core(e)).toList();
      });
    } catch (e) {
      commonPrint.warn('Failed to parse logs: $e');
      return [];
    }
  }

  Future<bool> clearLogs() async {
    return await clashInterface.clearLogs();
  }

  Future<List<TrackerInfo>> getRequests() async {
    final res = await clashInterface.getRequests();
    if (res.isEmpty) {
      return [];
    }
    try {
      return await Isolate.run<List<TrackerInfo>>(() {
        final requestsRaw = json.decode(res) as List? ?? [];
        return requestsRaw.map((e) => TrackerInfo.fromJson(e)).toList();
      });
    } catch (e) {
      commonPrint.warn('Failed to parse requests: $e');
      return [];
    }
  }

  void startTrackRequests() {
    clashInterface.startTrackRequests();
  }

  void stopTrackRequests() {
    clashInterface.stopTrackRequests();
  }

  Future<bool> clearRequests() async {
    return await clashInterface.clearRequests();
  }

  Future<void> requestGc({
    bool forceFreeOSMemory = false,
    bool purge = true,
  }) async {
    await clashInterface.forceGc(
      forceFreeOSMemory: forceFreeOSMemory,
      purge: purge,
    );
  }

  Future<bool> flushFakeIP() async {
    return await clashInterface.flushFakeIP();
  }

  Future<bool> flushDnsCache() async {
    return await clashInterface.flushDnsCache();
  }

  Future<Map<String, String>> generateAgeKeyPair({bool hybrid = false}) {
    return clashInterface.generateAgeKeyPair(hybrid: hybrid);
  }

  Future<Result<String>> convertAgeSecretKeyToPublicKey(String secretKey) {
    return clashInterface.convertAgeSecretKeyToPublicKey(secretKey);
  }

  Future<void> destroy() async {
    await clashInterface.destroy();
  }
}

final clashCore = ClashCore();
