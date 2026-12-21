import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/common/dav_client.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webdav_client/webdav_client.dart' as webdav;

void main() {
  group('davAddressNeedsInsecureHttpWarning (T602 F-14)', () {
    test('https never warns', () {
      expect(
        davAddressNeedsInsecureHttpWarning('https://dav.example.com'),
        isFalse,
      );
    });

    test('remote http hosts warn', () {
      expect(
        davAddressNeedsInsecureHttpWarning('http://dav.example.com'),
        isTrue,
      );
      expect(davAddressNeedsInsecureHttpWarning('http://8.8.8.8:5005'), isTrue);
      expect(
        davAddressNeedsInsecureHttpWarning('http://172.32.0.1/dav'),
        isTrue,
      );
      expect(
        davAddressNeedsInsecureHttpWarning('http://[2001:db8::1]/dav'),
        isTrue,
      );
    });

    test('local-network http addresses stay warning-free', () {
      for (final uri in [
        'http://localhost:5005',
        'http://127.0.0.1:5005',
        'http://192.168.1.10:5005',
        'http://10.0.0.5/dav',
        'http://172.16.0.9/dav',
        'http://172.31.255.1/dav',
        'http://169.254.1.1/dav',
        'http://nas.local:5005',
        'http://myserver/dav',
        'http://[::1]:5005',
        'http://[fe80::1]/dav',
        'http://[fd00::1]/dav',
      ]) {
        expect(davAddressNeedsInsecureHttpWarning(uri), isFalse, reason: uri);
      }
    });

    test('non-http input does not warn', () {
      expect(davAddressNeedsInsecureHttpWarning(''), isFalse);
      expect(davAddressNeedsInsecureHttpWarning('not a url'), isFalse);
    });
  });

  test('supports servers with multiple WWW-Authenticate headers', () async {
    final backupBytes = utf8.encode('backup-data');
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var storedBytes = <int>[];

    final subscription = server.listen((request) async {
      final authorization = request.headers.value(
        HttpHeaders.authorizationHeader,
      );
      if (authorization == null) {
        request.response.statusCode = HttpStatus.unauthorized;
        request.response.headers.add(
          HttpHeaders.wwwAuthenticateHeader,
          'Digest realm="DUFS", nonce="test-nonce", qop="auth"',
          preserveHeaderCase: true,
        );
        request.response.headers.add(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="DUFS"',
          preserveHeaderCase: true,
        );
      } else if (request.method == 'OPTIONS') {
        request.response.statusCode = HttpStatus.ok;
      } else if (request.method == 'MKCOL') {
        request.response.statusCode = HttpStatus.created;
      } else if (request.method == 'PUT') {
        storedBytes = await request.fold<List<int>>(
          <int>[],
          (bytes, chunk) => bytes..addAll(chunk),
        );
        request.response.statusCode = HttpStatus.created;
      } else if (request.method == 'GET') {
        request.response.statusCode = HttpStatus.ok;
        request.response.add(storedBytes);
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
      await request.response.close();
    });

    try {
      final client = DAVClient(
        DAV(
          uri: 'http://${server.address.host}:${server.port}',
          user: 'test',
          password: 'password',
        ),
      );

      expect(await client.pingCompleter.future, isTrue);
      expect(await client.backup(backupBytes), isTrue);
      expect(storedBytes, backupBytes);
      expect(await client.recovery(), backupBytes);
    } finally {
      await server.close(force: true);
      await subscription.cancel();
    }
  });

  test('removes WebDAV authorization after a cross-origin redirect', () async {
    final downloadedBytes = utf8.encode('backup-data');
    final storageServer = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final webDavServer = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    var storageReceivedAuthorization = false;

    final storageSubscription = storageServer.listen((request) async {
      storageReceivedAuthorization =
          request.headers.value(HttpHeaders.authorizationHeader) != null;
      if (storageReceivedAuthorization) {
        request.response.statusCode = HttpStatus.unauthorized;
      } else {
        request.response.statusCode = HttpStatus.ok;
        request.response.add(downloadedBytes);
      }
      await request.response.close();
    });

    final webDavSubscription = webDavServer.listen((request) async {
      final authorization = request.headers.value(
        HttpHeaders.authorizationHeader,
      );
      if (authorization == null) {
        request.response.statusCode = HttpStatus.unauthorized;
        request.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="test"',
        );
      } else if (request.method == 'OPTIONS') {
        request.response.statusCode = HttpStatus.ok;
      } else if (request.method == 'MKCOL') {
        request.response.statusCode = HttpStatus.methodNotAllowed;
      } else if (request.method == 'GET') {
        request.response.statusCode = HttpStatus.found;
        request.response.headers.set(
          HttpHeaders.locationHeader,
          'http://${storageServer.address.host}:${storageServer.port}/backup.zip',
        );
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
      await request.response.close();
    });

    try {
      final client = DAVClient(
        DAV(
          uri: 'http://${webDavServer.address.host}:${webDavServer.port}',
          user: 'user',
          password: 'password',
        ),
      );

      expect(await client.pingCompleter.future, isTrue);
      expect(await client.recovery(), downloadedBytes);
      expect(storageReceivedAuthorization, isFalse);
    } finally {
      await webDavServer.close(force: true);
      await storageServer.close(force: true);
      await webDavSubscription.cancel();
      await storageSubscription.cancel();
    }
  });

  group('filterUsableBackupFiles (empty backups never listed)', () {
    webdav.File f(String name, int? size, {bool isDir = false}) =>
        webdav.File(name: name, size: size, isDir: isDir);

    test('drops 0-byte and negative-size backups, keeps real ones', () {
      final files = filterUsableBackupFiles([
        f('backup_20261221_02.zip', 0),
        f('backup_20261221_01.zip', 54450426),
        f('backup_20261220_01.zip', -1),
        f('backup.zip', 1024),
      ], 'backup');
      expect(files.map((e) => e.name), [
        'backup_20261221_01.zip',
        'backup.zip',
      ]);
    });

    test('keeps unknown size, drops dirs and non-matching names', () {
      final files = filterUsableBackupFiles([
        f('backup_20261221_01.zip', null),
        f('backup_20261221_02.zip', 10, isDir: true),
        f('other_20261221_01.zip', 10),
        f('backup_20261221_03.txt', 10),
      ], 'backup');
      expect(files.map((e) => e.name), ['backup_20261221_01.zip']);
    });

    test('newest first by date then sequence', () {
      final files = filterUsableBackupFiles([
        f('backup_20261220_09.zip', 10),
        f('backup_20261221_01.zip', 10),
        f('backup_20261221_03.zip', 10),
      ], 'backup');
      expect(files.map((e) => e.name), [
        'backup_20261221_03.zip',
        'backup_20261221_01.zip',
        'backup_20261220_09.zip',
      ]);
    });
  });

  test('getBackupFiles times out instead of hanging silently', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final subscription = server.listen((request) async {
      final authorization = request.headers.value(
        HttpHeaders.authorizationHeader,
      );
      if (authorization == null) {
        request.response.statusCode = HttpStatus.unauthorized;
        request.response.headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Basic realm="test"',
        );
      } else if (request.method == 'OPTIONS') {
        request.response.statusCode = HttpStatus.ok;
      } else if (request.method == 'MKCOL') {
        request.response.statusCode = HttpStatus.created;
      } else if (request.method == 'PROPFIND') {
        // A hung listing: far beyond the caller's budget.
        await Future<void>.delayed(const Duration(seconds: 5));
        request.response.statusCode = 207;
      } else {
        request.response.statusCode = HttpStatus.notFound;
      }
      try {
        await request.response.close();
      } catch (_) {}
    });

    try {
      final client = DAVClient(
        DAV(
          uri: 'http://${server.address.host}:${server.port}',
          user: 'user',
          password: 'password',
        ),
      );
      expect(await client.pingCompleter.future, isTrue);
      final stopwatch = Stopwatch()..start();
      await expectLater(
        client.getBackupFiles(timeout: const Duration(milliseconds: 300)),
        throwsA(isA<TimeoutException>()),
      );
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 3)));
      expect(backupListTimeout, const Duration(seconds: 20));
    } finally {
      await server.close(force: true);
      await subscription.cancel();
    }
  });
}
