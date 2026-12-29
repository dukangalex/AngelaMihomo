import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'constant.dart';
import 'backup_recovery.dart';
import 'failure_notice.dart';
import 'path.dart';
import 'print.dart';
import 'tailscale_entry.dart';
import 'utils.dart';

/// T249 + T647 batch 5 (M7/M8): the config file at rest — and the
/// config.json inside a backup archive — must not be the weakest
/// copy of the user's credentials. The sensitive fields below are
/// stored encrypted with the per-install key (utils.encryptSecret,
/// AES-256-GCM, ENC2~ form):
///
/// - `dav.user` / `dav.password`
/// - `appSetting.backupPassword` (removed from backups instead)
/// - `appSetting.tailscale.authKey` (also removed from backups;
///   a backup never carries it, encrypted or not)
/// - `profiles[].url` (subscription URLs carry access tokens)
/// - `profiles[].ageSecretKey` (the age private key; leaking it
///   voids the subscription encryption it protects)
/// - `patchClashConfig.secret` (external-controller secret) and
///   `patchClashConfig.authentication` (mixed-port credentials)
/// - `nodes[].warpToken` and the credential fields inside
///   `nodes[].proxy` (password/uuid/psk/userkey/auth-key/
///   private-key/token/... — every kernel credential field,
///   recursively, including nested option maps)
/// - `scriptProps.scripts[].content` / `.url` (scripts can embed
///   tokens; the backup export inlines the content)
/// - autonomous-routing user rules, global
///   (`autonomousRouting.rules[]`) and per-profile
///   (`profiles[].autonomousRouting.rules[]`): `value` (the
///   domain / process / address the user routes on), `target`
///   (their group/node names) and `note`, plus the change
///   history (`history[].summary`, which can quote a rule
///   line, and `history[].snapshotJson`, a full rule snapshot),
///   switched-off subscription rules
///   (`disabledSubscriptionRules[].ruleLine`), scene rules
///   (`sceneRules[]`: name, SSIDs — device-local and never
///   exported — and target group/member) and inbound
///   per-app lists (`inboundPackages`: package and process
///   names). The same fields are covered inside history
///   snapshots, which are encrypted whole.
///
/// Reading is liberal: only ENC~/ENC2~ values are transformed, so
/// config files written by older builds (all plaintext) load
/// unchanged and are rewritten protected on the next save. A
/// value that cannot be decrypted on this install (foreign key,
/// e.g. a backup restored on another device) is dropped to empty
/// with a warning rather than crashing the load — the same
/// contract the WebDAV credentials already had.
///
/// T602 (F-14): a failure to encrypt never falls back to
/// plaintext; [protectConfigSecrets] returns false and the
/// caller aborts the save/export.
///
/// The transform is idempotent: an already-ENC2~ value is left
/// alone, so re-protecting a protected map cannot double-encrypt.
/// Kernel credential field names (batch B): every outbound
/// option field in core/Clash.Meta/adapter/outbound that carries
/// a credential, normalised by lower-casing and stripping
/// `-`/`_`. The set is matched against the normalised key so
/// `auth-key`, `auth_key` and `authKey` spellings all hit, and
/// the suffix/contains rules below catch the compound names
/// (`local-private-key`, `network-secret`, `obfs-password`,
/// `x-padding-key`, ...) without enumerating each one. Public
/// keys are deliberately excluded: they are not credentials and
/// stay readable. Regression coverage enumerates the kernel
/// fields in test/batch_b_security_honesty_test.dart — a new
/// kernel credential field must be added here and there.
const _sensitiveProxyKeys = {
  'password',
  'passwd',
  'pwd',
  'passphrase',
  'uuid',
  'psk',
  'userkey',
  'auth',
  'authkey',
  'authstr',
  'authorization',
  'token',
  'accesstoken',
  'secret',
  'clientsecret',
  'apikey',
  'key',
  'seed',
  'shortid',
  'username',
  'certificate',
  'tlsauth',
  'tlscrypt',
  'tlscryptv2',
  'obfsparam',
  'protocolparam',
};

bool _isSensitiveProxyKey(String key) {
  final normalized = key.toLowerCase().replaceAll(RegExp(r'[-_]'), '');
  if (normalized == 'publickey' || normalized == 'localpublickey') {
    return false;
  }
  return _sensitiveProxyKeys.contains(normalized) ||
      normalized.contains('password') ||
      normalized.contains('passphrase') ||
      normalized.contains('secret') ||
      normalized.contains('token') ||
      normalized.contains('privatekey') ||
      normalized.contains('presharedkey') ||
      normalized.endsWith('key');
}

