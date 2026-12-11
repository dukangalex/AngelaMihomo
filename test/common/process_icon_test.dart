import 'package:angelamihomo/common/process_icon.dart';
import 'package:flutter_test/flutter_test.dart';

// T647 slice6-m7: these rules are pure string logic; they used to
// be skipped on every non-macOS CI leg. macBundleOf takes the
// Safari-existence probe as a parameter so the whole rule runs
// everywhere.
void main() {
  test('macOS keys collapse helpers into their app bundle', () {
    const chrome = '/Applications/Google Chrome.app';
    expect(
      ProcessIcon.macBundleOf(
        '$chrome/Contents/Frameworks/Google Chrome Framework.framework/'
        'Helpers/Google Chrome Helper.app/Contents/MacOS/Google Chrome Helper',
      ),
      chrome,
    );
    expect(ProcessIcon.macBundleOf(chrome), chrome);
    expect(ProcessIcon.macBundleOf(''), '');
    expect(
      ProcessIcon.macBundleOf('/usr/sbin/mDNSResponder'),
      '/usr/sbin/mDNSResponder',
    );
  });

  test('macOS maps WebKit services to Safari when it is installed', () {
    const webkit =
        '/System/Library/Frameworks/WebKit.framework/Versions/A/XPCServices/'
        'com.apple.WebKit.Networking.xpc/Contents/MacOS/com.apple.WebKit.Networking';
    expect(
      ProcessIcon.macBundleOf(webkit, safariExists: (_) => true),
      '/Applications/Safari.app',
    );
    expect(ProcessIcon.macBundleOf(webkit, safariExists: (_) => false), webkit);
  });
}
