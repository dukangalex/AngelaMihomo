import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:angelamihomo/models/models.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'geo_release.dart';
import 'managed_script_update.dart';
import 'path.dart';
import 'route_icon.dart';
import 'string.dart';

const managedScriptId = 'managed';
const managedAnchorGroup = 'AdBlock';

/// The managed script's two anchor groups — the default
/// proxy group and the manual selection group. Node library
/// managed bindings target them (upstream Bettbox names,
/// T436); this fork's managed script builds groups with the
/// same names.
const managedDefaultGroup = '默认代理';
const managedManualGroup = '手动选择';

/// Id of the script-library record seeded by the scrapped chain.22 line
/// (its `BuiltinScript.id`). That line is frozen and never ships; the
/// record only survives in on-device data of builds that trialed it.
const legacyBuiltinScriptId = 'builtin-hiclash';

/// One-time stock cleanup for the scrapped line's seeded duplicate.
///
/// The chain.22 line seeded a plain library record (id
/// [legacyBuiltinScriptId], same HiClash content as the managed script)
/// and its early builds bound stock profiles to it before the
/// default-off ruling removed the migration — without ever reclaiming
/// the bindings already written. Left alone, upgraded devices show two
/// identical built-in entries and profiles silently run the duplicate.
///
/// Removes the record and every binding pointing at it (profiles fall
/// back to no script, the default-off state). Bindings the app created
/// and bindings a user made by hand during that line's trial cannot be
/// told apart; per the default-off ruling both are cleared — the same
/// content stays available, unbound, through the managed mechanism.
/// Scripts and bindings with any other id are untouched.
///
/// Returns the updated config, or null when there is nothing to purge.
Config? purgeLegacyBuiltinScript(Config config) {
  final hasRecord = config.scriptProps.scripts.any(
    (script) => script.id == legacyBuiltinScriptId,
  );
  final hasBinding = config.profiles.any(
    (profile) => profile.scriptId == legacyBuiltinScriptId,
  );
  if (!hasRecord && !hasBinding) return null;
  return config.copyWith(
    scriptProps: config.scriptProps.copyWith(
      scripts: [
        for (final script in config.scriptProps.scripts)
          if (script.id != legacyBuiltinScriptId) script,
      ],
    ),
    profiles: [
      for (final profile in config.profiles)
        if (profile.scriptId == legacyBuiltinScriptId)
          profile.copyWith(scriptId: null)
        else
          profile,
    ],
  );
}

/// Applies a script-library choice to [profile]: [choice] is
/// [managedScriptId] for the bundled managed script, a library script
/// id, or null for no script at all.
///
/// This is the single write behind every surface that binds a script
/// to a profile — the scripts page per-profile picker and the edit
/// page's managed switch (via [profileWithManagedSwitch]) — so the
/// surfaces can never drift into parallel binding state. The routing
/// authority is [Profile.autonomousRouting] resolved against
/// [global]; [Profile.managed] is only its legacy mirror. A choice
/// that changes whether this profile is managed therefore writes
/// both together: turning managed on pins a managed base (keeping a
/// custom layer's rules), turning it off pins an original base
/// (keeping a profile custom layer, never reviving dormant rules).
/// A choice that leaves managed-ness as it already effectively is
/// touches only the script binding, so following the global default
/// stays following it. Bundles keep their baked-in managed routing
/// and choose a library script independently, as before.
Profile profileWithScriptChoice(
  Profile profile,
  String? choice, {
  AutonomousRouting global = const AutonomousRouting(),
}) {
  if (profile.bundle != null) {
    return profile.copyWith(
      managed: choice == managedScriptId,
      scriptId: choice == null || choice == managedScriptId ? null : choice,
    );
  }
  return _profileWithManagedChoice(
    profile,
    global,
    managed: choice == managedScriptId,
    scriptId: choice == null || choice == managedScriptId ? null : choice,
  );
}

