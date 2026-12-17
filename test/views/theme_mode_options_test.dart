import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Dark only (user ruling 2026-12-17: 去掉浅态，只留深色).
/// The mode selector is gone; the stored themeMode field
/// remains only so old configs keep parsing, defaults to
/// dark, and a stored light/system value is ignored by the
/// app shell (ThemeMode.dark pinned in application.dart).
void main() {
  test('theme props default to dark', () {
    expect(const ThemeProps().themeMode, ThemeMode.dark);
    expect(ThemeProps.fromJson(const {}).themeMode, ThemeMode.dark);
  });
}
