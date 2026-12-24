import 'package:angelamihomo/common/common.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/state.dart';
import 'package:angelamihomo/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Owns the OS system-proxy lifecycle. An ownership marker is
/// written before the proxy is set and cleared after it is
/// removed, so an abnormal exit leaves evidence: the next
/// launch clears only *our* leftover and says so, instead of
/// unconditionally wiping whatever proxy the OS had (T670).
class ProxyManager extends ConsumerStatefulWidget {
  final Widget child;

  const ProxyManager({super.key, required this.child});

  @override
  ConsumerState createState() => _ProxyManagerState();
}

class _ProxyManagerState extends ConsumerState<ProxyManager> {
  static const _markerKey = 'system_proxy_owned';
  var _firstRun = true;

  Future<void> _updateProxy(ProxyState proxyState) async {
    final prefs = await preferences.sharedPreferencesCompleter.future;
    final owned = prefs?.getBool(_markerKey) ?? false;
    final action = decideSystemProxyAction(
      isStart: proxyState.isStart,
      systemProxy: proxyState.systemProxy,
      ownedMarker: owned,
      firstRun: _firstRun,
    );
    _firstRun = false;
    switch (action) {
      case SystemProxyAction.start:
        await prefs?.setBool(_markerKey, true);
        await proxy?.startProxy(proxyState.port, proxyState.bypassDomain);
      case SystemProxyAction.stop:
        await proxy?.stopProxy();
        await prefs?.setBool(_markerKey, false);
      case SystemProxyAction.stopRecovered:
        await proxy?.stopProxy();
        await prefs?.setBool(_markerKey, false);
        globalState.showNotifier(
          appLocalizations.systemProxyRecovered,
          kind: ToastKind.info,
        );
      case SystemProxyAction.none:
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(proxyStateProvider, (prev, next) {
      if (prev != next) {
        _updateProxy(next);
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
