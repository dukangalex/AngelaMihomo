import 'dart:async';
import 'dart:math';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/text.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:angelamihomo/widgets/a11y.dart';

const _lightShadows = [
  BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
  BoxShadow(color: Color(0x14000000), offset: Offset(0, 8), blurRadius: 20),
  BoxShadow(
    color: Color(0x24000000),
    offset: Offset(0, 24),
    blurRadius: 48,
    spreadRadius: -12,
  ),
];

const _darkShadows = [
  BoxShadow(color: Color(0x80000000), offset: Offset(0, 2), blurRadius: 5),
  BoxShadow(
    color: Color(0x99000000),
    offset: Offset(0, 24),
    blurRadius: 48,
    spreadRadius: -12,
  ),
];

/// Lucian UX/UI Prompt #070 · MIT License
///
/// Toast kinds from the #070 stacking-toast spec (angela-uxui):
/// info (accent), success (mint), error (danger) and loading
/// (warn, spins and never auto-dismisses until it is resolved into
/// a final kind in place).
enum ToastKind { info, success, error, loading }

class _ToastEntry {
  CommonMessage message;
  ToastKind kind;
  Duration remaining;
  bool exiting = false;

  /// Original (redacted) failure text behind the plain-language
  /// summary, expandable and copyable in the card (T625). Null for
  /// ordinary notices, which show their text alone as before.
  String? detail;

  final DateTime createdAt = DateTime.now();

  /// Arrival sequence for the attention queue's
  /// stable tie-break (Alma mechanism 1).
  int seq = 0;

  _ToastEntry(this.message, this.kind, {this.detail})
    : remaining = message.duration;

  String get id => message.id;
  bool get isLoading => kind == ToastKind.loading;
}

/// Lucian UX/UI Prompt #070 · MIT License
///
/// The app's notifier surface, rebuilt as the #070 stacking toast:
/// a new toast drops in at the front while earlier ones tuck
/// behind it (14px steps, 6% scale per step, hidden past the
/// second). Only the front toast's countdown runs — its length
/// is the message's own duration — shown as a shrinking bar in its
/// kind colour; tapping the stack (or long-pressing) fans it out
/// into a list and pauses the countdown. A toast can be swiped
/// sideways past 90px to dismiss just that one, or closed with its
/// × button. The previous single-toast behaviour is replaced, not
/// layered: every message still arrives, in order, none is dropped.
///
/// T625 (user directive 2026-12-10): the stack anchors at the TOP,
/// below the status bar and the header band, instead of the
/// bottom where it covered page content and fought the bottom
/// bar. Timing, queueing and dismissal are unchanged.
class MessageManager extends StatefulWidget {
  final Widget child;

  const MessageManager({super.key, required this.child});

  @override
  State<MessageManager> createState() => MessageManagerState();
}

class MessageManagerState extends State<MessageManager> {
  /// Kept in attention order (Alma mechanism 1,
  /// combined31): the LAST entry is the front of
  /// the stack and is always the item that most
  /// needs the user — an error waiting on action
  /// outranks a later success/info notice, which
  /// tucks behind instead of burying it. Only the
  /// front countdown runs, so the urgent item is
  /// also the one that stays until dealt with.
  final List<_ToastEntry> _entries = [];
  int _nextSeq = 0;

  AttentionTier _tierOf(_ToastEntry entry) => switch (entry.kind) {
    ToastKind.error => AttentionTier.actionRequired,
    ToastKind.loading => AttentionTier.inProgress,
    ToastKind.info => AttentionTier.info,
    ToastKind.success => AttentionTier.done,
  };

  /// Re-sort in place into attention order (front =
  /// last = most urgent). Inside one tier the newest
  /// notice is the front, exactly as the stack behaved
  /// before the attention queue (only a more urgent
  /// tier jumps the line), hence the negated arrival
  /// order. Call inside setState.
  void _resortByAttention() {
    final sorted = sortByAttention<_ToastEntry>(
      _entries,
      tierOf: _tierOf,
      hasActionOf: (e) => e.message.onAction != null,
      arrivalOrderOf: (e) => -e.seq,
    );
    _entries
      ..clear()
      ..addAll(sorted.reversed);
  }

  final Map<String, double> _heights = {};
  bool _expanded = false;

