import 'package:angelamihomo/views/dashboard/widgets/orbit_home.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// T456 (user: the rings were pure decoration and the two
/// orbiting dots just burned power): the orbit's contract is
/// now — three plain track rings, no arcs, no dots, no
/// rotation; the data lives in the bands between the rings
/// as direct-read text. What survives as pure logic: the
/// delay colour tiers the band's delay readout shares with
/// the node pill, the band geometry, and the painter's
/// repaint gate (active flag / theme tone only — an idle
/// hero repaints nothing).
void main() {
  test('T353/T456: delay colour tiers for the band readout', () {
    const fallback = Colors.teal;
    // No measurement yet: neutral tone, no verdict colour.
    expect(orbitDelayColor(null, fallback), fallback);
    expect(orbitDelayColor(0, fallback), fallback);
    expect(orbitDelayColor(-1, fallback), fallback);
    // Under 100 ms green; 100–300 amber (237 must read amber);
    // over 300 red.
    expect(orbitDelayColor(50, fallback), const Color(0xFF22C55E));
    expect(orbitDelayColor(99, fallback), const Color(0xFF22C55E));
    expect(orbitDelayColor(100, fallback), const Color(0xFFF59E0B));
    expect(orbitDelayColor(237, fallback), const Color(0xFFF59E0B));
    expect(orbitDelayColor(300, fallback), const Color(0xFFF59E0B));
    expect(orbitDelayColor(301, fallback), const Color(0xFFE11D48));
    expect(orbitDelayColor(900, fallback), const Color(0xFFE11D48));
  });

  test('T456: band geometry — two readable bands, core clear', () {
    expect(orbitRingFractions.length, 3);
    // Each band is at least a fifth of the half-size wide
    // (~18 px at the capped diameter) — one text line fits.
    expect(orbitRingFractions[0] - orbitRingFractions[1], greaterThan(0.15));
    expect(orbitRingFractions[1] - orbitRingFractions[2], greaterThan(0.15));
    // The inner ring clears the core's edge.
    expect(orbitRingFractions[2], greaterThan(orbitCoreFraction + 0.05));
    // The compressed diameter cap.
    expect(orbitDiameterCap, 320.0);
  });

  test('T456: painter repaints on active/tone change only', () {
    OrbitPainter make({bool active = true, Color glowLine = Colors.white}) =>
        OrbitPainter(active: active, glowLine: glowLine);
    expect(make().shouldRepaint(make()), isFalse);
    expect(make().shouldRepaint(make(active: false)), isTrue);
    expect(make().shouldRepaint(make(glowLine: Colors.black)), isTrue);
  });
}
