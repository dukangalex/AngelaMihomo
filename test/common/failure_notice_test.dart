import 'package:angelamihomo/common/failure_notice.dart';
import 'package:angelamihomo/common/profile_chain.dart';
import 'package:angelamihomo/common/profile_chain_overlay.dart';
import 'package:angelamihomo/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => AppLocalizations.load(const Locale('zh', 'CN')));

  group('chainStaleReferenceOf', () {
    test('classifies every dedicated exception kind', () {
      expect(
        chainStaleReferenceOf(
          const ChainSelectionStaleException(
            ChainStaleReference.exitProfile,
            'The selected exit profile is no longer available.',
          ),
        ),
        ChainStaleReference.exitProfile,
      );
      expect(
        chainStaleReferenceOf(
          const ChainSelectionStaleException(
            ChainStaleReference.exitTarget,
            'The selected group is no longer in this profile.',
          ),
        ),
        ChainStaleReference.exitTarget,
      );
      expect(
        chainStaleReferenceOf(
          const ChainSelectionStaleException(
            ChainStaleReference.entry,
            'entry is gone',
          ),
        ),
        ChainStaleReference.entry,
      );
      expect(
        chainStaleReferenceOf(
          const ChainSelectionStaleException(
            ChainStaleReference.exitSameProfile,
            'The chain exit must be selected from another profile.',
          ),
        ),
        ChainStaleReference.exitSameProfile,
      );
    });

    test('classifies core entry/exit staleness strings', () {
      // patchChainPolicy (cross-profile entry resolution).
      expect(
        chainStaleReferenceOf(
          'entry "Node A" is not a directly verifiable node or group in the active profile',
        ),
        ChainStaleReference.entry,
      );
      // patchChainPolicy (same-profile tail checks).
      expect(
        chainStaleReferenceOf('entry "Node A" not found in this profile'),
        ChainStaleReference.entry,
      );
      expect(
        chainStaleReferenceOf('exit "Node B" not found in this profile'),
        ChainStaleReference.exitTarget,
      );
      // The core may wrap the wording; classification must still land.
      expect(
        chainStaleReferenceOf(
          'setup failed: entry "Node A" not found in this profile',
        ),
        ChainStaleReference.entry,
      );
    });

    test('leaves ambiguous and unrelated errors unclassified', () {
      // The legacy combined wording does not say which end is stale.
      expect(
        chainStaleReferenceOf(
          'entry "Node A" or exit "Node B" not found in this profile',
        ),
        isNull,
      );
      expect(chainStaleReferenceOf(StateError('boom')), isNull);
      expect(chainStaleReferenceOf('some core parse error'), isNull);
    });
  });

  group('profile chain overlay staleness', () {
    final source = <String, dynamic>{
      'proxies': [
        {'name': 'Node A', 'type': 'http', 'server': 'a.example', 'port': 80},
      ],
      'proxy-groups': [
        {
          'name': 'Outer',
          'type': 'select',
          'proxies': ['Inner', 'Node A'],
        },
        {
          'name': 'Inner',
          'type': 'select',
          'proxies': ['Node A'],
        },
      ],
    };

    test('missing exit target throws the dedicated exception', () {
      expect(
        () => ProfileChainOverlay.build(
          profileId: 'profile-1793192612',
          source: source,
          targetKind: ChainTargetKind.group,
          targetName: 'Renamed Away',
        ),
        throwsA(
          isA<ChainSelectionStaleException>()
              .having(
                (e) => e.reference,
                'reference',
                ChainStaleReference.exitTarget,
              )
              .having(
                (e) => e.message,
                'legacy wording',
                'The selected group is no longer in this profile.',
              ),
        ),
      );
    });

    test('missing nested exit group throws the dedicated exception', () {
      final broken = <String, dynamic>{
        'proxies': [
          {'name': 'Node A', 'type': 'http', 'server': 'a.example', 'port': 80},
        ],
        'proxy-groups': [
          {
            'name': 'Outer',
            'type': 'select',
            'proxies': ['Inner', 'Node A'],
          },
        ],
      };
      expect(
        () => ProfileChainOverlay.build(
          profileId: 'profile-1793192612',
          source: broken,
          targetKind: ChainTargetKind.group,
          targetName: 'Outer',
        ),
        throwsA(
          isA<ChainSelectionStaleException>().having(
            (e) => e.reference,
            'reference',
            ChainStaleReference.exitTarget,
          ),
        ),
      );
    });

    test('valid chain target still builds the overlay', () {
      final overlay = ProfileChainOverlay.build(
        profileId: 'profile-1793192612',
        source: source,
        targetKind: ChainTargetKind.group,
        targetName: 'Outer',
      );
      expect(overlay['external-target-kind'], 'group');
      expect((overlay['external-groups'] as List), hasLength(2));
      expect((overlay['external-proxies'] as List), hasLength(1));
    });
  });

  group('failure notices', () {
    test(
      'switch failure with a stale exit profile selects the chain notice',
      () {
        final notice = profileSwitchFailureNotice(
          const ChainSelectionStaleException(
            ChainStaleReference.exitProfile,
            'The selected exit profile is no longer available.',
          ),
          rolledBack: true,
        );
        expect(notice, contains('链式出口所选的配置已不存在'));
        expect(notice, contains('重新选择出口配置'));
        expect(notice, isNot(contains('已切回原来的配置')));
      },
    );

    test('switch failure with a stale exit group selects the chain notice', () {
      final notice = profileSwitchFailureNotice(
        'exit "Node B" not found in this profile',
        rolledBack: false,
      );
      expect(notice, contains('链式出口所选的分组或节点已不在出口配置中'));
      expect(notice, contains('重新选择出口'));
    });

    test('switch failure with a stale entry selects the entry chain notice', () {
      final notice = profileSwitchFailureNotice(
        'entry "Node A" is not a directly verifiable node or group in the active profile',
        rolledBack: true,
      );
      expect(notice, contains('链式入口所选的分组或节点已不在当前配置中'));
      expect(notice, contains('重新选择入口'));
      expect(notice, isNot(contains('链式出口')));
    });

    test(
      'switch failure passes the reason through redacted, with a remedy',
      () {
        final notice = profileSwitchFailureNotice(
          'parse failed for https://example.com/sub?token=secret-token-value',
          rolledBack: true,
        );
        expect(notice, contains('已切回原来的配置'));
        expect(notice, contains('原因'));
        expect(notice, contains('重新导入'));
        // The reason is really interpolated, then redacted: the host
        // survives, the credential does not.
        expect(notice, contains('example.com'));
        expect(notice, isNot(contains('secret-token-value')));
        expect(notice, isNot(contains('token=')));
      },
    );

    test('update failure names the profile, the reason and the remedy', () {
      final parts = profileUpdateFailurePartsOf(
        'Airport A',
        'DioException [connection error]: HandshakeException: '
            'Connection closed during handshake '
            'https://example.com/feed?token=secret-token-value',
        automatic: false,
      );
      // One plain sentence first; no raw English in the summary.
      expect(parts.summary, contains('Airport A'));
      expect(parts.summary, contains('更新失败'));
      expect(parts.summary, contains('订阅链接'));
      expect(parts.summary, isNot(contains('DioException')));
      expect(parts.summary, isNot(contains('HandshakeException')));
      expect(parts.summary, isNot(contains('secret-token-value')));
      // Original folded as detail, credentials masked.
      expect(parts.detail, contains('HandshakeException'));
      expect(parts.detail, isNot(contains('secret-token-value')));
    });

    test('missed-update gate backs off and notifies once', () {
      final gate = ProfileUpdateFailureGate();
      final t0 = DateTime(2026, 12, 20, 12);
      expect(gate.shouldAttempt('p1', t0), isTrue);
      expect(gate.recordFailure('p1', t0), isTrue);
      // No per-minute re-dial or repeat popup after a failure.
      expect(
        gate.shouldAttempt('p1', t0.add(const Duration(minutes: 1))),
        isFalse,
      );
      expect(
        gate.shouldAttempt('p1', t0.add(const Duration(minutes: 29))),
        isFalse,
      );
      expect(
        gate.shouldAttempt('p1', t0.add(const Duration(minutes: 31))),
        isTrue,
      );
      final t1 = t0.add(const Duration(minutes: 31));
      expect(gate.recordFailure('p1', t1), isFalse);
      expect(
        gate.shouldAttempt('p1', t1.add(const Duration(minutes: 59))),
        isFalse,
      );
      expect(
        gate.shouldAttempt('p1', t1.add(const Duration(minutes: 61))),
        isTrue,
      );
      gate.recordSuccess('p1');
      expect(gate.shouldAttempt('p1', t1), isTrue);
      expect(gate.recordFailure('p1', t1), isTrue);
    });

    test('gate state survives a cold start (persisted)', () {
      // User 2026-12-21: in-memory only, every cold start
      // re-dialed and re-notified the same missed-update
      // failure. Encode -> fresh gate -> restore must keep
      // both the backoff and the notify cooldown.
      final t0 = DateTime(2026, 12, 21, 12);
      String? persisted;
      final gate = ProfileUpdateFailureGate()
        ..onChanged = (encoded) => persisted = encoded;
      expect(gate.recordFailure('p1', t0), isTrue);
      expect(persisted, isNotNull);

      final restarted = ProfileUpdateFailureGate()..restore(persisted);
      // Cold start five minutes later: no retry, no re-notify.
      final cold = t0.add(const Duration(minutes: 5));
      expect(restarted.shouldAttempt('p1', cold), isFalse);
      expect(
        restarted.shouldAttempt('p1', t0.add(const Duration(minutes: 31))),
        isTrue,
      );
      final t1 = t0.add(const Duration(minutes: 31));
      expect(restarted.recordFailure('p1', t1), isFalse);
      // Backoff kept doubling across the restart (60 min).
      expect(
        restarted.shouldAttempt('p1', t1.add(const Duration(minutes: 59))),
        isFalse,
      );
      // Success clears and persists the clear.
      String? afterSuccess;
      restarted.onChanged = (encoded) => afterSuccess = encoded;
      restarted.recordSuccess('p1');
      final cleared = ProfileUpdateFailureGate()..restore(afterSuccess);
      expect(cleared.shouldAttempt('p1', cold), isTrue);
      // Corrupt persisted state never blocks updates.
      final corrupt = ProfileUpdateFailureGate()..restore('{not json');
      expect(corrupt.shouldAttempt('p1', cold), isTrue);
    });

    test('core restart failure appends the remedy to the reason', () {
      final notice = coreRestartFailureNotice(StateError('core gone'));
      expect(notice, contains('core gone'));
      expect(notice, contains('等几秒再试一次'));
      expect(notice, contains('完全退出应用'));
    });

    test('missing rule-set name is extracted from the core error', () {
      expect(missingRuleSetNameOf('not found rule-set: cn'), 'cn');
      expect(
        missingRuleSetNameOf('load failed: not found rule-set: cn_bettbox'),
        'cn_bettbox',
      );
      expect(missingRuleSetNameOf('some other failure'), isNull);
    });

    test('switch failure with a missing rule-set names what to check', () {
      final notice = profileSwitchFailureNotice(
        'not found rule-set: cn',
        rolledBack: true,
      );
      expect(notice, contains('规则集「cn」'));
      expect(notice, contains('rule-providers'));
      expect(notice, contains('fake-ip-filter'));
      expect(notice, contains('nameserver-policy'));
      // The dedicated notice replaces the generic rollback wording.
      expect(notice, isNot(contains('已切回原来的配置')));
    });

    test('service toggle failure with a missing rule-set is dedicated', () {
      final notice = serviceToggleFailureNotice('not found rule-set: cn');
      expect(notice, contains('规则集「cn」'));
      expect(notice, contains('删掉含「cn」的条目'));
    });
  });

  group('rule-set file mismatch notices (T207)', () {
    test('the three core MRS rejections are classified', () {
      expect(isRuleSetFileMismatch('invalid behavior'), isTrue);
      expect(isRuleSetFileMismatch('invalid MrsMagic bytes'), isTrue);
      expect(isRuleSetFileMismatch('invalid format'), isTrue);
      expect(isRuleSetFileMismatch('connection refused'), isFalse);
      expect(isRuleSetFileMismatch('not found rule-set: cn'), isFalse);
    });

    test('failureNoticeOf swaps the bare core wording for the remedy', () {
      final notice = failureNoticeOf('invalid behavior');
      expect(notice, contains('类型不一致'));
      expect(notice, contains('重新同步'));
      expect(notice, isNot(contains('invalid behavior')));
    });

    test('unrelated provider errors keep their redacted reason', () {
      // T630 M4: the unclassified fallback leads with the localised
      // summary; the redacted reason follows as detail.
      final notice = failureNoticeOf('connection refused');
      expect(notice, startsWith('操作失败，原因未能识别'));
      expect(notice, contains('connection refused'));
    });
  });

  group('connection interrupted notices (geo download EOF)', () {
    test('bare EOF from the core is classified, not unidentified', () {
      const raw =
          'can\'t download MMDB database file: Get "https://***/***": EOF';
      expect(isConnectionInterrupted(raw), isTrue);
      final parts = failureNoticePartsOf(raw);
      expect(parts.summary, contains('连接失败'));
      expect(parts.summary, isNot(contains('原因未能识别')));
      expect(parts.detail, contains('EOF'));
      expect(failureNoticeOf(raw), startsWith('连接失败'));
    });

    test('unrelated errors are not claimed as interrupted', () {
      expect(isConnectionInterrupted('invalid format'), isFalse);
      expect(
        isConnectionInterrupted('geo manifest signature verification failed'),
        isFalse,
      );
    });
  });

  group('xhttp transport rejected notices', () {
    const payloads = [
      '(Entry) connect error: xhttp packet-up bad status: 400 Bad Request',
      '(Entry) xhttp packet-up download bad status: 400 Bad Request',
      '(Entry) xhttp read packet: http2: response body closed',
      '(Entry) xhttp dial: stream reset by server',
    ];

    test('core payloads read as entry transport rejected, detail kept', () {
      for (final payload in payloads) {
        expect(isXhttpTransportRejected(payload), isTrue, reason: payload);
        final parts = coreErrorNoticeParts(payload);
        expect(parts.summary, contains('入口节点的传输方式被服务器拒绝'));
        expect(parts.summary, isNot(contains('原因未能识别')));
        expect(parts.detail, isNotNull);
        expect(parts.detail, contains('Entry'));
      }
    });

    test('one transport incident shares one toast dedupe key', () {
      // The combined11 double toast: packet-up 400 classified
      // as xhttp rejected, the follow-on read-packet body
      // closed as connection closed — different sentences,
      // one failure, so one dedupe key.
      final rejected = coreErrorNoticeParts(payloads[0]);
      final closed = coreErrorNoticeParts(
        '(Entry) read packet: http2: response body closed',
      );
      expect(closed.summary, isNot(rejected.summary));
      expect(closed.dedupeKey, rejected.dedupeKey);
      final handshake = coreErrorNoticeParts(
        '(⛓WireGuard) failed to send handshake',
      );
      expect(handshake.dedupeKey, rejected.dedupeKey);
      // An unrelated class keeps its own key.
      final dns = coreErrorNoticeParts('(Entry) dns resolve failed');
      expect(dns.dedupeKey, isNot(rejected.dedupeKey));
    });

    test('generic failure surfaces keep the original folded', () {
      final parts = failureNoticePartsOf(payloads.first);
      expect(parts.summary, contains('入口节点的传输方式被服务器拒绝'));
      expect(parts.detail, contains('packet-up bad status'));
      expect(
        failureNoticeOf(payloads.first),
        startsWith('连接失败：入口节点的传输方式被服务器拒绝'),
      );
    });

    test('unrelated errors are not claimed as xhttp rejected', () {
      expect(isXhttpTransportRejected('dns resolve failed'), isFalse);
      expect(isXhttpTransportRejected('connection refused'), isFalse);
      // A bare packet-read wrapper proves nothing about xhttp:
      // a ws entry dying reads exactly like this.
      expect(
        isXhttpTransportRejected('(⛓WireGuard) read packet: ws closed: 1005'),
        isFalse,
      );
      expect(
        isXhttpTransportRejected(
          '(Entry) read packet: http2: response body closed',
        ),
        isFalse,
      );
      expect(isXhttpTransportRejected('xhttp dial: i/o timeout'), isFalse);
    });
  });

  group('entry transport closed / cancelled notices', () {
    test('ws closed reads as connection closed, not xhttp rejected', () {
      const raw = '(⛓WireGuard) read packet: ws closed: 1005';
      expect(isNodeConnectionClosed(raw), isTrue);
      final parts = coreErrorNoticeParts(raw);
      expect(parts.summary, contains('与节点的连接已被关闭'));
      expect(parts.summary, isNot(contains('xhttp')));
      expect(parts.detail, contains('ws closed'));
      expect(failureNoticePartsOf(raw).summary, contains('已被关闭'));
    });

    test('dial cancelled reads as cancelled, not timeout or refusal', () {
      const raw =
          '(⛓WireGuard) connect to server: *** connect error: '
          'dial tcp ***: operation was canceled';
      expect(isNodeConnectCanceled(raw), isTrue);
      final parts = coreErrorNoticeParts(raw);
      expect(parts.summary, contains('连接尝试被取消'));
      expect(failureNoticeOf(raw), startsWith('连接失败：这次连接尝试被取消'));
    });

    test("couldn't find ip reads as WG server DNS failure", () {
      const raw =
          '(⛓WireGuard-2) connect to server: *** connect error: '
          "dns resolve failed: couldn't find ip";
      expect(
        coreErrorNoticeParts(raw).summary,
        contains('WireGuard 出口的服务器地址解析不出来'),
      );
      const bare = "(⛓WireGuard-2) couldn't find ip: wg-exit.example.com";
      final parts = coreErrorNoticeParts(bare);
      expect(parts.summary, contains('WireGuard 出口的服务器地址解析不出来'));
      expect(parts.detail, isNot(contains('wg-exit.example.com')));
    });
  });
}
