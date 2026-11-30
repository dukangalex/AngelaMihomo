import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'constant.dart';
import 'backup_recovery.dart';
import 'path.dart';
import 'print.dart';
import 'utils.dart';

class Preferences {
  static Preferences? _instance;
  Completer<SharedPreferences?> sharedPreferencesCompleter = Completer();

  Future<bool> get isInit async =>
      await sharedPreferencesCompleter.future != null;

  Preferences._internal() {
    if (appPath.isPortable) {
      SharedPreferencesStorePlatform.instance = _FilePreferencesStore(
        appPath.sharedPreferencesPath,
      );
    }
    SharedPreferences.getInstance()
        .then((value) => sharedPreferencesCompleter.complete(value))
        .onError((_, _) => sharedPreferencesCompleter.complete(null));
  }

  factory Preferences() {
    _instance ??= Preferences._internal();
    return _instance!;
  }

  Future<ClashConfig?> getClashConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    final clashConfigString = preferences?.getString(clashConfigKey);
    if (clashConfigString == null) return null;
    try {
      final clashConfigMap = json.decode(clashConfigString);
      return ClashConfig.fromJson(clashConfigMap);
    } catch (e, stackTrace) {
      commonPrint.error(
        'Failed to parse clash config from preferences: $e\n$stackTrace',
      );
      return null;
    }
  }

  Config? _pendingConfig;
  Config? _lastConfig;
  String? _lastSaved;
  Future<bool>? _saving;

  Future<String?> _readText(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      return content.isEmpty ? null : content;
    } catch (_) {
      return null;
    }
  }

  Future<Config?> _parseConfig(String? content, String source) async {
    if (content == null) return null;
    try {
      final decoded = json.decode(content);
      if (decoded is! Map<String, dynamic>) return null;
      await _unprotectConfigSecrets(decoded);
      final config = Config.compatibleFromJson(decoded);
      final migrated = await _applyBandLayoutMigration(config);
      return await _applyConnectivityCardMigration(migrated);
    } catch (e, stackTrace) {
      commonPrint.error('Failed to parse config from $source: $e\n$stackTrace');
      return null;
    }
  }

  /// T386: the readout band absorbs the traffic / memory /
  /// intranet / connections tiles (the user's ruling: the four
  /// cards go, their functions live in the band). The default
  /// layouts have been band-only since T371, but layouts saved
  /// before that still carry the four tiles, so a stored layout
  /// is migrated exactly once: the four are stripped from all
  /// three layout lists, everything else keeps its saved order,
  /// and a preferences flag marks the migration done. The tiles
  /// stay in the catalog — a layout edited after the migration
  /// (including re-adding any of the four) is never touched
  /// again. The size tables are deliberately left alone, so a
  /// re-added tile comes back at its saved size.
  static const bandLayoutMigrationKey = 't386BandLayoutMerged';

  static const bandMergedTiles = {
    DashboardWidget.trafficUsage,
    DashboardWidget.intranetIp,
    DashboardWidget.memoryInfo,
    DashboardWidget.connectionsCount,
  };

  @visibleForTesting
  static List<DashboardWidget> stripBandMergedTiles(
    List<DashboardWidget> widgets,
  ) {
    return [
      for (final widget in widgets)
        if (!bandMergedTiles.contains(widget)) widget,
    ];
  }

  Future<Config> _applyBandLayoutMigration(Config config) async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      if (preferences == null) return config;
      if (preferences.getBool(bandLayoutMigrationKey) == true) return config;
      final setting = config.appSetting;
      final migrated = config.copyWith(
        appSetting: setting.copyWith(
          dashboardWidgets: stripBandMergedTiles(setting.dashboardWidgets),
          mobileDashboardWidgets: stripBandMergedTiles(
            setting.mobileDashboardWidgets,
          ),
          desktopDashboardWidgets: stripBandMergedTiles(
            setting.desktopDashboardWidgets,
          ),
        ),
      );
      await preferences.setBool(bandLayoutMigrationKey, true);
      return migrated;
    } catch (_) {
      // A failed migration must never cost the user their
      // config: load it as saved and try again next launch.
      return config;
    }
  }

  /// T388: the connectivity test card joins the shipped
  /// defaults; stored layouts gain it exactly once, inserted
  /// right after the readout band (the end of the list when
  /// the band is absent). Same one-shot discipline as T386:
  /// the flag is set on the first pass whether or not a given
  /// list needed the insert, and a user who later removes the
  /// card never gets it back from this migration.
  static const connectivityCardMigrationKey = 't388ConnectivityCardAdded';

  @visibleForTesting
  static List<DashboardWidget> ensureConnectivityCard(
    List<DashboardWidget> widgets,
  ) {
    if (widgets.contains(DashboardWidget.connectivityTest)) return widgets;
    final bandIndex = widgets.indexOf(DashboardWidget.readoutBand);
    if (bandIndex < 0) return [...widgets, DashboardWidget.connectivityTest];
    return [
      ...widgets.sublist(0, bandIndex + 1),
      DashboardWidget.connectivityTest,
      ...widgets.sublist(bandIndex + 1),
    ];
  }

  Future<Config> _applyConnectivityCardMigration(Config config) async {
    try {
      final preferences = await sharedPreferencesCompleter.future;
      if (preferences == null) return config;
      if (preferences.getBool(connectivityCardMigrationKey) == true) {
        return config;
      }
      final setting = config.appSetting;
      final migrated = config.copyWith(
        appSetting: setting.copyWith(
          dashboardWidgets: ensureConnectivityCard(setting.dashboardWidgets),
          mobileDashboardWidgets: ensureConnectivityCard(
            setting.mobileDashboardWidgets,
          ),
          desktopDashboardWidgets: ensureConnectivityCard(
            setting.desktopDashboardWidgets,
          ),
        ),
      );
      await preferences.setBool(connectivityCardMigrationKey, true);
      return migrated;
    } catch (_) {
      return config;
    }
  }

  /// T249: the config file at rest must not be the weakest copy of
  /// the user's credentials. The backup export has always encrypted
  /// the WebDAV credentials (and the whole archive can be password
  /// protected), while config.json itself held the same secrets —
  /// plus every subscription URL — in plaintext. The sensitive
  /// fields below are now stored encrypted with the per-install key
  /// (utils.encryptSecret, AES-256-GCM, ENC2~ form), the same
  /// machinery the backup export uses:
  ///
  /// - `dav.user` / `dav.password` (mirrors the export's set)
  /// - `appSetting.backupPassword`
  /// - `profiles[].url` (subscription URLs carry access tokens)
  ///
  /// Reading is liberal: only ENC~/ENC2~ values are transformed, so
  /// config files written by older builds (all plaintext) load
  /// unchanged and are rewritten protected on the next save. A value
  /// that cannot be decrypted on this install (foreign key) is
  /// dropped to empty with a warning rather than crashing the load;
  /// a failure to encrypt on save falls back to plaintext for that
  /// field with a warning — protecting the secret never costs the
  /// user their whole configuration.
  Future<void> _protectConfigSecrets(Map<String, dynamic> json) async {
    Future<String> protect(Object? value) async {
      if (value is! String || value.isEmpty) {
        return value is String ? value : '';
      }
      try {
        return await utils.encryptSecret(value);
      } catch (e) {
        commonPrint.warn('Failed to encrypt a config secret: $e');
        return value;
      }
    }

    final dav = json['dav'];
    if (dav is Map<String, dynamic>) {
      if (dav['user'] is String) dav['user'] = await protect(dav['user']);
      if (dav['password'] is String) {
        dav['password'] = await protect(dav['password']);
      }
    }
    final appSetting = json['appSetting'];
    if (appSetting is Map<String, dynamic> &&
        appSetting['backupPassword'] is String) {
      appSetting['backupPassword'] = await protect(
        appSetting['backupPassword'],
      );
    }
    final profiles = json['profiles'];
    if (profiles is List) {
      for (final profile in profiles) {
        if (profile is Map<String, dynamic> && profile['url'] is String) {
          profile['url'] = await protect(profile['url']);
        }
      }
    }
  }

  Future<void> _unprotectConfigSecrets(Map<String, dynamic> json) async {
    Future<String> unprotect(Object? value, String field) async {
      if (value is! String || value.isEmpty) {
        return value is String ? value : '';
      }
      final clear = await utils.decryptSecret(value);
      if (clear == null) {
        commonPrint.warn(
          'A stored $field could not be decrypted on this install; '
          'treating it as unset.',
        );
        return '';
      }
      return clear;
    }

    final dav = json['dav'];
    if (dav is Map<String, dynamic>) {
      if (dav['user'] is String) {
        dav['user'] = await unprotect(dav['user'], 'WebDAV user');
      }
      if (dav['password'] is String) {
        dav['password'] = await unprotect(dav['password'], 'WebDAV password');
      }
    }
    final appSetting = json['appSetting'];
    if (appSetting is Map<String, dynamic> &&
        appSetting['backupPassword'] is String) {
      appSetting['backupPassword'] = await unprotect(
        appSetting['backupPassword'],
        'backup password',
      );
    }
    final profiles = json['profiles'];
    if (profiles is List) {
      for (final profile in profiles) {
        if (profile is Map<String, dynamic> && profile['url'] is String) {
          profile['url'] = await unprotect(profile['url'], 'subscription URL');
        }
      }
    }
  }

  Future<void> _writeAtomic(String path, String content) async {
    final temp = File('$path.${DateTime.now().microsecondsSinceEpoch}.tmp');
    await temp.parent.create(recursive: true);
    await temp.writeAsString(content, flush: true);
    try {
      await temp.rename(path);
    } catch (_) {
      await temp.copy(path);
      await temp.delete();
    }
  }

  Future<void> _syncFlag(
    SharedPreferences? preferences,
    String key,
    bool value,
  ) async {
    if (preferences == null || preferences.getBool(key) == value) return;
    await preferences.setBool(key, value);
  }

  Future<Config?> getConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    final path = await appPath.appConfigPath;

    // AngelaMihomo: recover an interrupted backup restore before any
    // source is parsed, including an empty/missing file's
    // shared-preferences fallback. Do not catch recovery errors as parse
    // errors.
    await recoverInterruptedBackup(await appPath.homeDirPath, (value) async {
      if (preferences == null) {
        throw StateError('Preferences unavailable during backup recovery');
      }
      final saved = value == null
          ? await preferences.remove(configKey)
          : await preferences.setString(configKey, value);
      if (!saved) {
        throw StateError('Failed to restore config preference mirror');
      }
    });

    final content = await _readText(path);
    final fileConfig = await _parseConfig(content, 'file');
    var selected = fileConfig;
    _lastConfig = null;
    _lastSaved = fileConfig != null ? content : null;
    if (fileConfig != null && content != null) {
      try {
        await _writeAtomic('$path.bak', content);
      } catch (e) {
        commonPrint.warn('Failed to back up config: $e');
      }
    } else {
      selected = await _parseConfig(await _readText('$path.bak'), 'backup');
    }

    if (selected == null || selected.profiles.isEmpty) {
      final legacy = await _parseConfig(
        preferences?.getString(configKey),
        'preferences',
      );
      if (legacy != null && (selected == null || legacy.profiles.isNotEmpty)) {
        selected = legacy;
      }
    }

    // AngelaMihomo (chain.26, T165): the IP risk alert used to default to
    // on, and while on it sends the current exit IP to a third-party
    // scoring service. Turn it off once for existing installs; the flag
    // keeps this one-time, so users may turn it back on afterwards.
    if (preferences?.getBool(ipRiskAlertOffMigratedKey) != true) {
      if (selected != null && selected.appSetting.ipRiskAlert) {
        selected = selected.copyWith(
          appSetting: selected.appSetting.copyWith(ipRiskAlert: false),
        );
      }
      await preferences?.setBool(ipRiskAlertOffMigratedKey, true);
    }

    // AngelaMihomo (T309): find-process-mode used to default to always,
    // and that default is baked into every stored config. The default is
    // now strict — the kernel's own default, which only looks processes
    // up when a process rule needs it. Flip stored always values once;
    // the flag keeps this one-time, so users may pick always afterwards.
    if (preferences?.getBool(findProcessStrictMigratedKey) != true) {
      if (selected != null &&
          selected.patchClashConfig.findProcessMode == FindProcessMode.always) {
        selected = selected.copyWith(
          patchClashConfig: selected.patchClashConfig.copyWith(
            findProcessMode: FindProcessMode.strict,
          ),
        );
      }
      await preferences?.setBool(findProcessStrictMigratedKey, true);
    }

    // AngelaMihomo (T400): dashboardWatermark spent its first
    // month (2026-11-02 introduction → the T352 rebind on
    // 2026-11-29) with @Default(false), so every config saved
    // by those builds carries an explicit false — the old
    // default baked in, not a user's choice. The default is
    // true now (the guardian watermark is a fixed-presence
    // design element, T338/T359), but a stored false is honoured
    // as-is, so upgraded installs kept the watermark off
    // forever — the user's device showed the backdrop's sign
    // glyph (never gated) with the guardian figure and plate
    // (the gated layers) missing on every page. Flip a stored
    // false to true exactly once, the T309 discipline: the
    // flag keeps it one-time, and a user who turns the
    // watermark off afterwards — the switch lives in the
    // theme page and the dashboard menu — stays off.
    if (preferences?.getBool(watermarkDefaultMigratedKey) != true) {
      if (selected != null && !selected.appSetting.dashboardWatermark) {
        selected = selected.copyWith(
          appSetting: selected.appSetting.copyWith(dashboardWatermark: true),
        );
      }
      await preferences?.setBool(watermarkDefaultMigratedKey, true);
    }

    // AngelaMihomo (T416): the testUrl setting's factory default
    // was the gstatic generate_204 endpoint until T416, so every
    // config saved by earlier builds carries it verbatim — the old
    // default baked in, not a user's choice (nobody picks the
    // factory value out of the preset list on purpose; and the
    // setting page's own reset target is the default itself).
    // T415 removed the T329 direct ruler, so direct leaves now
    // fall back to this setting like every other leaf, and gstatic
    // is unreachable over a domestic direct connection. Flip a
    // stored legacy-default value to the new Apple default exactly
    // once, the T309 discipline: any other stored value (a preset
    // the user picked, a custom URL) is untouched, and a user who
    // re-selects gstatic afterwards keeps it.
    if (preferences?.getBool(testUrlDefaultMigratedKey) != true) {
      if (selected != null &&
          selected.appSetting.testUrl == legacyDefaultTestUrl) {
        selected = selected.copyWith(
          appSetting: selected.appSetting.copyWith(testUrl: defaultTestUrl),
        );
      }
      await preferences?.setBool(testUrlDefaultMigratedKey, true);
    }

    // AngelaMihomo (T436): the T407 node library kept its own
    // SharedPreferences store ('nodeLibrary.v1', a list of
    // {id, addedAt, proxy} where the front designation rode
    // inside the proxy map as dialer-proxy). The upstream-
    // aligned library lives in Config.nodes with a separate
    // binding layer, so migrate once: each stored node keeps
    // its id and proxy, its dialer-proxy is lifted out of the
    // map and becomes the initial binding for the profile
    // that is current at migration time — no stored node and
    // no front designation is lost. The legacy key is left in
    // place; the flag makes this run exactly once, so nodes
    // deleted in the new library never resurrect.
    if (preferences?.getBool(nodeLibraryMigratedKey) != true) {
      if (selected != null) {
        try {
          final raw = preferences?.getString('nodeLibrary.v1');
          final decoded = raw == null ? null : json.decode(raw);
          if (decoded is Map && decoded['nodes'] is List) {
            final existingIds = {for (final node in selected.nodes) node.id};
            final migrated = <ProxyNode>[];
            for (final item in decoded['nodes'] as List) {
              if (item is! Map) continue;
              final id = item['id'];
              final rawProxy = item['proxy'];
              if (id is! String ||
                  rawProxy is! Map ||
                  existingIds.contains(id)) {
                continue;
              }
              final proxy = Map<String, dynamic>.from(rawProxy);
              final front = proxy.remove('dialer-proxy');
              final currentId = selected.currentProfileId;
              migrated.add(
                ProxyNode(
                  id: id,
                  proxy: proxy,
                  bindings: {
                    if (front is String &&
                        front.isNotEmpty &&
                        currentId != null)
                      currentId: NodeBinding(front: front),
                  },
                ),
              );
            }
            if (migrated.isNotEmpty) {
              selected = selected.copyWith(
                nodes: [...selected.nodes, ...migrated],
              );
            }
          }
        } catch (_) {
          // A broken legacy store migrates as an empty
          // library; it must never block startup.
        }
      }
      await preferences?.setBool(nodeLibraryMigratedKey, true);
    }

    if (selected != null && !identical(selected, fileConfig)) {
      await saveConfig(selected);
    } else if (preferences?.containsKey(configKey) == true) {
      await preferences?.remove(configKey);
    }
    if (selected != null) {
      await _syncFlag(
        preferences,
        'autoLaunch',
        selected.appSetting.autoLaunch,
      );
      if (Platform.isMacOS) {
        await _syncFlag(
          preferences,
          'keepDockIcon',
          selected.appSetting.keepDockIcon,
        );
      }
    }

    return selected;
  }

  Future<bool> saveConfig(Config config) {
    _pendingConfig = config;
    return _saving ??= _drainConfig();
  }

  Future<bool> _drainConfig() async {
    var saved = true;
    try {
      for (
        var config = _pendingConfig;
        config != null;
        config = _pendingConfig
      ) {
        _pendingConfig = null;
        saved = await _writeConfig(config);
      }
    } finally {
      _saving = null;
    }
    return saved;
  }

  Future<bool> _writeConfig(Config config) async {
    if (identical(config, _lastConfig)) return true;
    final preferences = await sharedPreferencesCompleter.future;
    await _syncFlag(preferences, 'autoLaunch', config.appSetting.autoLaunch);
    if (Platform.isMacOS) {
      await _syncFlag(
        preferences,
        'keepDockIcon',
        config.appSetting.keepDockIcon,
      );
    }

    // T249: encrypt the sensitive fields before the JSON ever
    // reaches disk (see _protectConfigSecrets). The deep map comes
    // from an encode/decode round trip — the models' toJson is
    // shallow (nested values stay model objects until the encoder
    // walks them), the same conversion backupData uses. Key work
    // cannot run in an isolate, so it happens here; the final
    // encode still runs in one.
    final configMap = json.decode(json.encode(config)) as Map<String, dynamic>;
    await _protectConfigSecrets(configMap);
    final jsonStr = await Isolate.run(() => json.encode(configMap));
    final path = await appPath.appConfigPath;
    if (jsonStr == _lastSaved && await File(path).exists()) {
      _lastConfig = config;
      return true;
    }

    try {
      await _writeAtomic(path, jsonStr);
      _lastSaved = jsonStr;
      _lastConfig = config;
    } catch (e, stackTrace) {
      commonPrint.error('Failed to save config to file: $e\n$stackTrace');
      return false;
    }

    if (preferences?.containsKey(configKey) == true) {
      try {
        await preferences?.remove(configKey);
      } catch (e) {
        commonPrint.warn('Failed to remove legacy config mirror: $e');
      }
    }
    return true;
  }

  Future<void> clearClashConfig() async {
    final preferences = await sharedPreferencesCompleter.future;
    preferences?.remove(clashConfigKey);
  }

  Future<void> clearPreferences() async {
    final sharedPreferencesIns = await sharedPreferencesCompleter.future;
    await sharedPreferencesIns?.clear();
    final path = await appPath.appConfigPath;
    for (final file in [File(path), File('$path.bak')]) {
      try {
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
    _lastSaved = null;
    _lastConfig = null;
    await clashCore.storeClear(StoreSpace.ip);
  }
}

final preferences = Preferences();

class _FilePreferencesStore extends SharedPreferencesStorePlatform {
  _FilePreferencesStore(this._path);

  static const _defaultPrefix = 'flutter.';

  final Future<String> _path;
  Map<String, Object>? _cache;

  Future<Map<String, Object>> _read() async {
    final cached = _cache;
    if (cached != null) return cached;
    final file = File(await _path);
    var data = <String, Object>{};
    if (file.existsSync()) {
      final content = file.readAsStringSync();
      if (content.isNotEmpty) {
        final decoded = json.decode(content);
        if (decoded is Map) {
          data = decoded.cast<String, Object>();
        }
      }
    }
    return _cache ??= data;
  }

  Future<bool> _write(Map<String, Object> data) async {
    try {
      final file = File(await _path);
      if (!file.existsSync()) {
        file.createSync(recursive: true);
      }
      file.writeAsStringSync(json.encode(data), flush: true);
      return true;
    } catch (e) {
      commonPrint.warn('Failed to write preferences: $e');
      return false;
    }
  }

  bool _matches(String key, PreferencesFilter filter) =>
      key.startsWith(filter.prefix) &&
      (filter.allowList?.contains(key) ?? true);

  @override
  Future<bool> remove(String key) async {
    final data = await _read();
    data.remove(key);
    return _write(data);
  }

  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    final data = await _read();
    data[key] = value;
    return _write(data);
  }

  @override
  Future<bool> clear() => clearWithParameters(
    ClearParameters(filter: PreferencesFilter(prefix: _defaultPrefix)),
  );

  @override
  Future<bool> clearWithParameters(ClearParameters parameters) async {
    final data = await _read();
    data.removeWhere((key, _) => _matches(key, parameters.filter));
    return _write(data);
  }

  @override
  Future<Map<String, Object>> getAll() => getAllWithParameters(
    GetAllParameters(filter: PreferencesFilter(prefix: _defaultPrefix)),
  );

  @override
  Future<Map<String, Object>> getAllWithParameters(
    GetAllParameters parameters,
  ) async {
    final data = Map<String, Object>.from(await _read());
    data.removeWhere((key, _) => !_matches(key, parameters.filter));
    return data;
  }
}
