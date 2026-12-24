import 'dart:io';

import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/connection/trajectory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Full-App overflow audit (2026-12-18): fixed-height text
/// slots must follow the system text scale, and readings
/// the user acts on wrap instead of ellipsising.
void main() {
  testWidgets('trajectory header height follows text scale', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.delegate.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: const Scaffold(
            body: TrajectoryGroupHeader(
              process: 'a-very-long-process-name-that-keeps-going',
              count: 3720,
              isFirst: true,
              detail: '428.86 MB · detail line',
              trafficText: '428.86 MB',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(TrajectoryGroupHeader));
    expect(size.height, 84);
  });

  test('fixed text extents follow the text scaler', () {
    String read(String path) => File(path).readAsStringSync();
    // Package lists: no fixed 72 extent left.
    expect(read('lib/views/access.dart'), isNot(contains('itemExtent: 72')));
    // Icon picker grid: no fixed 92 extent left.
    expect(read('lib/views/icon_sets.dart'), isNot(contains('mainAxisExtent: 92')));
    // Traffic trend readout wraps, no fixed-height ellipsis slot.
    final traffic = read('lib/pages/toolbox/traffic_stats.dart');
    expect(traffic, contains('height: point == null ? 18 : null'));
  });
}
