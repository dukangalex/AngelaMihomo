[Setup]
AppId={{APP_ID}}
AppVersion={{APP_VERSION}}
AppName={{DISPLAY_NAME}}
AppPublisher={{PUBLISHER_NAME}}
AppPublisherURL={{PUBLISHER_URL}}
AppSupportURL={{PUBLISHER_URL}}
AppUpdatesURL={{PUBLISHER_URL}}
DefaultDirName={{INSTALL_DIR_NAME}}
; Never silently inherit a previous install location (older builds lived
; under a Bettbox folder): always show the destination page pre-filled
; with the AngelaMihomo default so the user chooses the path.
UsePreviousAppDir=no
DisableDirPage=no
DisableProgramGroupPage=yes
OutputDir=.
OutputBaseFilename={{OUTPUT_BASE_FILENAME}}
Compression=lzma
SolidCompression=yes
SetupIconFile={{SETUP_ICON_FILE}}
UninstallDisplayIcon={app}\{{EXECUTABLE_NAME}}
WizardStyle=modern
PrivilegesRequired={{PRIVILEGES_REQUIRED}}
ArchitecturesAllowed={{ARCH}}
ArchitecturesInstallIn64BitMode={{ARCH}}
CloseApplications=yes
CloseApplicationsFilter={{EXECUTABLE_NAME}},{{CORE_EXECUTABLE_NAME}},{{HELPER_EXECUTABLE_NAME}}
SetupLogging=yes

[Code]
var
  ShouldCleanUserData: Boolean;
  PreviousAppDir: String;

function IsProcessRunning(ProcessName: String): Boolean;
var
  ResultCode: Integer;
  BaseName: String;
