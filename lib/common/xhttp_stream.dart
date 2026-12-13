import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

/// How stream-mode XHTTP nodes are handled on import /
/// local conversion: ask each time (default), always fix
/// to packet-up, or always keep. Persisted; editable in
/// the converter hub.
enum XhttpStreamPolicy { ask, fix, keep }

const _policyKey = 'xhttpStreamPolicy.v1';

Future<XhttpStreamPolicy> xhttpStreamPolicy() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return switch (prefs.getString(_policyKey)) {
      'fix' => XhttpStreamPolicy.fix,
      'keep' => XhttpStreamPolicy.keep,
      _ => XhttpStreamPolicy.ask,
    };
  } catch (_) {
    return XhttpStreamPolicy.ask;
  }
}

Future<void> setXhttpStreamPolicy(XhttpStreamPolicy policy) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_policyKey, policy.name);
}

bool isXhttpStreamProxy(Map<dynamic, dynamic> proxy) {
  final network = proxy['network']?.toString().toLowerCase();
  if (network != 'xhttp' && network != 'splithttp') return false;
  final opts = proxy['xhttp-opts'];
  final mode = opts is Map ? opts['mode']?.toString().toLowerCase() : null;
  return mode == 'stream-up' || mode == 'stream-one';
}

/// Asks whether [count] stream-mode nodes should become
/// packet-up. Returns true to fix, false to keep; a
/// remembered choice is persisted as the new default.
/// Dismissing keeps the nodes unchanged.
Future<bool> askXhttpStreamFix(BuildContext context, int count) async {
  var remember = true;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(appLocalizations.xhttpStreamDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count · ${appLocalizations.xhttpStreamDialogBody}'),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: remember,
              onChanged: (v) => setState(() => remember = v ?? true),
              title: Text(appLocalizations.xhttpStreamRemember),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(appLocalizations.xhttpStreamKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(appLocalizations.xhttpStreamFix),
          ),
        ],
      ),
    ),
  );
  final fix = result ?? false;
  if (result != null && remember) {
    await setXhttpStreamPolicy(
      fix ? XhttpStreamPolicy.fix : XhttpStreamPolicy.keep,
    );
  }
  return fix;
}

/// Resolves the effective decision for [count] stream
/// nodes: remembered policy wins; ask shows the dialog
/// when a context is available, otherwise keeps.
Future<bool> resolveXhttpStreamFix(
  BuildContext? context,
  int count,
) async {
  if (count <= 0) return false;
  return switch (await xhttpStreamPolicy()) {
    XhttpStreamPolicy.fix => true,
    XhttpStreamPolicy.keep => false,
    XhttpStreamPolicy.ask =>
      context == null || !context.mounted
          ? false
          : askXhttpStreamFix(context, count),
  };
}