/// The edit page's managed switch: same single write as
/// [profileWithScriptChoice], except turning managed off keeps
/// any library script binding instead of clearing it.
Profile profileWithManagedSwitch(
  Profile profile,
  AutonomousRouting global, {
  required bool managed,
}) {
  if (profile.bundle != null) {
    return profile.copyWith(managed: managed);
  }
  return _profileWithManagedChoice(
    profile,
    global,
    managed: managed,
    scriptId: managed ? null : profile.scriptId,
  );
}

Profile _profileWithManagedChoice(
  Profile profile,
  AutonomousRouting global, {
  required bool managed,
  required String? scriptId,
}) {
  final effective = profile.effectiveRouting(global);
  if (managed == effective.isManaged) {
    // Already effectively so (explicit choice, legacy binding
    // or the global default): only the script binding moves,
    // and a follow-global profile keeps following. The legacy
    // mirror is still brought in step for an explicit choice
    // (a stale flag must not outlive it), but never set for a
    // profile that is managed only through the global
    // default — that would pin it against later global
    // changes.
    final explicit =
        profile.autonomousRouting.mode != AutonomousRoutingMode.followGlobal;
    return profile.copyWith(
      managed: managed && (explicit || profile.managed),
      scriptId: scriptId,
    );
  }
  final routing = profile.autonomousRouting;
  if (managed) {
    if (routing.mode == AutonomousRoutingMode.custom) {
      return profile.copyWith(
        managed: true,
        scriptId: null,
        autonomousRouting: routing.copyWith(
          baseMode: AutonomousRoutingMode.managed,
        ),
      );
    }
    if (routing.mode == AutonomousRoutingMode.followGlobal &&
        global.mode == AutonomousRoutingMode.custom) {
      // Custom rules come from the global layer: the legacy
      // binding pins a managed base under them without
      // reviving this profile's dormant rules.
      return profile.copyWith(managed: true, scriptId: null);
    }
    return profile.copyWith(
      managed: true,
      scriptId: null,
      autonomousRouting: routing.copyWith(
        mode: AutonomousRoutingMode.managed,
        baseMode: AutonomousRoutingMode.managed,
      ),
    );
  }
  if (routing.mode == AutonomousRoutingMode.custom) {
    return profile.copyWith(
      managed: false,
      scriptId: scriptId,
      autonomousRouting: routing.copyWith(
        baseMode: AutonomousRoutingMode.original,
      ),
    );
  }
  // Managed came from the legacy binding, an explicit managed
  // choice, or the global default (managed, or custom on a
  // managed base). Pinning original is the visible opt-out;
  // dormant rules stay dormant.
  return profile.copyWith(
    managed: false,
    scriptId: scriptId,
    autonomousRouting: routing.copyWith(
      mode: AutonomousRoutingMode.original,
      baseMode: AutonomousRoutingMode.original,
    ),
  );
}

/// Managed-script QUIC option keys — the single source of truth.
///
/// These are the keys the bundled managed script declares in
/// `ruleOptionsEnable` (assets/scripts/managed.js) and the only
/// spellings that may be written into [ManagedProps.options]:
/// the script rejects unknown custom-option keys outright, so a
/// drifted spelling does not merely no-op, it fails generation.
/// The settings page once wrote `禁用内核QUIC流量` /
/// `放行直连QUIC流量` (and an earlier build `屏蔽内核QUIC流量`),
/// which the script never recognised — both QUIC switches were
/// dead in managed mode and the two surfaces disagreed.
/// [migrateManagedOptions] folds those stored legacy spellings
/// onto the current keys; every read/write of managed options
/// goes through it (or these constants) so the drift cannot
/// return. A machine test pins the constants against the
/// script's declared keys.
const managedQuicBlockOption = '屏蔽国外QUIC';
const managedQuicAllowDirectOption = '放行直连QUIC';

