// ignore_for_file: invalid_annotation_target
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:angelamihomo/clash/core.dart';
import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/common/import_normalize.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/core.dart';
import 'package:angelamihomo/state.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'autonomous_routing.dart';
import 'clash_config.dart';

part 'generated/profile.freezed.dart';
part 'generated/profile.g.dart';

typedef SelectedMap = Map<String, String>;

@freezed
abstract class SubscriptionInfo with _$SubscriptionInfo {
  const factory SubscriptionInfo({
    @Default(0) int upload,
    @Default(0) int download,
    @Default(0) int total,
    @Default(0) int expire,
  }) = _SubscriptionInfo;

  factory SubscriptionInfo.fromJson(Map<String, Object?> json) =>
      _$SubscriptionInfoFromJson(json);

  static int? _parseValue(String? value) {
    if (value == null) return null;
    return int.tryParse(value) ?? double.tryParse(value)?.toInt();
  }

  factory SubscriptionInfo.formHString(String? info) {
    if (info == null) return const SubscriptionInfo();
    final list = info.split(';');
    Map<String, int?> map = {};
    for (final i in list) {
      final keyValue = i.trim().split('=');
      if (keyValue.length < 2) continue;
      map[keyValue[0]] = _parseValue(keyValue[1]);
    }
    return SubscriptionInfo(
      upload: map['upload'] ?? 0,
      download: map['download'] ?? 0,
      total: map['total'] ?? 0,
      expire: map['expire'] ?? 0,
    );
  }
}

extension SubscriptionInfoExtension on SubscriptionInfo {
  bool get hasUsage => upload + download + total > 0;

  // T57 carryback (T141): warning state for the profile card — expired,
  // expiring within seven days, or less than a tenth of the traffic
  // left. The card paints these in the error color so a subscription
  // about to run out is visible at a glance.
  bool get isExpired =>
      expire > 0 && expire * 1000 < DateTime.now().millisecondsSinceEpoch;

  bool get isExpiringSoon {
    if (expire <= 0 || isExpired) return false;
    final left = DateTime.fromMillisecondsSinceEpoch(
      expire * 1000,
    ).difference(DateTime.now());
    return left <= const Duration(days: 7);
  }

  int get remainingBytes =>
      total > 0 ? (total - upload - download).clamp(0, total) : 0;

  bool get isLowTraffic => total > 0 && remainingBytes * 10 < total;

  bool get hasWarning => isExpired || isExpiringSoon || isLowTraffic;

