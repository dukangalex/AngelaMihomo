/// Pure builders for the Windows Task Scheduler auto-launch integration.
///
/// The schtasks command lines are handed to ShellExecuteW as a single
/// parameter string, so every value that may contain spaces (the display
/// name "Angela Mihomo" does) must be quoted here: an unquoted task name
/// makes schtasks treat only the first word as the task name and reject
/// the rest, so the task is never created. These builders are free of
/// platform imports so they can be unit-tested on any host.
library;

/// Quotes [value] for a Windows command-line parameter string when it
/// contains characters that would otherwise split it into several
/// arguments. Embedded double quotes are backslash-escaped following the
/// standard C runtime convention.
String quoteSchtasksArgument(String value) {
  if (value.isEmpty) return '""';
  if (!value.contains(' ') && !value.contains('\t') && !value.contains('"')) {
    return value;
  }
  return '"${value.replaceAll('"', '\\"')}"';
}

/// Builds the `schtasks` parameter string that creates (or overwrites)
/// the auto-launch task [taskName] from the task XML at [taskXmlPath].
String buildRegisterTaskCommandLine({
  required String taskName,
  required String taskXmlPath,
}) {
  return [
    '/Create',
    '/TN',
    quoteSchtasksArgument(taskName),
    '/XML',
    quoteSchtasksArgument(taskXmlPath),
    '/F',
  ].join(' ');
}

/// Builds the `schtasks` parameter string that deletes the auto-launch
/// task [taskName].
String buildDeleteTaskCommandLine({required String taskName}) {
  return ['/Delete', '/TN', quoteSchtasksArgument(taskName), '/F'].join(' ');
}

/// Whether an exported Task Scheduler XML still matches the current
/// auto-launch definition: highest run level, the current executable
/// path, and the working directory. Tasks registered by older builds
/// keep their original definition forever, so existence alone does not
/// mean auto-launch works the way the current build intends; callers
/// re-register when this returns false.
bool autoLaunchTaskDefinitionIsCurrent(
  String exportedXml, {
  required String executablePath,
  required String workingDirectory,
}) {
  final xml = exportedXml.toLowerCase();
  bool containsElement(String tag, String value) {
    final raw = value.toLowerCase();
    if (xml.contains('<$tag>$raw</$tag>')) return true;
    // Exported XML entity-escapes the value (not the tags);
    // accept the escaped form too. Escaping the whole needle
    // mangled the tags and made every &-path read as stale.
    final escaped = raw
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;');
    return xml.contains('<$tag>$escaped</$tag>');
  }

  return xml.contains('<runlevel>highestavailable</runlevel>') &&
      containsElement('command', executablePath) &&
      containsElement('workingdirectory', workingDirectory);
}

/// Builds the Task Scheduler XML for the logon auto-launch task.
///
/// The `<Command>` element holds the executable path itself, not a
/// command line, so it must not be wrapped in quotes: Task Scheduler
/// does not parse it, and a quoted path may fail to resolve at runtime.
String buildAutoLaunchTaskXml({
  required String taskName,
  required String executablePath,
  required String workingDirectory,
}) {
  // Second-pass audit: paths/names containing XML metacharacters
  // (& in a user profile directory is the realistic case) made
  // schtasks reject the whole definition as malformed XML.
  String escape(String value) => value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
  return '''
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.3" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo>
    <Description>开机自动启动代理服务</Description>
    <URI>\\${escape(taskName)}</URI>
  </RegistrationInfo>
  <Principals>
    <Principal id="Author">
      <LogonType>InteractiveToken</LogonType>
      <RunLevel>HighestAvailable</RunLevel>
    </Principal>
  </Principals>
  <Triggers>
    <LogonTrigger>
      <Enabled>true</Enabled>
    </LogonTrigger>
  </Triggers>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>false</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings>
      <StopOnIdleEnd>false</StopOnIdleEnd>
      <RestartOnIdle>false</RestartOnIdle>
    </IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
    <ExecutionTimeLimit>PT0S</ExecutionTimeLimit>
    <Priority>6</Priority>
  </Settings>
  <Actions Context="Author">
    <Exec>
      <Command>${escape(executablePath)}</Command>
      <WorkingDirectory>${escape(workingDirectory)}</WorkingDirectory>
    </Exec>
  </Actions>
</Task>''';
}

/// Whether `sc qc <service>` output still points the helper
/// service at [expectedHelperPath].
///
/// After an install-location move the registered service can keep
/// pointing at the removed old directory while the old helper
/// process is still running from memory, so a ping alone reports
/// "healthy" and registration is skipped — then the next reboot
/// (or helper stop) leaves no helper at all, and core recovery
/// falls back to an unelevated core that cannot create the TUN.
/// A mismatched binary path must therefore read as unhealthy so
/// the service is re-registered against the current install.
///
/// When the output carries no recognisable BINARY_PATH_NAME line
/// this returns true: an unparseable query must not trigger a
/// re-registration (and UAC prompt) on every start.
bool helperServiceBinaryPathIsCurrent(
  String scQcOutput, {
  required String expectedHelperPath,
}) {
  String normalize(String value) {
    var v = value.trim().toLowerCase();
    // BINARY_PATH_NAME may carry trailing arguments after the
    // executable; compare the executable part only, or a service
    // registered with arguments would read as stale forever and
    // re-register (UAC) on every start.
    if (v.startsWith('"')) {
      final end = v.indexOf('"', 1);
      if (end > 0) v = v.substring(1, end);
    } else {
      final exeEnd = v.indexOf('.exe');
      if (exeEnd > 0) v = v.substring(0, exeEnd + 4);
    }
    return v.replaceAll('"', '').trim();
  }

  final expected = normalize(expectedHelperPath);
  for (final line in scQcOutput.split('\n')) {
    final separator = line.indexOf(':');
    if (separator == -1) continue;
    final label = line.substring(0, separator).trim().toUpperCase();
    if (label != 'BINARY_PATH_NAME') continue;
    return normalize(line.substring(separator + 1)) == expected;
  }
  return true;
}