/// Legacy spellings of [managedQuicBlockOption], newest first:
/// when several are stored, the newest spelling the user last
/// toggled wins over older ones, and the current key wins over
/// all legacy spellings.
const legacyManagedQuicBlockOptions = ['禁用内核QUIC流量', '屏蔽内核QUIC流量'];
const legacyManagedQuicAllowDirectOptions = ['放行直连QUIC流量'];

/// Returns [options] with every legacy QUIC spelling folded
/// onto its current key and removed. Other options pass
/// through untouched; the input map is not modified.
Map<String, bool> migrateManagedOptions(Map<String, bool> options) {
  final migrated = Map<String, bool>.of(options);
  void fold(String current, List<String> legacy) {
    bool? value = migrated[current];
    for (final key in legacy) {
      value ??= migrated[key];
      migrated.remove(key);
    }
    if (value != null) migrated[current] = value;
  }

  fold(managedQuicBlockOption, legacyManagedQuicBlockOptions);
  fold(managedQuicAllowDirectOption, legacyManagedQuicAllowDirectOptions);
  return migrated;
}

/// The stored value of a QUIC option under any spelling,
/// or null when the user never set it (script default applies).
bool? managedQuicOptionValue(Map<String, bool> options, String current) =>
    migrateManagedOptions(options)[current];

const _managedScriptAsset = 'assets/scripts/managed.js';
const _routeCatalogAsset = 'assets/scripts/routing.json';
const _routeIconBaseUrl =
    'https://raw.githubusercontent.com/dukangalex/angelamihomo-icons/main/icon/svg/';

/// Pre-T214 icon base under the upstream org. Stored profiles and
/// group configs still carry URLs with this prefix; they keep
/// resolving to the bundled assets so existing setups do not lose
/// their icons. New URLs are always built on [_routeIconBaseUrl].
const _legacyRouteIconBaseUrl =
    'https://raw.githubusercontent.com/appshubcc/Qure_Style_SVG/main/icon/svg/';

String? _routeIconBaseOf(String url) {
  if (url.startsWith(_routeIconBaseUrl)) return _routeIconBaseUrl;
  if (url.startsWith(_legacyRouteIconBaseUrl)) {
    return _legacyRouteIconBaseUrl;
  }
  return null;
}

const _routeIconCommonDir = 'common/';
const _routeIconAssetDir = 'assets/route_svg/';
final _versionPattern = RegExp(r'^//\s*@version\s+(\d+)\s*$', multiLine: true);
final _catalogSetPattern = RegExp(r'^(geosite|geoip):(.+)$');
Set<String> _bundledRouteIcons = const {};
Future<void>? _bundledRouteIconsLoad;

Future<void> loadBundledRouteIcons() => _bundledRouteIconsLoad ??= () async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  _bundledRouteIcons = {
    for (final asset in manifest.listAssets())
      if (asset.startsWith(_routeIconAssetDir))
        asset.substring(_routeIconAssetDir.length),
  };
}();

String? routeIconAsset(String? url) {
  if (url == null) return null;
  final segments = Uri.tryParse(url)?.pathSegments;
  final icon = segments?.lastOrNull;
  if (icon == null || icon.isEmpty) return null;
  // Own icon-library URLs (angelamihomo-icons raw, legacy Qure base,
  // HiClash jsdelivr mirror used by the converter skeletons) all
  // resolve to the bundled copy: never fetch over the network.
  final ownLibrary =
      _routeIconBaseOf(url) != null ||
      url.contains('/Icons/svg/') ||
      url.contains('/icon/svg/');
  if (!ownLibrary) return null;
  if (_bundledRouteIcons.contains(icon)) return '$_routeIconAssetDir$icon';
  // Skeleton filenames differ in case for a few icons (Fcm.svg vs
  // bundled FCM.svg); resolve case-insensitively.
  final lower = icon.toLowerCase();
  for (final bundled in _bundledRouteIcons) {
    if (bundled.toLowerCase() == lower) return '$_routeIconAssetDir$bundled';
  }
  return null;
}

