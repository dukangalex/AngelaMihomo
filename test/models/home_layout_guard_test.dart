import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('c34: non-finite home layout values fall back to defaults', () {
    final props = AppSettingProps.safeFromJson({
      'homeLayoutOpacity': double.nan,
      'homeModuleGap': double.infinity,
      'homeFontScale': double.negativeInfinity,
      'homeBackgroundName': '../escape.png',
    });
    expect(props.homeLayoutOpacity, 0);
    expect(props.homeModuleGap, 1);
    expect(props.homeFontScale, 1);
    expect(props.homeBackgroundName, isNull);
  });

  test('c34: out-of-range home layout values clamp to guarded range', () {
    final props = AppSettingProps.safeFromJson({
      'homeLayoutOpacity': 7.0,
      'homeModuleGap': 99.0,
      'homeFontScale': 0.1,
      'homeBackgroundName': 'home_background_1.jpg',
    });
    expect(props.homeLayoutOpacity, 1);
    expect(props.homeModuleGap, 1.75);
    expect(props.homeFontScale, 0.90);
    expect(props.homeBackgroundName, 'home_background_1.jpg');
  });
}
