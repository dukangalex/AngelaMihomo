import 'dart:io';

import 'package:launch_at_startup/src/app_auto_launcher.dart';

/// The autostart directory per the XDG base-directory spec:
/// `$XDG_CONFIG_HOME/autostart`, falling back to
/// `~/.config/autostart`. A relative XDG_CONFIG_HOME is
/// invalid per spec and ignored. Null when neither variable
/// gives a usable home.
String? linuxAutostartDir(Map<String, String> environment) {
  final xdg = environment['XDG_CONFIG_HOME'];
  if (xdg != null && xdg.startsWith('/')) return '$xdg/autostart';
  final home = environment['HOME'];
  if (home != null && home.isNotEmpty) return '$home/.config/autostart';
  return null;
}

/// Quote one argument for a desktop entry `Exec=` line
/// (Desktop Entry Specification): arguments containing
/// reserved characters are double-quoted with `"`, `` ` ``,
/// `$` and `\` backslash-escaped, and a literal `%` is
/// written `%%` so it is not read as a field code. An
/// unquoted path with spaces would launch the wrong program
/// (or nothing) at login.
String desktopExecQuote(String arg) {
  final escapedPercent = arg.replaceAll('%', '%%');
  final needsQuote = arg.split('').any(
    (char) => ' \t\n"\'\\\\><~|&;\$*?#()`'.contains(char),
  );
  if (!needsQuote) return escapedPercent;
  final escaped = escapedPercent
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll(r'$', r'\$')
      .replaceAll('`', r'\`');
  return '"$escaped"';
}

String linuxDesktopFileContents({
  required String appName,
  required String appPath,
  List<String> args = const [],
}) {
  final exec = [appPath, ...args].map(desktopExecQuote).join(' ');
  return '''
[Desktop Entry]
Type=Application
Name=$appName
Comment=$appName startup script
Exec=$exec
StartupNotify=false
Terminal=false
Hidden=false
X-GNOME-Autostart-enabled=true
''';
}

/// The program an existing desktop file would launch: the
/// first `Exec=` argument, unquoted and with `%%` collapsed.
/// Null when the file carries no usable Exec line.
String? desktopExecProgram(String contents) {
  for (final line in contents.split('\n')) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('Exec=')) continue;
    final value = trimmed.substring('Exec='.length).trim();
    if (value.isEmpty) return null;
    if (!value.startsWith('"')) {
      return value.split(RegExp(r'\s+')).first.replaceAll('%%', '%');
    }
    final buffer = StringBuffer();
    var i = 1;
    while (i < value.length) {
      final char = value[i];
      if (char == r'\' && i + 1 < value.length) {
        buffer.write(value[i + 1]);
        i += 2;
        continue;
      }
      if (char == '"') break;
      buffer.write(char);
      i++;
    }
    final program = buffer.toString().replaceAll('%%', '%');
    return program.isEmpty ? null : program;
  }
  return null;
}

class AppAutoLauncherImplLinux extends AppAutoLauncher {
  AppAutoLauncherImplLinux({
    required super.appName,
    required super.appPath,
    super.args,
  });

  File? get _desktopFile {
    final dir = linuxAutostartDir(Platform.environment);
    if (dir == null) return null;
    return File('$dir/$appName.desktop');
  }

  @override
  Future<bool> isEnabled() async {
    return _desktopFile?.existsSync() ?? false;
  }

  /// A desktop file left by an older install location still
  /// exists, so existence alone calls it healthy while login
  /// launches a stale (or missing) binary. Current means the
  /// Exec program is this executable and it is still there.
  @override
  Future<bool> isCurrent() async {
    final file = _desktopFile;
    if (file == null || !file.existsSync()) return false;
    try {
      final program = desktopExecProgram(file.readAsStringSync());
      return program == appPath && File(appPath).existsSync();
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<bool> enable() async {
    final file = _desktopFile;
    if (file == null) return false;
    try {
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      file.writeAsStringSync(
        linuxDesktopFileContents(
          appName: appName,
          appPath: appPath,
          args: args,
        ),
        flush: true,
      );
      return await isCurrent();
    } on FileSystemException {
      return false;
    }
  }

  @override
  Future<bool> disable() async {
    final file = _desktopFile;
    if (file == null) return false;
    try {
      if (file.existsSync()) {
        file.deleteSync();
      }
      return !file.existsSync();
    } on FileSystemException {
      return false;
    }
  }
}
