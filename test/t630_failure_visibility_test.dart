import 'package:angelamihomo/common/failure_notice.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/models/common.dart' show redactDialTargets;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  group('T630 C7 TUN failure classification', () {
    test('bridge and core-log wordings are recognised', () {
      expect(isTunStartFailure('tun start failed: operation not permitted'),
          isTrue);
      expect(
        isTunStartFailure('Start TUN listening error: invalid dns-mode'),
        isTrue,
      );
      expect(isTunStartFailure('connection refused'), isFalse);
    });

    test('dedicated notice states the unprotected consequence', () {
      final notice = tunStartFailureNoticeOf('tun start failed: boom');
      expect(notice, contains('TUN 启动失败'));
      expect(notice, contains('不受 TUN 代理保护'));
      expect(tunStartFailureNoticeOf('connection refused'), isNull);
    });

    test('failureNoticeOf and parts prefer the TUN notice', () {
      expect(failureNoticeOf('tun start failed: boom'), contains('TUN 启动失败'));
      final parts = failureNoticePartsOf('tun start failed: boom');
      expect(parts.summary, contains('TUN 启动失败'));
      expect(parts.detail, isNull);
    });

    test('core log TUN line classifies to the TUN summary', () {
      final parts = coreErrorNoticeParts(
        'Start TUN listening error: configure tun interface: '
        'operation not permitted',
      );
      expect(parts.summary, contains('TUN 启动失败'));
      expect(parts.detail, contains('operation not permitted'));
    });
  });

  group('T630 M4 dial-target redaction', () {
    test('host, IPv4, IPv6 and URL targets are masked', () {
      expect(
        redactDialTargets('connect to server: us1.example-node.com:443'),
        'connect to server: ***',
      );
      expect(redactDialTargets('dial tcp 1.12.12.12:443'), 'dial tcp ***');
      expect(redactDialTargets('dial tcp [2001:db8::1]:8443'), 'dial tcp ***');
      expect(
        redactDialTargets('requesting https://doh.example.com:443/dns-query'),
        'requesting https://***/dns-query',
      );
    });

    test('plain words, times and node names survive', () {
      expect(redactDialTargets('timeout after 12:30'), 'timeout after 12:30');
      expect(
        redactDialTargets('(Cloudflare WARP) connect error'),
        '(Cloudflare WARP) connect error',
      );
    });

    test('core error detail masks the dial target, summary stays clean', () {
      final parts = coreErrorNoticeParts(
        '(Cloudflare WARP) connect to server: us1.example-node.com:443 '
        'connect error: dns resolve failed: dial tcp 1.12.12.12:443: '
        'tun lifecycle is transitioning',
      );
      expect(parts.summary, contains('隧道切换中'));
      expect(parts.summary, isNot(contains('example-node')));
      expect(parts.detail, isNot(contains('example-node')));
      expect(parts.detail, isNot(contains('1.12.12.12')));
      expect(parts.detail, contains('tun lifecycle is transitioning'));
    });

    test('unclassified fallback leads with the localised summary', () {
      final notice = failureNoticeOf(
        'dial tcp node.example.com:443: i/o timeout',
      );
      expect(notice, startsWith('操作失败，原因未能识别'));
      expect(notice, isNot(contains('node.example.com')));
      expect(notice, contains('i/o timeout'));
    });
  });
}
