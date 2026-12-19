import 'dart:convert';

import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Advanced-settings test interval / tolerance and the
/// history-health recording switch: defaults keep the
/// standing behaviour (null = each group keeps its own
/// interval/tolerance, recording off), and set values
/// survive a stored-config round trip through the tolerant
/// parser.
void main() {
  test('defaults are null interval/tolerance and recording off', () {
    const config = Config(themeProps: ThemeProps());
    expect(config.testInterval, isNull);
    expect(config.testTolerance, isNull);
    expect(config.delayHistoryEnabled, isFalse);
  });

  test('set values round-trip through compatibleFromJson', () {
    const config = Config(
      themeProps: ThemeProps(),
      testInterval: 60,
      testTolerance: 50,
      delayHistoryEnabled: true,
    );
    final json =
        jsonDecode(jsonEncode(config.toJson())) as Map<String, Object?>;
    final parsed = Config.compatibleFromJson(json);
    expect(parsed.testInterval, 60);
    expect(parsed.testTolerance, 50);
    expect(parsed.delayHistoryEnabled, isTrue);
  });

  test('legacy stored config without the fields keeps defaults', () {
    final parsed = Config.compatibleFromJson(const {});
    expect(parsed.testInterval, isNull);
    expect(parsed.testTolerance, isNull);
    expect(parsed.delayHistoryEnabled, isFalse);
  });

  test('wrong-typed fields fall back instead of breaking the config', () {
    final parsed = Config.compatibleFromJson(const {
      'testInterval': 'soon',
      'testTolerance': [50],
      'delayHistoryEnabled': 'yes',
    });
    expect(parsed.testInterval, isNull);
    expect(parsed.testTolerance, isNull);
    expect(parsed.delayHistoryEnabled, isFalse);
  });
}
