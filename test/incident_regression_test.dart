import 'dart:io';

import 'package:angelamihomo/common/tailscale_entry.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/clash_config.dart';
import 'package:angelamihomo/models/config.dart';
import 'package:angelamihomo/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

// Alma mechanism 2 (combined31): three incidents as
// executable guards, not slogans. The human-readable
// checklist is docs/incident-audit-checklist.md; this
// file fails if a guard or a checklist gate is removed.

String _read(String path) => File(path).readAsStringSync();

void main() {
  group('incident 1: chain.36 formal release without the three gates', () {
    test('version-guard job exists and the build needs it', () {
      final workflow = _read('.github/workflows/build.yaml');
      expect(workflow, contains('version-guard:'));
      expect(
        workflow,
        contains('needs: [version-guard'),
        reason: 'a tag/pubspec mismatch must refuse the build',
      );
    });

    test('the three release gates are written in the checklist', () {
      final checklist = _read('docs/incident-audit-checklist.md');
      for (final gate in ['最新内核已同步', '出包前全量逐细节审计', '试用包已交付用户确认']) {
        expect(checklist, contains(gate), reason: gate);
      }
    });

    test('pubspec version carries the chain suffix the guard checks', () {
      final pubspec = _read('pubspec.yaml');
      final version = RegExp(
        r'^version:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec)?.group(1);
      expect(version, isNotNull);
      expect(version, matches(RegExp(r'^\d+\.\d+\.\d+-chain\.\d+\+\d+$')));
    });
  });

  group('incident 2: toolbox summary second line clipped', () {
    test('minimum tile height and scroll-instead-of-clip fallback exist', () {
      final toolbox = _read('lib/views/toolbox.dart');
      // Combined31 breathing tiles raised the floor
      // 74 -> 96 (summary second line plus air); the
      // scroll-instead-of-clip contract is unchanged.
      expect(toolbox, contains('minTileHeight = 96.0'));
      expect(
        toolbox,
        contains('share < minTileHeight'),
        reason: 'below the minimum the grid scrolls, never clips',
      );
      expect(toolbox, contains('ClampingScrollPhysics'));
    });

    test('checklist keeps the toolbox gate', () {
      expect(
        _read('docs/incident-audit-checklist.md'),
        contains('低于最小格高时网格滚动而非裁字'),
      );
    });
  });

  group('incident 3: exit fake-effective / hung probe', () {
    Map<String, Object?> payload({
      bool carrying = true,
      String probeOkAt = '',
      String dialOkAt = '',
      int dialOk = 0,
      List<String> health = const [],
    }) => {
      'present': true,
      'state': 'Running',
      'self-online': true,
      'exit-carrying': carrying,
      'health': health,
      'exit-dial-ok-count': dialOk,
      'last-exit-dial-ok-at': dialOkAt,
      'last-exit-probe-ok-at': probeOkAt,
      'last-exit-probe-fail-at': '',
      'exit-dial-fail-streak': 0,
      'peers': [
        {
          'id': 'n1',
          'online': true,
          'exit-node': true,
          'exit-routes-granted': true,
          'rx-bytes': 0,
        },
      ],
    };

    test('selected and carrying with zero data-plane evidence is '
        'never effective', () {
      final fakeActive = TailscaleStatus.fromCoreJson(
        payload(
          health: [
            "Tailscale could not connect to the 'Hong Kong' relay server.",
          ],
        ),
      );
      expect(fakeActive.exitEffective, isFalse);
      expect(
        tailscaleExitState(savedExit: 'exit-a', status: fakeActive),
        isNot(TailscaleExitState.active),
      );
      final unverified = TailscaleStatus.fromCoreJson(payload());
      expect(unverified.exitEffective, isFalse);
    });

    test('fresh dial or probe evidence is what makes it effective', () {
      final fresh = DateTime.now().toUtc().toIso8601String();
      expect(
        TailscaleStatus.fromCoreJson(
          payload(dialOk: 1, dialOkAt: fresh),
        ).exitEffective,
        isTrue,
      );
      expect(
        TailscaleStatus.fromCoreJson(payload(probeOkAt: fresh)).exitEffective,
        isTrue,
      );
    });

    test('the Go watchdog guard test stays in the tree', () {
      final goTest = File(
        'core/Clash.Meta/adapter/outbound/tailscale_status_test.go',
      );
      expect(goTest.existsSync(), isTrue);
      expect(goTest.readAsStringSync().toLowerCase(), contains('probe'));
    });
  });

  group('Alma 3 defaults: capability surfaces start off', () {
    test('external controller is closed by default, loopback when open', () {
      expect(
        defaultClashConfig.externalController,
        ExternalControllerStatus.close,
      );
      expect(ExternalControllerStatus.open.value, '127.0.0.1:9090');
    });

    test('a new profile runs no override script by default', () {
      final profile = Profile.normal();
      expect(profile.scriptId, isNull);
      const props = ScriptProps(scripts: []);
      expect(props.scriptOf(profile), isNull);
    });

    test('permission statements exist in every locale', () {
      for (final lang in ['en', 'fa', 'ja', 'ko', 'ru', 'zh_CN', 'zh_TC']) {
        final arb = _read('arb/intl_$lang.arb');
        expect(arb, contains('"scriptPermissionDesc"'), reason: lang);
        expect(arb, contains('127.0.0.1'), reason: '$lang external desc');
      }
    });
  });
}
