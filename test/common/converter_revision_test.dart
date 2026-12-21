import 'dart:convert';

import 'package:angelamihomo/common/converter/local_converter.dart';
import 'package:angelamihomo/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('converter revision stamp', () {
    test('unstamped and older stamps are stale, current is not', () {
      // Profiles converted before stamping existed carry no
      // stamp: their stored YAML is the old converter product
      // (forced packet-up era) and must re-convert once.
      expect(converterRevisionStale(null), isTrue);
      expect(converterRevisionStale(1), isTrue);
      expect(converterRevisionStale(kLocalConverterRevision), isFalse);
      expect(converterRevisionStale(kLocalConverterRevision + 1), isFalse);
    });

    test('only converter-produced profiles can be stale', () {
      final convertedOld = Profile.normal(
        label: 'sub',
      ).copyWith(converterItems: 'https://example.com/sub');
      expect(convertedOld.converterStale, isTrue);

      final convertedCurrent = convertedOld.copyWith(
        converterRevision: kLocalConverterRevision,
      );
      expect(convertedCurrent.converterStale, isFalse);

      // A hand-written / provider profile is never rewritten
      // by the converter migration, stamp or not.
      final plain = Profile.normal(label: 'file');
      expect(plain.converterStale, isFalse);
      final url = Profile.normal(
        label: 'url',
        url: 'https://example.com/sub.yaml',
      );
      expect(url.converterStale, isFalse);
    });

    test('stamp survives profile JSON round trip', () {
      final profile = Profile.normal(label: 'sub').copyWith(
        converterItems: 'https://example.com/sub',
        converterRevision: kLocalConverterRevision,
      );
      final restored = Profile.fromJson(
        jsonDecode(jsonEncode(profile.toJson())) as Map<String, Object?>,
      );
      expect(restored.converterRevision, kLocalConverterRevision);
      expect(restored.converterStale, isFalse);

      // Old stored JSON without the field restores unstamped.
      final oldJson =
          jsonDecode(jsonEncode(profile.toJson())) as Map<String, Object?>
            ..remove('converterRevision');
      final old = Profile.fromJson(oldJson);
      expect(old.converterRevision, isNull);
      expect(old.converterStale, isTrue);
    });
  });
}
