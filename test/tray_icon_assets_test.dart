import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// P1-5 (chain.36 audit): the four tray .ico files were byte
/// identical, so the Windows invert switch and the
/// running/stopped distinction did nothing. They are now
/// truly different marks: four-colour (stopped, black or
/// white cross) and mono black/white (running), frameless
/// with transparent gaps, 16–256px entries each. The PNG
/// twins (macOS) follow the same semantics.
void main() {
  const names = ['icon', 'icon_light', 'icon_black', 'icon_white'];

  test('tray ico/png variants are all distinct files', () {
    for (final ext in ['ico', 'png']) {
      final bytes = {
        for (final name in names)
          name: File('assets/images/$name.$ext').readAsBytesSync(),
      };
      for (var i = 0; i < names.length; i++) {
        for (var j = i + 1; j < names.length; j++) {
          expect(
            bytes[names[i]],
            isNot(equals(bytes[names[j]])),
            reason: '${names[i]}.$ext must differ from ${names[j]}.$ext',
          );
        }
      }
    }
  });

  test('each tray ico carries 16..256 entries', () {
    for (final name in names) {
      final data = File('assets/images/$name.ico').readAsBytesSync();
      // ICONDIR: reserved(2) type(2) count(2); entries 16 bytes.
      final count = data[4] | (data[5] << 8);
      final widths = <int>{
        for (var i = 0; i < count; i++)
          data[6 + i * 16] == 0 ? 256 : data[6 + i * 16],
      };
      expect(
        widths,
        containsAll([16, 20, 24, 32, 48, 64, 128, 256]),
        reason: '$name.ico sizes',
      );
    }
  });
}
