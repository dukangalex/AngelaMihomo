import 'dart:async';

import 'package:angelamihomo/manager/message_manager.dart';
import 'package:angelamihomo/widgets/scaffold.dart';
import 'package:material_ui/material_ui.dart';

export 'package:angelamihomo/manager/message_manager.dart' show ToastKind;

extension BuildContextExtension on BuildContext {
  CommonScaffoldState? get commonScaffoldState {
    return findAncestorStateOfType<CommonScaffoldState>();
  }

  Future<void> dismissKeyboard() async {
    final view = View.of(this);
    FocusManager.instance.primaryFocus?.unfocus();
    if (view.viewInsets.bottom <= 0) return;
    for (var i = 0; i < 30 && view.viewInsets.bottom > 0; i++) {
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  void afterRouteTransition(VoidCallback callback) {
    final animation = ModalRoute.of(this)?.animation;
    if (animation == null || animation.isCompleted) {
      callback();
      return;
    }
    // T647 C2: a transition interrupted into `dismissed` (or one
    // that never settles) used to swallow the callback forever,
    // so the page load behind it never even started. Fire once
    // on any terminal status, with a timer backstop, and always
    // detach the listener.
    var fired = false;
    Timer? backstop;
    late void Function(AnimationStatus) listener;
    void fire() {
      if (fired) return;
      fired = true;
      backstop?.cancel();
      animation.removeStatusListener(listener);
      callback();
    }

    listener = (status) {
      if (status.isCompleted || status == AnimationStatus.dismissed) {
        fire();
      }
    };

    backstop = Timer(const Duration(seconds: 2), fire);
    animation.addStatusListener(listener);
  }

  Future<void>? showNotifier(
    String text, {
    ToastKind kind = ToastKind.info,
    VoidCallback? onAction,
    String? actionLabel,
    bool showCountdown = false,
    String? detail,
  }) {
    return findAncestorStateOfType<MessageManagerState>()?.message(
      text,
      kind: kind,
      onAction: onAction,
      actionLabel: actionLabel,
      showCountdown: showCountdown,
      detail: detail,
    );
  }

  /// T625: one prompt surface only — the former bottom SnackBar
  /// now routes through the top-anchored toast like every other
  /// notice, so no prompt covers page content at the bottom.
  void showSnackBar(
    String message, {
    SnackBarAction? action,
    ToastKind kind = ToastKind.info,
    String? detail,
  }) {
    final shown = showNotifier(
      message,
      kind: kind,
      detail: detail,
      onAction: action?.onPressed,
      actionLabel: action?.label,
    );
    if (shown == null) {
      // No MessageManager ancestor (isolated harnesses only; the
      // app root always installs one) — fall back to a SnackBar
      // so the notice is never silently dropped.
      ScaffoldMessenger.of(this).showSnackBar(
        SnackBar(
          action: action,
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Size get appSize {
    return MediaQuery.sizeOf(this);
  }

  double get viewWidth {
    return appSize.width;
  }

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  T? findLastStateOfType<T extends State>() {
    T? state;

    visitor(Element element) {
      if (!element.mounted) {
        return;
      }
      if (element is StatefulElement) {
        if (element.state is T) {
          state = element.state as T;
        }
      }
      element.visitChildren(visitor);
    }

    visitor(this as Element);
    return state;
  }
}

class BackHandleInherited extends InheritedWidget {
  final Function handleBack;

  const BackHandleInherited({
    super.key,
    required this.handleBack,
    required super.child,
  });

  static BackHandleInherited? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BackHandleInherited>();

  @override
  bool updateShouldNotify(BackHandleInherited oldWidget) {
    return handleBack != oldWidget.handleBack;
  }
}