Future<bool> protectConfigSecrets(Map<String, dynamic> json) async {
  var allProtected = true;
  Future<String> protect(Object? value) async {
    if (value is! String || value.isEmpty || value.startsWith('ENC2~')) {
      return value is String ? value : '';
    }
    try {
      return await utils.encryptSecret(value);
    } catch (e) {
      commonPrint.warn('Failed to encrypt a config secret: $e');
      allProtected = false;
      return value;
    }
  }

  Future<void> protectMap(Map<String, dynamic> map, List<String> keys) async {
    for (final key in keys) {
      if (map[key] is String) map[key] = await protect(map[key]);
    }
  }

  Future<void> protectProxyMap(Map<dynamic, dynamic> map) async {
    for (final entry in map.entries.toList()) {
      final key = entry.key;
      final value = entry.value;
      if (value is String && key is String && _isSensitiveProxyKey(key)) {
        map[key] = await protect(value);
      } else if (value is Map) {
        await protectProxyMap(value);
      } else if (value is List) {
        for (final item in value) {
          if (item is Map) await protectProxyMap(item);
        }
      }
    }
  }

  final dav = json['dav'];
  if (dav is Map<String, dynamic>) {
    await protectMap(dav, ['user', 'password']);
  }
  final appSetting = json['appSetting'];
  if (appSetting is Map<String, dynamic>) {
    await protectMap(appSetting, ['backupPassword']);
    final tailscale = appSetting['tailscale'];
    if (tailscale is Map<String, dynamic>) {
      await protectMap(tailscale, ['authKey']);
    }
    final byProfile = appSetting['tailscaleByProfile'];
    if (byProfile is Map<String, dynamic>) {
      for (final entry in byProfile.values) {
        if (entry is Map<String, dynamic>) {
          await protectMap(entry, ['authKey']);
        }
      }
    }
  }
  Future<void> protectStringList(Map<String, dynamic> map, String key) async {
    final list = map[key];
    if (list is List) {
      for (var i = 0; i < list.length; i++) {
        if (list[i] is String) list[i] = await protect(list[i]);
      }
    }
  }

  Future<void> protectAutonomousRouting(Object? section) async {
    if (section is! Map<String, dynamic>) return;
    final rules = section['rules'];
    if (rules is List) {
      for (final rule in rules) {
        if (rule is Map<String, dynamic>) {
          await protectMap(rule, ['value', 'target', 'note']);
        }
      }
    }
    final disabled = section['disabledSubscriptionRules'];
    if (disabled is List) {
      for (final entry in disabled) {
        if (entry is Map<String, dynamic>) {
          await protectMap(entry, ['ruleLine']);
        }
      }
    }
    final scenes = section['sceneRules'];
    if (scenes is List) {
      for (final scene in scenes) {
        if (scene is Map<String, dynamic>) {
          await protectMap(scene, ['name', 'targetGroup', 'targetMember']);
          await protectStringList(scene, 'ssids');
          await protectStringList(scene, 'excludeSsids');
        }
      }
    }
    final inbound = section['inboundPackages'];
    if (inbound is Map<String, dynamic>) {
      await protectStringList(inbound, 'acceptPackages');
      await protectStringList(inbound, 'rejectPackages');
      await protectStringList(inbound, 'acceptProcesses');
      await protectStringList(inbound, 'rejectProcesses');
    }
    Future<void> protectGroup(Object? group) async {
      if (group is! Map<String, dynamic>) return;
      await protectMap(group, ['name', 'groupName', 'note']);
      final conditions = group['conditions'];
      if (conditions is List) {
        for (final condition in conditions) {
          if (condition is Map<String, dynamic>) {
            await protectMap(condition, ['value']);
          }
        }
      }
    }

    final groups = section['diversionGroups'];
    if (groups is List) {
      for (final group in groups) {
        await protectGroup(group);
      }
    }
    Future<void> protectPackage(Object? package) async {
      if (package is! Map<String, dynamic>) return;
      await protectMap(package, [
        'name',
        'description',
        'author',
        'homepage',
        'sourceUrl',
      ]);
      final values = package['parameterValues'];
      if (values is Map<String, dynamic>) {
        for (final key in values.keys.toList()) {
          if (values[key] is String) {
            values[key] = await protect(values[key]);
          }
        }
      }
      await protectStringList(package, 'ruleTemplates');
      final packageGroups = package['groups'];
      if (packageGroups is List) {
        for (final group in packageGroups) {
          await protectGroup(group);
        }
      }
      await protectPackage(package['pendingUpdate']);
    }

    final packages = section['overridePackages'];
    if (packages is List) {
      for (final package in packages) {
        await protectPackage(package);
      }
    }
    final history = section['history'];
    if (history is List) {
      for (final entry in history) {
        if (entry is Map<String, dynamic>) {
          await protectMap(entry, ['summary', 'snapshotJson']);
        }
      }
    }
  }

  await protectAutonomousRouting(json['autonomousRouting']);
  final profiles = json['profiles'];
  if (profiles is List) {
    for (final profile in profiles) {
      if (profile is Map<String, dynamic>) {
        await protectMap(profile, ['url', 'ageSecretKey', 'converterItems']);
        await protectAutonomousRouting(profile['autonomousRouting']);
      }
    }
  }
  final patchClashConfig = json['patchClashConfig'];
  if (patchClashConfig is Map<String, dynamic>) {
    await protectMap(patchClashConfig, ['secret']);
    final authentication = patchClashConfig['authentication'];
    if (authentication is List) {
      for (var i = 0; i < authentication.length; i++) {
        if (authentication[i] is String) {
          authentication[i] = await protect(authentication[i]);
        }
      }
    }
  }
  final nodes = json['nodes'];
  if (nodes is List) {
    for (final node in nodes) {
      if (node is Map<String, dynamic>) {
        await protectMap(node, ['warpToken']);
        final proxy = node['proxy'];
        if (proxy is Map) await protectProxyMap(proxy);
      }
    }
  }
  final scriptProps = json['scriptProps'];
  if (scriptProps is Map<String, dynamic>) {
    final scripts = scriptProps['scripts'];
    if (scripts is List) {
      for (final script in scripts) {
        if (script is Map<String, dynamic>) {
          await protectMap(script, ['content', 'url']);
        }
      }
    }
  }
  return allProtected;
}

