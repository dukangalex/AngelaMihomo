import 'package:angelamihomo/enum/enum.dart';
import 'package:angelamihomo/models/models.dart';
import 'package:angelamihomo/state.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'event_log.dart';

class CommonPrint {
  static CommonPrint? _instance;

  CommonPrint._internal();

  factory CommonPrint() {
    _instance ??= CommonPrint._internal();
    return _instance!;
  }

  void log(String? text) => _dispatch(text, LogLevel.info);

  void debug(String? text) => _dispatch(text, LogLevel.debug);

  void warn(String? text) => _dispatch(text, LogLevel.warning);

  void error(String? text) => _dispatch(text, LogLevel.error);

  void _dispatch(String? text, LogLevel level) {
    final safeText = redactSensitiveText(text ?? '');
    debugPrint('[APP] $safeText');
    if (!globalState.isInit) {
      // Blank-screen evidence must not wait for the app
      // controller: a [ui-error] raised during startup (the
      // guard now installs in main, before runApp) bypasses
      // the isInit gate straight to the on-disk event log,
      // redacted like every other line that reaches disk.
      if (safeText.startsWith('[ui-error]')) {
        appEventLog.record('ui-error', safeText);
      }
      return;
    }
    globalState.appController.addLog(Log.app(safeText, level: level));
  }
}

final commonPrint = CommonPrint();
