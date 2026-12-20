import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/system_explicit.dart';
import 'package:flutter_test/flutter_test.dart';

/// Three-surface QUIC / skeleton sync gate (chain.36 audit
/// P1-4 + P2 icons/external-ui): the local converter skeleton,
/// the managed script, and the Dart prepend rule must agree on
/// the QUIC block's direct-class exemption, and the skeleton's
/// exported icon / external-ui URLs must point at the project's
/// own repositories, never a CDN mirror or the upstream UI.
void main() {
  final skeleton =
      jsonDecode(
            File('assets/converter/skeleton_clash.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final managed = File('assets/scripts/managed.js').readAsStringSync();

  String managedQuicRule(String name) {
    final m = RegExp('const $name = \\[\\s*\'([^\']+)\'').firstMatch(managed);
    expect(m, isNotNull, reason: 'managed $name');
    return m!.group(1)!;
  }

  test('skeleton QUIC rule equals managed allow-direct variant', () {
    final rules = (skeleton['rules'] as List).cast<String>();
    final quic = rules.where(
      (r) => r.contains('(NETWORK,UDP)') && r.contains('(DST-PORT,443)'),
    );
    expect(quic, hasLength(1));
    // The skeleton has no switch: its standing口径 is the
    // managed default (block foreign QUIC, allow direct-class),
    // so the rule must be byte-identical to that variant —
    // including the private_ip exemption the skeleton lacked
    // (LAN IP UDP/443 was rejected while managed let it pass).
    expect(quic.single, managedQuicRule('blockForeignQuicAllowDirect'));
    expect(quic.single, contains('(RULE-SET,private_ip,no-resolve)'));
    // The no-exemption variant differs exactly by private_ip.
    expect(managedQuicRule('blockForeignQuic'), isNot(contains('private_ip')));
  });

  test('Dart prepend QUIC rule keeps the same direct exemption', () {
    // Deliberate difference, documented: the non-managed Dart
    // prepend rule cannot reference rule-providers that a plain
    // subscription may not define, so it spells the private
    // ranges out (plus tailnet / private domains) instead of
    // RULE-SET,private_ip. The traffic class exempted is the
    // same direct class; only the spelling differs.
    final rule = quicBlockRule(exemptChina: true, allowDirectQuic: true);
    for (final cidr in [
      '10.0.0.0/8',
      '172.16.0.0/12',
      '192.168.0.0/16',
      'fc00::/7',
      'fe80::/10',
    ]) {
      expect(rule, contains(cidr), reason: cidr);
    }
    final strict = quicBlockRule(exemptChina: true, allowDirectQuic: false);
    expect(strict, isNot(contains('192.168.0.0/16')));
  });

  test('skeleton group icons all point at the own icons repo', () {
    const ownBase =
        'https://raw.githubusercontent.com/dukangalex/'
        'angelamihomo-icons/main/icon/svg/';
    final groups = (skeleton['proxy-groups'] as List).cast<Map>();
    var iconCount = 0;
    for (final g in groups) {
      final icon = g['icon'] as String?;
      if (icon == null) continue;
      iconCount++;
      expect(icon, startsWith(ownBase), reason: '${g['name']} icon');
      final file = icon.substring(icon.lastIndexOf('/') + 1);
      expect(
        File('assets/route_svg/$file').existsSync(),
        isTrue,
        reason: 'bundled $file for ${g['name']}',
      );
    }
    expect(iconCount, greaterThanOrEqualTo(26));
    // Former divergence, resolved 2026-12-20: Remote.svg was
    // missing from the icons repo (export URL 404), so the
    // skeleton temporarily exported TeamViewer.svg while
    // managed.js pointed at Remote.svg. The icons repo has
    // since gained common/Remote.svg (commit 84c78daa, HEAD
    // 200 verified 2026-12-20), so both surfaces unify back
    // on Remote.svg.
    final remoteGroup = groups.firstWhere((g) => g['name'] == '远控工具');
    expect(remoteGroup['icon'], '${ownBase}common/Remote.svg');
    final raw = File('assets/converter/skeleton_clash.json').readAsStringSync();
    expect(raw, isNot(contains('jsdelivr')));
    expect(raw, isNot(contains('HiClash@assets-v1')));
    final converterData = File(
      'lib/common/converter/converter_data.g.dart',
    ).readAsStringSync();
    expect(converterData, isNot(contains('jsdelivr')));
  });

  test('skeleton external-ui points at the own bundle', () {
    // Same own-package URL the app itself injects
    // (lib/state.dart) and the managed script writes; the
    // upstream zashboard release URL must not ship in exports.
    const ownUi =
        'https://github.com/dukangalex/angelamihomo-geo/'
        'releases/download/core-bundle-2026.12/zash.zip';
    expect(skeleton['external-ui-url'], ownUi);
    expect(managed, contains(ownUi));
    expect(File('lib/state.dart').readAsStringSync(), contains(ownUi));
  });
}