Future<void> unprotectConfigSecrets(Map<String, dynamic> json) async {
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

  Future<void> unprotectMap(
    Map<String, dynamic> map,
    Map<String, String> keys,
  ) async {
    for (final entry in keys.entries) {
      if (map[entry.key] is String) {
        map[entry.key] = await unprotect(map[entry.key], entry.value);
      }
    }
  }

  Future<void> unprotectProxyMap(Map<dynamic, dynamic> map) async {
    for (final entry in map.entries.toList()) {
      final key = entry.key;
      final value = entry.value;
      if (value is String && key is String && _isSensitiveProxyKey(key)) {
        map[key] = await unprotect(value, 'node credential');
      } else if (value is Map) {
        await unprotectProxyMap(value);
      } else if (value is List) {
        for (final item in value) {
          if (item is Map) await unprotectProxyMap(item);
        }
      }
    }
  }

  final dav = json['dav'];
  if (dav is Map<String, dynamic>) {
    await unprotectMap(dav, {
      'user': 'WebDAV user',
      'password': 'WebDAV password',
    });
  }
  final appSetting = json['appSetting'];
  if (appSetting is Map<String, dynamic>) {
    await unprotectMap(appSetting, {'backupPassword': 'backup password'});
    final tailscale = appSetting['tailscale'];
    if (tailscale is Map<String, dynamic>) {
      await unprotectMap(tailscale, {'authKey': 'Tailscale auth key'});
    }
    final byProfile = appSetting['tailscaleByProfile'];
    if (byProfile is Map<String, dynamic>) {
      for (final entry in byProfile.values) {
        if (entry is Map<String, dynamic>) {
          await unprotectMap(entry, {'authKey': 'Tailscale auth key'});
        }
      }
    }
  }
  Future<void> unprotectStringList(
    Map<String, dynamic> map,
    String key,
    String field,
  ) async {
    final list = map[key];
    if (list is List) {
      for (var i = 0; i < list.length; i++) {
        if (list[i] is String) list[i] = await unprotect(list[i], field);
      }
    }
  }

  Future<void> unprotectAutonomousRouting(Object? section) async {
    if (section is! Map<String, dynamic>) return;
    final rules = section['rules'];
    if (rules is List) {
      for (final rule in rules) {
        if (rule is Map<String, dynamic>) {
          await unprotectMap(rule, {
            'value': 'autonomous-routing rule value',
            'target': 'autonomous-routing rule target',
            'note': 'autonomous-routing rule note',
          });
        }
      }
    }
    final disabled = section['disabledSubscriptionRules'];
    if (disabled is List) {
      for (final entry in disabled) {
        if (entry is Map<String, dynamic>) {
          await unprotectMap(entry, {'ruleLine': 'disabled subscription rule'});
        }
      }
    }
    final scenes = section['sceneRules'];
    if (scenes is List) {
      for (final scene in scenes) {
        if (scene is Map<String, dynamic>) {
          await unprotectMap(scene, {
            'name': 'scene name',
            'targetGroup': 'scene target group',
            'targetMember': 'scene target member',
          });
          await unprotectStringList(scene, 'ssids', 'scene SSID');
          await unprotectStringList(scene, 'excludeSsids', 'scene SSID');
        }
      }
    }
    Future<void> unprotectGroup(Object? group) async {
      if (group is! Map<String, dynamic>) return;
      await unprotectMap(group, {
        'name': 'diversion group name',
        'groupName': 'diversion group target',
        'note': 'diversion group note',
      });
      final conditions = group['conditions'];
      if (conditions is List) {
        for (final condition in conditions) {
          if (condition is Map<String, dynamic>) {
            await unprotectMap(condition, {
              'value': 'diversion condition value',
            });
          }
        }
      }
    }

    final groups = section['diversionGroups'];
    if (groups is List) {
      for (final group in groups) {
        await unprotectGroup(group);
      }
    }
    Future<void> unprotectPackage(Object? package) async {
      if (package is! Map<String, dynamic>) return;
      await unprotectMap(package, {
        'name': 'override package name',
        'description': 'override package description',
        'author': 'override package author',
        'homepage': 'override package homepage',
        'sourceUrl': 'override package source',
      });
      final values = package['parameterValues'];
      if (values is Map<String, dynamic>) {
        for (final key in values.keys.toList()) {
          if (values[key] is String) {
            values[key] = await unprotect(
              values[key],
              'override parameter value',
            );
          }
        }
      }
      await unprotectStringList(
        package,
        'ruleTemplates',
        'override rule template',
      );
      final packageGroups = package['groups'];
      if (packageGroups is List) {
        for (final group in packageGroups) {
          await unprotectGroup(group);
        }
      }
      await unprotectPackage(package['pendingUpdate']);
    }

    final packages = section['overridePackages'];
    if (packages is List) {
      for (final package in packages) {
        await unprotectPackage(package);
      }
    }
    final inbound = section['inboundPackages'];
    if (inbound is Map<String, dynamic>) {
      await unprotectStringList(inbound, 'acceptPackages', 'inbound package');
      await unprotectStringList(inbound, 'rejectPackages', 'inbound package');
      await unprotectStringList(inbound, 'acceptProcesses', 'inbound process');
      await unprotectStringList(inbound, 'rejectProcesses', 'inbound process');
    }
    final history = section['history'];
    if (history is List) {
      for (final entry in history) {
        if (entry is Map<String, dynamic>) {
          await unprotectMap(entry, {
            'summary': 'autonomous-routing history summary',
            'snapshotJson': 'autonomous-routing history snapshot',
          });
        }
      }
    }
  }

  await unprotectAutonomousRouting(json['autonomousRouting']);
  final profiles = json['profiles'];
  if (profiles is List) {
    for (final profile in profiles) {
      if (profile is Map<String, dynamic>) {
        await unprotectMap(profile, {
          'url': 'subscription URL',
          'ageSecretKey': 'age secret key',
          'converterItems': 'converter sources',
        });
        await unprotectAutonomousRouting(profile['autonomousRouting']);
      }
    }
  }
  final patchClashConfig = json['patchClashConfig'];
  if (patchClashConfig is Map<String, dynamic>) {
    await unprotectMap(patchClashConfig, {
      'secret': 'external-controller secret',
    });
    final authentication = patchClashConfig['authentication'];
    if (authentication is List) {
      for (var i = 0; i < authentication.length; i++) {
        if (authentication[i] is String) {
          authentication[i] = await unprotect(
            authentication[i],
            'mixed-port credential',
          );
        }
      }
    }
  }
  final nodes = json['nodes'];
  if (nodes is List) {
    for (final node in nodes) {
      if (node is Map<String, dynamic>) {
        await unprotectMap(node, {'warpToken': 'WARP token'});
        final proxy = node['proxy'];
        if (proxy is Map) await unprotectProxyMap(proxy);
      }
    }
  }
  final scriptProps = json['scriptProps'];
  if (scriptProps is Map<String, dynamic>) {
    final scripts = scriptProps['scripts'];
    if (scripts is List) {
      for (final script in scripts) {
        if (script is Map<String, dynamic>) {
          await unprotectMap(script, {
            'content': 'script content',
            'url': 'script URL',
          });
        }
      }
    }
  }
}

