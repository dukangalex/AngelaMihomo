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
import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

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
    final map = <String, int?>{};
    for (final part in info.split(';')) {
      final eq = part.indexOf('=');
      if (eq <= 0) continue;
      // Providers vary the casing and spacing freely
      // (" Upload = 1024 ; EXPIRE=..."); both must parse.
      final key = part.substring(0, eq).trim().toLowerCase();
      map[key] = _parseValue(part.substring(eq + 1).trim());
    }
    int nonNegative(String key) {
      final value = map[key] ?? 0;
      return value < 0 ? 0 : value;
    }

    return SubscriptionInfo(
      upload: nonNegative('upload'),
      download: nonNegative('download'),
      total: nonNegative('total'),
      expire: normalizeExpireSeconds(nonNegative('expire')),
    );
  }

  /// Expire stamps arrive in seconds from most providers but in
  /// milliseconds (occasionally microseconds) from some; every
  /// stored/displayed value is seconds. Anything past the year
  /// 2100 in seconds cannot be a real expiry, so it is scaled
  /// down until it can be.
  static int normalizeExpireSeconds(int expire) {
    var value = expire;
    while (value > 4102444800) {
      value ~/= 1000;
    }
    return value;
  }
}

extension SubscriptionInfoExtension on SubscriptionInfo {
  bool get hasUsage => upload + download + total > 0;

  /// Usage figures or a bare expiry: an expire-only header still
  /// carries a fact the card must show, even with no traffic
  /// numbers at all.
  bool get hasInfo => hasUsage || expire > 0;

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
    String? converterTraffic,
    String? converterUsed,
    String? converterExpire,
    @JsonKey(name: 'group-switches')
    @Default({})
    Map<String, bool> groupSwitches,
    // T578: count reported by the core after the last setup —
    // subscription rules retargeted off DIRECT onto the proxy
    // path (see SetupResult.directRulesRetargeted). Shown on
    // the profile card when greater than zero.
    @Default(0) int directRulesRetargeted,
    @Default(ProfileUsageStyle.bar) ProfileUsageStyle usageStyle,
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

/// Merge a finished update into the profile as it stands now.
/// The download ran against a snapshot; edits made meanwhile
/// (label, URL, selections, overrides, bundle membership) are
/// the user's latest word and must not roll back, and a profile
/// deleted meanwhile must not resurrect — that returns null.
/// Only what the update itself produced is carried over: the
/// content/check stamps, the usage figures, and a label the
/// download supplied for a profile that still has none.
Profile? mergeUpdatedProfile({
  required Profile? latest,
  required Profile updated,
}) {
  if (latest == null) return null;
  return latest.copyWith(
    label: latest.label ?? updated.label,
    lastUpdateDate: updated.lastUpdateDate,
    lastCheckedDate: updated.lastCheckedDate,
    subscriptionInfo: updated.subscriptionInfo,
    isUpdating: false,
  );
}

/// How long automatic update waits after [failures]
/// consecutive failures: five minutes doubling to a six-hour
/// ceiling, so a dead subscription is not retried every
/// scheduler tick forever.
Duration autoUpdateBackoffDelay(int failures) {
  if (failures <= 0) return Duration.zero;
  final minutes = 5 << (failures - 1).clamp(0, 7);
  return Duration(minutes: minutes > 360 ? 360 : minutes);
}

extension ProfileExtension on Profile {
  ProfileType get type => bundle != null
      ? ProfileType.bundle
      : url.isEmpty
      ? ProfileType.file
      : ProfileType.url;

  bool get hasConverterSources =>
      converterItems != null && converterItems!.trim().isNotEmpty;

  /// The one refresh-eligibility rule every surface reads:
  /// automatic update, update-all, the single card, the
  /// broadcast action, bundle members and the home widget.
  /// A converter profile has no URL (its type reads as file)
  /// but re-runs its stored sources, and a bundle refreshes
  /// through its members; only a plain local file cannot
  /// refresh. Gating on `type == ProfileType.url` anywhere
  /// silently excludes converter subscriptions.
  bool get canRefresh =>
      bundle != null || url.isNotEmpty || hasConverterSources;

  bool get realAutoUpdate => canRefresh ? autoUpdate : false;

  bool get isManaged => bundle != null || managed;

  /// T647 m7: the checked age is worth showing separately only
  /// when it is not the same moment as the content update.
  bool get hasDistinctCheckedDate {
    final checked = lastCheckedDate;
    if (checked == null) return false;
    final updated = lastUpdateDate;
    if (updated == null) return true;
    return checked.difference(updated).abs() > const Duration(minutes: 1);
  }