  String? get expireDesc {
    if (expire > 0) {
      final expireDate = DateTime.fromMillisecondsSinceEpoch(
        expire * 1000,
      ).show;
      final isExpired = expire * 1000 < DateTime.now().millisecondsSinceEpoch;
      return isExpired
          ? '${appLocalizations.expired} · $expireDate'
          : expireDate;
    }
    return total > 0 ? appLocalizations.infiniteTime : null;
  }
}

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String id,
    String? label,
    String? currentGroupName,
    @Default('') String url,
    // T647 m7: lastUpdateDate is when the stored content last
    // actually changed; lastCheckedDate is when a download /
    // re-conversion last succeeded and verified the content
    // (changed or not). The two ages must not be conflated:
    // an unchanged check moves only lastCheckedDate.
    DateTime? lastUpdateDate,
    DateTime? lastCheckedDate,
    required Duration autoUpdateDuration,
    SubscriptionInfo? subscriptionInfo,
    @Default({}) Map<String, SubscriptionInfo> providerSubscriptions,
    @Default(true) bool autoUpdate,
    @Default({}) SelectedMap selectedMap,
    @Default({}) Set<String> unfoldSet,
    @Default(OverrideData()) OverrideData overrideData,
    @JsonKey(includeToJson: false, includeFromJson: false)
    @Default(false)
    bool isUpdating,
    @Default(false) bool useScriptOverride,
    String? scriptId,
    @Default(false) bool managed,
    @Default(false) bool managedStyleApplied,
    String? ageSecretKey,
    // T562: local-conversion sources. When converterItems is
    // set, update() re-runs the on-device converter over
    // these sources instead of downloading [url]; the manual
    // usage fields mirror the converter's optional
    // traffic/used/expire inputs.
    String? converterItems,
    // Converter output revision that produced the stored
    // file (kLocalConverterRevision); null on profiles
    // converted before stamping existed. A stale stamp
    // forces one re-conversion after an app upgrade.
    int? converterRevision,
    String? converterTraffic,
    String? converterUsed,
    String? converterExpire,
    @JsonKey(name: 'group-switches')
    @Default({})
    Map<String, bool> groupSwitches,
    // T578: managed profiles only — count reported by the
    // core after the last setup, subscription rules managed
    // routing retargeted off DIRECT onto the proxy path (see
    // SetupResult.directRulesRetargeted). Shown on the
    // profile card when greater than zero. A non-managed
    // profile's routing is never rewritten; its count is
    // always zero.
    @Default(0) int directRulesRetargeted,
    @Default(ProfileUsageStyle.bar) ProfileUsageStyle usageStyle,
    // Autonomous routing: this profile's own choice. Default
    // follows the global default, which defaults to original
    // routing — the subscription runs as authored until the
    // user deliberately picks managed or custom.
    @JsonKey(fromJson: AutonomousRouting.safeFromJson)
    @Default(AutonomousRouting())
    AutonomousRouting autonomousRouting,
    ProfileBundle? bundle,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) =>
      _$ProfileFromJson(json);

  factory Profile.normal({
    String? label,
    String url = '',
    String? ageSecretKey,
  }) {
    return Profile(
      label: label,
      url: url,
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      autoUpdateDuration: defaultUpdateDuration,
      ageSecretKey: ageSecretKey,
    );
  }
}

@freezed
abstract class BundleMember with _$BundleMember {
  const factory BundleMember({required String id, String? prefix}) =
      _BundleMember;

  factory BundleMember.fromJson(Map<String, Object?> json) =>
      _$BundleMemberFromJson(json);
}

@freezed
abstract class BundleReport with _$BundleReport {
  const factory BundleReport({
    @Default(0) int proxies,
    @Default(0) int duplicates,
    @Default(0) int groups,
    // T406: member proxies the kernel parser rejected and the
    // merge dropped instead of failing the whole bundle.
    @Default(0) int dropped,
  }) = _BundleReport;

  factory BundleReport.fromJson(Map<String, Object?> json) =>
      _$BundleReportFromJson(json);
}

@freezed
abstract class ProfileBundle with _$ProfileBundle {
  const factory ProfileBundle({
    @Default([]) List<BundleMember> members,
    @Default(BundleReport()) BundleReport report,
    @Default({}) Map<String, String> failures,
    @Default(false) bool collapsed,
  }) = _ProfileBundle;

  factory ProfileBundle.fromJson(Map<String, Object?> json) =>
      _$ProfileBundleFromJson(json);
}

@freezed
abstract class OverrideData with _$OverrideData {
  const factory OverrideData({
    @Default(false) bool enable,
    @Default(OverrideRule()) OverrideRule rule,
  }) = _OverrideData;

  factory OverrideData.fromJson(Map<String, Object?> json) =>
      _$OverrideDataFromJson(json);
}

extension OverrideDataExt on OverrideData {
  List<String> get runningRule {
    if (!enable) {
      return [];
    }
    return rule.rules.map((item) => item.value).toList();
  }
}

@freezed
abstract class OverrideRule with _$OverrideRule {
  const factory OverrideRule({@Default([]) List<Rule> addedRules}) =
      _OverrideRule;

  factory OverrideRule.fromJson(Map<String, Object?> json) =>
      _$OverrideRuleFromJson(json);
}

extension OverrideRuleExt on OverrideRule {
  List<Rule> get rules => addedRules;

