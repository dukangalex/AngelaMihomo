import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
// TextDirection is hidden from intl for the same
// reason as in block_home.dart: the layout uses
// dart:ui's, intl's same-named bidi class would
// shadow it.
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'block_home.dart';

/// T521/T528 （版面设置， user rulings 2026-12-04
/// 06:01 and the block-era follow-up): the home
/// layout settings — panel opacity, module gap,
/// text size, label colour and a custom home
/// background. Every control writes the
/// AppSettingProps store the moment it moves
/// (live effect, persisted with the rest of the
/// app settings), every range is clamped to the
/// guarded band the home panel can honour, and
/// every item carries its own restore-default.
///
/// Ranges and defaults:
/// - opacity 0..1 (default 0, most transparent) — a normalized
///   value; the painter maps it onto the block
///   faces' alpha tokens so the faces stay plainly
///   translucent at both ends, never invisible,
///   never opaque. Manual setting always wins.
/// - module gap 0.5..1.75 (default 1.0) — the
///   block panel's gap factor: the three named
///   stops are 紧凑 0.5 / 标准 1.0 / 宽松 1.75;
///   block widths redistribute so the panel's
///   total size never moves. (T528: this replaces
///   the ribbon's track width — the blocks have
///   no track, and the old stored value is
///   ignored on read.)
/// - text size 0.90..1.25 (default 1.0) — the
///   block text additionally never drops below
///   the 11dp readability floor.
/// - label colour: a preset id or null （跟随默认）.
/// - background: a file name inside the app data
///   directory, or null for the default field.
class HomeLayoutSettingsView extends ConsumerWidget {
  const HomeLayoutSettingsView({super.key});

  static const double opacityDefault = 0.0;
  static const double moduleGapDefault = 1.0;
  static const double fontScaleDefault = 1.0;
  static const double moduleGapMin = 0.5;
  static const double moduleGapMax = 1.75;
  static const double fontScaleMin = 0.90;
  static const double fontScaleMax = 1.25;

  void _update(WidgetRef ref, AppSettingProps Function(AppSettingProps) fn) {
    ref.read(appSettingProvider.notifier).updateState(fn);
  }

