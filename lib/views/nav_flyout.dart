import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/views/tools.dart';
import 'package:material_ui/material_ui.dart';
import 'package:angelamihomo/widgets/a11y.dart';

/// The settings hover panel's content, shared by the
/// two navigation shells that raise it: the
/// wide-tablet sidebar (panel beside the settings
/// item) and the desktop dock (panel above the
/// settings face, 2026-12-19 desktop bottom-nav
/// ruling). Placement, hover timing and the overlay
/// portal stay with each shell; the panel itself —
/// title, shortcut rows, floating fill — is one
/// implementation so the two shells cannot drift.
class NavFlyoutPanel extends StatelessWidget {
  final String title;
  final List<ToolsShortcut> shortcuts;
  final void Function(ToolsShortcut shortcut) onOpen;

  const NavFlyoutPanel({
    super.key,
    required this.title,
    required this.shortcuts,
    required this.onOpen,
  });

  Widget _buildItem(BuildContext context, ToolsShortcut shortcut) {
    final colorScheme = context.colorScheme;
    final subtitle = shortcut.subtitle;
    return Semantics(
      button: true,
      label: subtitle == null ? shortcut.title : '${shortcut.title}, $subtitle',
      onTap: () => onOpen(shortcut),
      child: ExcludeSemantics(
        child: ExpandedHitArea(
          minWidth: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(StarRailRadius.navItem),
            onTap: () => onOpen(shortcut),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StarRailSpace.panelInset,
                vertical: StarRailSpace.panelItemPadV,
              ),
              child: Row(
                children: [
                  IconTheme(
                    data: IconThemeData(
                      color: colorScheme.onSurfaceVariant,
                      size: 24,
                    ),
                    child: shortcut.icon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shortcut.title,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    return Material(
      // T529: the flyout panel takes the one
      // PorcelainSurface token, not a solid scheme tone.
      // T539+T542: the flyout floats over the page, so
      // it takes the token's sheet tier.
      color: floatingFillFor(context),
      elevation: 6,
      shadowColor: Colors.black.withValues(alpha: isLight ? 0.35 : 0.6),
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(StarRailRadius.menu),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(
            alpha: isLight ? 0.6 : 0.5,
          ),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 168, maxWidth: 280),
        child: IntrinsicWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              StarRailSpace.panelInset,
              StarRailSpace.panelInset,
              StarRailSpace.panelInsetEnd,
              StarRailSpace.panelInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    StarRailSpace.panelInset,
                    StarRailSpace.panelInset,
                    StarRailSpace.panelInset,
                    StarRailSpace.smMd,
                  ),
                  child: Text(
                    title,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final shortcut in shortcuts) _buildItem(context, shortcut),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
