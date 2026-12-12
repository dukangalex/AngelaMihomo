import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:angelamihomo/widgets/sync_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bench evidence generator (not a gate): captures the sync chip
/// through idle -> running (rotating) -> success -> idle in light
/// and dark, writing PNG frames the batch stitches into GIFs.
void main() {
  testWidgets('capture sync motion bench frames', (tester) async {
    if (!Platform.environment.containsKey('SYNC_BENCH_DIR')) return;
    await tester.runAsync(() async {
      for (final (family, path) in [
        ('MaterialIcons', 'test/fixtures/fonts/MaterialIcons-Regular.otf'),
        ('NotoSansSC', 'assets/fonts/NotoSansSC-Regular.ttf'),
      ]) {
        final bytes = await File(path).readAsBytes();
        await (FontLoader(
          family,
        )..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
      }
    });
    final outDir = Directory(
      Platform.environment['SYNC_BENCH_DIR'] ?? '/tmp/sync-bench',
    )..createSync(recursive: true);
    for (final brightness in Brightness.values) {
      final key = GlobalKey();
      var state = SyncActionState.idle;
      late StateSetter setBenchState;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: brightness,
            colorSchemeSeed: const Color(0xFF0A437C),
            fontFamily: 'NotoSansSC',
          ),
          home: Scaffold(
            body: RepaintBoundary(
              key: key,
              child: StatefulBuilder(
                builder: (context, setState) {
                  setBenchState = setState;
                  return ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SyncChip(
                            label: '同步',
                            state: state,
                            onPressed: () {},
                          ),
                          const SizedBox(width: 24),
                          SyncActionIcon(state: state, size: 28),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      Future<void> capture(String name) async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final bytes = await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          return image.toByteData(format: ui.ImageByteFormat.png);
        });
        File(
          '${outDir.path}/${brightness.name}-$name.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      }

      await tester.pump();
      await capture('0-idle');
      setBenchState(() => state = SyncActionState.running);
      for (var i = 1; i <= 4; i++) {
        await tester.pump(const Duration(milliseconds: 150));
        await capture('$i-running');
      }
      setBenchState(() => state = SyncActionState.success);
      await tester.pump(const Duration(milliseconds: 140));
      await capture('5-success-morph');
      await tester.pump(const Duration(milliseconds: 300));
      await capture('6-success');
      setBenchState(() => state = SyncActionState.failure);
      await tester.pump(const Duration(milliseconds: 300));
      await capture('7-failure');
      setBenchState(() => state = SyncActionState.idle);
      await tester.pump(const Duration(milliseconds: 400));
      await capture('8-idle');
    }
  });
}