  Widget _sliderRow({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required double defaultValue,
    required ValueChanged<double> onChanged,
  }) => _ThrottledSliderRow(
    title: title,
    value: value,
    min: min,
    max: max,
    divisions: divisions,
    defaultValue: defaultValue,
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingProvider);
    final brightness = Theme.of(context).brightness;
    // T610 item 5 (P0): the live miniature is pinned
    // at the sheet's top; the controls scroll under
    // it. The settings write through the moment they
    // move, so the miniature — driven by the same
    // store — is the covered home surface's stand-in,
    // never a draft with an apply step. The miniature
    // is height-capped at half the sheet body: the
    // panel's aspect is a full screen's, and an
    // uncapped miniature would crowd the controls
    // out of a short sheet (or overflow it); the
    // shell's FittedBox absorbs the cap by scaling
    // the whole miniature down further.
    return LayoutBuilder(
      builder: (context, constraints) {
        // c34: never let an unbounded sheet height turn the
        // preview cap / Expanded below into a layout error
        // that blanks the sheet (and reads as a blank page).
        final bodyHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height * 0.58;
        return SizedBox(
          height: bodyHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: bodyHeight * 0.5),
                child: const HomePreviewThumb(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _sliderRow(
                        title: appLocalizations.homeBandOpacity,
                        value: settings.homeLayoutOpacity,
                        min: 0,
                        max: 1,
                        divisions: 20,
                        defaultValue: opacityDefault,
                        onChanged: (v) => _update(
                          ref,
                          (s) => s.copyWith(homeLayoutOpacity: v),
                        ),
                      ),
                      _sliderRow(
                        title: appLocalizations.homeModuleSpacing,
                        value: settings.homeModuleGap,
                        min: moduleGapMin,
                        max: moduleGapMax,
                        divisions: 5,
                        defaultValue: moduleGapDefault,
                        onChanged: (v) =>
                            _update(ref, (s) => s.copyWith(homeModuleGap: v)),
                      ),
                      _sliderRow(
                        title: appLocalizations.homeFontScale,
                        value: settings.homeFontScale,
                        min: fontScaleMin,
                        max: fontScaleMax,
                        divisions: 35,
                        defaultValue: fontScaleDefault,
                        onChanged: (v) =>
                            _update(ref, (s) => s.copyWith(homeFontScale: v)),
                      ),
                      ListItem(title: Text(appLocalizations.homeLabelColor)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            _LabelColorChip(
                              label: appLocalizations.homeFollowDefault,
                              color: null,
                              selected: settings.homeLabelColorId == null,
                              onTap: () => _update(
                                ref,
                                (s) => s.copyWith(homeLabelColorId: null),
                              ),
                            ),
                            for (final (id, darkColor, lightColor)
                                in kHomeLabelPresets)
                              _LabelColorChip(
                                label: id,
                                color: brightness == Brightness.dark
                                    ? darkColor
                                    : lightColor,
                                selected: settings.homeLabelColorId == id,
                                onTap: () => _update(
                                  ref,
                                  (s) => s.copyWith(homeLabelColorId: id),
                                ),
                              ),
                          ],
                        ),
                      ),
                      ListItem(
                        title: Text(appLocalizations.homeCustomBackground),
                        trailing: settings.homeBackgroundName != null
                            ? TextButton(
                                onPressed: () => _clearBackground(context, ref),
                                child: Text(appLocalizations.homeClear),
                              )
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        child: Row(
                          children: [
                            if (settings.homeBackgroundName != null) ...[
                              _BackgroundThumbnail(
                                name: settings.homeBackgroundName!,
                              ),
                              const SizedBox(width: 12),
                            ],
                            OutlinedButton.icon(
                              onPressed: () => _pickBackground(context, ref),
                              icon: const Icon(Icons.image_outlined),
                              label: Text(appLocalizations.homePickImage),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Picks an image from the gallery and copies
  /// it into the app data directory — the stored
  /// copy is the only thing the home page reads,
  /// so the setting survives the original being
  /// moved or deleted. The image never leaves the
  /// device.
  Future<void> _pickBackground(BuildContext context, WidgetRef ref) async {
    // Cap the stored copy at background size: a
    // full-resolution photo decoded whole on every
    // repaint was the custom-background jank (and
    // megabytes of decoded bitmap for a backdrop).
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 88,
    );
    if (picked == null) return;
    final dir = await appPath.dataDir.future;
    var ext = p.extension(picked.path).toLowerCase();
    if (!RegExp(r'^\.[a-z0-9]{2,5}$').hasMatch(ext)) ext = '.jpg';
    // T535: every pick gets a fresh stored name.
    // A fixed name made a re-pick invisible: the
    // stored string stayed equal, so the watching
    // layer never rebuilt, and FileImage — keyed
    // by path — kept serving the first image from
    // the cache even though the file's bytes had
    // been replaced (v7 field recording).
    final name = 'home_background_${DateTime.now().microsecondsSinceEpoch}$ext';
    final previous = ref.read(appSettingProvider).homeBackgroundName;
    await File(picked.path).copy(p.join(dir.path, name));
    // Delete the previous copy, but never let that abort
    // the pick: on Windows the displayed FileImage still
    // holds it open and the delete throws — the original
    // order (delete, then switch) left the state on the
    // old image with both files behind (caught by the
    // Windows test leg). Evict it from the image cache
    // first, delete best-effort, switch, then retry once
    // the new image owns the screen.
    var previousDeleted = true;
    if (previous != null && previous != name) {
      previousDeleted = await _deleteStoredBackground(dir.path, previous);
    }
    _update(ref, (s) => s.copyWith(homeBackgroundName: name));
    if (!previousDeleted) {
      // The old Image widget still holds the file until
      // the frame that swaps in the new background has
      // rendered; delete only after that frame.
      await WidgetsBinding.instance.endOfFrame;
      await _deleteStoredBackground(dir.path, previous!);
    }
  }

  /// Best-effort removal of a stored background copy. A
  /// file the image cache still holds open (Windows)
  /// must not fail the pick/clear that replaced it; the
  /// orphan is unreferenced and the next pick's cleanup
  /// or a clear removes it once released.
  Future<bool> _deleteStoredBackground(String dirPath, String name) async {
    // Wait out any in-flight async read first: on Windows
    // an open read handle blocks the delete.
    final pending = _backgroundBytesCache.remove(name);
    if (pending != null) {
      try {
        await pending;
      } catch (_) {}
    }
    final file = File(p.join(dirPath, name));
    // Release the image cache's hold so Windows lets the
    // file go; harmless where nothing is cached.
    await FileImage(file).evict();
    for (var attempt = 0; attempt < 5; attempt++) {
      try {
        if (await file.exists()) await file.delete();
        return true;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
    // Still held open; caller retries after the switch.
    return false;
  }

  /// Clears the custom background: deletes the
  /// stored copy and returns the home page to its
  /// default field.
  Future<void> _clearBackground(BuildContext context, WidgetRef ref) async {
    final name = ref.read(appSettingProvider).homeBackgroundName;
    var deleted = true;
    String? dirPath;
    if (name != null) {
      dirPath = (await appPath.dataDir.future).path;
      deleted = await _deleteStoredBackground(dirPath, name);
    }
    _update(ref, (s) => s.copyWith(homeBackgroundName: null));
    if (!deleted) {
      await WidgetsBinding.instance.endOfFrame;
      await _deleteStoredBackground(dirPath!, name!);
    }
  }
}

/// A layout slider that keeps the drag local and
/// writes the store at most every 100 ms (trailing),
/// flushing on release. Writing the store on every
/// tick rebuilt the whole settings sheet, the live
/// miniature (a full home panel) and the dashboard
/// behind it per tick — the 版面设置 drag jank,
/// worst with a custom background repainting under
/// the glass. The thumb itself still tracks the
/// finger at full rate from local state.
class _ThrottledSliderRow extends StatefulWidget {
  const _ThrottledSliderRow({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.defaultValue,
    required this.onChanged,
  });

  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final double defaultValue;
  final ValueChanged<double> onChanged;

  @override
  State<_ThrottledSliderRow> createState() => _ThrottledSliderRowState();
}

class _ThrottledSliderRowState extends State<_ThrottledSliderRow> {
  double? _dragValue;
  Timer? _flushTimer;
  double? _pending;

  @override
  void dispose() {
    _flushTimer?.cancel();
    // A pending trailing write must not be lost when
    // the sheet closes mid-drag.
    final pending = _pending;
    if (pending != null) {
      // c34: writing the store synchronously inside dispose
      // rebuilds the dashboard mid-route-pop; defer one
      // microtask so the pop finishes first.
      final onChanged = widget.onChanged;
      scheduleMicrotask(() => onChanged(pending));
    }
    super.dispose();
  }

  void _schedule(double v) {
    _pending = v;
    _flushTimer ??= Timer(const Duration(milliseconds: 100), () {
      _flushTimer = null;
      final pending = _pending;
      _pending = null;
      if (pending != null && mounted) widget.onChanged(pending);
    });
  }

  void _flush(double v) {
    _flushTimer?.cancel();
    _flushTimer = null;
    _pending = null;
    widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final value = (_dragValue ?? widget.value).clamp(widget.min, widget.max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListItem(
          title: Text(widget.title),
          trailing: value != widget.defaultValue
              ? IconButton(
                  tooltip: appLocalizations.homeResetItem,
                  icon: const Icon(Icons.restore),
                  onPressed: () {
                    setState(() => _dragValue = null);
                    _flush(widget.defaultValue);
                  },
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Slider(
            min: widget.min,
            max: widget.max,
            divisions: widget.divisions,
            value: value,
            onChanged: (v) {
              setState(() => _dragValue = v);
              _schedule(v);
            },
            onChangeEnd: (v) {
              _flush(v);
              setState(() => _dragValue = null);
            },
          ),
        ),
      ],
    );
  }
}

/// T610 item 5 (P0): the home layout settings' live
/// miniature — the real [BlockHomePanel] fed with a
/// localized fixture, driven by the same five
/// settings the sheet below it edits (panel opacity,
/// module gap, text size, label colour, custom
/// background). The panel composes at the design
/// width of the tier the user actually runs — the
/// phone stack's 411 on a phone-class window, the
/// wide tier's grid width on a desktop-class one —
/// and [MiniScreenThumb] scales that miniature down
/// whole into the sheet.
class HomePreviewThumb extends ConsumerWidget {
  const HomePreviewThumb({super.key});

  /// The phone stack's design width (block_home.dart's
  /// phone design space).
  static const double phoneDesignWidth = 411;

  /// The wide tier's design width: two 700-unit
  /// columns, a 760-unit right column and two module
  /// gaps of 41 units scaled by the gap setting (the
  /// desktop layout's own arithmetic).
  static double wideDesignWidth(double gapScale) =>
      2160 + 82 * gapScale.clamp(0.5, 1.75);

  /// The height budgets the miniature fits the
  /// panel into, per tier: a phone screen's room
  /// (the bench harness's 914-high account) and a
  /// representative desktop window room. The fit is
  /// the production solver's, so the miniature seats
  /// the panel exactly as the home page seats it —
  /// the user's gap setting passes through untouched
  /// and the overall scale alone absorbs the fit.
  static const double phoneHeightBudget = 914 - 56 - 84 - 16;
  static const double desktopHeightBudget = 1000;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingProvider);
    final brightness = Theme.of(context).brightness;
    final zodiacId = ref.watch(
      themeSettingProvider.select((s) => s.zodiacTheme),
    );
    final desktopTier = MediaQuery.sizeOf(context).width > maxMobileWidth;
    final variant = resolveZodiacTheme(zodiacId).variantFor(brightness);
    final fit = solveBlockHomeFit(
      desktop: desktopTier,
      availWidth: desktopTier
          ? wideDesignWidth(settings.homeModuleGap)
          : phoneDesignWidth,
      heightBudget: desktopTier ? desktopHeightBudget : phoneHeightBudget,
      userGapScale: settings.homeModuleGap,
      subHasUsage: true,
      textScaler: MediaQuery.textScalerOf(context).scale(1),
    );
    final seatWidth = fit.size.width * fit.scale;
    final seatHeight = fit.size.height * fit.scale;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // T647 C1: same preview label as the proxies sheet —
          // a miniature is a preview, never a loading state.
          Row(
            children: [
              Icon(
                Icons.visibility_outlined,
                size: 16,
                color: context.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                appLocalizations.appearancePreview,
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Flexible: the label row must not break the half-body
          // height cap — a plain Column hands the thumb unbounded
          // height and it overflows the sheet (T647 C1 follow-up).
          Flexible(
            child: RepaintBoundary(
              child: MiniScreenThumb(
                designWidth: seatWidth,
                backgroundColor: variant.background.firstColor,
                child: SizedBox(
                  width: seatWidth,
                  height: seatHeight,
                  child: BlockHomePanel(
                    data: _homePreviewFixture(
                      settings: settings,
                      brightness: brightness,
                      activeZodiac: zodiacId,
                    ),
                    gapScaleOverride: fit.gapScale,
                    layoutKindOverride: fit.kind,
                    densityOverride: fit.density,
                    extraHeightOverride: fit.extraHeight,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The fixture the preview miniature renders: every
/// label resolves through the ambient localization
/// (the same keys [BlockHomeHero] feeds the live
/// panel), the values are plausible sample readings,
/// and the five layout fields ride in from the live
/// settings store — that ride is the whole point:
/// move a slider below and the miniature moves with
/// it. All callbacks are inert; the shell swallows
/// pointer input anyway.
BlockHomeData _homePreviewFixture({
  required AppSettingProps settings,
  required Brightness brightness,
  required String activeZodiac,
}) {
  void noop() {}
  final l10n = appLocalizations;
  return BlockHomeData(
    statusLabel: l10n.homeStatusLabel,
    statusValue: l10n.coreConnected,
    statusLit: true,
    durationLabel: l10n.homeDurationLabel,
    durationText: '02:17:23',
    powerHint: l10n.homePowerHint,
    modeLabel: l10n.homeModeLabel,
    modeSegments: [for (final m in Mode.values) Intl.message(m.name)],
    modeIndex: 0,
    tunLabel: l10n.tun,
    tunCompactLabel: 'VPN',
    tunOn: true,
    sysProxyLabel: l10n.systemProxy,
    sysProxyOn: true,
    unlockLabel: l10n.mediaUnlock,
    toolboxLabel: l10n.toolbox,
    groupLabel: l10n.homeGroupLabel,
    groupName: 'PROXY',
    groupLocation: '',
    intranetLabel: l10n.intranetIP,
    intranetValue: '192.16…',
    connectionsLabel: l10n.connection,
    connectionsValue: '128',
    todayTrafficLabel: l10n.todayTraffic,
    todayTrafficValue: '1.02 GB',
    memoryLabel: l10n.memoryInfo,
    memoryValue: '96.00 MB',
    nodeName: 'US anytls',
    nodeDelay: '177 ms',
    speedTestLabel: l10n.currentNode,
    zodiacLabel: l10n.homeZodiacLabel,
    activeZodiac: activeZodiac,
    onZodiacTap: (_) {},
    subscriptionLabel: l10n.homeSubscriptionLabel,
    subscriptionBadge: l10n.inUse,
    subscriptionName: l10n.profile,
    updatedLabel: l10n.updateTime,
    updatedAgo: '',
    remainingLabel: l10n.usageRemainingLabel,
    remainingValue: '63.76 GB',
    totalLabel: l10n.usageTotalLabel,
    totalValue: '100.00 GB',
    expiryLabel: l10n.usageExpiryLabel,
    expiryValue: '2027-11-22',
    usedLabel: l10n.usageUsedLabel,
    usedValue: '36.24 GB (36.2%)',
    remainingText: '${l10n.usageRemainingLabel} 63.76 GB (63.8%)',
    remainingPctText: '${l10n.usageRemainingLabel} 63.8%',
    downLabel: l10n.homeDownloadLabel,
    upLabel: l10n.homeUploadLabel,
    downRate: '128.00 KB/s',
    upRate: '64.00 KB/s',
    wheelEnabled: false,
    opacitySetting: settings.homeLayoutOpacity,
    gapScale: settings.homeModuleGap,
    fontScale: settings.homeFontScale,
    labelColor: resolveHomeLabelColor(settings.homeLabelColorId, brightness),
    customBackgroundActive: settings.homeBackgroundName != null,
    onPower: noop,
    onSelectNode: noop,
    onTestNode: noop,
    onNodeInfo: noop,
    onMode: noop,
    onToggleTun: noop,
    onToggleSysProxy: noop,
    onUnlock: noop,
    onToolbox: noop,
    onLowerCentre: noop,
    onLowerSelect: noop,
    onMemory: noop,
    onIntranetIp: noop,
    onTodayTraffic: noop,
    onConnections: noop,
    onSpeedTest: noop,
  );
}

class _LabelColorChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  const _LabelColorChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      selected: selected,
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (color != null) ...[
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stored-background bytes, read once per stored
/// name and shared by the thumbnail and the home
/// layer. The old build-time readAsBytesSync +
/// fresh MemoryImage re-read and re-decoded the
/// whole photo on EVERY rebuild — each slider tick
/// in 版面设置 paid a synchronous multi-megabyte
/// read and a full decode on the UI thread.
final _backgroundBytesCache = <String, Future<Uint8List?>>{};

Future<Uint8List?> _backgroundBytes(String name) {
  return _backgroundBytesCache.putIfAbsent(name, () async {
    try {
      final dir = await appPath.dataDir.future;
      final file = File(p.join(dir.path, name));
      if (!await file.exists()) return null;
      return await file.readAsBytes();
    } catch (_) {
      return null;
    }
  });
}

class _BackgroundThumbnail extends StatelessWidget {
  final String name;

  const _BackgroundThumbnail({required this.name});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _backgroundBytes(name),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          if (!snapshot.hasError &&
              snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(width: 44, height: 44);
          }
          // T647 M1: named failure placeholder, not blank.
          return const Tooltip(
            message: 'background image unavailable',
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.broken_image_outlined, size: 22),
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          // MemoryImage, not FileImage: a file-backed
          // image keeps the stored copy open on Windows,
          // so replacing/clearing the background could
          // not delete it (orphan files piled up).
          // cacheWidth: decode at thumbnail size, never
          // the photo's full resolution.
          child: Image.memory(
            bytes,
            width: 44,
            height: 44,
            cacheWidth: 132,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.broken_image_outlined, size: 22),
            ),
          ),
        );
      },
    );
  }
}

/// The dashboard's custom-background layer: the
/// user's stored photo filling the page body
/// behind the content, when one is set. Renders
/// nothing while no background is set or the
/// stored copy is missing.
class HomeBackgroundLayer extends StatelessWidget {
  final String name;

  const HomeBackgroundLayer({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _backgroundBytes(name),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        // A read failure renders no backdrop, same as
        // a missing stored copy — never a crash.
        if (snapshot.hasError || bytes == null) {
          return const SizedBox.expand();
        }
        // Decode at display width (capped), never the
        // photo's full resolution; RepaintBoundary so
        // content repaints above never re-raster the
        // backdrop. MemoryImage for the same Windows
        // file-lock reason as the thumbnail above.
        final mq = MediaQuery.of(context);
        final decodeWidth = (mq.size.width * mq.devicePixelRatio).ceil().clamp(
          720,
          1600,
        );
        return RepaintBoundary(
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            cacheWidth: decodeWidth,
            gaplessPlayback: true,
            // c34: an undecodable stored copy (HEIC pick,
            // torn file) renders no backdrop, never an
            // error widget over the home page.
            errorBuilder: (_, _, _) => const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
