import 'package:angelamihomo/common/motion.dart';
import 'package:angelamihomo/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class SlidePages extends ConsumerStatefulWidget {
  final int index;
  final ValueChanged<int> onChanged;
  final List<Widget> children;
  final bool animate;
  final bool scrollable;

  /// T590: an externally owned controller, when the owner needs
  /// to drive the slide itself (the page chain's pager adapter).
  /// The owner creates it with the current index as its initial
  /// page and disposes it; SlidePages only borrows it.
  final PageController? controller;

  const SlidePages({
    super.key,
    required this.index,
    this.animate = true,
    this.scrollable = true,
    required this.onChanged,
    required this.children,
    this.controller,
  });

  @override
  ConsumerState<SlidePages> createState() => _SlidePagesState();
}

class _SlidePagesState extends ConsumerState<SlidePages> {
  late final _controller =
      widget.controller ?? PageController(initialPage: widget.index);
  late bool _scrollable = widget.scrollable;

  bool get _isScrolling =>
      _controller.hasClients && _controller.position.isScrollingNotifier.value;

  bool _handleScrollEnd(ScrollEndNotification notification) {
    if (notification.depth == 0 && _scrollable != widget.scrollable) {
      setState(() => _scrollable = widget.scrollable);
    }
    return false;
  }

  @override
  void didUpdateWidget(SlidePages oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isScrolling) {
      _scrollable = widget.scrollable;
    }
    final index = widget.index;
    if (oldWidget.index == index ||
        !_controller.hasClients ||
        _controller.page?.round() == index) {
      return;
    }
    if (widget.animate &&
        ref.read(isMobileViewProvider) &&
        ref.read(appSettingProvider).enableNavBarHapticFeedback &&
        !MediaQuery.of(context).disableAnimations) {
      _controller.animateToPage(
        index,
        duration: kTabScrollDuration,
        curve: AppCurves.easeOut,
      );
    } else {
      _controller.jumpToPage(index);
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollEndNotification>(
      onNotification: _handleScrollEnd,
      child: PageView(
        controller: _controller,
        physics: _scrollable ? null : const NeverScrollableScrollPhysics(),
        scrollBehavior: ScrollConfiguration.of(
          context,
        ).copyWith(scrollbars: false),
        onPageChanged: widget.onChanged,
        children: [
          for (final (index, child) in widget.children.indexed)
            SlideSnapshot(
              controller: _controller,
              position: index,
              child: child,
            ),
        ],
      ),
    );
  }
}

/// T614 C: this wrapper used to rasterise each page into
/// a permissive-mode SnapshotWidget for the whole
/// mid-swipe window (both pages snapshotted whenever the
/// offset was in (0.001, 0.999)) — a classic stale-raster
/// doubling source: the snapshot and the live repaint of
/// the same text drift apart during station transitions
/// and the eye reads every line twice. The pages now
/// render live at every offset; the class stays as a
/// pass-through so the pager's structure (and any future
/// per-page wrapper) has its seat, but no snapshot is
/// ever taken.
class SlideSnapshot extends StatelessWidget {
  final PageController controller;
  final int position;
  final Widget child;

  const SlideSnapshot({
    super.key,
    required this.controller,
    required this.position,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => child;
}