/// Whether [url] addresses the built-in route icon set. Since chain.26
/// (T167) every catalog icon ships inside the app, so these URLs resolve
/// locally via [routeIconAsset] and must never be fetched over the
/// network; an unbundled one renders the default icon instead.
bool isRouteIconUrl(String? url) =>
    url != null &&
    (_routeIconBaseOf(url) != null ||
        url.contains('/Icons/svg/') ||
        url.contains('/icon/svg/'));

final _prefixStart = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _prefixPattern = RegExp(
  r'^(?:\p{Script=Han}{1,2}|(?:(?!\p{Script=Han})[\p{L}\p{N}])+)',
  unicode: true,
);

String bundlePrefixOf(String label) {
  final text = label.trim();
  final start = text.indexOf(_prefixStart);
  if (start < 0) return text;
  return _prefixPattern.firstMatch(text.substring(start))?.group(0) ?? text;
}

/// Normalizes a user-supplied GitHub URL to its canonical
/// raw.githubusercontent.com form. Non-GitHub URLs (including any
/// jsDelivr URL a user pasted themselves) are returned unchanged —
/// the app never rewrites user URLs onto a CDN mirror.
String mirrorUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return url;
  final segments = uri.pathSegments;
  final (owner, repo, rest) = switch (uri.host) {
    'raw.githubusercontent.com' when segments.length >= 4 => (
      segments[0],
      segments[1],
      segments.sublist(2),
    ),
    'github.com'
        when segments.length >= 5 &&
            (segments[2] == 'blob' || segments[2] == 'raw') =>
      (segments[0], segments[1], segments.sublist(3)),
    _ => (null, null, const <String>[]),
  };
  if (owner == null || repo == null) return url;
  final heads = rest.length >= 4 && rest[0] == 'refs' && rest[1] == 'heads';
  final branch = heads ? rest[2] : rest[0];
  final path = (heads ? rest.sublist(3) : rest.sublist(1)).join('/');
  return 'https://raw.githubusercontent.com/$owner/$repo/$branch/$path';
}

String? routeIconUrl(String? icon) {
  if (icon == null || icon.isEmpty) return null;
  if (icon.startsWith('http://') || icon.startsWith('https://')) {
    return mirrorUrl(icon);
  }
  final path = icon.contains('/') ? icon : '$_routeIconCommonDir$icon';
  return '$_routeIconBaseUrl${path.split('/').map(Uri.encodeComponent).join('/')}';
}

const builtInIconSetId = 'qure';

IconSet routeIconSet(RouteCatalog catalog) => IconSet(
  id: builtInIconSetId,
  name: 'Qure Style SVG',
  icons: [
    for (final icon in catalog.icons)
      if (routeIconUrl(icon) case final url?) IconSetIcon(name: icon, url: url),
  ],
);

String routeIconValue(String url) {
  final base = _routeIconBaseOf(url);
  if (base == null) return url;
  final path = Uri.decodeComponent(url.substring(base.length));
  return path.startsWith(_routeIconCommonDir)
      ? path.substring(_routeIconCommonDir.length)
      : path;
}

List<String> managedRegions(
  RouteCatalog catalog,
  List<String>? enabled, [
  List<CustomRegion> customRegions = const [],
]) {
  // An empty stored list is "not configured", never "no
  // regions" — it once nuked every region group and dumped
  // all nodes into 其他节点 (2027-01-02). Fall back to the
  // preset defaults, same as a null list.
  final effective = (enabled == null || enabled.isEmpty) ? null : enabled;
  return [
    for (final region in catalog.regions)
      if (effective?.contains(region.name) ?? region.preset) region.name,
    for (final region in customRegions)
      if (effective?.contains(region.name) ?? true) region.name,
  ];
}