begin
  { Do not probe with tasklist's table output: its image-name column is
    truncated, so the find-based check never matched the 30-character
    helper executable name and the running helper service was silently
    left alive, locking its file during upgrades. PowerShell matches the
    full process name regardless of length or console width. }
  BaseName := ProcessName;
  if Lowercase(Copy(BaseName, Length(BaseName) - 3, 4)) = '.exe' then
    BaseName := Copy(BaseName, 1, Length(BaseName) - 4);
  Exec('powershell.exe',
    '-NoProfile -NonInteractive -Command "if (Get-Process -Name ''' + BaseName + ''' -ErrorAction SilentlyContinue) { exit 0 } else { exit 1 }"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Result := (ResultCode = 0);
end;

procedure ForceKillProcesses(IsUninstall: Boolean);
var
  ResultCode: Integer;
  WaitCount: Integer;
  HelperPath: String;
begin
  { The main app and core go first: while the app is alive it manages
    the helper service's lifecycle and can relaunch it, which would
    silently undo the service stop below and leave the helper
    executable locked again by the time files are copied (the upgrade
    then fails replacing it with DeleteFile error 5). }
  { Try to elegantly exit the main app using --exit parameter }
  if FileExists(ExpandConstant('{app}\{{EXECUTABLE_NAME}}')) and IsProcessRunning('{{EXECUTABLE_NAME}}') then
  begin
    if IsUninstall then
      UninstallProgressForm.StatusLabel.Caption := CustomMessage('ShuttingDownRunningApp')
    else
      WizardForm.StatusLabel.Caption := CustomMessage('ShuttingDownRunningApp');
    Exec(ExpandConstant('{app}\{{EXECUTABLE_NAME}}'), '--exit', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

    { Wait up to 4 seconds for the main app and core to exit }
    WaitCount := 0;
    while (WaitCount < 8) and (IsProcessRunning('{{EXECUTABLE_NAME}}') or IsProcessRunning('{{CORE_EXECUTABLE_NAME}}')) do
    begin
      Sleep(500);
      WaitCount := WaitCount + 1;
    end;
  end;

  { Fallback: force-kill if still running }
  if IsProcessRunning('{{EXECUTABLE_NAME}}') then
    Exec('taskkill', '/f /im {{EXECUTABLE_NAME}}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  if IsProcessRunning('{{CORE_EXECUTABLE_NAME}}') then
    Exec('taskkill', '/f /im {{CORE_EXECUTABLE_NAME}}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  WaitCount := 0;
  while (WaitCount < 4) and (IsProcessRunning('{{EXECUTABLE_NAME}}') or IsProcessRunning('{{CORE_EXECUTABLE_NAME}}')) do
  begin
    Sleep(500);
    WaitCount := WaitCount + 1;
  end;

  { Now stop the helper service and wait until its process is really
    gone so its file is unlocked before Inno Setup starts copying.
    sc stop only initiates the stop, so poll for up to 10 seconds;
    force-kill as a fallback and poll again for up to 5 seconds. }
  if IsProcessRunning('{{HELPER_EXECUTABLE_NAME}}') then
  begin
    Exec('sc', 'stop {{HELPER_SERVICE_NAME}}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

    WaitCount := 0;
    while (WaitCount < 20) and IsProcessRunning('{{HELPER_EXECUTABLE_NAME}}') do
    begin
      Sleep(500);
      WaitCount := WaitCount + 1;
    end;

    if IsProcessRunning('{{HELPER_EXECUTABLE_NAME}}') then
    begin
      Exec('taskkill', '/f /im {{HELPER_EXECUTABLE_NAME}}', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

      WaitCount := 0;
      while (WaitCount < 10) and IsProcessRunning('{{HELPER_EXECUTABLE_NAME}}') do
      begin
        Sleep(500);
        WaitCount := WaitCount + 1;
      end;
    end;
  end;

  { Last resort: a running executable can still be renamed, which
    frees its original path for the file copy even while the old
    process finishes exiting. The post-install step restarts the
    service from the new binary and removes the renamed copy; on
    uninstall the renamed copy is removed in the post-uninstall
    step. }
  HelperPath := ExpandConstant('{app}\{{HELPER_EXECUTABLE_NAME}}');
  if IsProcessRunning('{{HELPER_EXECUTABLE_NAME}}') and FileExists(HelperPath) then
  begin
    DeleteFile(HelperPath + '.bak-old');
    RenameFile(HelperPath, HelperPath + '.bak-old');
  end;
end;

procedure CleanWintunDevices;
var
  ResultCode: Integer;
  PowerShellScript: String;
  TempScriptPath: String;
begin
  PowerShellScript := 
    '$ErrorActionPreference = ''SilentlyContinue'';' + #13#10 +
    'Write-Host "Cleaning legacy tunnel network adapters...";' + #13#10 +
    '$adapters = Get-NetAdapter | Where-Object {' + #13#10 +
    '$_.InterfaceDescription -like "*AngelaMihomo*" -or' + #13#10 +
    '  $_.Name -like "*AngelaMihomo*" -or' + #13#10 +
    '$_.InterfaceDescription -like "*Bettbox*" -or' + #13#10 +
    '  $_.Name -like "*Bettbox*"' + #13#10 +
    '};' + #13#10 +
    'if ($adapters) {' + #13#10 +
    '  foreach ($adapter in $adapters) {' + #13#10 +
    '    Write-Host "Removing adapter: $($adapter.Name) - $($adapter.InterfaceDescription)";' + #13#10 +
    '    try {' + #13#10 +
    '      $adapter | Disable-NetAdapter -Confirm:$false -ErrorAction Stop;' + #13#10 +
    '      Start-Sleep -Milliseconds 500;' + #13#10 +
    '      $adapter | Remove-NetAdapter -Confirm:$false -ErrorAction Stop;' + #13#10 +
    '      Write-Host "Successfully removed: $($adapter.Name)";' + #13#10 +
    '    } catch {' + #13#10 +
    '      Write-Host "Failed to remove $($adapter.Name): $_";' + #13#10 +
    '    }' + #13#10 +
    '  }' + #13#10 +
    '} else {' + #13#10 +
    '  Write-Host "No old adapters found.";' + #13#10 +
    '}' + #13#10 +
    'Write-Host "Cleanup completed.";';
  
  TempScriptPath := ExpandConstant('{tmp}\clean_wintun.ps1');
  SaveStringToFile(TempScriptPath, PowerShellScript, False);

  Exec('powershell.exe', 
    '-NoProfile -ExecutionPolicy Bypass -File "' + TempScriptPath + '"', 
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  
  DeleteFile(TempScriptPath);
end;

function GenerateAuthKey: String;
var
  i: Integer;
  HexChars: String;
begin
  HexChars := '0123456789abcdef';
  Result := '';
  for i := 1 to 64 do
  begin
    Result := Result + Copy(HexChars, Random(16) + 1, 1);
  end;
end;

{ AM-01/T277: the Environment value written by RegisterHelperService
  carries HELPER_AUTH_KEY, and the service registry key's default ACL
  lets every local user read it. This procedure tightens the key ACL to
  SYSTEM + Administrators (full control) plus the interactive user
  (read only, which is all the unelevated app needs to sync the key).
  It mirrors the app-side hardening in lib/common/system.dart.
  Best effort: a failure here must never fail the installation. }
procedure HardenHelperServiceKeyAcl(ServiceName: String);
var
  ResultCode: Integer;
  PowerShellScript: String;
  TempScriptPath: String;
begin
  PowerShellScript :=
    '$ErrorActionPreference = ''Stop'';' + #13#10 +
    '$keyPath = ''HKLM:\SYSTEM\CurrentControlSet\Services\' + ServiceName + ''';' + #13#10 +
    '$acl = Get-Acl -Path $keyPath;' + #13#10 +
    '$acl.SetAccessRuleProtection($true, $false);' + #13#10 +
    'foreach ($rule in @($acl.Access)) { [void]$acl.RemoveAccessRule($rule); }' + #13#10 +
    '$inherit = [System.Security.AccessControl.InheritanceFlags]::ContainerInherit;' + #13#10 +
    '$prop = [System.Security.AccessControl.PropagationFlags]::None;' + #13#10 +
    '$allow = [System.Security.AccessControl.AccessControlType]::Allow;' + #13#10 +
    '$full = [System.Security.AccessControl.RegistryRights]::FullControl;' + #13#10 +
    '$read = [System.Security.AccessControl.RegistryRights]::ReadKey;' + #13#10 +
    '$systemSid = New-Object System.Security.Principal.SecurityIdentifier(''S-1-5-18'');' + #13#10 +
    '$adminsSid = New-Object System.Security.Principal.SecurityIdentifier(''S-1-5-32-544'');' + #13#10 +
    '$acl.AddAccessRule((New-Object System.Security.AccessControl.RegistryAccessRule($systemSid, $full, $inherit, $prop, $allow)));' + #13#10 +
    '$acl.AddAccessRule((New-Object System.Security.AccessControl.RegistryAccessRule($adminsSid, $full, $inherit, $prop, $allow)));' + #13#10 +
    'try {' + #13#10 +
    '  $userName = (Get-CimInstance Win32_ComputerSystem).UserName;' + #13#10 +
    '  if ($userName) {' + #13#10 +
    '    $userSid = (New-Object System.Security.Principal.NTAccount($userName)).Translate([System.Security.Principal.SecurityIdentifier]);' + #13#10 +
    '    $acl.AddAccessRule((New-Object System.Security.AccessControl.RegistryAccessRule($userSid, $read, $inherit, $prop, $allow)));' + #13#10 +
    '  }' + #13#10 +
    '} catch { }' + #13#10 +
    'Set-Acl -Path $keyPath -AclObject $acl;';

  TempScriptPath := ExpandConstant('{tmp}\harden_helper_key_acl.ps1');
  SaveStringToFile(TempScriptPath, PowerShellScript, False);

  Exec('powershell.exe',
    '-NoProfile -ExecutionPolicy Bypass -File "' + TempScriptPath + '"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  DeleteFile(TempScriptPath);
end;

procedure RegisterHelperService;
var
  ResultCode: Integer;
  HelperPath: String;
  ServiceName: String;
  PipeName: String;
  AuthKey: String;
  ExistingEnv: String;
  EnvData: String;
  P: Integer;
begin
  ServiceName := '{{HELPER_SERVICE_NAME}}';
  PipeName := '{{HELPER_PIPE_NAME}}';
  if (PipeName = '') or (Pos('{' + '{', PipeName) > 0) then
  begin
    if Pos('Dev', ServiceName) > 0 then
      PipeName := '\\.\pipe\AngelaMihomoDev.Helper'
    else
      PipeName := '\\.\pipe\AngelaMihomo.Helper';
  end;
  HelperPath := ExpandConstant('{app}\{{HELPER_EXECUTABLE_NAME}}');
  
  Exec('sc', 'stop ' + ServiceName, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec('sc', 'config ' + ServiceName + ' binPath= "' + HelperPath + '" start= auto', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  if ResultCode <> 0 then
  begin
    Exec('sc', 'create ' + ServiceName + ' binPath= "' + HelperPath + '" start= auto', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;

  AuthKey := '';
  if RegQueryMultiStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Services\' + ServiceName, 'Environment', ExistingEnv) then
  begin
    P := Pos('HELPER_AUTH_KEY=', ExistingEnv);
    if P > 0 then
    begin
      AuthKey := Copy(ExistingEnv, P + Length('HELPER_AUTH_KEY='), 64);
    end;
  end;

  if Length(AuthKey) <> 64 then
  begin
    AuthKey := GenerateAuthKey;
  end;

  EnvData := 'HELPER_AUTH_KEY=' + AuthKey + #0 +
             'HELPER_SERVICE_NAME=' + ServiceName + #0 +
             'HELPER_PIPE_NAME=' + PipeName;

  RegWriteMultiStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Services\' + ServiceName, 'Environment', EnvData);

  { AM-01/T277: the value just written carries the HMAC key; tighten the
    service key ACL before the service starts. }
  HardenHelperServiceKeyAcl(ServiceName);

  { T712-5: restart the helper if it crashes (after 5s, then 15s,
    then 60s; the failure count resets after a day). failureflag 1
    extends recovery to non-zero exits; a normal stop exits 0 and
    never triggers it. Best effort: a failure here must never fail
    the installation. }
  Exec('sc', 'failure ' + ServiceName + ' reset= 86400 actions= restart/5000/restart/15000/restart/60000', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec('sc', 'failureflag ' + ServiceName + ' 1', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  Exec('sc', 'start ' + ServiceName, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure UnregisterHelperService;
var
  ResultCode: Integer;
  ServiceName: String;
begin
  ServiceName := '{{HELPER_SERVICE_NAME}}';
  
  Exec('sc', 'stop ' + ServiceName, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec('sc', 'delete ' + ServiceName, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

{ fix6 item 7: an auto-launch task registered by an older install
  keeps pointing at the removed directory forever; the app cannot
  always heal it unelevated (the task runs at HighestAvailable)
  and a startup UAC prompt is not acceptable. The installer is
  already elevated, so repair an existing task here: rewrite only
  Command/WorkingDirectory to this install, preserving principal,
  trigger and run level. No task = auto-launch off = create
  nothing. Best effort: never fail the installation. }
procedure RepairAutoLaunchTask;
var
  ResultCode: Integer;
  PowerShellScript: String;
  TempScriptPath: String;
begin
  PowerShellScript :=
    '$ErrorActionPreference = ''Stop'';' + #13#10 +
    '$taskName = ''{{TASK_NAME}}'';' + #13#10 +
    '$exe = ''' + ExpandConstant('{app}\{{EXECUTABLE_NAME}}') + ''';' + #13#10 +
    '$dir = ''' + ExpandConstant('{app}') + ''';' + #13#10 +
    'schtasks /Query /TN $taskName 2>$null | Out-Null;' + #13#10 +
    'if ($LASTEXITCODE -ne 0) { exit 0 }' + #13#10 +
    '$xmlText = schtasks /Query /TN $taskName /XML;' + #13#10 +
    'if ($LASTEXITCODE -ne 0) { exit 0 }' + #13#10 +
    '$doc = [xml]($xmlText -join "`n");' + #13#10 +
    '$ns = New-Object System.Xml.XmlNamespaceManager($doc.NameTable);' + #13#10 +
    '$ns.AddNamespace(''t'', ''http://schemas.microsoft.com/windows/2004/02/mit/task'');' + #13#10 +
    '$command = $doc.SelectSingleNode(''//t:Exec/t:Command'', $ns);' + #13#10 +
    'if (-not $command) { exit 0 }' + #13#10 +
    '$command.InnerText = $exe;' + #13#10 +
    '$workDir = $doc.SelectSingleNode(''//t:Exec/t:WorkingDirectory'', $ns);' + #13#10 +
    'if (-not $workDir) {' + #13#10 +
    '  $workDir = $doc.CreateElement(''WorkingDirectory'', $doc.DocumentElement.NamespaceURI);' + #13#10 +
    '  [void]$command.ParentNode.AppendChild($workDir);' + #13#10 +
    '}' + #13#10 +
    '$workDir.InnerText = $dir;' + #13#10 +
    '$tmp = Join-Path $env:TEMP ''angelamihomo-task-repair.xml'';' + #13#10 +
    '$doc.Save($tmp);' + #13#10 +
    'schtasks /Create /TN $taskName /XML $tmp /F | Out-Null;' + #13#10 +
    'Remove-Item $tmp -ErrorAction SilentlyContinue;';

  TempScriptPath := ExpandConstant('{tmp}\repair_autolaunch_task.ps1');
  SaveStringToFile(TempScriptPath, PowerShellScript, False);

  Exec('powershell.exe',
    '-NoProfile -ExecutionPolicy Bypass -File "' + TempScriptPath + '"',
    '', SW_HIDE, ewWaitUntilTerminated, ResultCode);

  DeleteFile(TempScriptPath);
end;

procedure UnregisterTaskScheduler;
var
  ResultCode: Integer;
  TaskNames: TArrayOfString;
  i: Integer;
begin
  TaskNames := ['{{TASK_NAME}}'];
  
  for i := 0 to GetArrayLength(TaskNames)-1 do
  begin
    Exec('schtasks', '/Delete /TN ' + TaskNames[i] + ' /F', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  end;
end;

procedure CleanRegistry;
var
  RegistryKeys: TArrayOfString;
  i: Integer;
begin
  SetArrayLength(RegistryKeys, 3);
  RegistryKeys[0] := 'Software\AngelaMihomo';
  RegistryKeys[1] := 'Software\com.appshub.bettbox';
  RegistryKeys[2] := 'Software\com.appshub\Bettbox';
  
  for i := 0 to GetArrayLength(RegistryKeys)-1 do
  begin
    RegDeleteKeyIncludingSubkeys(HKCU, RegistryKeys[i]);
  end;
end;

procedure CleanUserData;
var
  UserDataPaths: TArrayOfString;
  i: Integer;
  AppDataPath: String;
begin
  AppDataPath := ExpandConstant('{userappdata}');
  
  SetArrayLength(UserDataPaths, 3);
  UserDataPaths[0] := AppDataPath + '\AngelaMihomo';
  UserDataPaths[1] := AppDataPath + '\com.appshub.bettbox';
  UserDataPaths[2] := AppDataPath + '\com.appshub\Bettbox';
  
  for i := 0 to GetArrayLength(UserDataPaths)-1 do
  begin
    if DirExists(UserDataPaths[i]) then
    begin
      DelTree(UserDataPaths[i], True, True, True);
    end;
  end;
  
  if DirExists(AppDataPath + '\com.appshub') then
  begin
    RemoveDir(AppDataPath + '\com.appshub');
  end;
end;

procedure RemoveLegacyHelperService;
var
  ResultCode: Integer;
begin
  { Pre-rename builds registered a BettboxHelperService; drop that stale
    registration whenever it is still around. }
  Exec('sc', 'stop BettboxHelperService', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Exec('sc', 'delete BettboxHelperService', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure CleanPreviousInstallDir;
var
  CurrentDir: String;
begin
  if PreviousAppDir = '' then
    Exit;
  CurrentDir := ExpandConstant('{app}');
  if CompareText(RemoveBackslashUnlessRoot(PreviousAppDir), RemoveBackslashUnlessRoot(CurrentDir)) = 0 then
    Exit;
  { Only remove a directory that really holds a previous copy of this app:
    it must contain the main executable. }
  if not FileExists(PreviousAppDir + '\{{EXECUTABLE_NAME}}') then
    Exit;
  DelTree(PreviousAppDir, True, True, True);
  RemoveDir(PreviousAppDir);
end;

function InitializeSetup(): Boolean;
var
  PrevDir: String;
begin
  Result := True;
  PreviousAppDir := '';
  if RegQueryStringValue(HKEY_LOCAL_MACHINE, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{{APP_ID}}_is1', 'Inno Setup: App Path', PrevDir) then
    PreviousAppDir := PrevDir
  else if RegQueryStringValue(HKEY_CURRENT_USER, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\{{APP_ID}}_is1', 'Inno Setup: App Path', PrevDir) then
    PreviousAppDir := PrevDir;
end;

function InitializeUninstall(): Boolean;
var
  Response: Integer;
begin
  { A silent uninstall must never block on the data-removal prompt (in a
    non-interactive session the dialog can wait forever); keep user data
    in that case, exactly like answering No. }
  if UninstallSilent() then
  begin
    ShouldCleanUserData := False;
    Result := True;
    Exit;
  end;

  Response := MsgBox(CustomMessage('RemoveUserDataPrompt'), mbConfirmation, MB_YESNOCANCEL);
  
  if Response = IDCANCEL then
  begin
    Result := False;
  end
  else
  begin
    ShouldCleanUserData := (Response = IDYES);
    Result := True;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    { Let Inno Setup try CloseApplications first; force-kill any leftovers before files are copied. }
    ForceKillProcesses(False);
  end;

  if CurStep = ssPostInstall then
  begin
    RepairAutoLaunchTask;
    RegisterHelperService;
    RemoveLegacyHelperService;
    CleanPreviousInstallDir;
    { RegisterHelperService has restarted the service from the new
      binary, so the renamed copy of the old executable (see
      ForceKillProcesses) is no longer running and can be removed.
      Best effort: if it is somehow still locked, the next upgrade's
      ForceKillProcesses deletes it before renaming again. }
    DeleteFile(ExpandConstant('{app}\{{HELPER_EXECUTABLE_NAME}}.bak-old'));
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    ForceKillProcesses(True);
    CleanWintunDevices;
  end;
  
  if CurUninstallStep = usPostUninstall then
  begin
    UnregisterHelperService;
    DeleteFile(ExpandConstant('{app}\{{HELPER_EXECUTABLE_NAME}}.bak-old'));

    UnregisterTaskScheduler;
    
    if ShouldCleanUserData then
    begin
      CleanUserData;
      CleanRegistry;
    end;
  end;
end;

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
{% if LOCALES %}
{% for locale in LOCALES %}
{% if locale.lang == 'zh' %}
Name: "chineseSimplified"; MessagesFile: {% if locale.file %}{{ locale.file }}{% else %}"compiler:Languages\\ChineseSimplified.isl"{% endif %}
{% endif %}
{% endfor %}
{% endif %}

[CustomMessages]
english.ShuttingDownRunningApp=Shutting down running {{DISPLAY_NAME}}...
english.RemoveUserDataPrompt=Do you want to remove all user data?%n%nThis will remove:%n• Configuration files%n• Profiles and subscriptions%n• Settings and preferences%n• Registry entries%n%nThis action cannot be undone.
{% if LOCALES %}
{% for locale in LOCALES %}
{% if locale.lang == 'zh' %}
chineseSimplified.ShuttingDownRunningApp=正在关闭运行中的 {{DISPLAY_NAME}}...
chineseSimplified.RemoveUserDataPrompt=是否要删除所有用户数据？%n%n这将删除：%n• 配置文件%n• 代理配置与订阅%n• 设置和偏好%n• 注册表记录%n%n此操作无法撤销。
{% endif %}
{% endfor %}
{% endif %}

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: {% if CREATE_DESKTOP_ICON != true %}unchecked{% else %}checkedonce{% endif %}
[Files]
Source: "{{SOURCE_DIR}}\\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; NOTE: Don't use "Flags: ignoreversion" on any shared system files

[Icons]
Name: "{autoprograms}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"
Name: "{autodesktop}\\{{DISPLAY_NAME}}"; Filename: "{app}\\{{EXECUTABLE_NAME}}"; Tasks: desktopicon
[Run]
Filename: "{app}\\{{EXECUTABLE_NAME}}"; Description: "{cm:LaunchProgram,{{DISPLAY_NAME}}}"; Flags: {% if PRIVILEGES_REQUIRED == 'admin' %}runascurrentuser{% endif %} nowait postinstall skipifsilent