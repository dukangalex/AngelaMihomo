// T647 batch 7: report-only bench (prints/screenshots, no assertions).
// Tagged 'bench' and excluded from the required regression suite;
// run manually with: flutter test --tags bench <this file>
@Tags(['bench'])
library;

// T526: frame-cost re-probe for the production glass
// recipe, run with the sample probe's own method
// (apple-batch2-samples/sample-index.md): 411x914,
// DPR 2, an animated busy backdrop, four configs —
// no glass / capsule-size glass / band-size glass /
// both — two rounds (forward + reverse order to
// cancel warm-up bias), 8 warm-up frames then 40
// measured frames, average build+raster ms/frame
// printed per config.
//
// The bench rasterises in software on a shared vCPU:
// the numbers can only rule out a catastrophic cost,
// they are not a device frame-rate promise (the
// sample index's caveat stands, and the fusion spec
// keeps the real-device re-test as the ribbon glass's
// gate).

import 'package:angelamihomo/common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _BusyBackdrop extends StatelessWidget {
  const _BusyBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BusyPainter(), child: const SizedBox.expand());
  }
}

class _BusyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final base = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1B1440), Color(0xFF0E2A4A), Color(0xFF123B33)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, base);
    void orb(double fx, double fy, double r, Color c) {
      canvas.drawCircle(
        Offset(size.width * fx, size.height * fy),
        r,
        Paint()..color = c,
      );
    }

    orb(0.18, 0.22, 64, const Color(0xFFE4572E).withValues(alpha: 0.85));
    orb(0.82, 0.16, 46, const Color(0xFFF2B134).withValues(alpha: 0.9));
    orb(0.68, 0.62, 78, const Color(0xFF2E9E6B).withValues(alpha: 0.75));
    orb(0.24, 0.78, 52, const Color(0xFF3D6FD1).withValues(alpha: 0.85));
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 9;
    for (var i = -2; i < 9; i++) {
      canvas.drawLine(
        Offset(i * 62.0, size.height),
        Offset(i * 62.0 + size.height * 0.55, 0),
        stripe,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// mode: 0 = plain translucent fills only,
/// 1 = capsule-size glass only, 2 = band-size glass
/// only, 3 = both. Glass areas use the production
/// [glassFilter] recipe.
class _PerfScene extends StatefulWidget {
  final int mode;
  const _PerfScene({required this.mode});

  @override
  State<_PerfScene> createState() => _PerfSceneState();
}

class _PerfSceneState extends State<_PerfScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) => Transform.translate(
            offset: Offset(-30 + 60 * _ctrl.value, 0),
            child: const _BusyBackdrop(),
          ),
        ),
        if (mode == 2 || mode == 3)
          Positioned(
            left: 40,
            top: 60,
            width: 330,
            height: 430,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(120),
              child: BackdropFilter(
                filter: glassFilter(sigma: 13),
                child: Container(
                  color: const Color(0xFFF5F2EA).withValues(alpha: 0.10),
                ),
              ),
            ),
          )
        else if (mode != 1)
          Positioned(
            left: 40,
            top: 60,
            width: 330,
            height: 430,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F2EA).withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(120),
              ),
            ),
          ),
        if (mode == 1 || mode == 3)
          Positioned(
            left: 18,
            right: 18,
            bottom: 14,
            height: 62,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: glassFilter(sigma: 16),
                child: Container(
                  color: const Color(0xFF2A2350).withValues(alpha: 0.38),
                ),
              ),
            ),
          )
        else
          Positioned(
            left: 18,
            right: 18,
            bottom: 14,
            height: 62,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2A2350).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
      ],
    );
  }
}

void main() {
  testWidgets('glass frame-cost probe (production recipe)', (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(411 * 2, 914 * 2);
    addTearDown(tester.view.reset);
    final results = <int, List<double>>{};
    for (final order in [
      [0, 1, 2, 3],
      [3, 2, 1, 0],
    ]) {
      for (final mode in order) {
        await tester.pumpWidget(MaterialApp(home: _PerfScene(mode: mode)));
        // Warm-up frames.
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        var total = Duration.zero;
        for (var i = 0; i < 40; i++) {
          final sw = Stopwatch()..start();
          await tester.pump(const Duration(milliseconds: 16));
          sw.stop();
          total += sw.elapsed;
        }
        final avg = total.inMicroseconds / 40 / 1000;
        results.putIfAbsent(mode, () => []).add(avg);
      }
    }
    for (final mode in [0, 1, 2, 3]) {
      final rounds = results[mode]!;
      final mean = rounds.reduce((a, b) => a + b) / rounds.length;
      // ignore: avoid_print
      print(
        'PERF mode=$mode ms/frame rounds='
        '${rounds.map((r) => r.toStringAsFixed(2)).join(', ')} '
        'mean=${mean.toStringAsFixed(2)}',
      );
    }
  });
}