List<String> orderManagedGroups({
  required List<String> presets,
  required List<String> customs,
  required List<String> saved,
  List<String> regions = const [],
}) {
  final groups = [...presets];
  final anchor = groups.indexOf(managedAnchorGroup);
  groups.insertAll(anchor < 0 ? groups.length : anchor, customs);
  groups.addAll(regions);
  if (saved.isEmpty) return groups;
  final rank = {for (final (index, name) in saved.indexed) name: index};
  var last = -1.0;
  final keyed = <({String name, int index, double key})>[];
  for (final (index, name) in groups.indexed) {
    final order = rank[name];
    if (order != null) last = order.toDouble();
    keyed.add((name: name, index: index, key: order?.toDouble() ?? last + 0.5));
  }
  keyed.sort(
    (a, b) => a.key != b.key ? a.key.compareTo(b.key) : a.index - b.index,
  );
  return [for (final entry in keyed) entry.name];
}

class CustomRuleSet {
  static const domain = 'domain';
  static const ipcidr = 'ipcidr';
  static const behaviors = [domain, ipcidr];
  static final _ipPattern = RegExp(
    r'geoip|ipcidr|(^|[/_.-])ip([/_.-]|$)',
    caseSensitive: false,
  );
  static final _extensionPattern = RegExp(
    r'\.(mrs|ya?ml|txt|list|conf)$',
    caseSensitive: false,
  );
  static final _tagPattern = RegExp(r'[^\p{L}\p{N}_-]', unicode: true);

  final String behavior;
  final String url;

  const CustomRuleSet({required this.behavior, required this.url});

  static CustomRuleSet? parse(String key) {
    for (final behavior in behaviors) {
      if (key.startsWith('$behavior:')) {
        return CustomRuleSet(
          behavior: behavior,
          url: key.substring(behavior.length + 1),
        );
      }
    }
    return null;
  }

  static bool isValidUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static String guessBehavior(String url) =>
      _ipPattern.hasMatch(Uri.tryParse(url.trim())?.path ?? '')
      ? ipcidr
      : domain;

  bool get ip => behavior == ipcidr;

  String get key => '$behavior:$url';

  String get format {
    final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
    if (path.endsWith('.mrs')) return 'mrs';
    if (path.endsWith('.yaml') || path.endsWith('.yml')) return 'yaml';
    return 'text';
  }

  String get name {
    final uri = Uri.tryParse(url);
    final file =
        uri?.pathSegments.lastWhere(
          (segment) => segment.isNotEmpty,
          orElse: () => '',
        ) ??
        '';
    final name = file.replaceFirst(_extensionPattern, '');
    return name.isEmpty ? uri?.host ?? url : name;
  }

  String get tag => name.replaceAll(_tagPattern, '_');
}

class RouteCatalogIndex {
  final RouteCatalog catalog;
  final Map<String, RouteRuleSet> sets;
  final Map<String, String> icons;
  final Set<String> _names;
  final Map<String, String> _aliases;
  final List<String> _sortedAliasKeys;
  final Map<String, String> _serviceSets;

  RouteCatalogIndex(this.catalog)
    : sets = {for (final set in catalog.sets) set.key: set},
      icons = routeIconIndex(catalog.icons),
      _names = catalog.icons.toSet(),
      _aliases = _buildAliases(catalog, catalog.icons.toSet()),
      _sortedAliasKeys = _buildSortedAliasKeys(
        _buildAliases(catalog, catalog.icons.toSet()),
      ),
      _serviceSets = {
        for (final service in catalog.services)
          if (service.icon case final icon? when icon.isNotEmpty)
            for (final key in service.sets) key: icon,
      };

  static Map<String, String> _buildAliases(
    RouteCatalog catalog,
    Set<String> names,
  ) {
    final map = <String, String>{};
    void put(String key, String? icon) {
      if (icon == null || icon.isEmpty || !names.contains(icon)) return;
      final clean = key.trim().toLowerCase();
      if (clean.isNotEmpty) map.putIfAbsent(clean, () => icon);
    }

    for (final region in catalog.regions) {
      put(region.name, region.icon);
    }
    for (final service in catalog.services) {
      put(service.name, service.icon);
      for (final keyword in service.keywords) {
        put(keyword, service.icon);
      }
    }
    for (final MapEntry(:key, :value) in defaultRouteAliases.entries) {
      put(key, value);
    }
    return map;
  }

