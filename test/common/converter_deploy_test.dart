import 'dart:convert';

import 'package:angelamihomo/common/converter_deploy.dart';
import 'package:flutter_test/flutter_test.dart';

// T558: the converter contract, pinned at the unit
// level — the link shapes the import stores, the
// deployment record's round-trip, and the settled
// deployment constants (worker name, compatibility
// date, cron, storage names) the deploy flow sends
// to the user's own Cloudflare account.
void main() {
  group('contract constants', () {
    test('match the settled converter repository contract', () {
      expect(ConverterContract.workerName, 'subscription-chain-converter');
      expect(ConverterContract.compatibilityDate, '2026-10-01');
      expect(ConverterContract.cron, '35 20 * * *');
      expect(ConverterContract.d1Name, 'subscription-chain-converter');
      expect(ConverterContract.r2Bucket, 'subscription-chain-converter-rules');
      expect(ConverterContract.apiBase, 'https://api.cloudflare.com/client/v4');
      expect(
        ConverterContract.repoRawBase,
        contains('dukangalex/subscription-chain-converter-cf'),
      );
    });
  });

  group('buildConverterImportUrl', () {
    const base = 'https://subscription-chain-converter.alice.workers.dev';

    test('normal conversion joins sources with | and encodes once', () {
      final url = buildConverterImportUrl(
        base: base,
        chain: false,
        sources: ['https://a.example/sub?token=1&x=2', ' https://b.example/s '],
      );
      expect(url, startsWith('$base/conv?'));
      final uri = Uri.parse(url);
      expect(uri.queryParameters['target'], 'clash');
      expect(
        uri.queryParameters['url'],
        'https://a.example/sub?token=1&x=2|https://b.example/s',
      );
    });

    test('empty sources are dropped, name rides along when given', () {
      final url = buildConverterImportUrl(
        base: '$base/',
        chain: false,
        sources: ['', 'https://a.example/s'],
        name: '我的订阅',
      );
      final uri = Uri.parse(url);
      expect(uri.queryParameters['url'], 'https://a.example/s');
      expect(uri.queryParameters['name'], '我的订阅');
      expect(url.contains(' '), isFalse);
    });

    test('chain conversion carries entry and exit', () {
      final url = buildConverterImportUrl(
        base: base,
        chain: true,
        entry: 'https://entry.example/s',
        exitNode: 'https://exit.example/s',
      );
      expect(url, startsWith('$base/chain?'));
      final uri = Uri.parse(url);
      expect(uri.queryParameters['target'], 'clash');
      expect(uri.queryParameters['entry'], 'https://entry.example/s');
      expect(uri.queryParameters['exit'], 'https://exit.example/s');
    });
  });

  group('ConverterDeployment', () {
    test('json round-trips and the storage tier reads correctly', () {
      const record = ConverterDeployment(
        accountId: 'acc1',
        accountName: "Alice's Account",
        workerUrl: 'https://subscription-chain-converter.alice.workers.dev',
        version: '1.1.16',
        scriptSha256: 'abc123',
        hasD1: true,
        hasR2: false,
        deployedAt: '2026-12-06T00:00:00.000Z',
      );
      final restored = ConverterDeployment.fromJson(
        jsonDecode(jsonEncode(record.toJson())) as Map<String, dynamic>,
      );
      expect(restored.accountId, 'acc1');
      expect(restored.accountName, "Alice's Account");
      expect(restored.workerUrl, record.workerUrl);
      expect(restored.version, '1.1.16');
      expect(restored.scriptSha256, 'abc123');
      expect(restored.hasD1, isTrue);
      expect(restored.hasR2, isFalse);
      expect(restored.storageFull, isFalse);
    });
  });
}
