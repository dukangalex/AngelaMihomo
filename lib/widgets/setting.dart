import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';

import 'a11y.dart';
import 'card.dart';
import 'text.dart';

class SettingInfoCard extends StatelessWidget {
  final Info info;
  final bool? isSelected;
  final VoidCallback onPressed;

  const SettingInfoCard(
    this.info, {
    super.key,
    this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      elevated: false,
      isSelected: isSelected,
      onPressed: onPressed,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Flexible(child: Icon(info.iconData)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(info.label, style: context.textTheme.bodyMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingTextCard extends StatelessWidget {
  final String text;
  final bool? isSelected;
  final VoidCallback onPressed;

  const SettingTextCard(
    this.text, {
    super.key,
    this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      elevated: false,
      onPressed: onPressed,
      isSelected: isSelected,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: EmojiText(text, style: context.textTheme.bodyMedium),
      ),
    );
  }
}

class TitleSettingButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;

  const TitleSettingButton({
    super.key,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        onTap: onTap,
        child: ExcludeSemantics(
          child: ExpandedHitArea(
            child: Material(
              color: Colors.transparent,
              child: InkResponse(
                radius: 16,
                highlightShape: BoxShape.circle,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(
                    Icons.settings_outlined,
                    size: 18,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The ⓘ beside a settings item title: tapping it lands
/// directly on the matching guide chapter (app-wide guide
/// entry rule). Hugs the title instead of owning a trailing
/// column, so long values cannot crush the title column.
class GuideInfoButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onTap;

  const GuideInfoButton({
    super.key,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        onTap: onTap,
        child: ExcludeSemantics(
          child: ExpandedHitArea(
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                AppHaptics.press();
                onTap();
              },
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 17,
                  color: context.colorScheme.primary.withValues(alpha: 0.75),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The one switch every page seats (combined51 开关
/// 共用组件). Colour already had a single source
/// (zodiacSwitchTheme in the app theme); size did not —
/// the grouped-list delegate scaled its switch to 0.86
/// (≈46×27, the HomeBodyMetrics phone switch) while
/// twenty page-level raw Switch sites rendered at the
/// full Material 52×32, so the same control read two
/// sizes across pages. This widget owns the scale;
/// call sites pass only value/onChanged. Disabled is
/// onChanged == null, exactly like Switch.
class CommonSwitch extends StatelessWidget {
  const CommonSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.materialTapTargetSize,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final MaterialTapTargetSize? materialTapTargetSize;

  /// The grouped-list scale, now the house scale.
  static const scale = 0.86;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      alignment: Alignment.centerRight,
      child: Switch(
        value: value,
        onChanged: onChanged,
        materialTapTargetSize: materialTapTargetSize,
      ),
    );
  }
}