  static List<String> _buildSortedAliasKeys(Map<String, String> aliases) =>
      aliases.keys.toList()..sort((a, b) => b.length.compareTo(a.length));

  String? _matchName(String name) {
    final clean = name.trim().toLowerCase();
    if (clean.isEmpty) return null;
    if (_aliases[clean] case final icon?) return icon;
    final tokens = routeWordPattern
        .allMatches(clean)
        .map((m) => m.group(0) ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    for (final key in _sortedAliasKeys) {
      if (routeHanPattern.hasMatch(key)) {
        if (clean.contains(key)) return _aliases[key];
      } else {
        if (tokens.contains(key)) return _aliases[key];
      }
    }
    for (final token in tokens) {
      if (_aliases[token] case final icon?) return icon;
    }
    if (matchRouteIcon(clean, icons) case final icon?) return icon;
    for (final token in tokens) {
      if (token.length < 2) continue;
      if (matchRouteIcon(token, icons) case final icon?) return icon;
    }
    return null;
  }

  String? autoIcon(String name, Iterable<String> keys) {
    if (_matchName(name) case final icon?) return icon;
    for (final key in keys) {
      if (CustomRuleSet.parse(key) case final custom?) {
        if (_matchName(custom.name) case final icon?) return icon;
      }
      if (_serviceSets[key] case final icon?) return icon;
      if (sets[key]?.icon case final icon? when icon.isNotEmpty) return icon;
      if (_catalogSetPattern.firstMatch(key) case final match?) {
        if (match.group(2) case final tag? when tag.isNotEmpty) {
          if (_matchName(tag) case final icon?) return icon;
        }
      }
    }
    return null;
  }

  String? iconOf(CustomRoute route) {
    final icon = route.icon;
    if (icon == null) return autoIcon(route.name, route.sets);
    if (icon.isEmpty) return null;
    if (icon.isHttpUrl || _names.contains(icon)) return icon;
    final name = icon.substring(icon.lastIndexOf('/') + 1);
    return matchRouteIcon(
          name.endsWith('.svg') ? name.substring(0, name.length - 4) : name,
          icons,
        ) ??
        autoIcon(route.name, route.sets);
  }

  String? iconUrlOf(CustomRoute route) => routeIconUrl(iconOf(route));
}

class ManagedScript {
  const ManagedScript._();

  static Future<File> _catalogFile() async {
    final script = await appPath.getScriptPath(managedScriptId);
    return File(p.join(p.dirname(script), '$managedScriptId.routing.json'));
  }

  static Future<String> _readCatalog(ManagedProps props) async {
    if (syncedVersion(props) != null) {
      final file = await _catalogFile();
      if (await file.exists()) return file.readAsString();
    }
    return rootBundle.loadString(_routeCatalogAsset, cache: false);
  }

  static Future<RouteCatalogIndex> _parseCatalog(String text) => Isolate.run(
    () => RouteCatalogIndex(
      RouteCatalog.fromJson(jsonDecode(text) as Map<String, Object?>),
    ),
  );

  static Future<RouteCatalogIndex> catalog(ManagedProps props) async {
    final (index, _) = await (
      _readCatalog(props).then(_parseCatalog),
      loadBundledRouteIcons(),
    ).wait;
    return index;
  }

