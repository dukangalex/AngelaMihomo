import 'dart:async';

import 'package:angelamihomo/common/print.dart';
import 'package:angelamihomo/common/proxy.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/providers/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxyManager extends ConsumerStatefulWidget {
  final Widget child;

  const ProxyManager({super.key, required this.child});

  @override
  ConsumerState createState() => _ProxyManagerState();
}

class _ProxyManagerState extends ConsumerState<ProxyManager> {
  // Serialized: a start and a stop racing each other could land
  // in the wrong order and leave the OS proxy pointing at a
  // dead port (or cleared while the core runs).
  Future<void> _tail = Future.value();

  void _updateProxy(ProxyState proxyState) {
    _tail = _tail.then((_) => _applyProxy(proxyState));
    unawaited(_tail);
  }

  Future<void> _applyProxy(ProxyState proxyState) async {
    final isStart = proxyState.isStart;
    final systemProxy = proxyState.systemProxy;
    final port = proxyState.port;
    final wantOn = isStart && systemProxy;
    try {
      final ok = wantOn
          ? await proxy?.startProxy(port, proxyState.bypassDomain)
          : await proxy?.stopProxy();
      if (ok == true) {
        commonPrint.log(
          'System proxy ${wantOn ? 'set to 127.0.0.1:$port' : 'cleared'}',
        );
      } else if (proxy != null) {
        commonPrint.warn(
          'System proxy ${wantOn ? 'set' : 'clear'} failed: '
          'the OS reported no success',
        );
      }
    } catch (e) {
      commonPrint.warn(
        'System proxy ${wantOn ? 'set' : 'clear'} failed: $e',
      );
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
