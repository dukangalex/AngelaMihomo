import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_data.g.dart';
import 'package:flutter_test/flutter_test.dart';

// Icon-mapping sync gate: the dual-warehouse converter口径
// (Claude/GitHub/Server/Airport/Auto filenames), the built-in
// managed script, and the local converter must agree exactly.
void main() {
  const ownBase =
      'https://raw.githubusercontent.com/dukangalex/angelamihomo-icons'
      '/main/icon/svg/common/';

  test('managed script and local converter icon mapping agree', () {
    final managed = File('assets/scripts/managed.js').readAsStringSync();
    String managedIcon(String group) {
      final m = RegExp(
        "name: '$group',.*?icon: '([^']+)'",
        dotAll: true,
      ).firstMatch(managed);
      expect(m, isNotNull, reason: 'managed group $group');
      return m!.group(1)!;
    }

    final skeleton =
        jsonDecode(
              File('assets/converter/skeleton_clash.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final groups = {
      for (final g in skeleton['proxy-groups'] as List)
        (g as Map)['name'] as String: g['icon'] as String?,
    };

    expect(managedIcon('Claude'), '${ownBase}Claude.svg');
    expect(groups['Claude'], managedIcon('Claude'));
    expect(managedIcon('GitHub'), '${ownBase}GitHub.svg');
    expect(groups['GitHub'], managedIcon('GitHub'));
    expect(groups['自动选择'], '${ownBase}Auto.svg');
    // 远控工具： former divergence (skeleton exported
    // TeamViewer.svg while managed pointed at Remote.svg,
    // because Remote.svg was missing from the icons repo and
    // its export URL 404'd) resolved 2026-12-20 — the icons
    // repo gained common/Remote.svg (commit 84c78daa, HEAD
    // 200), so skeleton and managed unify on Remote.svg.
    expect(managedIcon('远控工具'), '${ownBase}Remote.svg');
    expect(groups['远控工具'], managedIcon('远控工具'));
    expect(kConverterAutoIcon, '${ownBase}Auto.svg');

    final extras = {for (final e in kConverterExtras) e.name: e.icon};
    expect(extras['高倍率节点'], '${ownBase}Airport.svg');
    expect(extras['家宽节点'], '${ownBase}Server.svg');
    expect(managed, contains('${ownBase}Airport.svg'));
    expect(managed, contains('${ownBase}Server.svg'));
    expect(managed, contains('${ownBase}Auto.svg'));

    for (final f in ['Claude', 'GitHub', 'Server', 'Airport', 'Auto']) {
      expect(
        File('assets/route_svg/$f.svg').existsSync(),
        isTrue,
        reason: 'bundled $f.svg',
      );
    }
  });
}