  static Future<List<Map<String, Object?>>> _routes(ManagedProps props) async {
    final enabled = [
      for (final route in props.routes)
        if (route.enabled && route.sets.isNotEmpty) route,
    ];
    if (enabled.isEmpty) return const [];
    final index = enabled.any((route) => route.icon?.isHttpUrl != true)
        ? await catalog(props)
        : null;
    return [
      for (final route in enabled)
        {
          'name': route.name,
          'icon': ?routeIconUrl(index?.iconOf(route) ?? route.icon),
          'target': ?route.target,
          'sets': [
            for (final key in route.sets)
              if (_catalogSetPattern.firstMatch(key) case final match?)
                {'type': match.group(1), 'tag': match.group(2)}
              else if (CustomRuleSet.parse(key) case final custom?)
                {
                  'type': custom.ip ? 'geoip' : 'geosite',
                  'tag': custom.tag,
                  'url': mirrorUrl(custom.url),
                  'format': custom.format,
                },
          ],
        },
    ];
  }

  static const _customVersionPrefix = 'custom:';

  static String _bundledVersion = '';

  static String get bundledVersion => _bundledVersion;

  static String? parseVersion(String content) =>
      _versionPattern.firstMatch(content)?.group(1);

  static Future<String> readBundled() =>
      rootBundle.loadString(_managedScriptAsset);

  /// The bundled script as refreshed by the data channel (chain.28,
  /// T199): the channel copy stored by ManagedScriptUpdateService
  /// wins when it exists and its @version is at least the bundled
  /// asset's, otherwise the bundled asset itself. Any channel-side
  /// problem falls back to the bundled asset — the bundled copy is
  /// the floor and always works.
  static Future<String> readEffective() async {
    final bundled = await readBundled();
    // The channel copy lives under the app support directory, whose
    // resolution starts in AppPath's constructor. Only consult it
    // once that resolution has landed: before it (app startup race,
    // plugin-less test environments) the bundled asset applies, and
    // awaiting the directory here could stall script loading.
    if (!appPath.dataDir.isCompleted) return bundled;
    String effective;
    try {
      final channel = await ManagedScriptUpdateService().readChannelCopy();
      effective = ManagedScriptUpdateService.resolveEffectiveContent(
        bundledContent: bundled,
        channelContent: channel,
      );
    } catch (_) {
      effective = bundled;
    }
    // The script's rule-provider and geox-url entries name a
    // dated geo-data release; re-point the project's own URLs
    // at the newest resolved release so a daily data release
    // takes effect without an app update. Only the effective
    // (bundled/channel) script is rewritten — a user-customised
    // script goes through read() and is never touched — and
    // only project geo-data URLs move; custom sources inside
    // the script stay exactly as written. Payloads from the
    // new tag still pass the signed-manifest gate in the
    // kernel before use.
    try {
      final tag = await GeoReleaseResolver().currentGeoDataTag();
      return rewriteProjectGeoUrlsInText(effective, tag);
    } catch (_) {
      return effective;
    }
  }

  static Future<void> loadBundledVersion() async {
    final content = await readBundled();
    _bundledVersion = parseVersion(content) ?? '';
  }

  static int compareVersions(String a, String b) {
    final numA = BigInt.tryParse(a);
    final numB = BigInt.tryParse(b);
    if (numA != null && numB != null) {
      return numA.compareTo(numB);
    }
    return a.compareTo(b);
  }

  static bool isCustom(ManagedProps props) =>
      props.syncedVersion?.startsWith(_customVersionPrefix) ?? false;

  static String? syncedVersion(ManagedProps props) {
    final version = props.syncedVersion;
    if (version == null) return null;
    if (version.startsWith(_customVersionPrefix)) return version;
    // AngelaMihomo (chain.26, T166): remote sync is gone — the bundled
    // script and route catalog are the only built-in source and they
    // update with the app. A stored sync version from an older install
    // is ignored, so its files fall back to the bundled copies.
    return null;
  }

  static String version(ManagedProps props) =>
      syncedVersion(props) ?? bundledVersion;

  static Future<String> read(ManagedProps props) async {
    if (syncedVersion(props) != null) {
      final file = File(await appPath.getScriptPath(managedScriptId));
      if (await file.exists()) return file.readAsString();
    }
    return readEffective();
  }

