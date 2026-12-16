import 'dart:io';

import 'package:angelamihomo/common/region_flag.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('regionFlagAssetForName', () {
    test('screenshot region groups', () {
      expect(regionFlagAssetForName('香港'), 'Hong_Kong.svg');
      expect(regionFlagAssetForName('台湾'), 'China_Taiwan.svg');
      expect(regionFlagAssetForName('日本'), 'Japan.svg');
      expect(regionFlagAssetForName('韩国'), 'South_Korea.svg');
      expect(regionFlagAssetForName('新加坡'), 'Singapore.svg');
      expect(regionFlagAssetForName('美国'), 'United_States.svg');
      expect(regionFlagAssetForName('英国'), 'United_Kingdom.svg');
    });

    test('suffixed and decorated names', () {
      expect(regionFlagAssetForName('香港-自动选择'), 'Hong_Kong.svg');
      expect(regionFlagAssetForName('美国西雅图'), 'United_States.svg');
      expect(regionFlagAssetForName('🇯🇵 日本-大阪'), 'Japan.svg');
      expect(regionFlagAssetForName('HK-01'), 'Hong_Kong.svg');
      expect(regionFlagAssetForName('JPN Tokyo'), 'Japan.svg');
      expect(regionFlagAssetForName('sgp'), 'Singapore.svg');
    });

    test('traditional and multilingual names', () {
      expect(regionFlagAssetForName('台灣'), 'China_Taiwan.svg');
      expect(regionFlagAssetForName('韓國首爾'), 'South_Korea.svg');
      expect(regionFlagAssetForName('Hong Kong'), 'Hong_Kong.svg');
      expect(regionFlagAssetForName('United States'), 'United_States.svg');
      expect(regionFlagAssetForName('Deutschland'), 'Germany.svg');
      expect(regionFlagAssetForName('中国大陆'), 'China.svg');
      expect(regionFlagAssetForName('中国台湾'), 'China_Taiwan.svg');
    });

    test('longest alias wins', () {
      expect(regionFlagAssetForName('印度尼西亚'), 'Indonesia.svg');
      expect(regionFlagAssetForName('印度'), 'India.svg');
      expect(regionFlagAssetForName('南非'), 'South_Africa.svg');
    });

    test('chain entry and landing get the chain mark', () {
      expect(regionFlagAssetForName('链式落地'), 'Chain.svg');
      expect(regionFlagAssetForName('链式入口'), 'Chain.svg');
      expect(regionFlagAssetForName('链式入口-自动选择'), 'Chain.svg');
      expect(regionFlagAssetForName('鏈式入口'), 'Chain.svg');
      expect(isChainGroupName('链式入口'), isTrue);
      expect(isChainGroupName('链式落地-自动选择'), isTrue);
      expect(isChainGroupName('自动选择'), isFalse);
      expect(isChainGroupName('默认代理'), isFalse);
    });

    test('non-region names keep the current icon', () {
      expect(regionFlagAssetForName('自动选择'), isNull);
      expect(regionFlagAssetForName('全球'), isNull);
      expect(regionFlagAssetForName('亚洲'), isNull);
      expect(regionFlagAssetForName('漏网之鱼'), isNull);
      expect(regionFlagAssetForName(''), isNull);
      // Lowercase English words that spell ISO codes never fire.
      expect(regionFlagAssetForName('in the cloud'), isNull);
      expect(regionFlagAssetForName('it works'), isNull);
    });

    test('every returned asset is bundled locally', () {
      for (final name in ['香港', '美国', '链式落地', '链式入口', '德国', '巴西']) {
        final asset = regionFlagAssetForName(name);
        expect(asset, isNotNull);
        expect(
          File('assets/route_svg/$asset').existsSync(),
          isTrue,
          reason: '$asset must ship in the app, never fetched',
        );
      }
    });

    test('flag artwork is authentic and flutter_svg-safe', () {
      // Real flags, not simplified glyphs: the US flag carries all
      // 50 stars as explicit paths (flutter_svg has no marker-mid),
      // and no bundled flag relies on <use> or markers.
      final us = File('assets/route_svg/United_States.svg').readAsStringSync();
      expect('transform="translate('.allMatches(us).length, 51);
      for (final f in Directory('assets/route_svg').listSync()) {
        if (f is! File || !f.path.endsWith('.svg')) continue;
        final body = f.readAsStringSync();
        if (!body.contains('flag-icons')) continue;
        expect(body.contains('<use'), isFalse, reason: f.path);
        expect(body.contains('marker-mid'), isFalse, reason: f.path);
      }
    });
  });
}
