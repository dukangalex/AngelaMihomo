import 'package:angelamihomo/l10n/l10n.dart';
import 'package:angelamihomo/views/profiles/scripts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'built-in Chinese option keys display localized, keys unchanged',
    () async {
      const keys = [
        '手动选择',
        '自动选择',
        '负载均衡',
        '故障转移',
        '远控工具',
        '学术科研',
        '极简模式',
        '生成地区自动选择组',
        '隐藏地区手动选择组',
        '生成倍率组',
        '生成家宽节点组',
        '分流组添加所有节点',
        '过滤低倍率节点',
        '过滤高倍率节点',
        '过滤非地区节点',
        '屏蔽国外QUIC',
        '放行直连QUIC',
        '屏蔽WebRTC',
        '强制TUN',
        '代理IPV4优先',
        '代理IPV6优先',
        '极简国内外分流模式',
        '生成高低倍率组',
        '优先国内DNS加速',
        '优先连接IPv6节点',
      ];
      for (final locale in const [
        Locale('en'),
        Locale('ru'),
        Locale('fa'),
        Locale('ja'),
        Locale('ko'),
      ]) {
        final l10n = await AppLocalizations.load(locale);
        for (final key in keys) {
          final shown = scriptOptionDisplayName(key, l10n);
          expect(shown, isNot(key), reason: '$locale $key');
          expect(shown, isNotEmpty);
        }
      }
      final zh = await AppLocalizations.load(const Locale('zh', 'CN'));
      for (final key in keys) {
        expect(scriptOptionDisplayName(key, zh), key);
      }
      final tc = await AppLocalizations.load(const Locale('zh', 'TC'));
      expect(scriptOptionDisplayName('手动选择', tc), '手動選擇');
      // Unknown user-script keys pass through untouched.
      final en = await AppLocalizations.load(const Locale('en'));
      expect(
        scriptOptionDisplayName('my custom option', en),
        'my custom option',
      );
    },
  );
}
