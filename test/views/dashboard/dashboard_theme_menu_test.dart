import 'package:angelamihomo/common/zodiac_themes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Dark only (user ruling 2026-12-17): the dashboard menu's
/// light/dark flip is removed, and whichever brightness a
/// caller asks for, the sign's dark variant answers — a
/// stored light selection migrates to the same sign's dark.
void main() {
  test('every sign resolves light requests to its dark variant', () {
    for (final def in zodiacThemeDefs) {
      expect(def.variantFor(Brightness.light), same(def.dark), reason: def.id);
      expect(def.variantFor(Brightness.dark), same(def.dark), reason: def.id);
    }
  });
}
