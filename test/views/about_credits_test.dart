import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Combined22 (user ruling): acknowledgements live only
/// in the repository documentation; the in-app About
/// page carries no credits list.
void main() {
  test('about page has no credits section, README keeps them', () {
    final about = File('lib/views/about.dart').readAsStringSync();
    expect(about, isNot(contains('_buildCreditsSection')));
    expect(about, isNot(contains('creditsTitle')));
    expect(about, isNot(contains('creditRole')));

    final readme = File('README.md').readAsStringSync();
    expect(readme, contains('## 致谢'));
    for (final name in [
      'Bettbox',
      'FlClash',
      'Mihomo',
      'HiClash',
      'hev-socks5-tunnel',
      'Xrose',
      'Roamtty',
    ]) {
      expect(readme, contains(name), reason: name);
    }

    // No locale still ships the removed credits strings
    // or points at an in-app credits section.
    for (final arb in Directory('arb').listSync().whereType<File>()) {
      final text = arb.readAsStringSync();
      expect(text, isNot(contains('"creditsTitle"')), reason: arb.path);
      expect(text, isNot(contains('"creditRole')), reason: arb.path);
    }
  });
}
