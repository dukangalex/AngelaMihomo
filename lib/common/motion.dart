import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Spring motion constants and reduced-motion helpers.
///
/// T523 (Apple-design batch 1, research items 34/36). Apple's
/// fluid-interface system (WWDC18 803) parameterises springs by
/// damping ratio + response instead of mass/stiffness/damping,
/// and ships a small lookup table of house values:
///
///   move (page transitions, element travel)  ratio 1.0, response 0.4
///   rotation                                 ratio 0.8, response 0.4
///   drawer / sheet                           ratio 0.8, response 0.3
///
/// [AppSprings] converts those pairs into [SpringDescription]s
/// (mass 1: stiffness = (2π/response)², damping = 4π·ratio/response)
/// so every spring-driven animation in the app pulls from one
/// table instead of scattering ease curves. Where a call site
/// still animates with a [Curve], it should take the curve from
/// here too, so the whole app shares one motion vocabulary.
///
/// The constant names are fixed by the fusion spec (通则一/二)
/// and are the single source every later batch must reference —
/// batch 2's segmented indicator, tab-bar minimisation and
/// long-press preview read [AppSprings.springMove],
/// [AppSprings.springSheet] and [AppSprings.springDrawer] from
/// this file (lib/common, the design_tokens layer); no second
/// parameter table may be started elsewhere.
///
/// Reduced motion (research item 36): when the system asks for
/// reduced motion (Flutter surfaces this as
/// [MediaQueryData.disableAnimations]), animations degrade —
/// springs lose their bounce (critical damping, shortest
/// response) and durations collapse to zero-length fades. The
/// helpers below are the single place that decision is made.
abstract final class AppSprings {
  static SpringDescription _fromRatioResponse(double ratio, double response) {
    final omega = 2 * math.pi / response;
    return SpringDescription(
      mass: 1,
      stiffness: omega * omega,
      damping: 2 * ratio * omega,
    );
  }

  /// Page transitions and element travel: critically damped,
  /// no overshoot (Apple "move": ratio 1.0, response 0.4).
  static final SpringDescription springMove = _fromRatioResponse(1.0, 0.4);

  /// Rotation (Apple "rotation": ratio 0.8, response 0.4).
  static final SpringDescription springRotation = _fromRatioResponse(0.8, 0.4);

  /// Sheets (Apple "drawer/sheet": ratio 0.8, response 0.3) — a
  /// hint of overshoot so the surface feels caught, not placed.
  static final SpringDescription springSheet = _fromRatioResponse(0.8, 0.3);

  /// Drawers: the same house pair as [springSheet] (the spec's
  /// table groups sheet and drawer at 0.8/0.3) under the name
  /// drawer call sites reference.
  static final SpringDescription springDrawer = _fromRatioResponse(0.8, 0.3);

  /// The reduced-motion counterpart of the house springs:
  /// critically damped at the shortest house response, so a
  /// degraded animation settles immediately instead of bouncing.
  static final SpringDescription springReduced = _fromRatioResponse(1.0, 0.3);

  /// The spring a call site should use for [base] under the
  /// ambient reduced-motion preference.
  static SpringDescription resolve(
    BuildContext context,
    SpringDescription base,
  ) {
    return MediaQuery.disableAnimationsOf(context) ? springReduced : base;
  }
}

/// Named curves for the call sites that still animate by curve
/// rather than by spring simulation. [standard] is the app's
/// de-facto house curve (the easeOutCubic the codebase already
/// converged on); naming it here means the scattered literals
/// retire into one constant with no visual change, and a future
/// retune touches one line.
abstract final class AppCurves {
  static const Curve standard = Curves.easeOutCubic;
  static const Curve reverse = Curves.easeInCubic;
}

/// The app-wide motion policy for one ambient context.
extension AppMotion on BuildContext {
  /// True when the system asks for reduced motion. Every
  /// animation the app starts itself must honour this (research
  /// item 36); framework-driven transitions already do.
  bool get reducedMotion => MediaQuery.disableAnimationsOf(this);

  /// [normal] with the reduced-motion degradation applied:
  /// zero duration (an instant fade/cut) when reduced motion is
  /// on, the untouched duration otherwise.
  Duration motionDuration(Duration normal) =>
      reducedMotion ? Duration.zero : normal;

  /// The curve for a fade-style animation under the ambient
  /// preference: linear under reduced motion (no easing theatre),
  /// [normal] otherwise.
  Curve motionCurve(Curve normal) => reducedMotion ? Curves.linear : normal;
}
