import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/common.dart' show Log;
import 'package:path/path.dart' as p;
import 'package:synchronized/synchronized.dart';

import 'event_log.dart';
import 'log_file_codec.dart';
import 'path.dart';

/// T263: persistent on-device runtime (core) log store — the app's
/// flight recorder.
///
/// The in-memory log list used to be the only home of core runtime
/// logs, and the profile-switch flow reset it, so the run-up to a
/// failure vanished exactly when it was needed. This store appends
/// every flushed batch of [Log] entries to per-day files in the same
/// `event_logs` directory as [AppEventLog] (prefix `runtime-`, so the
/// two never interfere), and the app seeds the in-memory list back
/// from it on startup.
///
/// Black-box discipline: each batch is written with `flush: true`,
/// so once a batch lands it survives the process being killed — at
/// most the one throttled batch still in flight (300 ms) can be
/// lost. Entries reach this store only after [Log.core]/[Log.app]
/// have redacted them, so unredacted content never reaches disk.
///
/// Retention mirrors [AppEventLog]: a rolling six hours
/// ([logRetention]), pruned opportunistically on write and
/// filtered on every read. A per-day size cap (8 MiB by default)
/// keeps a debug-level log flood from filling the disk; hitting it
/// ring-trims the oldest lines so the newest always lands.
class RuntimeLogStore {
  RuntimeLogStore({
    Future<Directory> Function()? directoryProvider,
    DateTime Function()? clock,
    AppEventLog? eventLog,
    int maxDailyBytes = defaultMaxDailyBytes,
  }) : _directoryProvider = directoryProvider ?? _defaultDirectory,
       _clock = clock ?? DateTime.now,
       _eventLog = eventLog ?? appEventLog,
       _maxDailyBytes = maxDailyBytes;

  static const defaultMaxDailyBytes = 8 * 1024 * 1024;

  /// How often the cached day-file size is recalibrated against the
  /// real file length, in appended batches.
  static const _recalibrateEveryBatches = 100;

  static Future<Directory> _defaultDirectory() async {
    final home = await appPath.homeDirPath;
    return Directory(p.join(home, 'event_logs'));
  }

  final Future<Directory> Function() _directoryProvider;
  final DateTime Function() _clock;
  final AppEventLog _eventLog;
  final int _maxDailyBytes;
  final Lock _lock = Lock();
  DateTime? _lastCleanup;

  /// Cached size accounting for the current day file. Recalibrated
  /// from disk on the first batch of a day (the file may already
  /// exist from a previous process run) and every
  /// [_recalibrateEveryBatches] batches after that.
  String? _countedDay;
  int _countedBytes = 0;
  int _batchesSinceCalibration = 0;

  /// Day stamp for which the size cap already fired; appending is
  /// suspended for that day and the truncation event is recorded
  /// only once.
  String? _truncatedDay;

  static File dayFile(Directory dir, DateTime time) =>
      File(p.join(dir.path, 'runtime-${AppEventLog.dayStamp(time)}.log'));

  /// Retained day files, plain (`.log`, today) or
  /// gzip-archived (`.log.gz`, past days — T472).
  static final _dayFilePattern = RegExp(
    r'^runtime-(\d{4})-(\d{2})-(\d{2})\.log(\.gz)?$',
  );