  OverrideRule updateRules(List<Rule> Function(List<Rule> rules) builder) {
    return copyWith(addedRules: builder(addedRules));
  }
}

/// Old backups encrypted config secrets with the per-install
/// key; restored on another install the subscription URL /
/// converter sources / age key drop to empty and URL profiles
/// degrade to local files. When the current install still has
/// the same profile (by id, else unique label), carry its
/// source metadata over instead of losing it. Fields the
/// backup itself carries always win.
List<Profile> salvageProfileMetadata(
  List<Profile> restored,
  List<Profile> existing,
) {
  Profile? match(Profile profile) {
    for (final candidate in existing) {
      if (candidate.id == profile.id) return candidate;
    }
    final label = profile.label;
    if (label == null || label.isEmpty) return null;
    final byLabel = existing.where((c) => c.label == label).toList();
    return byLabel.length == 1 ? byLabel.single : null;
  }

  return [
    for (final profile in restored)
      if (match(profile) case final local?)
        profile.copyWith(
          url: profile.url.isEmpty ? local.url : profile.url,
          converterItems: (profile.converterItems?.isEmpty ?? true)
              ? local.converterItems
              : profile.converterItems,
          ageSecretKey: (profile.ageSecretKey?.isEmpty ?? true)
              ? local.ageSecretKey
              : profile.ageSecretKey,
        )
      else
        profile,
  ];
}

extension ProfilesExt on List<Profile> {
  Profile? getProfile(String? profileId) {
    final index = indexWhere((profile) => profile.id == profileId);
    return index == -1 ? null : this[index];
  }

  Set<String> get collapsedMemberIds => {
    for (final profile in this)
      if (profile.bundle case final bundle? when bundle.collapsed)
        for (final member in bundle.members) member.id,
  };

  List<Profile> bundlesOf(String memberId) => [
    for (final profile in this)
      if (profile.bundle?.members.any((member) => member.id == memberId) ??
          false)
        profile,
  ];

  bool hasAddedOrChanged(List<Profile> previous) {
    return any((profile) {
      final old = previous.getProfile(profile.id);
      return old == null || old.backupView != profile.backupView;
    });
  }
}

extension SubscriptionUsagesExtension
    on List<MapEntry<String, SubscriptionInfo>> {
  List<MapEntry<String, SubscriptionInfo>> topByUsage(int count) {
    int used(SubscriptionInfo info) => info.upload + info.download;
    final sorted = [...this]
      ..sort((a, b) {
        final compare = used(b.value).compareTo(used(a.value));
        return compare != 0 ? compare : a.key.compareTo(b.key);
      });
    return sorted.take(count).toList()..sort((a, b) => a.key.compareTo(b.key));
  }
}

/// T647 m7: stamps for a successful check (download or
/// re-conversion). The checked age always moves; the updated
/// age moves only when the content actually changed.
({DateTime? lastUpdateDate, DateTime lastCheckedDate}) checkedProfileStamps({
  required DateTime? previousUpdate,
  required bool changed,
  required DateTime now,
}) => (lastUpdateDate: changed ? now : previousUpdate, lastCheckedDate: now);

/// Whether [next] differs from the previously stored plaintext.
/// A missing/unreadable previous file counts as changed: the
/// save replaces whatever was (or was not) there.
bool profileContentChanged(String? previous, String next) =>
    previous == null || previous != next;

