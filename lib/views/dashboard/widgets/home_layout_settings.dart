import 'dart:io';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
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
/// - opacity 0..1 (default 0.5) — a normalized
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

  static const double opacityDefault = 0.5;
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListItem(
          title: Text(title),
          trailing: value != defaultValue
              ? IconButton(
                  tooltip: appLocalizations.homeResetItem,
                  icon: const Icon(Icons.restore),
                  onPressed: () => onChanged(defaultValue),
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Slider(
            min: min,
            max: max,
            divisions: divisions,
            value: value.clamp(min, max),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingProvider);
    final brightness = Theme.of(context).brightness;
    return SingleChildScrollView(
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
            onChanged: (v) =>
                _update(ref, (s) => s.copyWith(homeLayoutOpacity: v)),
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
            onChanged: (v) => _update(ref, (s) => s.copyWith(homeFontScale: v)),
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
                  onTap: () =>
                      _update(ref, (s) => s.copyWith(homeLabelColorId: null)),
                ),
                for (final (id, darkColor, lightColor) in kHomeLabelPresets)
                  _LabelColorChip(
                    label: id,
                    color: brightness == Brightness.dark
                        ? darkColor
                        : lightColor,
                    selected: settings.homeLabelColorId == id,
                    onTap: () =>
                        _update(ref, (s) => s.copyWith(homeLabelColorId: id)),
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
                  _BackgroundThumbnail(name: settings.homeBackgroundName!),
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
    );
  }

  /// Picks an image from the gallery and copies
  /// it into the app data directory — the stored
  /// copy is the only thing the home page reads,
  /// so the setting survives the original being
  /// moved or deleted. The image never leaves the
  /// device.
  Future<void> _pickBackground(BuildContext context, WidgetRef ref) async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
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
    final name =
        'home_background_${DateTime.now().microsecondsSinceEpoch}$ext';
    final previous = ref.read(appSettingProvider).homeBackgroundName;
    await File(picked.path).copy(p.join(dir.path, name));
    if (previous != null && previous != name) {
      final old = File(p.join(dir.path, previous));
      if (await old.exists()) await old.delete();
    }
    _update(ref, (s) => s.copyWith(homeBackgroundName: name));
  }

  /// Clears the custom background: deletes the
  /// stored copy and returns the home page to its
  /// default field.
  Future<void> _clearBackground(BuildContext context, WidgetRef ref) async {
    final name = ref.read(appSettingProvider).homeBackgroundName;
    _update(ref, (s) => s.copyWith(homeBackgroundName: null));
    if (name != null) {
      final dir = await appPath.dataDir.future;
      final file = File(p.join(dir.path, name));
      if (await file.exists()) await file.delete();
    }
  }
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
    return InkWell(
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
    );
  }
}

class _BackgroundThumbnail extends StatelessWidget {
  final String name;

  const _BackgroundThumbnail({required this.name});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Directory>(
      future: appPath.dataDir.future,
      builder: (context, snapshot) {
        final dir = snapshot.data;
        if (dir == null) return const SizedBox(width: 44, height: 44);
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(p.join(dir.path, name)),
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(width: 44, height: 44),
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
    return FutureBuilder<Directory>(
      future: appPath.dataDir.future,
      builder: (context, snapshot) {
        final dir = snapshot.data;
        if (dir == null) return const SizedBox.expand();
        final file = File(p.join(dir.path, name));
        if (!file.existsSync()) return const SizedBox.expand();
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      },
    );
  }
}
