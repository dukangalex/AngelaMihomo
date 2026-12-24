import 'dart:async';

import 'package:angelamihomo/common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

/// Long-list working interval (report batch 3): during
/// the route transition the cache extent is zero (no
/// off-screen nodes built while the page travels);
/// once settled it is calibrated to ONE viewport on
/// each side — visible screen plus one buffered screen
/// fore and aft, out-of-interval nodes released by the
/// sliver machinery. That bounds live nodes (and their
/// bitmaps/text layouts) to roughly three screens
/// regardless of list length, instead of the framework
/// default pixel extent which under-buffers fast
/// scrolls on tall phones and over-buffers nothing.
/// Applies to proxies / logs / connections / providers.
class RouteScrollCacheBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, ScrollCacheExtent? cacheExtent)
  builder;

  const RouteScrollCacheBuilder({super.key, required this.builder});

  @override
  State<RouteScrollCacheBuilder> createState() =>
      _RouteScrollCacheBuilderState();
}

class _RouteScrollCacheBuilderState extends State<RouteScrollCacheBuilder> {
  bool _settled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.afterRouteTransition(() {
        if (!mounted) return;
        setState(() {
          _settled = true;
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      _settled
          ? const ScrollCacheExtent.viewport(1.0)
          : const ScrollCacheExtent.pixels(0),
    );
  }
}

class IdleFocusBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  const IdleFocusBuilder({super.key, required this.builder});

  @override
  State<IdleFocusBuilder> createState() => _IdleFocusBuilderState();
}

class _IdleFocusBuilderState extends State<IdleFocusBuilder> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    unawaited(_focusNode.requestFocusWhenIdle());
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _focusNode);
  }
}

class FocusStateBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, bool focused) builder;

  const FocusStateBuilder({super.key, required this.builder});

  @override
  State<FocusStateBuilder> createState() => _FocusStateBuilderState();
}

class _FocusStateBuilderState extends State<FocusStateBuilder> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (focused != _focused) setState(() => _focused = focused);
      },
      child: widget.builder(context, _focused),
    );
  }
}

class ScrollOverBuilder extends StatefulWidget {
  final Widget Function(bool isOver) builder;

  const ScrollOverBuilder({super.key, required this.builder});

  @override
  State<ScrollOverBuilder> createState() => _ScrollOverBuilderState();
}

class _ScrollOverBuilderState extends State<ScrollOverBuilder> {
  final isOverNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    isOverNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (scrollNotification) {
        isOverNotifier.value = scrollNotification.metrics.maxScrollExtent > 0;
        return true;
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: isOverNotifier,
        builder: (_, isOver, _) {
          return widget.builder(isOver);
        },
      ),
    );
  }
}

// class ActiveBuilder extends StatelessWidget {
//   final String label;
//   final StateAndChildWidgetBuilder<bool> builder;
//   final Widget? child;
//
//   const ActiveBuilder({
//     super.key,
//     required this.label,
//     required this.builder,
//     required this.child,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Selector<AppState, bool>(
//       selector: (_, appState) => appState.currentLabel == label,
//       builder: (_, state, child) {
//         return builder(
//           state,
//           child,
//         );
//       },
//       child: child,
//     );
//   }
// }

typedef StateWidgetBuilder<T> = Widget Function(T state);

typedef StateAndChildWidgetBuilder<T> = Widget Function(T state, Widget? child);
