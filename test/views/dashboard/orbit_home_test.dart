import 'dart:math' as math;

import 'package:angelamihomo/views/dashboard/widgets/orbit_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T334 batch 2: the orbit painter's geometry contract — the exit
/// dot starts at the top of its ring, the chain dot rides the
/// same ring away from it, and a phase step is the only thing
/// that moves them (state changes repaint, idle frames do not
/// exist because the painter is driven by the gated controller).
/// T345: the node dots moved to the inner ring — the outer ring
/// carries the subscription arc and the middle ring the live
/// up/down arcs, so the dots sit on the node ring they describe.
void main() {
  const size = Size(300, 300);

  test('exit dot starts at the top of the inner (node) ring', () {
    final offset = orbitDotOffset(
      size,
      orbitRingFractions[2],
      orbitExitAngle(0),
    );
    expect(offset.dx, closeTo(150, 0.001));
    expect(offset.dy, closeTo(150 - 150 * orbitRingFractions[2], 0.001));
  });

  test('dots advance with the phase and stay on their rings', () {
    for (final phase in [0.0, 0.25, 0.5, 0.87]) {
      final exit = orbitDotOffset(
        size,
        orbitRingFractions[2],
        orbitExitAngle(phase),
      );
      final chain = orbitDotOffset(
        size,
        orbitRingFractions[2],
        orbitChainAngle(phase),
      );
      expect(
        (exit - const Offset(150, 150)).distance,
        closeTo(150 * orbitRingFractions[2], 0.001),
      );
      expect(
        (chain - const Offset(150, 150)).distance,
        closeTo(150 * orbitRingFractions[2], 0.001),
      );
      // The two hops never share a point at any phase.
      expect((exit - chain).distance, greaterThan(20));
    }
    // A quarter phase is a quarter turn.
    final quarter = orbitDotOffset(
      size,
      orbitRingFractions[2],
      orbitExitAngle(0.25),
    );
    expect(quarter.dx, closeTo(150 + 150 * orbitRingFractions[2], 0.001));
    expect(quarter.dy, closeTo(150, 0.001));
    expect(orbitExitAngle(1) - orbitExitAngle(0), closeTo(2 * math.pi, 1e-9));
  });

  test('painter repaints on state or phase change only', () {
    OrbitPainter make({
      double phase = 0,
      bool active = true,
      double? subscriptionUsed,
      double upFraction = 0,
      double downFraction = 0,
    }) => OrbitPainter(
      phase: phase,
      active: active,
      hasChain: false,
      subscriptionUsed: subscriptionUsed,
      subscriptionColor: Colors.blue,
      upFraction: upFraction,
      downFraction: downFraction,
      glowLine: Colors.white,
      primary: Colors.purple,
      secondary: Colors.teal,
    );
    expect(make().shouldRepaint(make()), isFalse);
    expect(make().shouldRepaint(make(phase: 0.5)), isTrue);
    expect(make().shouldRepaint(make(active: false)), isTrue);
    // T345: the ring data feeds are repaint inputs too.
    expect(make().shouldRepaint(make(subscriptionUsed: 0.5)), isTrue);
    expect(make().shouldRepaint(make(upFraction: 0.25)), isTrue);
    expect(make().shouldRepaint(make(downFraction: 0.25)), isTrue);
  });

  test('T345: speed fraction maps onto the 100 Mbps full scale', () {
    expect(orbitSpeedFraction(0), 0);
    expect(orbitSpeedFraction(-5), 0);
    expect(orbitSpeedFraction(orbitSpeedFullScaleBytes), 1);
    expect(orbitSpeedFraction(orbitSpeedFullScaleBytes * 3), 1);
    expect(
      orbitSpeedFraction(orbitSpeedFullScaleBytes / 4),
      closeTo(0.25, 1e-9),
    );
  });

  test('T345: subscription sweep clamps the used ratio', () {
    expect(orbitSubscriptionSweep(0), 0);
    expect(orbitSubscriptionSweep(0.5), closeTo(math.pi, 1e-9));
    expect(orbitSubscriptionSweep(1), closeTo(2 * math.pi, 1e-9));
    expect(orbitSubscriptionSweep(1.4), closeTo(2 * math.pi, 1e-9));
    expect(orbitSubscriptionSweep(-0.2), 0);
  });
}