  /// The card's age text: content-update age, plus the checked
  /// age when the last successful check is not the moment the
  /// content last changed, so a verified-unchanged sync visibly
  /// moves the checked age instead of leaving a stale update
  /// age as the only timestamp. Every surface that shows a
  /// profile's age uses this one text; showing the update age
  /// alone after an "already latest" sync read as the sync not
  /// having happened.
  String get agesText {
    final updated = lastUpdateDate?.lastUpdateTimeDesc ?? '';
    if (!hasDistinctCheckedDate) return updated;
    final checked = appLocalizations.checkedAgo(
      lastCheckedDate!.lastUpdateTimeDesc,
    );
    return updated.isEmpty ? checked : '$updated · $checked';
  }

  /// Homepage one-liner (Bettbox-style wording only): a single
  /// "updated {age}" using the most recent successful sync
  /// moment — content change or verified-unchanged check,
  /// whichever is later — so the line always moves on sync
  /// without the verbose two-timestamp form.
  String get homeUpdatedText {
    final updated = lastUpdateDate;
    final checked = lastCheckedDate;
    final latest = updated == null
        ? checked
        : checked == null || updated.isAfter(checked)
        ? updated
        : checked;
    if (latest == null) return '';
    return appLocalizations.updatedAtAgo(latest.lastUpdateTimeDesc);
  }

  bool get runsManagedScript => bundle == null && managed;

  List<MapEntry<String, SubscriptionInfo>> get subscriptionUsages {
    final info = subscriptionInfo;
    if (info != null && info.hasInfo) return [MapEntry(label ?? id, info)];
    final seen = <SubscriptionInfo>{};
    return [
      for (final entry in providerSubscriptions.entries)
        if (entry.value.hasInfo && seen.add(entry.value)) entry,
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
      return _stamped(changed: changed, isCheck: isCheck);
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
    return _stamped(changed: changed, isCheck: isCheck);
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
      return _stamped(changed: changed, isCheck: isCheck);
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
    return _stamped(changed: changed, isCheck: isCheck);
  }

  Future<void> _import(
    String source, {
    required bool validate,
    List<String>? encodings,
    String? previousContentHash,
  }) async {
    final setup = validate ? await globalState.buildValidateParams(this) : null;
    final message = await clashCore.importProfile(
      source: source,
      output: await appPath.getProfilePath(id),
      encodings: encodings,
      ageSecretKey: ageSecretKey ?? '',
      validate: validate,
      setup: setup,
      previousContentHash: previousContentHash,
    );
    if (message.isNotEmpty) {
      throw message;
    }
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
      if (result.failedSourceCount > 0) {
        commonPrint.warn(
          'Converter refresh: ${result.failedSourceCount} source(s) '
          'could not be fetched; the profile holds the rest',
        );
      }
      final usage = result.usage;
      final withInfo = copyWith(
        // No usage reported this run keeps the last known
        // figures instead of blanking the card.
        subscriptionInfo: usage == null
            ? subscriptionInfo
            : SubscriptionInfo(
                upload: usage.upload,
                download: usage.download,
                total: usage.total,
                expire: SubscriptionInfo.normalizeExpireSeconds(usage.expire),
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
        label: label ?? utils.getFileNameForDisposition(disposition) ?? id,
        subscriptionInfo: userinfo == null
            ? subscriptionInfo
            : SubscriptionInfo.formHString(userinfo),
      );
      final encodings = headers?['content-encoding'] ?? const <String>[];
      final previousContent = await _existingContent();
      await profile._import(
        source.path,
        validate: validate,
        encodings: source.remote ? encodings : null,
        // The stored profile is encrypted at rest, so the core
        // cannot byte-compare the download against it and used
        // to run a full config parse (serialized behind the
        // core's parse lock) on every sync, changed or not.
        // Handing it the stored plaintext's hash lets it skip
        // validation and the rewrite when the normalized
        // download is byte-identical to what is already stored
        // and was validated when stored.
        previousContentHash: previousContent == null
            ? null
            : sha256.convert(utf8.encode(previousContent)).toString(),
      );
      final changed = profileContentChanged(
        previousContent,
        await _existingContent() ?? '',
      );
      return profile._stamped(changed: changed, isCheck: true);
    } finally {
      await _deleteStaging(downloadPath);
    }
  }
}
