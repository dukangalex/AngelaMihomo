import 'package:angelamihomo/models/media_unlock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('v3 mainstream platforms and finance category', () {
    expect(MediaCategory.values, contains(MediaCategory.finance));
    for (final p in [
      MediaPlatform.copilot,
      MediaPlatform.primeVideo,
      MediaPlatform.max,
      MediaPlatform.whatsapp,
      MediaPlatform.dockerHub,
      MediaPlatform.pypi,
      MediaPlatform.huggingFace,
      MediaPlatform.xbox,
      MediaPlatform.playstation,
      MediaPlatform.binance,
      MediaPlatform.bybit,
      MediaPlatform.wise,
      MediaPlatform.stripe,
      MediaPlatform.revolut,
    ]) {
      expect(MediaPlatform.values, contains(p), reason: '$p');
    }
    expect(MediaPlatform.paypal.category, MediaCategory.finance);
    expect(MediaPlatform.binance.category, MediaCategory.crypto);
    // Mainstream, not bloated.
    expect(MediaPlatform.values.length, lessThanOrEqualTo(72));
  });

  test('every target has a routable domain and rule replaces', () {
    for (final p in MediaPlatform.values) {
      expect(p.domain.contains('.'), true, reason: '$p');
    }
    expect(MediaPlatform.okx.domain, 'okx.com');
    final rules = replaceUnlockRule(
      ['DOMAIN-SUFFIX,okx.com,Old', 'MATCH,DIRECT'],
      'okx.com',
      'Crypto',
    );
    expect(rules, ['MATCH,DIRECT', 'DOMAIN-SUFFIX,okx.com,Crypto']);
    expect(replaceUnlockRule(rules, 'okx.com', null), ['MATCH,DIRECT']);
  });

  test('custom target normalize and round-trip', () {
    final t = CustomUnlockTarget.tryParse(' My Site ', 'example.com/path');
    expect(t, isNotNull);
    expect(t!.name, 'My Site');
    expect(t.url, 'https://example.com/path');
    final back = CustomUnlockTarget.decodeList(
      CustomUnlockTarget.encodeList([t]),
    );
    expect(back.single.name, 'My Site');
    expect(back.single.url, 'https://example.com/path');
    expect(CustomUnlockTarget.tryParse('', 'not a url'), isNull);
    expect(CustomUnlockTarget.tryParse('x', 'ftp://example.com'), isNull);
  });
}
