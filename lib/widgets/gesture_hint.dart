import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';

/// Desktop hover hint for hidden gestures (user ruling
/// 2026-12-22, extending the approved title tooltip
/// 「长按或右键进入隐私模式」): every long-press,
/// right-click, double-tap or drag that has no visible
/// affordance carries the same short hover tooltip on
/// desktop, so the gesture is discoverable without a
/// manual. Touch platforms get no tooltip — it would
/// fight the long press itself.
class GestureHintTooltip extends StatelessWidget {
  final String message;
  final Widget child;

  const GestureHintTooltip({
    super.key,
    required this.message,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!system.isDesktop) return child;
    return Tooltip(
      message: message,
      waitDuration: const Duration(milliseconds: 500),
      child: child,
    );
  }
}