  /// Entry whose original-message detail is open; its countdown
  /// pauses while the user reads or copies it.
  String? _detailOpenId;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> message(
    String text, {
    ToastKind kind = ToastKind.info,
    VoidCallback? onAction,
    String? actionLabel,
    bool showCountdown = false,
    String? detail,
  }) async {
    // T647 m4: dedupe only a truly identical notice (same text,
    // kind and detail) — same summary with a different detail or
    // kind is a new failure and must not be swallowed. An exact
    // repeat refreshes its lifetime and returns to the front.
    final duplicate = _entries
        .where(
          (e) => e.message.text == text && e.kind == kind && e.detail == detail,
        )
        .firstOrNull;
    if (duplicate != null) {
      setState(() {
        _entries.remove(duplicate);
        duplicate.remaining = duplicate.message.duration;
        duplicate.exiting = false;
        duplicate.seq = _nextSeq++;
        _entries.add(duplicate);
        _resortByAttention();
        _expanded = false;
      });
      _ensureTicker();
      return;
    }
    final entry = _ToastEntry(
      CommonMessage(
        id: utils.uuidV4,
        text: text,
        // The spec's auto-dismiss lifetime for a toast.
        duration: const Duration(milliseconds: 4500),
        onAction: onAction,
        actionLabel: actionLabel,
        showCountdown: showCountdown,
      ),
      kind,
      detail: detail,
    );
    entry.seq = _nextSeq++;
    setState(() {
      _entries.add(entry);
      _resortByAttention();
      _expanded = false;
    });
    _ensureTicker();
  }

  /// Pushes a loading toast (spinner, no countdown) and returns its
  /// id so the owner can resolve it in place with [resolveMessage].
  String messageLoading(String text) {
    final id = utils.uuidV4;
    setState(() {
      _entries.add(
        _ToastEntry(
          CommonMessage(
            id: id,
            text: text,
            duration: const Duration(milliseconds: 4500),
          ),
          ToastKind.loading,
        )..seq = _nextSeq++,
      );
      _resortByAttention();
      _expanded = false;
    });
    _ensureTicker();
    return id;
  }

  /// Turns a loading toast into its final kind (and optionally a
  /// final text) in place; its auto-dismiss countdown starts now.
  void resolveMessage(
    String id, {
    required ToastKind kind,
    String? text,
    String? detail,
  }) {
    final index = _entries.indexWhere((e) => e.id == id);
    if (index < 0) return;
    setState(() {
      final entry = _entries[index];
      entry.kind = kind;
      if (text != null) {
        entry.message = entry.message.copyWith(text: text);
      }
      if (detail != null) entry.detail = detail;
      entry.remaining = entry.message.duration;
      // A loading toast resolving into an error is
      // now the item needing the user: it takes the
      // front instead of expiring behind a success.
      _resortByAttention();
    });
  }

