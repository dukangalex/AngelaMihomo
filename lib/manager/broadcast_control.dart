import 'dart:async';

/// T438 (user, 2026-11-30): broadcast control trial, modelled
/// on AsteriskMETA's Broadcast Control and implemented in
/// this app's own terms.
///
/// Other apps — in practice adb — send explicit broadcasts
/// to the app's receiver component with one of four actions
/// in the app's own namespace:
///
///   app.angelamihomo.action.PROXY_START
///   app.angelamihomo.action.PROXY_STOP
///   app.angelamihomo.action.PROXY_TOGGLE
///   app.angelamihomo.action.SUBSCRIPTION_UPDATE
///
/// The Android receiver checks the persisted gate (the
/// settings switch, default off) before anything reaches
/// Dart, forwards the action's short name over the app
/// channel, and this router is the Dart side of the gate:
/// it re-checks the setting, then routes onto the same
/// implementation paths the UI uses — AppController
/// .updateStatus for start/stop/toggle and AppController
/// .updateAllUrlProfiles (over updateProfile) for the
/// subscription update. Nothing here is a second
/// implementation of anything.
///
/// Semantics aligned with upstream: the subscription update
/// runs in the background and does not require the proxy to
/// be started; a duplicate SUBSCRIPTION_UPDATE arriving
/// while one is still running is coalesced (dropped, and
/// the drop is logged); every outcome is written to the app
/// event log, because a broadcast's delivery says nothing
/// about completion.
class BroadcastControlActions {
  static const proxyStart = 'PROXY_START';
  static const proxyStop = 'PROXY_STOP';
  static const proxyToggle = 'PROXY_TOGGLE';
  static const subscriptionUpdate = 'SUBSCRIPTION_UPDATE';

  static const all = {
    proxyStart,
    proxyStop,
    proxyToggle,
    subscriptionUpdate,
  };
}

class BroadcastControlRouter {
  BroadcastControlRouter({
    required bool Function() isEnabled,
    required Future<void> Function() startProxy,
    required Future<void> Function() stopProxy,
    required Future<void> Function() toggleProxy,
    required Future<void> Function() updateSubscriptions,
    void Function(String message)? log,
  }) : _isEnabled = isEnabled,
       _startProxy = startProxy,
       _stopProxy = stopProxy,
       _toggleProxy = toggleProxy,
       _updateSubscriptions = updateSubscriptions,
       _log = log;

  final bool Function() _isEnabled;
  final Future<void> Function() _startProxy;
  final Future<void> Function() _stopProxy;
  final Future<void> Function() _toggleProxy;
  final Future<void> Function() _updateSubscriptions;
  final void Function(String message)? _log;

  bool _updateInFlight = false;

  /// Whether a subscription update is currently running —
  /// exposed for tests and for the wiring's own logging.
  bool get updateInFlight => _updateInFlight;

  Future<void> handle(String action) async {
    if (!_isEnabled()) {
      _log?.call('ignored (broadcast control is off): $action');
      return;
    }
    switch (action) {
      case BroadcastControlActions.proxyStart:
        _log?.call('PROXY_START');
        await _startProxy();
      case BroadcastControlActions.proxyStop:
        _log?.call('PROXY_STOP');
        await _stopProxy();
      case BroadcastControlActions.proxyToggle:
        _log?.call('PROXY_TOGGLE');
        await _toggleProxy();
      case BroadcastControlActions.subscriptionUpdate:
        if (_updateInFlight) {
          _log?.call(
            'SUBSCRIPTION_UPDATE coalesced: an update is already running',
          );
          return;
        }
        _updateInFlight = true;
        _log?.call('SUBSCRIPTION_UPDATE');
        try {
          await _updateSubscriptions();
        } finally {
          _updateInFlight = false;
        }
      default:
        _log?.call('ignored (unknown action): $action');
    }
  }
}