class Preferences {
  static Preferences? _instance;

  /// T602 (F-14): how a config-protection failure reaches the user.
  /// Defaults to the app-wide toast; tests substitute a recorder so
  /// they can assert the failure was surfaced, not just logged.
  static void Function(String message) protectionFailureReporter = (message) =>
      globalState.showNotifier(message);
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
      return config;
    } catch (e, stackTrace) {
      commonPrint.error('Failed to parse config from $source: $e\n$stackTrace');
      return null;
    }
  }

  // T469: the T386 one-shot band-layout migration is gone.
  // Its four tiles are retired enum-wide now, and config
  // decode drops their names from every stored layout on
  // every load (see _retiredDashboardWidgetNames in
  // models/config.dart) — the strip the migration did once
  // is now permanent and needs no flag. A leftover
  // 't386BandLayoutMerged' preference is simply never read.

  // T511/T512: the T388 one-shot connectivity-card
  // migration is gone with the card itself. Its enum value
  // is retired and config decode drops the name from every
  // stored layout on every load (see
  // _retiredDashboardWidgetNames in models/config.dart),
  // so the insert the migration did once is permanently
  // undone. A leftover 't388ConnectivityCardAdded'
  // preference is simply never read.

  /// See [protectConfigSecrets]. Returns false when any field
  /// could not be encrypted; the save is then aborted (T602).
  Future<bool> _protectConfigSecrets(Map<String, dynamic> json) =>
      protectConfigSecrets(json);

  Future<void> _unprotectConfigSecrets(Map<String, dynamic> json) =>
      unprotectConfigSecrets(json);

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
    // no front designation is lost. Privacy P1: the legacy
    // key holds plaintext node credentials, so it is deleted
    // as soon as migration has run (and on any later start
    // that finds it left behind by an older build); the flag
    // makes migration run exactly once, so nodes deleted in
    // the new library never resurrect.
    if (preferences?.getBool(nodeLibraryMigratedKey) == true) {
      // Already migrated by an older build that left the
      // plaintext legacy store behind: delete it now.
      await preferences?.remove('nodeLibrary.v1');
    } else if (selected != null) {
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
            if (id is! String || rawProxy is! Map || existingIds.contains(id)) {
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
                  if (front is String && front.isNotEmpty && currentId != null)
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
      await preferences?.remove('nodeLibrary.v1');
      await preferences?.setBool(nodeLibraryMigratedKey, true);
    }
    // No config yet (selected == null): leave both the
    // legacy store and the flag for the first start that
    // has a config to migrate into.

    // AngelaMihomo (2026-12-19 user ruling): Tailscale is
    // default off on every start, even when fully configured
    // and signed in. The switch is session-only; a stored
    // enabled:true from a previous session is forced off
    // here (global + every per-profile entry, all other
    // fields and the sign-in preserved) and persisted by
    // the save below, so neither the UI nor a tile/boot
    // service start can resurrect the connection. Turning
    // it on again is always the user's explicit act.
    // reloadConfigFromDisk deliberately does not do this:
    // it runs mid-session, where it must honour a switch
    // the user just turned on.
    if (selected != null) {
      final appSetting = tailscaleDefaultOff(selected.appSetting);
      if (!identical(appSetting, selected.appSetting)) {
        selected = selected.copyWith(appSetting: appSetting);
      }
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

  /// Re-read the persisted config (secrets decrypted) without
  /// the startup migrations [getConfig] performs. The Android
  /// service isolate uses this before a tile/boot/quick start:
  /// it loaded its config once at engine start, so a Tailscale
  /// switch/key (or any setting) changed afterwards in the UI
  /// isolate would otherwise be invisible to that start, which
  /// would rebuild the core from the stale state.
  Future<Config?> reloadConfigFromDisk() async {
    final path = await appPath.appConfigPath;
    return await _parseConfig(await _readText(path), 'file') ??
        await _parseConfig(await _readText('$path.bak'), 'backup');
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
    // T602 (F-14): if a secret cannot be encrypted, abort the save
    // and tell the user — never persist the secret in plaintext.
    // The on-disk configuration keeps its last protected state and
    // _lastConfig is left unset, so a later save retries the write.
    if (!await _protectConfigSecrets(configMap)) {
      commonPrint.error(
        'Config save aborted: a secret could not be encrypted; '
        'nothing was written.',
      );
      try {
        protectionFailureReporter(configProtectionFailureNotice());
      } catch (e) {
        // The notice must never break the save path itself; the
        // abort above is the protection, this is only its surfacing.
        commonPrint.warn('Failed to surface config protection notice: $e');
      }
      return false;
    }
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

  /// The per-app access baseline: the effective access
  /// control the running tunnel was actually built with.
  /// Persisted so leaving and re-entering the access page
  /// cannot wash away a pending-reconnect warning while
  /// the tunnel still runs the old list. Advanced only
  /// when a tunnel (re)start applies the current config
  /// (see GlobalState.handleStart) or the access page's
  /// own reconnect succeeds.
  static const accessBaselineKey = 'accessAppliedBaseline.v1';

  Future<AccessControl?> getAccessBaseline() async {
    try {
      final prefs = await sharedPreferencesCompleter.future;
      final raw = prefs?.getString(accessBaselineKey);
      if (raw == null) return null;
      return decodeAccessBaseline(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> setAccessBaseline(AccessControl value) async {
    try {
      final prefs = await sharedPreferencesCompleter.future;
      await prefs?.setString(accessBaselineKey, encodeAccessBaseline(value));
    } catch (_) {
      // Best-effort bookkeeping: a failed write only means
      // the pending warning may need one reconnect to
      // re-sync; it must never break a tunnel start.
    }
  }

  /// Exit-node frecency (T695): peer name/dnsName -> last
  /// chosen epoch seconds, so the picker can rank recently
  /// used exits first inside one reachability class.
  /// Device-local bookkeeping only; never leaves the device
  /// and carries no credential.
  static const tailscaleExitLastUsedKey = 'tailscaleExitLastUsed.v1';

  Future<Map<String, int>> getTailscaleExitLastUsed() async {
    try {
      final prefs = await sharedPreferencesCompleter.future;
      final raw = prefs?.getString(tailscaleExitLastUsedKey);
      final decoded = raw == null ? null : json.decode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final entry in decoded.entries)
          if (entry.key is String && entry.value is num)
            entry.key as String: (entry.value as num).toInt(),
      };
    } catch (_) {
      return const {};
    }
  }

  Future<void> recordTailscaleExitUsed(String name) async {
    if (name.trim().isEmpty) return;
    try {
      final prefs = await sharedPreferencesCompleter.future;
      final current = await getTailscaleExitLastUsed();
      final next = {
        ...current,
        name.trim(): DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };
      await prefs?.setString(tailscaleExitLastUsedKey, json.encode(next));
    } catch (_) {
      // Best-effort ranking bookkeeping; never block a switch.
    }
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

/// Effective-field encoding of the access baseline: only
/// the fields that need a reconnect to take effect
/// (switch / mode / lists), never sort or filters.
String encodeAccessBaseline(AccessControl value) => json.encode({
  'enable': value.enable,
  'mode': value.mode.name,
  'acceptList': value.acceptList,
  'rejectList': value.rejectList,
});

AccessControl? decodeAccessBaseline(String raw) {
  try {
    final map = json.decode(raw);
    if (map is! Map) return null;
    List<String> strings(Object? v) => [
      for (final e in (v as List? ?? const [])) e.toString(),
    ];
    return AccessControl(
      enable: map['enable'] == true,
      mode: AccessControlMode.values.firstWhere(
        (m) => m.name == map['mode'],
        orElse: () => AccessControlMode.rejectSelected,
      ),
      acceptList: strings(map['acceptList']),
      rejectList: strings(map['rejectList']),
    );
  } catch (_) {
    return null;
  }
}

/// Whether two access controls are effectively the same
/// for the running tunnel (list order does not matter).
bool sameEffectiveAccess(AccessControl a, AccessControl b) {
  bool sameSet(List<String> x, List<String> y) =>
      x.length == y.length && x.toSet().containsAll(y);
  return a.enable == b.enable &&
      a.mode == b.mode &&
      sameSet(a.acceptList, b.acceptList) &&
      sameSet(a.rejectList, b.rejectList);
}