  static DateTime? _fileDate(String name) {
    final match = _dayFilePattern.firstMatch(name);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  /// One stored line: ISO time, level, source, module, payload,
  /// tab-separated. Payload and module have tabs/newlines flattened
  /// to spaces so a line always stays a single physical line.
  static String formatLine(Log log) {
    final payload = log.payload
        .replaceAll('\n', ' ')
        .replaceAll('\t', ' ')
        .replaceAll('\r', ' ');
    final module = (log.module ?? '')
        .replaceAll('\n', ' ')
        .replaceAll('\t', ' ')
        .replaceAll('\r', ' ');
    return '${log.time.toIso8601String()}\t${log.logLevel.name}'
        '\t${log.source.name}\t$module\t$payload';
  }

  /// Parses one stored line back into a [Log]; null when the line is
  /// not a well-formed record (bad lines are skipped, never fatal).
  /// Unknown level/source names fall back to error/core.
  static Log? parseLine(String line) {
    final parts = line.split('\t');
    if (parts.length < 5) return null;
    final time = DateTime.tryParse(parts[0]);
    if (time == null) return null;
    final level = LogLevel.values.asNameMap()[parts[1]] ?? LogLevel.error;
    final source = LogSource.values.asNameMap()[parts[2]] ?? LogSource.core;
    final module = parts[3].isEmpty ? null : parts[3];
    return Log(
      logLevel: level,
      payload: parts.sublist(4).join('\t'),
      time: time,
      source: source,
      module: module,
    );
  }

  /// Appends one flushed batch of logs to today's file. The write is
  /// flushed to disk before the future completes; a process kill can
  /// therefore lose at most a batch that has not been flushed yet.
  Future<void> appendBatch(List<Log> logs) {
    if (logs.isEmpty) return Future.value();
    return _lock.synchronized(() async {
      final now = _clock();
      final today = AppEventLog.dayStamp(now);
      final dir = await _directoryProvider();
      await dir.create(recursive: true);
      if (_lastCleanup == null ||
          now.isBefore(_lastCleanup!) ||
          DateTime(now.year, now.month, now.day) !=
              DateTime(
                _lastCleanup!.year,
                _lastCleanup!.month,
                _lastCleanup!.day,
              ) ||
          now.difference(_lastCleanup!) >= logCleanupInterval) {
        _lastCleanup = now;
        await cleanupExpired(dir, now);
        // Pruning may have shrunk today's file: recalibrate the
        // size accounting, and lift a cap suspension the prune
        // made room under.
        _countedDay = null;
      }
      final file = dayFile(dir, now);
      if (_countedDay != today) {
        _countedDay = today;
        _countedBytes = await _fileLength(file);
        _batchesSinceCalibration = 0;
      } else if (++_batchesSinceCalibration >= _recalibrateEveryBatches) {
        _batchesSinceCalibration = 0;
        _countedBytes = await _fileLength(file);
      }
      var lines = logs.map(formatLine).toList();
      var text = '${lines.join('\n')}\n';
      var bytes = utf8.encode(text).length;
      if (bytes > _maxDailyBytes) {
        // Single oversized batch: keep its newest lines only.
        while (lines.length > 1 && bytes > _maxDailyBytes) {
          bytes -= utf8.encode(lines.first).length + 1;
          lines = lines.sublist(1);
        }
        text = '${lines.join('\n')}\n';
        bytes = utf8.encode(text).length;
      }
      if (_countedBytes + bytes > _maxDailyBytes) {
        // Ring trim oldest half-room; newest must never be dropped
        // just because a flood filled the cap earlier.
        _countedBytes = await trimLogFileToBytes(
          file,
          (_maxDailyBytes - bytes).clamp(0, _maxDailyBytes),
        );
        if (_truncatedDay != today) {
          _truncatedDay = today;
          _eventLog.record(
            'log',
            'runtime log ring-trimmed oldest lines at '
                '${_maxDailyBytes ~/ (1024 * 1024)} MiB cap',
          );
        }
      }
      await file.writeAsString(text, mode: FileMode.append, flush: true);
      _countedBytes += bytes;
    });
  }

  static Future<int> _fileLength(File file) async {
    try {
      return await file.length();
    } catch (_) {
      return 0;
    }
  }

  /// The newest [maxLines] retained entries, oldest first, reading
  /// day files newest-to-oldest down to the retention window edge.
  Future<List<Log>> readTail({int maxLines = 2000}) {
    return _lock.synchronized(() async {
      final dir = await _directoryProvider();
      if (!await dir.exists()) return const [];
      await cleanupExpired(dir, _clock());
      final cutoff = logRetentionCutoff(_clock());
      final cutoffDay = DateTime(cutoff.year, cutoff.month, cutoff.day);
      final files = <File>[];
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final date = _fileDate(p.basename(entity.path));
        if (date == null || date.isBefore(cutoffDay)) continue;
        files.add(entity);
      }
      files.sort((a, b) => b.path.compareTo(a.path));
      final collected = <Log>[];
      for (final file in files) {
        if (collected.length >= maxLines) break;
        List<String> lines;
        try {
          lines = await readLogFileLines(file);
        } catch (_) {
          continue;
        }
        for (var i = lines.length - 1; i >= 0; i--) {
          if (collected.length >= maxLines) break;
          final log = parseLine(lines[i]);
          if (log != null && !log.time.isBefore(cutoff)) {
            collected.add(log);
          }
        }
      }
      return collected.reversed.toList();
    });
  }