  void _ensureTicker() {
    // 100 ms (c24 optimize): the tick only advances the
    // front toast's remaining bar and expiry; 50 ms rebuilt
    // the whole toast stack 20x/s for a bar nobody can read
    // at that granularity. Halving it changes no timing
    // semantics beyond 50 ms of expiry granularity.
    _ticker ??= Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_entries.isEmpty) {
        _ticker?.cancel();
        _ticker = null;
        return;
      }
      if (_expanded) return;
      if (_detailOpenId != null) return;
      // T647 m4: nothing lives forever behind a stuck front —
      // entries older than a minute expire wherever they sit,
      // and a loading toast whose owner died resolves into a
      // visible timeout instead of blocking the stack for good.
      final now = DateTime.now();
      for (final entry in List.of(_entries)) {
        if (now.difference(entry.createdAt) <= const Duration(minutes: 1)) {
          continue;
        }
        if (entry.isLoading) {
          entry.kind = ToastKind.error;
          entry.message = entry.message.copyWith(
            text: appLocalizations.loadingTimedOut,
          );
          entry.remaining = entry.message.duration;
        } else if (entry != _entries.last) {
          _removeEntry(entry);
        }
      }
      if (_entries.isEmpty) return;
      final front = _entries.last;
      if (front.isLoading || front.exiting) return;
      front.remaining -= const Duration(milliseconds: 100);
      if (front.remaining <= Duration.zero) {
        _removeEntry(front);
      } else {
        setState(() {});
      }
    });
  }

  void _removeEntry(_ToastEntry entry) {
    setState(() {
      _entries.remove(entry);
      _heights.remove(entry.id);
      if (_detailOpenId == entry.id) _detailOpenId = null;
      if (_entries.length <= 1) _expanded = false;
    });
  }

  void _handleSize(String id, double height) {
    if (_heights[id] == height) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _heights[id] != height) {
        setState(() => _heights[id] = height);
      }
    });
  }

  Color _kindColor(BuildContext context, ToastKind kind) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    return switch (kind) {
      ToastKind.success =>
        isLight ? const Color(0xFF119C72) : const Color(0xFF7EE8C0),
      ToastKind.error =>
        isLight ? const Color(0xFFD93A55) : const Color(0xFFFF7D8C),
      ToastKind.loading =>
        isLight ? const Color(0xFFD6731E) : const Color(0xFFFFB26B),
      ToastKind.info => colorScheme.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isMobile =
        utils.getViewMode(MediaQuery.sizeOf(context).width) == ViewMode.mobile;
    // T625 top anchor: clear of the status bar, below the header
    // band — the desktop window header (kHeaderHeight) plus, in
    // mobile view, the page title bar (kToolbarHeight) — so the
    // toast never sits on the title row's tap targets.
    final topInset =
        MediaQuery.paddingOf(context).top +
        kHeaderHeight +
        (isMobile ? kToolbarHeight : 0) +
        8;
    return Stack(
      children: [
        widget.child,
        if (_entries.isNotEmpty)
          Positioned(
            left: 16,
            right: 16,
            top: topInset,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isMobile ? double.infinity : 500,
                ),
                child: _buildStack(context),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStack(BuildContext context) {
    final count = _entries.length;
    double heightOf(int stackIndex) {
      final entry = _entries[count - 1 - stackIndex];
      return _heights[entry.id] ?? 68;
    }

    final double stackHeight;
    if (_expanded) {
      var total = 0.0;
      for (var i = 0; i < count; i++) {
        total += heightOf(i) + (i > 0 ? 8 : 0);
      }
      stackHeight = total;
    } else {
      stackHeight = heightOf(0) + min(count - 1, 2) * 14.0;
    }
    return SizedBox(
      height: stackHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < count; index++)
            _buildCard(context, index),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, int index) {
    final count = _entries.length;
    final entry = _entries[index];
    // Stack index: 0 is the front (newest, at the top), growing
    // downwards as toasts tuck behind it.
    final stackIndex = count - 1 - index;
    final isFront = stackIndex == 0;
    double offsetFromTop;
    if (_expanded) {
      var acc = 0.0;
      for (var i = 0; i < stackIndex; i++) {
        acc += (_heights[_entries[count - 1 - i].id] ?? 68) + 8;
      }
      offsetFromTop = acc;
    } else {
      offsetFromTop = stackIndex * 14.0;
    }
    final scale = _expanded ? 1.0 : 1 - stackIndex * 0.06;
    final hidden = !_expanded && stackIndex > 2;
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: offsetFromTop),
        duration: const Duration(milliseconds: 500),
        curve: AppCurves.springBack,
        builder: (context, offset, child) {
          return Transform.translate(
            offset: Offset(0, offset),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 350),
                opacity: hidden ? 0 : 1,
                child: child,
              ),
            ),
          );
        },
        child: _ToastCard(
          key: ValueKey(entry.id),
          entry: entry,
          isFront: isFront,
          expanded: _expanded,
          kindColor: _kindColor(context, entry.kind),
          progress: entry.isLoading
              ? null
              : (entry.remaining.inMilliseconds /
                        entry.message.duration.inMilliseconds)
                    .clamp(0.0, 1.0),
          onSize: (height) => _handleSize(entry.id, height),
          onClose: () => _removeEntry(entry),
          onTapStack: () {
            if (!isFront || _entries.length > 1) {
              setState(() => _expanded = !_expanded);
            }
          },
          onLongPress: () {
            if (_entries.length > 1) {
              setState(() => _expanded = true);
            }
          },
          onDetailToggled: (open) {
            setState(() => _detailOpenId = open ? entry.id : null);
          },
        ),
      ),
    );
  }
}

