import 'package:flutter/services.dart';

/// Semantic haptic feedback, one vocabulary for the whole app.
///
/// T523 (Apple-design batch 1, research item 19). Apple's haptics
/// guideline (HIG "Playing haptics") names three families —
/// notification (success / warning / error), impact (a physical
/// tap graded light→heavy) and selection (a light tick when a
/// value changes) — and warns against firing them so often they
/// become noise. Flutter's [HapticFeedback] exposes the impact
/// and selection grades directly; the notification family has no
/// distinct API on Android, so it maps onto the closest impact
/// grades and is named by intent at the call site:
///
///   success      → mediumImpact (a confirming, weighty tap)
///   warning      → heavyImpact (the strongest stock tap)
///   error        → vibrate (the platform alert pattern)
///   selection    → selectionClick
///   toggle       → lightImpact (a switch being thrown)
///
/// The graded table covers the state-linkage events by name
/// (fusion audit D1, spec 通则一/通则五): connection success →
/// [success], connection failure → [error], speed-test
/// completion → [success]/[error], node switch → [selection],
/// subscription (profile) switch → [selection], the home hero's
/// two switches → [toggle].
///
/// Call sites must use these names, never raw [HapticFeedback]
/// calls, so the mapping can be retuned in one place. Haptics are
/// never the only channel for their information (research item
/// 33): every event named here also has a visual state change.
abstract final class AppHaptics {
  /// A consequential action succeeded: connection established,
  /// speed test finished, profile applied.
  static void success() => HapticFeedback.mediumImpact();

  /// The user is about to cross a destructive threshold (delete
  /// confirmations and the like).
  static void warning() => HapticFeedback.heavyImpact();

  /// An action failed: connection refused, test errored.
  static void error() => HapticFeedback.vibrate();

  /// A value changed under the finger: node picked, subscription
  /// (profile) switched, tab switched, list row chosen, sheet
  /// item tapped.
  static void selection() => HapticFeedback.selectionClick();

  /// A switch was thrown (the home hero's two switches, settings
  /// toggles).
  static void toggle() => HapticFeedback.lightImpact();

  /// A deliberate action button was pressed and work started
  /// (the clean button's press, before its result is known).
  static void press() => HapticFeedback.lightImpact();

  /// A long press was recognised (grid edit entry, row menus) —
  /// the acknowledgement that the hidden action is now armed.
  static void longPress() => HapticFeedback.mediumImpact();
}
