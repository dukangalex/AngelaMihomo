class AppAutoLauncher {
  AppAutoLauncher({
    required this.appName,
    required this.appPath,
    this.args = const [],
  });

  final String appName;
  final String appPath;
  final List<String> args;

  Future<bool> isEnabled() {
    throw UnimplementedError();
  }

  /// Whether the registered definition still points at this
  /// executable. Platforms whose registration cannot drift
  /// (or is checked elsewhere) report enabled as current.
  Future<bool> isCurrent() => isEnabled();

  Future<bool> enable() {
    throw UnimplementedError();
  }

  Future<bool> disable() {
    throw UnimplementedError();
  }
}
