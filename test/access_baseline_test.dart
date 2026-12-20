import 'package:angelamihomo/common/preferences.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Per-app access pending-reconnect baseline persistence:
/// the baseline the tunnel was built with survives leaving
/// and re-entering the access page, so the warning stays
/// while the tunnel still runs the old list.
void main() {
  const applied = AccessControl(
    enable: true,
    mode: AccessControlMode.acceptSelected,
    acceptList: ['com.example.a', 'com.example.b'],
  );
  const edited = AccessControl(
    enable: true,
    mode: AccessControlMode.acceptSelected,
    acceptList: ['com.example.a', 'com.example.c'],
  );

  test('baseline round-trips through persistence encoding', () {
    final restored = decodeAccessBaseline(encodeAccessBaseline(applied));
    expect(restored, isNotNull);
    expect(sameEffectiveAccess(restored!, applied), isTrue);
  });

  test('re-entering the page still sees the pending change', () {
    // Simulate: edit on the page, leave, re-enter — the
    // baseline comes back from storage, config holds the
    // edit, tunnel still runs the applied list.
    final restored = decodeAccessBaseline(encodeAccessBaseline(applied))!;
    expect(sameEffectiveAccess(restored, edited), isFalse);
  });

  test('list order and sort/filter fields do not pend', () {
    const reordered = AccessControl(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['com.example.b', 'com.example.a'],
      sort: AccessSortType.installTime,
      isFilterSystemApp: false,
    );
    expect(sameEffectiveAccess(applied, reordered), isTrue);
  });

  test('switch or mode change pends; garbage decodes to null', () {
    expect(
      sameEffectiveAccess(applied, applied.copyWith(enable: false)),
      isFalse,
    );
    expect(
      sameEffectiveAccess(
        applied,
        applied.copyWith(mode: AccessControlMode.rejectSelected),
      ),
      isFalse,
    );
    expect(decodeAccessBaseline('not json'), isNull);
    expect(decodeAccessBaseline('[]'), isNull);
  });
}