  static Future<Script> script(
    ManagedProps props, {
    String? raw,
    bool bundled = false,
  }) async {
    final source = raw ?? (bundled ? await readBundled() : await read(props));
    final routes = await _routes(props);
    final prelude = [
      if (routes.isNotEmpty) 'const bettboxRoutes = ${jsonEncode(routes)};',
      // Empty list = not configured: injecting it would filter
      // out every region group in the script (2027-01-02).
      if (props.regions case final regions? when regions.isNotEmpty)
        'const bettboxRegions = ${jsonEncode(regions)};',
      if (props.customRegions.isNotEmpty)
        'const bettboxCustomRegions = ${jsonEncode([
          for (final cr in props.customRegions) {'name': cr.name, 'regex': cr.regex, 'icon': ?routeIconUrl(defaultRouteAliases[cr.name.trim().toLowerCase()] ?? defaultRouteAliases[cr.name.trim()])},
        ])};',
      if (props.order.isNotEmpty)
        'const bettboxOrder = ${jsonEncode(props.order)};',
    ];
    final content = prelude.isEmpty ? source : '${prelude.join('\n')}\n$source';
    return Script(
      id: managedScriptId,
      label: managedScriptId,
      content: content,
      // Legacy QUIC spellings stored by older builds fold onto
      // the script's current keys here, at the one place the
      // options cross into the script (which rejects unknown
      // keys), so stored state self-heals on the next save.
      customOptions: migrateManagedOptions(props.options),
      digest: content.toMd5(),
      volatile: volatileScriptPattern.hasMatch(source),
    );
  }

  static Future<String?> save(String content) async {
    final normalized = content.replaceAll(RegExp(r'\r\n?'), '\n');
    final bundled = (await readBundled()).replaceAll(RegExp(r'\r\n?'), '\n');
    if (normalized == bundled) {
      await restore();
      return null;
    }
    await _write(File(await appPath.getScriptPath(managedScriptId)), content);
    return '$_customVersionPrefix${normalized.toMd5()}';
  }

  static Future<void> _write(File file, String content) async {
    final temp = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    await temp.parent.create(recursive: true);
    await temp.writeAsString(content, flush: true);
    await temp.rename(file.path);
  }

  static Future<void> restore() async {
    for (final file in [
      File(await appPath.getScriptPath(managedScriptId)),
      await _catalogFile(),
    ]) {
      if (await file.exists()) await file.delete();
    }
  }
}

/// Dialer-proxy references the scripted-config pass
/// fail-closed, as `proxyName → originalTarget` lines.
///
/// The managed script's fixDialerProxy step (and its final
/// sweep in main) points a node's `dialer-proxy` at REJECT
/// when the entry was filtered out of the generated config
/// or names a group that was not generated — a chained node
/// must never degrade to direct dialing. The script itself
/// cannot report this, so the app compares the script's
/// input and output proxy lists and logs every fail-close.
/// A reference merely renamed alongside its entry node (the
/// script normalizes node names) is not reported.
List<String> failClosedDialerProxyRefs(
  List<dynamic> inputProxies,
  List<dynamic> outputProxies,
) {
  final outputByName = <String, Map>{};
  for (final proxy in outputProxies) {
    if (proxy is Map && proxy['name'] is String) {
      outputByName[proxy['name'] as String] = proxy;
    }
  }
  final blocked = <String>[];
  for (final proxy in inputProxies) {
    if (proxy is! Map) continue;
    final name = proxy['name'];
    final target = proxy['dialer-proxy'];
    if (name is! String || target is! String || target.isEmpty) continue;
    if (target == 'REJECT' || target == 'REJECT-DROP') continue;
    final output = outputByName[name];
    if (output == null) continue; // node itself was dropped; not this report
    final outputTarget = output['dialer-proxy'];
    if (outputTarget == null ||
        outputTarget == 'REJECT' ||
        outputTarget == 'REJECT-DROP') {
      blocked.add('$name → $target');
    }
  }
  return blocked;
}
