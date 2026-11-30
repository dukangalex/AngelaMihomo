import 'dart:async';
import 'dart:convert';

import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'media_unlock_section.dart';

/// T388 (user: 「加回连通性测试功能」): the connectivity test is a
/// first-class feature again. Its home is this standalone page
/// — deliberately not welded to the dashboard layout, so the
/// one-page batch can move it wholesale. Entering the page runs
/// the test at once: every target of the one detection engine
/// (checkIp's own source lists, exit group first, then the
/// domestic group) is probed one by one through the current
/// exit, each row landing on its own result; a failure carries
/// its cause and the remedy, never a bare failure (charter).
/// The dashboard card (DashboardWidget.connectivityTest) is
/// the entrance and shows the last run's summary, which this
/// page persists through [ConnectivityTestStore].
///
/// T409 (user ruling 2026-11-29): the page is one page with
/// two sections — the T388 checks above keep their behaviour
/// exactly (this section still runs on entry), and the
/// restored media unlock suite sits below as
/// [MediaUnlockSection], which by contrast never runs on its
/// own: it probes only on the user's tap.
typedef ConnectivityChecker = Future<Result<IpInfo?>> Function(String source);

/// The persisted summary of one finished run — what the
/// dashboard card reads back after a restart.
class ConnectivityTestSummary {
  final int ok;
  final int total;
  final DateTime at;

  const ConnectivityTestSummary({
    required this.ok,
    required this.total,
    required this.at,
  });

  bool get allOk => total > 0 && ok == total;
  bool get noneOk => ok == 0;

  Map<String, dynamic> toJson() => {
    'ok': ok,
    'total': total,
    'at': at.millisecondsSinceEpoch,
  };

  static ConnectivityTestSummary? fromJson(Map<String, dynamic> json) {
    final ok = json['ok'];
    final total = json['total'];
    final at = json['at'];
    if (ok is! int || total is! int || at is! int) return null;
    return ConnectivityTestSummary(
      ok: ok,
      total: total,
      at: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }
}

/// The last run's summary: an in-memory listenable the card
/// binds to, backed by SharedPreferences so it survives
/// restarts. One store, one key — the page writes, the card
/// reads.
abstract final class ConnectivityTestStore {
  static const String _prefsKey = 'connectivityTestLastRun';

  static final ValueNotifier<ConnectivityTestSummary?> lastRun =
      ValueNotifier<ConnectivityTestSummary?>(null);

  static Future<ConnectivityTestSummary?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final decoded = json.decode(raw);
        if (decoded is Map<String, dynamic>) {
          lastRun.value = ConnectivityTestSummary.fromJson(decoded);
        }
      }
    } catch (_) {
      // A broken store must never break the dashboard; the
      // card simply reads "not tested yet".
    }
    return lastRun.value;
  }

  static Future<void> save(ConnectivityTestSummary summary) async {
    lastRun.value = summary;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, json.encode(summary.toJson()));
    } catch (_) {}
  }

  @visibleForTesting
  static void reset() {
    lastRun.value = null;
  }
}

enum _TargetGroup { exit, domestic }

enum _TargetState { pending, testing, ok, failed }

class _Target {
  final String source;
  final _TargetGroup group;
  _TargetState state = _TargetState.pending;
  IpInfo? info;
  int? latencyMs;
  bool timedOut = false;

  _Target(this.source, this.group);

  String get host {
    final uri = Uri.tryParse(source);
    return uri?.host ?? source;
  }
}

class ConnectivityTestPage extends StatefulWidget {
  /// Test seam: widget tests inject canned per-target results
  /// instead of probing the real trace endpoints.
  final ConnectivityChecker? checker;

  /// Test seam for the unlock section (T409): widget tests
  /// inject a counting probe to assert the section's
  /// zero-auto-trigger discipline.
  final MediaUnlockProbe? unlockProbe;

  const ConnectivityTestPage({super.key, this.checker, this.unlockProbe});

