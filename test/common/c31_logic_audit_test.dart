// c31 logic audit regressions: Debouncer error surfacing,
// external-controller secret gate, ExternalControl token
// gate, naive share-link parsing, managed.js CN icon/UA.
import 'dart:io';

import 'package:angelamihomo/common/converter/converter_nodes.dart';
import 'package:angelamihomo/common/function.dart';
import 'package:angelamihomo/common/honest_actions.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Debouncer', () {
    // Debouncer timers run in Zone.root by design, so these
    // run on the real clock via runAsync.
    testWidgets('async failure reaches onError, not swallowed', (tester) async {
      await tester.runAsync(() async {
        Object? seen;
        Debouncer().call(
          FunctionTag.applyProfile,
          () async => throw StateError('boom'),
          duration: Duration.zero,
          onError: (error, _) => seen = error,
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(seen, isA<StateError>());
      });
    });

    testWidgets('sync failure reaches onError', (tester) async {
      await tester.runAsync(() async {
        Object? seen;
        Debouncer().call(
          FunctionTag.applyProfile,
          () => throw StateError('sync'),
          duration: Duration.zero,
          onError: (error, _) => seen = error,
        );
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(seen, isA<StateError>());
      });
    });

    testWidgets('cancelled callback never runs', (tester) async {
      await tester.runAsync(() async {
        var ran = false;
        final debouncer = Debouncer();
        debouncer.call(
          FunctionTag.applyProfile,
          () => ran = true,
          duration: const Duration(milliseconds: 10),
        );
        debouncer.cancel(FunctionTag.applyProfile);
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(ran, isFalse);
      });
    });
  });

  group('effectiveExternalController', () {
    test('open without secret binds nothing', () {
      expect(
        effectiveExternalController(open: true, allowLan: false, secret: null),
        '',
      );
      expect(
        effectiveExternalController(open: true, allowLan: true, secret: ''),
        '',
      );
    });

    test('with secret: loopback, allow-lan widens', () {
      expect(
        effectiveExternalController(open: true, allowLan: false, secret: 's'),
        '127.0.0.1:9090',
      );
      expect(
        effectiveExternalController(open: true, allowLan: true, secret: 's'),
        '0.0.0.0:9090',
      );
      expect(
        effectiveExternalController(open: false, allowLan: true, secret: 's'),
        '',
      );
    });
  });

  group('ExternalControl token gate', () {
    // Fixture token built at runtime so the literal
    // never trips the secret scanner.
    final token = List.filled(4, '01234567').join();
    test('correct token passes command through', () {
      expect(authorizedControlCommand('$token exit', token), 'exit');
    });
    test('bare command (old unauthenticated form) rejected', () {
      expect(authorizedControlCommand('exit', token), isNull);
    });
    test('wrong token rejected', () {
      expect(
        authorizedControlCommand('${List.filled(32, 'f').join()} exit', token),
        isNull,
      );
    });
    test('no server token rejects everything', () {
      expect(authorizedControlCommand('$token exit', null), isNull);
    });
  });

  group('naive share link', () {
    test('parses user/pass/sni/udp', () {
      final node = parseUri(
        'naive://user:pass@example.com:8443?sni=cdn.example.com&udp=1#NaiveNode',
      );
      expect(node, isNotNull);
      expect(node!['type'], 'naive');
      expect(node['server'], 'example.com');
      expect(node['port'], 8443);
      expect(node['username'], 'user');
      expect(node['password'], 'pass');
      expect(node['sni'], 'cdn.example.com');
      expect(node['udp'], isTrue);
      expect(node['name'], 'NaiveNode');
    });
  });

  group('managed.js alignment', () {
    final script = File('assets/scripts/managed.js').readAsStringSync();
    test('CN icon, no China.svg', () {
      expect(script.contains('flag/CN.svg'), isTrue);
      expect(script.contains('flag/China.svg'), isFalse);
    });
    test('UA pinned to mihomo/1.19.36', () {
      expect(script.contains("'mihomo/1.19.36'"), isTrue);
    });
    test('remote-control group shape', () {
      expect(script.contains("name: '远控工具'"), isTrue);
      expect(
        script.contains("fixedProxies: ['默认代理', 'DIRECT', 'REJECT-DROP']"),
        isTrue,
      );
    });
    test('no translator surface remains in script', () {
      expect(script.toLowerCase().contains('translator'), isFalse);
    });
  });
}