  /// All retained runtime log text, oldest day first, for log
  /// export — the black box retrieval path, mirroring
  /// [AppEventLog.readAllRetained]. Newest-priority under a total
  /// byte budget: when the retained files exceed [maxBytes], the
  /// oldest content is dropped and a marker line says so, because a
  /// post-incident export cares most about the run-up to the
  /// failure, which is the newest part.
  Future<String> readAllRetained({int maxBytes = 32 * 1024 * 1024}) {
    return _lock.synchronized(() async {
      final dir = await _directoryProvider();
      if (!await dir.exists()) return '';
      await cleanupExpired(dir, _clock());
      final cutoff = logRetentionCutoff(_clock());
      final files = <File>[];
      await for (final entity in dir.list()) {
        if (entity is File &&
            _dayFilePattern.hasMatch(p.basename(entity.path))) {
          files.add(entity);
        }
      }
      files.sort((a, b) => a.path.compareTo(b.path));
      final chunks = <String>[];
      var remaining = maxBytes;
      var truncated = false;
      for (final file in files.reversed) {
        if (remaining <= 0) {
          truncated = true;
          break;
        }
        try {
          // Filter to the six-hour window before the byte
          // budget, so expired lines never reach an export.
          final kept = (await readLogFileLines(
            file,
          )).where((line) => logLineRetained(line, cutoff)).toList();
          if (kept.isEmpty) continue;
          final text = '${kept.join('\n')}\n';
          final bytes = utf8.encode(text).length;
          if (bytes <= remaining) {
            chunks.add(text);
            remaining -= bytes;
          } else {
            final encoded = utf8.encode(text);
            var slice = encoded.sublist(encoded.length - remaining);
            final newline = slice.indexOf(10);
            if (newline >= 0) slice = slice.sublist(newline + 1);
            chunks.add(utf8.decode(slice, allowMalformed: true));
            truncated = true;
            remaining = 0;
          }
        } catch (_) {}
      }
      final body = chunks.reversed.join();
      if (!truncated) return body;
      return '(export size cap: oldest runtime log lines omitted)\n$body';
    });
  }

  /// Deletes all retained runtime day files (the log page's clear
  /// action), and resets the size accounting with them.
  Future<void> clear() {
    return _lock.synchronized(() async {
      final dir = await _directoryProvider();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File &&
              _dayFilePattern.hasMatch(p.basename(entity.path))) {
            try {
              await entity.delete();
            } catch (_) {}
          }
        }
      }
      _countedDay = null;
      _countedBytes = 0;
      _batchesSinceCalibration = 0;
      _truncatedDay = null;
    });
  }

  /// Deletes runtime day files fully outside the rolling
  /// six-hour retention window, prunes expired lines from the
  /// file the cutoff falls in, and gzip-archives surviving
  /// past days' files in place (T472 — today's file stays
  /// plain, it is still being appended to). Same cutoff rule
  /// as [AppEventLog]; only `runtime-` files are touched.
  static Future<void> cleanupExpired(Directory dir, DateTime now) async {
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = logRetentionCutoff(now);
    final cutoffDay = DateTime(cutoff.year, cutoff.month, cutoff.day);
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final date = _fileDate(p.basename(entity.path));
      if (date == null) continue;
      if (date.isBefore(cutoffDay)) {
        try {
          await entity.delete();
        } catch (_) {}
        continue;
      }
      if (date == cutoffDay) {
        await pruneExpiredLogLines(entity, cutoff);
        if (!await entity.exists()) continue;
      }
      if (date.isBefore(today) && !isCompressedLogFile(entity.path)) {
        await archiveLogFile(entity);
      }
    }
  }
}

final runtimeLogStore = RuntimeLogStore();