class _ToastCard extends StatefulWidget {
  final _ToastEntry entry;
  final bool isFront;
  final bool expanded;
  final Color kindColor;
  final double? progress;
  final ValueChanged<double> onSize;
  final VoidCallback onClose;
  final VoidCallback onTapStack;
  final VoidCallback onLongPress;
  final ValueChanged<bool> onDetailToggled;

  const _ToastCard({
    super.key,
    required this.entry,
    required this.isFront,
    required this.expanded,
    required this.kindColor,
    required this.progress,
    required this.onSize,
    required this.onClose,
    required this.onTapStack,
    required this.onLongPress,
    required this.onDetailToggled,
  });

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard> with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final AnimationController _swipe;
  double _dx = 0;
  bool _dragging = false;
  double _exitDirection = 0;
  bool _detailOpen = false;

  _ToastEntry get entry => widget.entry;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _swipe =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 300),
        )..addListener(() {
          if (_exitDirection != 0 && mounted) {
            setState(() {
              _dx = _exitDirection * 420 * _swipe.value;
            });
          }
        });
  }

  @override
  void dispose() {
    _enter.dispose();
    _swipe.dispose();
    super.dispose();
  }

  void _dismissSideways(double direction) {
    _exitDirection = direction;
    _swipe.forward(from: 0).whenComplete(() {
      if (mounted) widget.onClose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isLight = colorScheme.brightness == Brightness.light;
    final shape = RoundedSuperellipseBorder(
      borderRadius: const BorderRadius.all(
        Radius.circular(StarRailRadius.dialog),
      ),
      side: BorderSide(
        color: colorScheme.outlineVariant.withValues(
          alpha: isLight ? 0.5 : 0.35,
        ),
      ),
    );
    final showContent = widget.expanded || widget.isFront;
    final swipeOpacity = (1 - _dx.abs() / 260).clamp(0.2, 1.0);
    final exitOpacity = _exitDirection != 0 ? 1 - _swipe.value : 1.0;
    return AnimatedBuilder(
      animation: _enter,
      builder: (context, child) {
        final t = AppCurves.springBack.transform(_enter.value);
        return Opacity(
          opacity: (_enter.value.clamp(0.0, 1.0) * swipeOpacity * exitOpacity)
              .clamp(0.0, 1.0),
          child: Transform.translate(
            // T625: enters dropping from above the top anchor.
            offset: Offset(_dx, -90 * (1 - t)),
            child: Transform.rotate(
              angle: _exitDirection * 0.14 * _swipe.value,
              child: Transform.scale(
                scale: 0.9 + 0.1 * t,
                alignment: Alignment.topCenter,
                child: child,
              ),
            ),
          ),
        );
      },
      child: _SizeReporting(
        onSize: widget.onSize,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTapStack,
          onLongPress: widget.onLongPress,
          onHorizontalDragStart: (_) => _dragging = true,
          onHorizontalDragUpdate: (details) {
            if (!_dragging) return;
            setState(() => _dx += details.delta.dx);
          },
          onHorizontalDragEnd: (_) {
            _dragging = false;
            if (_dx.abs() > 90) {
              _dismissSideways(_dx > 0 ? 1 : -1);
            } else {
              setState(() => _dx = 0);
            }
          },
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: isLight ? _lightShadows : _darkShadows,
            ),
            child: Material(
              shape: shape,
              clipBehavior: Clip.antiAlias,
              // T529: the toast card takes the one PorcelainSurface
              // token, not a solid scheme tone.
              // T539+T542: the toast floats over whatever page is
              // up, so it takes the token's sheet tier.
              color: floatingFillFor(context),
              child: Stack(
                children: [
                  Container(
                    constraints: const BoxConstraints(minHeight: 68),
                    padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 250),
                      opacity: showContent ? 1 : 0,
                      child: IgnorePointer(
                        ignoring: !showContent,
                        child: Row(
                          children: [
                            _buildIcon(context),
                            const SizedBox(width: 12),
                            if (entry.message.showCountdown)
                              _CountdownWidget(
                                duration: entry.message.duration,
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  EmojiText(
                                    entry.message.text,
                                    style: context.textTheme.bodyMedium
                                        ?.copyWith(
                                          color: colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  if (entry.detail != null)
                                    _buildDetail(context),
                                ],
                              ),
                            ),
                            if (entry.message.actionLabel != null &&
                                entry.message.onAction != null) ...[
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () {
                                  widget.onClose();
                                  entry.message.onAction?.call();
                                },
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 32),
                                  tapTargetSize: MaterialTapTargetSize.padded,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                  ),
                                  foregroundColor: colorScheme.onSurface,
                                  backgroundColor:
                                      colorScheme.surfaceContainerHighest,
                                  textStyle: context.textTheme.labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                  shape: RoundedSuperellipseBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(entry.message.actionLabel!),
                              ),
                            ],
                            ExpandedHitArea(
                              child: IconButton(
                                onPressed: widget.onClose,
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).closeButtonLabel,
                                iconSize: 14,
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                padding: EdgeInsets.zero,
                                color: colorScheme.onSurfaceVariant,
                                icon: const Icon(Icons.close),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Countdown bar of the front toast (spec: 2px,
                  // kind colour at 50% opacity, shrinking with the
                  // remaining time).
                  if (widget.isFront &&
                      widget.progress != null &&
                      !entry.message.showCountdown)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 0,
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: widget.progress,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            color: widget.kindColor.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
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

  /// T625: the original failure text behind the summary —
  /// collapsed by default, expandable to read in full and
  /// copyable; opening it pauses the countdown (reported up).
  Widget _buildDetail(BuildContext context) {
    final colorScheme = context.colorScheme;
    final detail = entry.detail!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                setState(() => _detailOpen = !_detailOpen);
                widget.onDetailToggled(_detailOpen);
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.padded,
                padding: EdgeInsets.zero,
                foregroundColor: colorScheme.onSurfaceVariant,
                textStyle: context.textTheme.labelMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _detailOpen
                        ? appLocalizations.toastHideDetail
                        : appLocalizations.toastViewDetail,
                  ),
                  Icon(
                    _detailOpen ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            ExpandedHitArea(
              child: IconButton(
                onPressed: () async {
                  // Copying is a sharing surface: same scrub as log
                  // export, so a pasted detail never carries
                  // domains, IPs or node/group/subscription names
                  // (the on-screen detail stays diagnosable).
                  await Clipboard.setData(
                    ClipboardData(text: redactLogForExport(detail)),
                  );
                },
                iconSize: 14,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: EdgeInsets.zero,
                color: colorScheme.onSurfaceVariant,
                tooltip: appLocalizations.copy,
                icon: const Icon(Icons.copy_outlined),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: !_detailOpen
              ? const SizedBox(width: double.infinity)
              : Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxHeight: 180),
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SingleChildScrollView(
                    child: SelectionArea(
                      child: Text(
                        detail,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildIcon(BuildContext context) {
    final color = widget.kindColor;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: switch (entry.kind) {
        ToastKind.success => Icon(Icons.check, size: 18, color: color),
        ToastKind.error => Icon(Icons.priority_high, size: 18, color: color),
        ToastKind.info => Icon(
          Icons.mode_comment_outlined,
          size: 18,
          color: color,
        ),
        ToastKind.loading => SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: color),
        ),
      },
    );
  }
}

/// Reports the card's laid-out height so the stack can fan out to
/// real heights when expanded.
class _SizeReporting extends SingleChildRenderObjectWidget {
  final ValueChanged<double> onSize;

  const _SizeReporting({required this.onSize, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporting(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporting renderObject,
  ) {
    renderObject.onSize = onSize;
  }
}

class _RenderSizeReporting extends RenderProxyBox {
  ValueChanged<double> onSize;

  _RenderSizeReporting(this.onSize);

  @override
  void performLayout() {
    super.performLayout();
    onSize(size.height);
  }
}

class _CountdownWidget extends StatefulWidget {
  final Duration duration;

  const _CountdownWidget({required this.duration});

  @override
  State<_CountdownWidget> createState() => _CountdownWidgetState();
}

class _CountdownWidgetState extends State<_CountdownWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late int _totalSeconds;

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.duration.inSeconds;
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = context.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 24,
        height: 24,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final remaining = (_totalSeconds * (1 - _controller.value)).ceil();
            final currentSecond = remaining > 0 ? remaining : 1;

            return Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: 1 - _controller.value,
                  strokeWidth: 2,
                  backgroundColor: primaryColor.withAlpha(56),
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
                Text(
                  '$currentSecond',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
