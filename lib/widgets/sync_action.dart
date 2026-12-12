import 'dart:async';
import 'dart:math' as math;

import 'package:angelamihomo/common/motion.dart';
import 'package:material_ui/material_ui.dart';

import 'chip.dart';

/// Animated sync/update affordance (user directive 2026-12-12:
/// "更更钮加动效" — the update buttons should move).
///
/// One motion vocabulary for every sync/update button in the app
/// (provider single sync, sync-all, rule/GEO update, subscription
/// update): the sync glyph rotates while the real operation runs,
/// then morphs — scale + fade, Apple-style continuity — into a
/// check on success or an error mark on failure, holds briefly,
/// and settles back to the idle glyph. The animation is tied to
/// the operation's real state only: no fake progress, no minimum
/// spin theatre; an instant verified-current result morphs
/// straight to the check, which is exactly the honest feedback
/// T644 asks for. Reduced motion (disableAnimations) removes the
/// rotation and shake and collapses morphs to instant cuts.
enum SyncActionState { idle, running, success, failure }

/// The animated glyph alone, for embedding in chips/buttons.
class SyncActionIcon extends StatefulWidget {
  final SyncActionState state;
  final IconData icon;
  final double? size;
  final Color? color;

  const SyncActionIcon({
    super.key,
    required this.state,
    this.icon = Icons.sync,
    this.size,
    this.color,
  });

  @override
  State<SyncActionIcon> createState() => _SyncActionIconState();
}

class _SyncActionIconState extends State<SyncActionIcon>
    with TickerProviderStateMixin {
  late final AnimationController _spin;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    if (widget.state == SyncActionState.running) _spin.repeat();
  }

  @override
  void didUpdateWidget(SyncActionIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == oldWidget.state) return;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (widget.state == SyncActionState.running) {
      if (!reduced) _spin.repeat();
    } else {
      _spin.stop();
      // Settle the glyph upright instead of freezing mid-turn:
      // animate the remaining fraction of the revolution.
      if (!reduced && _spin.value != 0) {
        _spin
            .animateTo(
              1,
              duration: Duration(
                milliseconds: (900 * (1 - _spin.value)).round(),
              ),
              curve: AppCurves.standard,
            )
            .whenComplete(() {
              if (mounted && widget.state != SyncActionState.running) {
                _spin.value = 0;
              }
            });
      } else {
        _spin.value = 0;
      }
      if (widget.state == SyncActionState.failure && !reduced) {
        _shake.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final scheme = Theme.of(context).colorScheme;
    final (glyph, color) = switch (widget.state) {
      SyncActionState.success => (Icons.check_rounded, scheme.primary),
      SyncActionState.failure => (Icons.error_outline_rounded, scheme.error),
      _ => (widget.icon, widget.color),
    };
    final icon = Icon(
      glyph,
      size: widget.size,
      color: color,
      key: ValueKey(glyph),
    );
    Widget child = AnimatedSwitcher(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 260),
      switchInCurve: AppCurves.springBack,
      switchOutCurve: AppCurves.reverse,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.6, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: icon,
    );
    if (!reduced) {
      child = AnimatedBuilder(
        animation: Listenable.merge([_spin, _shake]),
        builder: (context, child) {
          final shakeX = _shake.isAnimating
              ? math.sin(_shake.value * math.pi * 4) * 2.5 * (1 - _shake.value)
              : 0.0;
          return Transform.translate(
            offset: Offset(shakeX, 0),
            child: Transform.rotate(
              angle: _spin.value * 2 * math.pi,
              child: child,
            ),
          );
        },
        child: child,
      );
    }
    return child;
  }
}

/// Drives [SyncActionState] from a real async operation: running
/// while it runs, success/failure morph on its true outcome,
/// then back to idle after a short hold. A null outcome means
/// "nothing ran" (empty list, cancelled) and returns straight
/// to idle without claiming a result.
mixin SyncActionDriver<T extends StatefulWidget> on State<T> {
  SyncActionState syncState = SyncActionState.idle;
  Timer? _holdTimer;

  Future<void> runSyncAction(Future<SyncActionState?> Function() action) async {
    if (syncState == SyncActionState.running) return;
    _holdTimer?.cancel();
    setState(() => syncState = SyncActionState.running);
    SyncActionState? outcome;
    try {
      outcome = await action();
    } on Object {
      outcome = SyncActionState.failure;
    }
    if (!mounted) return;
    if (outcome == null) {
      setState(() => syncState = SyncActionState.idle);
      return;
    }
    setState(() => syncState = outcome!);
    _holdTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => syncState = SyncActionState.idle);
    });
  }

  void disposeSyncAction() => _holdTimer?.cancel();
}

/// Icon-button form (app-bar / section-header sync-all).
class SyncIconButton extends StatefulWidget {
  final Future<SyncActionState?> Function() onPressed;
  final String? tooltip;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;

  const SyncIconButton({
    super.key,
    required this.onPressed,
    this.tooltip,
    this.iconSize,
    this.padding,
    this.constraints,
  });

  @override
  State<SyncIconButton> createState() => _SyncIconButtonState();
}

class _SyncIconButtonState extends State<SyncIconButton> with SyncActionDriver {
  @override
  void dispose() {
    disposeSyncAction();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: syncState == SyncActionState.running
          ? null
          : () => runSyncAction(widget.onPressed),
      tooltip: widget.tooltip,
      iconSize: widget.iconSize,
      padding: widget.padding,
      constraints: widget.constraints,
      icon: SyncActionIcon(state: syncState, size: widget.iconSize),
    );
  }
}

/// Chip form (per-item sync). Declarative: the caller owns the
/// state (e.g. provider.isUpdating from the core), so externally
/// started syncs animate too.
class SyncChip extends StatelessWidget {
  final String label;
  final SyncActionState state;
  final VoidCallback? onPressed;

  const SyncChip({
    super.key,
    required this.label,
    required this.state,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CommonChip(
      avatar: SyncActionIcon(state: state),
      label: label,
      onPressed: state == SyncActionState.running ? null : onPressed,
    );
  }
}
