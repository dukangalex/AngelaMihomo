import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/common.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'google_bottom_nav_bar.dart';

/// T371 （仪轨导航）: the bottom bar as one orbit rail. A hairline
/// rail runs the width of the bar and strings one star point per
/// face; every face's full name stays visible under its point —
/// never icon-only guessing — and the current face is the risen
/// bright star: a larger, glowing point lifted off the rail.
/// Taps go through the same onTabChange contract (and the same
/// selection haptic) the old bar used; page switching itself is
/// untouched.
class OrbitRailNavBar extends ConsumerWidget {
  final List<NavigationItem> navigationItems;
  final int selectedIndex;
  final ValueChanged<int> onTabChange;
  final ValueChanged<int>? onTabReselect;

  const OrbitRailNavBar({
    super.key,
    required this.navigationItems,
    required this.selectedIndex,
    required this.onTabChange,
    this.onTabReselect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enableFeedback = ref.watch(
      appSettingProvider.select((state) => state.enableNavBarHapticFeedback),
    );
    final colorScheme = context.colorScheme;
    final selectedColor = context.zodiac?.navSelected ?? colorScheme.primary;
    final navColor =
        context.zodiac?.variant.navBar ?? navBarBodyColor(colorScheme);
    final railColor = (context.starRail?.glowLine ?? colorScheme.outline)
        .withValues(alpha: 0.35);
    final idleColor = colorScheme.onSurfaceVariant;
    final count = navigationItems.length;
    final haptic = SelectionHaptic();

    return Container(
      decoration: BoxDecoration(
        color: navColor,
        border: Border(top: BorderSide(color: colorScheme.outline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        child: SizedBox(
          height: 64,
          child: Stack(
            children: [
              // The rail itself: a hairline through the star
              // points' rest height, inset by half a slot on
              // each side so it strings the outermost points.
              Positioned(
                left: 0,
                right: 0,
                top: 17,
                child: Center(
                  child: FractionallySizedBox(
                    widthFactor: count <= 1 ? 0 : (count - 1) / count,
                    child: Container(height: 1.5, color: railColor),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < count; index++)
                    Expanded(
                      child: _RailSlot(
                        label: navigationItems[index].label.localizedName,
                        selected: index == selectedIndex,
                        selectedColor: selectedColor,
                        idleColor: idleColor,
                        onTap: () {
                          if (index != selectedIndex) {
                            haptic(enableFeedback);
                            onTabChange(index);
                          } else {
                            onTabReselect?.call(index);
                          }
                        },
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailSlot extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final Color idleColor;
  final VoidCallback onTap;

  const _RailSlot({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.idleColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(
            height: 26,
            child: Align(
              alignment: Alignment.topCenter,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                margin: EdgeInsets.only(top: selected ? 0 : 6),
                width: selected ? 13 : 7,
                height: selected ? 13 : 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? selectedColor
                      : idleColor.withValues(alpha: 0.55),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: selectedColor.withValues(alpha: 0.55),
                            blurRadius: 10,
                            spreadRadius: 1.5,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? selectedColor : idleColor,
            ),
          ),
        ],
      ),
    );
  }
}