extension ProfileExtension on Profile {
  /// A name a human would recognise: not empty, not the
  /// profile id, not a bare digit string and not an IP
  /// literal / localhost (2026-12-22 spare-phone photo:
  /// the home card showed 127.0.0.1 — a locally converted
  /// profile whose stored label / URL host is the loopback
  /// converter address, which is plumbing, not a name).
  bool _isHumanLabel(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty || v == id) return false;
    if (RegExp(r'^\d+$').hasMatch(v)) return false;
    final lower = v.toLowerCase();
    if (lower == 'localhost' || lower.endsWith('.local')) return false;
    final bare = v.startsWith('[') && v.endsWith(']')
        ? v.substring(1, v.length - 1)
        : v;
    if (InternetAddress.tryParse(bare) != null) return false;
    return true;
  }

  /// Human name for display. A stored human label wins;
  /// otherwise the subscription URL's host when that host
  /// is a real name; otherwise empty — callers substitute
  /// their localised generic word, never the id or an IP.
  String get displayLabel {
    if (_isHumanLabel(label)) return label!.trim();
    final host = Uri.tryParse(url)?.host ?? '';
    if (_isHumanLabel(host)) return host;
    return '';
  }

  String displayLabelOr(String fallback) {
    final name = displayLabel;
    return name.isEmpty ? fallback : name;
  }

  ProfileType get type => bundle != null
      ? ProfileType.bundle
      : url.isEmpty
      ? ProfileType.file
      : ProfileType.url;

  bool get hasConverterSources =>
      converterItems != null && converterItems!.trim().isNotEmpty;

  /// Stored YAML was produced by an older converter revision:
  /// re-convert once at the next update pass, whatever the
  /// interval says, so an app upgrade's converter fix reaches
  /// already-imported profiles. Only converter-produced
  /// profiles qualify — a hand-written or provider YAML file
  /// is never rewritten by this.
  bool get converterStale =>
      hasConverterSources && converterRevisionStale(converterRevision);

  bool get realAutoUpdate =>
      (url.isEmpty && !hasConverterSources) ? false : autoUpdate;

  bool get isManaged => bundle != null || managed;

  /// Displayed update time: the latest successful sync check,
  /// so an unchanged-but-verified profile does not keep showing
  /// the age of its last content change.
  DateTime? get displayUpdateDate {
    final checked = lastCheckedDate;
    final updated = lastUpdateDate;
    if (checked == null) return updated;
    if (updated == null) return checked;
    return checked.isAfter(updated) ? checked : updated;
  }

  /// T647 m7: the checked age is worth showing separately only
  /// when it is not the same moment as the content update.
  bool get hasDistinctCheckedDate {
    final checked = lastCheckedDate;
    if (checked == null) return false;
    final updated = lastUpdateDate;
    if (updated == null) return true;
    return checked.difference(updated).abs() > const Duration(minutes: 1);
  }

  bool get runsManagedScript => bundle == null && managed;

  /// Autonomous routing resolved against the global default.
  EffectiveRouting effectiveRouting(AutonomousRouting global) =>
      resolveAutonomousRouting(
        global: global,
        profile: autonomousRouting,
        legacyManaged: isManaged,
        bundleLocked: bundle != null,
      );

  /// Whether the managed script should run for this profile
  /// under [global]: legacy binding, or an autonomous choice
  /// (global or per-profile) of managed / custom-on-managed.
  bool runsManagedScriptFor(AutonomousRouting global) =>
      bundle == null && effectiveRouting(global).isManaged;

  List<MapEntry<String, SubscriptionInfo>> get subscriptionUsages {
    final info = subscriptionInfo;
    if (info != null && info.hasUsage) return [MapEntry(label ?? id, info)];
    final seen = <SubscriptionInfo>{};
    return [
      for (final entry in providerSubscriptions.entries)
        if (entry.value.hasUsage && seen.add(entry.value)) entry,
    ];
  }

  Profile get backupView => copyWith(
    currentGroupName: null,
    lastCheckedDate: null,
    subscriptionInfo: null,
    providerSubscriptions: const {},
    selectedMap: const {},
    unfoldSet: const {},
    isUpdating: false,
    usageStyle: ProfileUsageStyle.bar,
  );

  Future<void> checkAndUpdate() async {
    final isExists = await check();
    if (!isExists) {
      if (url.isNotEmpty || hasConverterSources) {
        await update();
      }
    }
  }

  Future<bool> check() async {
    final profilePath = await appPath.getProfilePath(id);
    return await File(profilePath).exists();
  }

  Future<File> getFile() async {
    final path = await appPath.getProfilePath(id);
    final file = File(path);
    final isExists = await file.exists();
    if (!isExists) {
      await file.create(recursive: true);
    }
    return file;
  }

  Future<void> _writeFile(String content, {SetupParams? setup}) async {
    final path = await appPath.getProfilePath(id);
    if (setup == null && await _hasContent(path, content)) return;
    final tempFile = File('$path.${DateTime.now().microsecondsSinceEpoch}.tmp');
    await tempFile.parent.create(recursive: true);
    try {
      await tempFile.writeAsString(content, flush: true);
      if (setup != null) {
        final message = await clashCore.validateConfig(
          '',
          setup: setup.copyWith(profilePath: tempFile.path),
        );
        if (message.isNotEmpty) {
          throw message;
        }
      }
      // T602 F-13: the stored profile is encrypted at rest; the
      // plaintext temp file above only ever served validation and
      // is removed by the finally block instead of being renamed
      // into place.
      await profileFileStore.writeProfileFile(path, content);
    } finally {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }
  }

  void _requireProfileContent(String content) {
    if (content.replaceFirst('\uFEFF', '').trim().isEmpty) {
      throw const FormatException(
        'Configuration is empty. The existing profile was kept.',
      );
    }
  }

  Future<bool> _hasContent(String path, String content) async {
    final file = File(path);
    if (!await file.exists()) return false;
    try {
      // Compare against the decrypted stored content (T602 F-13);
      // an undecryptable stored file counts as different so a fresh
      // save can replace it.
      return await profileFileStore.readProfileFile(path) == content;
    } catch (_) {
      return false;
    }
  }

  /// Stored plaintext, or null when missing/unreadable/empty.
  /// Comparison is at plaintext level: the encrypted stored
  /// form changes on every rewrite (fresh nonce), so a file
  /// hash would report every check as a content change.
  Future<String?> _existingContent() async {
    final path = await appPath.getProfilePath(id);
    if (!await File(path).exists()) return null;
    try {
      final content = await profileFileStore.readProfileFile(path);
      return content.isEmpty ? null : content;
    } catch (_) {
      return null;
    }
  }

  /// T647 m7: a local save moves the updated age only when the
  /// content changed; a check additionally moves the checked
  /// age. Neither age is stamped for a no-op rewrite.
  Profile _stamped({required bool changed, required bool isCheck}) {
    final now = DateTime.now();
    if (isCheck) {
      final stamps = checkedProfileStamps(
        previousUpdate: lastUpdateDate,
        changed: changed,
        now: now,
      );
      return copyWith(
        lastUpdateDate: stamps.lastUpdateDate,
        lastCheckedDate: stamps.lastCheckedDate,
      );
    }
    return changed ? copyWith(lastUpdateDate: now) : this;
  }

  /// combined37: recompute this profile's
  /// direct-rules-retargeted count through the core patch
  /// pipeline and return a copy stamped with it. Runs on
  /// save/update/import and as a backfill for stored
  /// profiles — previously the count was only recorded
  /// when a profile was made current and set up, so
  /// identical profiles showed different counts. Only
  /// managed profiles have their routing rewritten, so a
  /// non-managed profile's count is simply cleared (a
  /// stale count from a managed spell, or from before
  /// this scoping, must not linger). A failed report keeps
  /// the old count and never blocks the caller.
  Future<Profile> refreshDirectRulesCount([AutonomousRouting? global]) async {
    if (!effectiveRouting(
      global ?? globalState.config.autonomousRouting,
    ).isManaged) {
      return directRulesRetargeted == 0
          ? this
          : copyWith(directRulesRetargeted: 0);
    }
    try {
      if (!await check()) return this;
      final setup = await globalState.buildReportParams(this);
      if (setup == null) return this;
      final verdict = await clashCore.validateConfigReport(setup);
      if (verdict.message.isNotEmpty) return this;
      if (verdict.directRulesRetargeted == directRulesRetargeted) {
        return this;
      }
      return copyWith(directRulesRetargeted: verdict.directRulesRetargeted);
    } catch (_) {
      return this;
    }
  }

  Future<int> get profileLastModified async {
    final file = await getFile();
    return (await file.stat()).modified.microsecondsSinceEpoch;
  }

  String _stagingPath(String profilePath, String suffix) =>
      '$profilePath.${DateTime.now().microsecondsSinceEpoch}.$suffix';

  Future<void> _deleteStaging(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<Profile> saveFile(
    Uint8List bytes, {
    bool validate = true,
    bool isCheck = false,
  }) async {
    String content = utf8.decode(bytes);
    _requireProfileContent(content);
    // Backups written while profiles were stored ENC2~-encrypted
    // carry the at-rest ciphertext verbatim; decrypt it here so
    // restore parses YAML, not ciphertext. Plaintext passes
    // through unchanged; an undecryptable ENC2~ value throws
    // ProfileFileException instead of a YAML unmarshal error.
    if (profileFileStore.isEncryptedContent(content.trim())) {
      content = await profileFileStore.decryptContent(content.trim());
    }
    _requireProfileContent(content);
    final key = ageSecretKey;
    if (key != null && key.isNotEmpty) {
      try {
        final decrypted = await clashCore.decryptAgeConfig(content, key);
        if (decrypted.isNotEmpty) {
          content = decrypted;
        }
      } catch (_) {}
    }
    content = ImportNormalize.toMihomo(content);
    content = utils.patchYamlConfig(content);
    _requireProfileContent(content);
    final setup = validate ? await globalState.buildValidateParams(this) : null;
    if (setup != null) {
      final changed = profileContentChanged(await _existingContent(), content);
      await _writeFile(content, setup: setup);
      return _stamped(
        changed: changed,
        isCheck: isCheck,
      ).refreshDirectRulesCount();
    }
    if (validate) {
      final message = await clashCore.validateConfig(
        content,
        ageSecretKey: ageSecretKey,
      );
      if (message.isNotEmpty) {
        final patched = utils.patchValidateConfig(content);
        if (patched != content) {
          final patchedMessage = await clashCore.validateConfig(
            patched,
            ageSecretKey: ageSecretKey,
          );
          if (patchedMessage.isEmpty) {
            content = patched;
          } else {
            throw message;
          }
        } else {
          throw message;
        }
      }
    }
    final changed = profileContentChanged(await _existingContent(), content);
    await _writeFile(content);
    return _stamped(
      changed: changed,
      isCheck: isCheck,
    ).refreshDirectRulesCount();
  }

  Future<Profile> saveFileWithString(
    String value, {
    bool isCheck = false,
  }) async {
    String content = value;
    _requireProfileContent(content);
    if (profileFileStore.isEncryptedContent(content.trim())) {
      content = await profileFileStore.decryptContent(content.trim());
    }
    _requireProfileContent(content);
    final key = ageSecretKey;
    if (key != null && key.isNotEmpty) {
      try {
        final decrypted = await clashCore.decryptAgeConfig(content, key);
        if (decrypted.isNotEmpty) {
          content = decrypted;
        }
      } catch (_) {}
    }
    content = ImportNormalize.toMihomo(content);
    content = utils.patchYamlConfig(content);
    _requireProfileContent(content);
    final setup = await globalState.buildValidateParams(this);
    if (setup != null) {
      final changed = profileContentChanged(await _existingContent(), content);
      await _writeFile(content, setup: setup);
      return _stamped(
        changed: changed,
        isCheck: isCheck,
      ).refreshDirectRulesCount();
    }
    final message = await clashCore.validateConfig(
      content,
      ageSecretKey: ageSecretKey,
    );
    if (message.isNotEmpty) {
      final patched = utils.patchValidateConfig(content);
      if (patched != content) {
        final patchedMessage = await clashCore.validateConfig(
          patched,
          ageSecretKey: ageSecretKey,
        );
        if (patchedMessage.isEmpty) {
          content = patched;
        } else {
          throw message;
        }
      } else {
        throw message;
      }
    }
    final changed = profileContentChanged(await _existingContent(), content);
    await _writeFile(content);
    return _stamped(
      changed: changed,
      isCheck: isCheck,
    ).refreshDirectRulesCount();
  }

  Future<void> _import(
    String source, {
    required bool validate,
    List<String>? encodings,
  }) async {
    final setup = validate ? await globalState.buildValidateParams(this) : null;
    final message = await clashCore.importProfile(
      source: source,
      output: await appPath.getProfilePath(id),
      encodings: encodings,
      ageSecretKey: ageSecretKey ?? '',
      validate: validate,
      setup: setup,
    );
    if (message.isNotEmpty) {
      throw message;
    }
  }

  String? _derivedLabel(String? disposition) {
    if (_isHumanLabel(label)) return label!.trim();
    var fileName = utils.getFileNameForDisposition(disposition)?.trim();
    if (fileName != null) {
      fileName = fileName.replaceFirst(
        RegExp(r'\.(ya?ml|txt|conf)$', caseSensitive: false),
        '',
      );
      if (_isHumanLabel(fileName)) return fileName;
    }
    final host = Uri.tryParse(url)?.host ?? '';
    // Never persist an IP / localhost host as the label
    // (the 127.0.0.1 home-card name): leave it unset so
    // display falls back to the generic word.
    return _isHumanLabel(host) ? host : null;
  }

  Future<Profile> update({bool validate = true}) async {
    // T562: locally converted profiles re-run the on-device
    // converter over their stored sources; the produced YAML
    // lands through the same save path as a downloaded
    // profile, so managed overlays, chain injection and the
    // group defaults downstream see an ordinary profile file.
    if (hasConverterSources) {
      final result = await LocalConverterService.convert(
        converterItems!,
        traffic: converterTraffic,
        used: converterUsed,
        expire: converterExpire,
      );
      final usage = result.usage;
      final withInfo = copyWith(
        converterRevision: kLocalConverterRevision,
        subscriptionInfo: usage == null
            ? const SubscriptionInfo()
            : SubscriptionInfo(
                upload: usage.upload,
                download: usage.download,
                total: usage.total,
                expire: usage.expire,
              ),
      );
      return withInfo.saveFileWithString(result.yaml, isCheck: true);
    }
    final downloadPath = _stagingPath(
      await appPath.getProfilePath(id),
      'download',
    );
    try {
      await File(downloadPath).parent.create(recursive: true);
      final source = await request.fetchProfileSource(url, downloadPath);
      final headers = source.headers;
      final disposition = headers?['content-disposition']?.firstOrNull;
      final userinfo = headers?['subscription-userinfo']?.firstOrNull;
      final profile = copyWith(
        // Never persist the id as the label (it rendered
        // as a bare digit string on the home card): a real
        // stored label wins, then the disposition file
        // name (extension stripped, digit-only names
        // rejected), then the URL host.
        label: _derivedLabel(disposition),
        subscriptionInfo: SubscriptionInfo.formHString(userinfo),
      );
      final encodings = headers?['content-encoding'] ?? const <String>[];
      final previousContent = await _existingContent();
      await profile._import(
        source.path,
        validate: validate,
        encodings: source.remote ? encodings : null,
      );
      final changed = profileContentChanged(
        previousContent,
        await _existingContent() ?? '',
      );
      return await profile
          ._stamped(changed: changed, isCheck: true)
          .refreshDirectRulesCount();
    } finally {
      await _deleteStaging(downloadPath);
    }
  }
}
