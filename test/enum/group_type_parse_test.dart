import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

// T647 batch 7 (slice 6 m1): parseProfileType is the JSON decoder for
// proxy-group types in subscription configs. Unknown values are bad
// input and must surface as a catchable FormatException, not an
// UnimplementedError (an Error, which escapes `on Exception` handlers).
void main() {
  test('known group types parse', () {
    expect(GroupType.parseProfileType('select'), GroupType.Selector);
    expect(GroupType.parseProfileType('url-test'), GroupType.URLTest);
    expect(GroupType.parseProfileType('fallback'), GroupType.Fallback);
    expect(GroupType.parseProfileType('load-balance'), GroupType.LoadBalance);
  });

  test('unknown group type throws FormatException naming the value', () {
    expect(
      () => GroupType.parseProfileType('relay'),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('relay'),
        ),
      ),
    );
  });
}
