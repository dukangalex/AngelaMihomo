import 'dart:convert';
import 'dart:io';

import 'package:angelamihomo/clash/clash.dart';
import 'package:angelamihomo/common/path.dart';
import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:synchronized/synchronized.dart';

/// Bounded chart series for the speed-test page (c24
/// optimize): points used to append by spread-copy — O(n)
/// per point, O(n^2) per run, unbounded for a long test.
/// Appending is O(1); past [cap] the series decimates
/// (every other point drops, the newest always stays), so
/// the painted shape survives at bounded memory.
class SpeedTestPoints {
  static const cap = 600;

  final List<(double, double)> _points = [];

  List<(double, double)> get points => _points;
  bool get isEmpty => _points.isEmpty;

  void clear() => _points.clear();

  void add((double, double) point) {
    if (_points.isNotEmpty && _points.last == point) return;
    _points.add(point);
    if (_points.length > cap) {
      final kept = <(double, double)>[
        for (var i = 0; i < _points.length; i += 2) _points[i],
      ];
      if (kept.last != _points.last) kept.add(_points.last);
      _points
        ..clear()
        ..addAll(kept);
    }
  }
}

class SpeedTestStore {
  static const _settingsKey = 'speedTestSettings';

  final _lock = Lock();
  bool _migrated = false;

  SpeedTestStore._();

  static final instance = SpeedTestStore._();

  Future<void> _migrate() async {
    if (_migrated) return;
    final file = File(await appPath.speedTestPath);
    if (!await file.exists()) {
      _migrated = true;
      return;
    }
    SpeedTestData? legacy;
    try {
      final decoded = json.decode(await file.readAsString());
      if (decoded is Map) {
        legacy = SpeedTestData.fromJson(Map<String, Object?>.from(decoded));
      }
    } catch (_) {}
    if (legacy != null) {
      final saved = [
        await clashCore.storeSet(
          StoreSpace.toolbox,
          _settingsKey,
          legacy.settings.toJson(),
        ),
        for (final record in legacy.records)
          await clashCore.storeSet(
            StoreSpace.speedTest,
            '${record.time}',
            record.toJson(),
            time: record.time,
          ),
      ];
      if (saved.contains(false)) return;
    }
    await file.delete();
    _migrated = true;
  }

  Future<SpeedTestData> _read() async {
    final settings = await clashCore.storeGet(StoreSpace.toolbox, _settingsKey);
    final records = await clashCore.storeList(StoreSpace.speedTest);
    try {
      final settingsJson = settings.isEmpty ? null : json.decode(settings);
      final recordsJson = records.isEmpty ? null : json.decode(records);
      return SpeedTestData(
        settings: settingsJson is Map<String, Object?>
            ? SpeedTestSettings.fromJson(settingsJson)
            : const SpeedTestSettings(),
        records: [
          if (recordsJson is List)
            for (final item in recordsJson.whereType<Map<String, Object?>>())
              SpeedTestRecord.fromJson(item),
        ],
      );
    } catch (_) {
      return const SpeedTestData();
    }
  }

  Future<SpeedTestData> _update([Future<void> Function()? write]) {
    return _lock.synchronized(() async {
      await _migrate();
      await write?.call();
      return _read();
    });
  }

  Future<SpeedTestData> load() => _update();

  Future<SpeedTestData> addRecord(SpeedTestRecord record) => _update(
    () => clashCore.storeSet(
      StoreSpace.speedTest,
      '${record.time}',
      record.toJson(),
      time: record.time,
    ),
  );

  Future<SpeedTestData> saveSettings(SpeedTestSettings settings) => _update(
    () =>
        clashCore.storeSet(StoreSpace.toolbox, _settingsKey, settings.toJson()),
  );

  Future<SpeedTestData> clearRecords() =>
      _update(() => clashCore.storeClear(StoreSpace.speedTest));
}

final speedTestStore = SpeedTestStore.instance;