  @override
  State<ConnectivityTestPage> createState() => _ConnectivityTestPageState();
}

class _ConnectivityTestPageState extends State<ConnectivityTestPage> {
  late final List<_Target> _targets;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _targets = [
      for (final source in request.exitIpTargets)
        _Target(source, _TargetGroup.exit),
      for (final source in request.domesticIpTargets)
        _Target(source, _TargetGroup.domestic),
    ];
    unawaited(_run());
  }

  Future<void> _run() async {
    if (_running) return;
    setState(() {
      _running = true;
      for (final target in _targets) {
        target.state = _TargetState.pending;
        target.info = null;
        target.latencyMs = null;
        target.timedOut = false;
      }
    });
    final check =
        widget.checker ??
        (source) =>
            request.checkIpTarget(source, timeout: const Duration(seconds: 6));
    var ok = 0;
    for (final target in _targets) {
      if (!mounted) return;
      setState(() => target.state = _TargetState.testing);
      final stopwatch = Stopwatch()..start();
      Result<IpInfo?> res;
      try {
        res = await check(target.source);
      } catch (_) {
        res = Result.error('unreachable');
      }
      stopwatch.stop();
      if (!mounted) return;
      final info = res.data;
      setState(() {
        if (!res.isError && info != null && info.ip.isNotEmpty) {
          target.state = _TargetState.ok;
          target.info = info;
          target.latencyMs = stopwatch.elapsedMilliseconds;
          ok++;
        } else {
          target.state = _TargetState.failed;
          target.timedOut = res.isError && res.message == 'timeout';
        }
      });
    }
    if (!mounted) return;
    setState(() => _running = false);
    await ConnectivityTestStore.save(
      ConnectivityTestSummary(
        ok: ok,
        total: _targets.length,
        at: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: appLocalizations.connectivityTest,
      actions: [
        IconButton(
          onPressed: _running ? null : _run,
          icon: const Icon(Icons.refresh),
          tooltip: appLocalizations.retry,
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          for (final group in _TargetGroup.values) ...[
            ListHeader(
              title: group == _TargetGroup.exit
                  ? appLocalizations.connectivityExitTargets
                  : appLocalizations.connectivityDomesticTargets,
            ),
            for (final target in _targets.where((t) => t.group == group))
              _buildRow(context, target),
          ],
          // T409: the restored media unlock suite is this
          // page's lower section — one page, two sections, the
          // card-catalog card stays the single entrance. The
          // section never auto-runs; see media_unlock_section.
          MediaUnlockSection(probe: widget.unlockProbe),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, _Target target) {
    final (icon, color) = switch (target.state) {
      _TargetState.pending => (Icons.hourglass_empty, null),
      _TargetState.testing => (Icons.sync, null),
      _TargetState.ok => (Icons.check_circle, Colors.green),
      _TargetState.failed => (Icons.error, Colors.red),
    };
    final String subtitle;
    final String trailing;
    switch (target.state) {
      case _TargetState.pending:
        subtitle = '';
        trailing = '';
      case _TargetState.testing:
        subtitle = appLocalizations.connectivityTesting;
        trailing = '';
      case _TargetState.ok:
        final info = target.info!;
        final place = info.countryCode.isNotEmpty
            ? ' · ${info.countryCode}'
            : '';
        subtitle = '${info.ip}$place';
        trailing = '${target.latencyMs} ms';
      case _TargetState.failed:
        subtitle = target.timedOut
            ? appLocalizations.connectivityTimeoutRemedy
            : appLocalizations.connectivityFailedRemedy;
        trailing = appLocalizations.connectivityUnreachable;
    }
    return ListItem(
      leading: target.state == _TargetState.testing
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon, color: color),
      title: Text(target.host),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: trailing.isEmpty
          ? null
          : Text(
              trailing,
              style: context.textTheme.bodySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
    );
  }
}
