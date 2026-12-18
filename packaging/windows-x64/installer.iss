#ifndef PayloadDir
  #error PayloadDir must point at a verified portable package
#endif
#ifndef OutputDir
  #error OutputDir must be provided by build-windows-installer.ps1
#endif
#ifndef AppVersion
  #error AppVersion must be provided by build-windows-installer.ps1
#endif
#ifndef SetupIconPath
  #error SetupIconPath must point at the TerrieFlow setup icon
#endif
; x64 (default), x86 (the 32-bit flavour for 32-bit Windows, installed in 32-bit mode) or arm64
; (Windows on ARM, installed in 64-bit mode like x64).
#ifndef Arch
  #define Arch "x64"
#endif
#if Arch != "x64" && Arch != "x86" && Arch != "arm64"
  #error Arch must be x64, x86 or arm64
#endif

#ifdef InternalTest
  #if Arch != "x64"
    #error InternalTest is only supported for the Windows x64 control build
  #endif
  #define AppName "TerrieFlow Client (Test)"
#else
  #define AppName "TerrieFlow Client"
#endif
#define AppPublisher "TerrieFlow"
#define AppExeName "TerrieFlow.exe"

[Setup]
AppId={{D95AB954-248C-44C9-9E3A-952398802A2D}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
; Service mode (default): Program Files + the TerrieFlow service. "Без службы": per-user.
DefaultDirName={autopf}\TerrieFlow
DefaultGroupName=TerrieFlow Client
UsePreviousAppDir=no
DisableProgramGroupPage=yes
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=commandline dialog
; Always ask: an existing per-user 1.0.x install must not silently pin the choice to "Без службы".
; "Без службы" over a service install removes the service install first (PrepareToInstall).
UsePreviousPrivileges=no
UsedUserAreasWarning=no
; The language follows the Windows UI language, never a dialog or an earlier install: Russian UI
; gets Russian, any other English (the first entry in [Languages] is the fallback).
ShowLanguageDialog=no
LanguageDetectionMethod=uilanguage
UsePreviousLanguage=no
#if Arch == "x64"
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
#ifdef InternalTest
OutputBaseFilename=TerrieFlow-Client-Setup-x64-Test
#else
OutputBaseFilename=TerrieFlow-Client-Setup-x64
#endif
#elif Arch == "arm64"
; Same AppId, folders and 64-bit uninstall entry as x64, so on Windows on ARM it replaces an
; (emulated) x64 install in place. ARM64 Windows only: an x64 or x86 PC refuses this installer.
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
OutputBaseFilename=TerrieFlow-Client-Setup-arm64
#else
; Same AppId as x64. Always 32-bit install mode: {commonpf} is Program Files (x86) on 64-bit
; Windows, Program Files on 32-bit Windows; the uninstall entry lives in the 32-bit view.
ArchitecturesAllowed=x86compatible
OutputBaseFilename=TerrieFlow-Client-Setup-x86
#endif
OutputDir={#OutputDir}
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
CloseApplicationsFilter=TerrieFlow.exe,MultiCore.exe,multicore-daemon.exe,multicore-updater.exe,multicore-core-host.exe,mihomo.exe,xray.exe
RestartApplications=no
UninstallDisplayIcon={app}\TerrieFlow-Symbol.ico
SetupIconFile={#SetupIconPath}
VersionInfoVersion={#AppVersion}
VersionInfoProductName={#AppName}
VersionInfoProductVersion={#AppVersion}

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"

[Messages]
russian.PrivilegesRequiredOverrideTitle=Как установить TerrieFlow
russian.PrivilegesRequiredOverrideInstruction=Выберите способ установки
russian.PrivilegesRequiredOverrideText1=Со службой TerrieFlow подключается мгновенно. Один запрос прав администратора сейчас и ни одного потом. Без службы установка не требует прав: системный прокси работает как раньше, а режим TUN будет запрашивать права при каждом подключении.
russian.PrivilegesRequiredOverrideText2=Со службой TerrieFlow подключается мгновенно. Один запрос прав администратора сейчас и ни одного потом. Без службы установка не требует прав: системный прокси работает как раньше, а режим TUN будет запрашивать права при каждом подключении.
russian.PrivilegesRequiredOverrideAllUsers=Со службой (рекомендуется)
russian.PrivilegesRequiredOverrideAllUsersRecommended=Со службой (рекомендуется)
russian.PrivilegesRequiredOverrideCurrentUser=Без службы
russian.PrivilegesRequiredOverrideCurrentUserRecommended=Без службы
english.PrivilegesRequiredOverrideTitle=How to install TerrieFlow
english.PrivilegesRequiredOverrideInstruction=Choose how to install
english.PrivilegesRequiredOverrideText1=With the service TerrieFlow connects instantly: one administrator prompt now and none later. Without the service no administrator rights are needed: the system proxy works as before, and TUN mode asks for rights on every connect.
english.PrivilegesRequiredOverrideText2=With the service TerrieFlow connects instantly: one administrator prompt now and none later. Without the service no administrator rights are needed: the system proxy works as before, and TUN mode asks for rights on every connect.
english.PrivilegesRequiredOverrideAllUsers=With service (recommended)
english.PrivilegesRequiredOverrideAllUsersRecommended=With service (recommended)
english.PrivilegesRequiredOverrideCurrentUser=No service
english.PrivilegesRequiredOverrideCurrentUserRecommended=No service

; Every text of this script, in both languages; [Code] reads them with CustomMessage.
[CustomMessages]
#ifdef InternalTest
russian.TestReplace=Тестовая сборка заменит установленный TerrieFlow {#AppVersion}. Подписки, авторизация и настройки сохранятся. Продолжайте только в изолированной Windows со снимком для отката. Заменить установленную копию?
english.TestReplace=This test build will replace the installed TerrieFlow {#AppVersion}. Subscriptions, sign-in and settings will be kept. Continue only in an isolated Windows environment with a rollback snapshot. Replace the installed copy?
russian.TestReplaceRejected=Замена установленной копии требует явного подтверждения в мастере. Установка остановлена.
english.TestReplaceRejected=Replacing the installed copy requires explicit confirmation in the wizard. Setup has stopped.
russian.TestConflict=Тестовый установщик обнаружил несовместимую или неопознанную установку либо службу. Используйте чистую Windows или обновляйте {#AppVersion} x64 в том же режиме установки и каталоге.
english.TestConflict=Setup found an incompatible or unrecognized installation or service. Use clean Windows or update {#AppVersion} x64 using the same installation mode and location.
#endif
russian.ShortcutsGroup=Ярлыки:
english.ShortcutsGroup=Icons:
russian.DesktopIconTask=Создать ярлык на рабочем столе
english.DesktopIconTask=Create a desktop shortcut
russian.AutostartGroup=Автозапуск:
english.AutostartGroup=Startup:
russian.AutostartTask=Запускать TerrieFlow вместе с Windows
english.AutostartTask=Start TerrieFlow with Windows
russian.DataGroup=Данные:
english.DataGroup=Data:
russian.CleanDataTask=Удалить старые подписки и настройки
english.CleanDataTask=Delete old subscriptions and settings
russian.LaunchApp=Запустить TerrieFlow
english.LaunchApp=Launch TerrieFlow
russian.ServiceDescription=TerrieFlow: ядра Mihomo и Xray для мгновенного подключения
english.ServiceDescription=TerrieFlow: Mihomo and Xray cores for instant connection
russian.ServiceRegisterFailed=Не удалось зарегистрировать службу TerrieFlow (код %1). Приложение будет работать без службы и запрашивать права для TUN. Перезагрузите компьютер и запустите установку снова.
english.ServiceRegisterFailed=Could not register the TerrieFlow service (code %1). The app will run without it and ask for rights for TUN. Restart the computer and run Setup again.
russian.ServiceInstallPresent=TerrieFlow уже установлен со службой. Чтобы установить его без службы, версию со службой нужно удалить (потребуются права администратора). Подписки и настройки сохранятся.%n%nУдалить TerrieFlow со службой и продолжить?
english.ServiceInstallPresent=TerrieFlow is installed with the service. To install it without the service, that version must be removed first (administrator rights needed). Subscriptions and settings are kept.%n%nRemove TerrieFlow with the service and continue?
russian.ServiceInstallKept=TerrieFlow уже установлен со службой. Запустите установку снова и выберите «Со службой» или сначала удалите TerrieFlow в «Параметры → Приложения».
english.ServiceInstallKept=TerrieFlow is installed with the service. Run Setup again and choose "With service", or first remove TerrieFlow in Settings → Apps.
russian.StillRunning=TerrieFlow ещё запущен. Закройте его (значок в трее → Выйти) и запустите установку снова.
english.StillRunning=TerrieFlow is still running. Close it (tray icon → Quit) and run Setup again.
russian.ServiceInstallRemoveFailed=Не удалось удалить TerrieFlow со службой. Удалите его в «Параметры → Приложения» и запустите установку снова.
english.ServiceInstallRemoveFailed=Could not remove TerrieFlow with the service. Remove it in Settings → Apps and run Setup again.
russian.X86RemoveFailedCode=Не удалось удалить 32-битный TerrieFlow (код %1). Удалите его в «Параметры → Приложения» и запустите установку снова.
english.X86RemoveFailedCode=Could not remove the 32-bit TerrieFlow (code %1). Remove it in Settings → Apps and run Setup again.
russian.X86RemoveFailed=Не удалось удалить 32-битный TerrieFlow. Удалите его в «Параметры → Приложения» и запустите установку снова.
english.X86RemoveFailed=Could not remove the 32-bit TerrieFlow. Remove it in Settings → Apps and run Setup again.
russian.X86SetupOn64BitWindows=Это 32-битная версия TerrieFlow. На 64-битной Windows лучше установить %1: 32-битная версия работает, но медленнее и может дольше поднимать TUN.%n%nВсё равно установить 32-битную версию?
english.X86SetupOn64BitWindows=This is the 32-bit TerrieFlow. On 64-bit Windows, %1 fits better: the 32-bit version works, but slower, and TUN may take longer to start.%n%nInstall the 32-bit version anyway?
russian.X64SetupOnArm64=Это версия TerrieFlow для x64. На Windows для ARM лучше установить TerrieFlow-Client-Setup-arm64.exe: версия x64 работает здесь только через эмуляцию, медленнее и расходует больше заряда.%n%nВсё равно установить версию x64?
english.X64SetupOnArm64=This is TerrieFlow for x64. On Windows on ARM, TerrieFlow-Client-Setup-arm64.exe fits better: x64 runs here only emulated, slower and with more battery drain.%n%nInstall the x64 version anyway?
russian.X64InstallPresent=На этом компьютере уже установлен 64-битный TerrieFlow. Установите %1 или сначала удалите TerrieFlow в «Параметры → Приложения».
english.X64InstallPresent=The 64-bit TerrieFlow is already installed on this PC. Install %1, or first remove TerrieFlow in Settings → Apps.
russian.Arm64InstallPresent=На этом компьютере уже установлен TerrieFlow для ARM64. Установите TerrieFlow-Client-Setup-arm64.exe или сначала удалите TerrieFlow в «Параметры → Приложения».
english.Arm64InstallPresent=TerrieFlow for ARM64 is already installed on this PC. Install TerrieFlow-Client-Setup-arm64.exe, or first remove TerrieFlow in Settings → Apps.
russian.ServiceDirOnly=Со службой TerrieFlow устанавливается только в %1.
english.ServiceDirOnly=With the service, TerrieFlow installs only to %1.
russian.DeleteDataPrompt=Удалить подписки и настройки?
english.DeleteDataPrompt=Erase subscriptions and settings?
russian.LegacyMigrationFailed=Не удалось безопасно перенести прежнюю установку TerrieFlow из папки MultiCore. Старая версия и пользовательские данные сохранены. Закройте TerrieFlow и повторите установку.
english.LegacyMigrationFailed=The previous TerrieFlow installation could not be migrated safely from the MultiCore folder. The old version and user data were preserved. Close TerrieFlow and run Setup again.
russian.ForeignMultiCoreFound=В папке MultiCore найдена установка, которую нельзя надёжно определить как TerrieFlow. Она не будет изменена. Удалите только прежнюю тестовую сборку TerrieFlow вручную либо выберите установщик на чистой системе.
english.ForeignMultiCoreFound=An installation in the MultiCore folder could not be reliably identified as TerrieFlow and will not be changed. Remove only the previous TerrieFlow test build manually, or use this installer on a clean system.

[Tasks]
Name: "desktopicon"; Description: "{cm:DesktopIconTask}"; GroupDescription: "{cm:ShortcutsGroup}"; Flags: unchecked
Name: "autostart"; Description: "{cm:AutostartTask}"; GroupDescription: "{cm:AutostartGroup}"; Flags: unchecked
#ifndef InternalTest
  #if AppVersion != "1.0.0"
    #define AllowCleanData
  #endif
#endif
#ifdef AllowCleanData
Name: "cleandata"; Description: "{cm:CleanDataTask}"; GroupDescription: "{cm:DataGroup}"; Flags: unchecked
#endif

[Files]
Source: "{#PayloadDir}\*"; DestDir: "{app}\current"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SetupIconPath}"; DestDir: "{app}"; DestName: "TerrieFlow-Symbol.ico"; Flags: ignoreversion

[InstallDelete]
; Up to 1.1.1 the shortcuts were "MultiCore.lnk". NTFS is case-insensitive, so writing
; "TerrieFlow.lnk" over them would keep the old name: delete them before [Icons] recreates them.
Type: files; Name: "{autoprograms}\MultiCore.lnk"
Type: files; Name: "{autodesktop}\MultiCore.lnk"; Tasks: desktopicon
Type: files; Name: "{autoprograms}\TerrieFlow.lnk"
Type: files; Name: "{autodesktop}\TerrieFlow.lnk"; Tasks: desktopicon
; Recreate TerrieFlow shortcuts instead of updating them in place: Explorer caches icons by the
; shortcut and icon paths, so an older square-backed icon could otherwise survive reinstalling.
Type: files; Name: "{autoprograms}\TerrieFlow Client.lnk"
Type: files; Name: "{autodesktop}\TerrieFlow Client.lnk"; Tasks: desktopicon
Type: files; Name: "{app}\TerrieFlow.ico"
; A transitional build used the new folder with the old executable name.
Type: files; Name: "{app}\current\MultiCore.exe"

[Icons]
Name: "{autoprograms}\TerrieFlow Client"; Filename: "{app}\current\{#AppExeName}"; WorkingDir: "{app}\current"; IconFilename: "{app}\TerrieFlow-Symbol.ico"
Name: "{autodesktop}\TerrieFlow Client"; Filename: "{app}\current\{#AppExeName}"; WorkingDir: "{app}\current"; IconFilename: "{app}\TerrieFlow-Symbol.ico"; Tasks: desktopicon

[Registry]
; Service mode: an elevated Setup may run as another account (a standard user typing an
; administrator's credentials), so its HKCU is not the user's. The user's launch at sign-in is
; written by [Code] into the signed-in user's hive; the URL handler is machine-wide (HKA = HKLM)
; and the app registers it again for each user that starts it.
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "MultiCore"; ValueData: """{app}\current\{#AppExeName}"" --background"; Tasks: autostart; Check: not IsAdminInstallMode
Root: HKA; Subkey: "Software\Classes\multicore"; ValueType: string; ValueName: ""; ValueData: "URL:TerrieFlow Protocol"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Classes\multicore"; ValueType: string; ValueName: "URL Protocol"; ValueData: ""
Root: HKA; Subkey: "Software\Classes\multicore\DefaultIcon"; ValueType: string; ValueName: ""; ValueData: "{app}\current\{#AppExeName},0"
Root: HKA; Subkey: "Software\Classes\multicore\shell\open\command"; ValueType: string; ValueName: ""; ValueData: """{app}\current\{#AppExeName}"" ""%1"""

[Run]
#ifdef InternalTest
Filename: "{app}\current\{#AppExeName}"; Description: "{cm:LaunchApp}"; WorkingDir: "{app}\current"; Flags: postinstall shellexec skipifsilent unchecked
#else
Filename: "{app}\current\{#AppExeName}"; Description: "{cm:LaunchApp}"; WorkingDir: "{app}\current"; Flags: postinstall shellexec skipifsilent
#endif

[UninstallDelete]
Type: filesandordirs; Name: "{app}\.multicore-previous-*"
Type: filesandordirs; Name: "{app}\.multicore-failed-*"
Type: filesandordirs; Name: "{app}\.multicore-stage-*"

[Code]
const
  ServiceName = 'MultiCore';
  { FILE_ATTRIBUTE_REPARSE_POINT }
  ReparsePointAttribute = $400;
  PerUserProcessWaitSeconds = 30;
  ServiceUninstallWaitSeconds = 60;
  RunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';
  { This installer's own uninstall entry; in HKLM only for a service-mode (all users) install. }
  UninstallKey = 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{D95AB954-248C-44C9-9E3A-952398802A2D}_is1';

var
  UserLookupDone: Boolean;
  { The user signed in to this session when Setup/Uninstall runs elevated; '' means HKCU. }
  UserSid: String;
  { That user's %LOCALAPPDATA%; '' when it could not be found. }
  UserLocalAppDataPath: String;
  { "Без службы" replaced a service install, or x64/arm64 replaced an x86 install, whose launch
    at sign-in was on: turn it on again for this install. }
  MoveAutostartFromServiceInstall: Boolean;

function GetCurrentProcessId: Cardinal;
  external 'GetCurrentProcessId@kernel32.dll stdcall';
function ProcessIdToSessionId(ProcessId: Cardinal; var SessionId: Cardinal): Boolean;
  external 'ProcessIdToSessionId@kernel32.dll stdcall';

function RunTool(const Tool, Params: String): Integer;
var
  ResultCode: Integer;
begin
  if not Exec(Tool, Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  Result := ResultCode;
end;

function RunSc(const Params: String): Integer;
begin
  Result := RunTool(ExpandConstant('{sys}\sc.exe'), Params);
  if Result <> 0 then
    Log('sc ' + Params + ' exited with ' + IntToStr(Result));
end;

function ServiceBinaryPath: String;
begin
  Result := ExpandConstant('{app}\current\runtime\multicore-core-host.exe');
end;

{ Service mode installs only here: the SYSTEM service must never run from a user-writable folder.
  The x86 installer always runs in 32-bit install mode (Program Files (x86) on 64-bit Windows),
  the x64 and arm64 ones always in 64-bit mode (Program Files, also on Windows on ARM). }
function ServiceInstallDir: String;
begin
  if not Is64BitInstallMode then
  begin
    Result := ExpandConstant('{commonpf32}\TerrieFlow');
    exit;
  end;
  Result := ExpandConstant('{commonpf64}\TerrieFlow');
end;

function LegacyServiceInstallDir: String;
begin
  if not Is64BitInstallMode then
  begin
    Result := ExpandConstant('{commonpf32}\MultiCore');
    exit;
  end;
  Result := ExpandConstant('{commonpf64}\MultiCore');
end;

function AutostartCommand: String;
begin
  Result := '"' + ExpandConstant('{app}\current\{#AppExeName}') + '" --background';
end;

{ A SID goes into a registry path, so accept only "S-1-" followed by digits and dashes. }
function IsSidString(const Value: String): Boolean;
var
  I: Integer;
begin
  Result := (Length(Value) > 4) and (Copy(Value, 1, 4) = 'S-1-');
  if not Result then
    exit;
  for I := 5 to Length(Value) do
    case Value[I] of
      '0'..'9', '-': ;
    else
      begin
        Result := False;
        exit;
      end;
    end;
end;

function CurrentSessionId: Cardinal;
var
  Session: Cardinal;
begin
  if ProcessIdToSessionId(GetCurrentProcessId, Session) then
    Result := Session
  else
    Result := $FFFFFFFF;
end;

function WmiService: Variant;
var
  Locator: Variant;
begin
  Locator := CreateOleObject('WbemScripting.SWbemLocator');
  Result := Locator.ConnectServer('.', 'root\CIMV2');
end;

{ The owner of explorer.exe in this session: the user who signed in here. Only numbers go into
  the query, and the answer is checked before it is used in a registry path. }
function InteractiveUserSid: String;
var
  Session: Cardinal;
  Shells, Owner: Variant;
  Sid: String;
  I: Integer;
begin
  Result := '';
  Session := CurrentSessionId;
  if Session = $FFFFFFFF then
    exit;
  try
    Shells := WmiService.ExecQuery('SELECT Handle FROM Win32_Process WHERE Name = ''explorer.exe'' AND SessionId = ' + IntToStr(Session));
    for I := 0 to Shells.Count - 1 do
    begin
      Owner := Shells.ItemIndex(I).ExecMethod_('GetOwnerSid');
      if (Owner.ReturnValue = 0) and not VarIsNull(Owner.Sid) then
      begin
        Sid := Owner.Sid;
        if IsSidString(Sid) then
        begin
          Result := Sid;
          exit;
        end;
      end;
    end;
  except
    Log('Signed-in user lookup failed: ' + GetExceptionMessage);
  end;
end;

{ An elevated Setup or Uninstall runs as whoever typed the administrator credentials, so its
  HKCU and %LOCALAPPDATA% may belong to another account than the user who signed in. }
procedure LookupInteractiveUser;
var
  Sid, Path: String;
begin
  if UserLookupDone then
    exit;
  UserLookupDone := True;
  UserSid := '';
  UserLocalAppDataPath := ExpandConstant('{localappdata}');
  { A per-user Setup or Uninstall runs as the user itself. }
  if not IsAdminInstallMode then
    exit;
  Sid := InteractiveUserSid;
  if Sid = '' then
  begin
    Log('Signed-in user unknown; per-user state goes to the account running Setup');
    exit;
  end;
  UserSid := Sid;
  if not RegQueryStringValue(HKEY_USERS, Sid + '\Volatile Environment', 'LOCALAPPDATA', Path) then
    if not RegQueryStringValue(HKEY_USERS, Sid + '\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders', 'Local AppData', Path) then
      Path := '';
  if (Path <> '') and DirExists(Path) then
    UserLocalAppDataPath := Path
  else
  begin
    UserLocalAppDataPath := '';
    Log('Local AppData of the signed-in user not found; their files are left alone');
  end;
  Log('Per-user state belongs to ' + Sid);
end;

function UserLocalAppData: String;
begin
  LookupInteractiveUser;
  Result := UserLocalAppDataPath;
end;

function UserHiveRoot: Integer;
begin
  LookupInteractiveUser;
  if UserSid <> '' then
    Result := HKEY_USERS
  else
    Result := HKEY_CURRENT_USER;
end;

function UserHiveKey(const Subkey: String): String;
begin
  LookupInteractiveUser;
  if UserSid <> '' then
    Result := UserSid + '\' + Subkey
  else
    Result := Subkey;
end;

function PerUserInstallDir: String;
begin
  Result := UserLocalAppData;
  if Result <> '' then
    Result := Result + '\Programs\TerrieFlow';
end;

function LegacyPerUserInstallDir: String;
begin
  Result := UserLocalAppData;
  if Result <> '' then
    Result := Result + '\Programs\MultiCore';
end;

{ Deletes a data folder, but never through a junction or symbolic link planted at its path. }
procedure SafeDelTree(const Path: String);
var
  FindRec: TFindRec;
  IsReparsePoint: Boolean;
begin
  if not FindFirst(Path, FindRec) then
    exit;
  IsReparsePoint := (FindRec.Attributes and ReparsePointAttribute) <> 0;
  FindClose(FindRec);
  if IsReparsePoint then
    Log('Refusing to delete a reparse point: ' + Path)
  else
    DelTree(Path, True, True, True);
end;

{ Removes launch at sign-in only when it starts this install. }
procedure DeleteAutostartValue(const Root: Integer; const Key: String);
var
  AutostartValue: String;
  ExpectedAutostartValue: String;
begin
  ExpectedAutostartValue := AutostartCommand;
  if RegQueryStringValue(Root, Key, 'MultiCore', AutostartValue) and
     (CompareText(AutostartValue, ExpectedAutostartValue) = 0) then
    RegDeleteValue(Root, Key, 'MultiCore');
end;

procedure RegisterAutostartForUser;
begin
  if not RegWriteStringValue(UserHiveRoot, UserHiveKey(RunKey), 'MultiCore', AutostartCommand) then
    Log('Could not turn on launch at sign-in for the signed-in user');
end;

{ The app registers multicore:// for every user who starts it (HKCU); remove the signed-in
  user's registration when it opens this install. }
procedure DeleteUserProtocolHandler;
var
  Root: Integer;
  Key, Command: String;
begin
  LookupInteractiveUser;
  if UserSid <> '' then
  begin
    Root := HKEY_USERS;
    Key := UserSid + '_Classes\multicore';
  end
  else
  begin
    Root := HKEY_CURRENT_USER;
    Key := 'Software\Classes\multicore';
  end;
  if RegQueryStringValue(Root, Key + '\shell\open\command', '', Command) and
     (CompareText(Command, '"' + ExpandConstant('{app}\current\{#AppExeName}') + '" "%1"') = 0) then
    RegDeleteKeyIncludingSubkeys(Root, Key);
end;

procedure StopService;
begin
  { net stop waits until the service has stopped; "not started" is fine. }
  RunTool(ExpandConstant('{sys}\net.exe'), 'stop ' + ServiceName);
end;

{ The display name must differ from the service name "MultiCore" by more than case: the SCM
  shows the service name instead of a display name that matches it case-insensitively. }
procedure RegisterService;
var
  Registered: Integer;
begin
  if RunSc('query ' + ServiceName) = 0 then
    Registered := RunSc('config ' + ServiceName + ' binPath= "\"' + ServiceBinaryPath + '\" --service" start= auto obj= LocalSystem DisplayName= "TerrieFlow Service"')
  else
    Registered := RunSc('create ' + ServiceName + ' binPath= "\"' + ServiceBinaryPath + '\" --service" start= auto obj= LocalSystem DisplayName= "TerrieFlow Service"');
  if Registered <> 0 then
  begin
    { 1072: the old service is still marked for deletion until a reboot. }
    SuppressibleMsgBox(FmtMessage(CustomMessage('ServiceRegisterFailed'), [IntToStr(Registered)]), mbError, MB_OK, IDOK);
    exit;
  end;
  RunSc('description ' + ServiceName + ' "' + CustomMessage('ServiceDescription') + '"');
  RunSc('failure ' + ServiceName + ' reset= 86400 actions= restart/5000/restart/5000');
  RunSc('start ' + ServiceName);
end;

{ True while a process runs from Dir. SessionOnly skips other sessions (a service runs in
  session 0). WMI compares the paths here, so no shell or script ever sees a user's path. }
function ProcessRunningUnder(const Dir: String; const SessionOnly: Boolean): Boolean;
var
  Prefix, Path: String;
  Session: Cardinal;
  Processes, Process: Variant;
  I: Integer;
begin
  Result := False;
  if Dir = '' then
    exit;
  Prefix := AnsiLowercase(AddBackslash(Dir));
  Session := CurrentSessionId;
  try
    Processes := WmiService.ExecQuery('SELECT Handle, ExecutablePath, SessionId FROM Win32_Process');
    for I := 0 to Processes.Count - 1 do
    begin
      Process := Processes.ItemIndex(I);
      if (not VarIsNull(Process.ExecutablePath)) and ((not SessionOnly) or (Process.SessionId = Session)) then
      begin
        Path := Process.ExecutablePath;
        if Copy(AnsiLowercase(Path), 1, Length(Prefix)) = Prefix then
        begin
          Log('Still running: ' + Path);
          Result := True;
          exit;
        end;
      end;
    end;
  except
    Log('Running process check failed: ' + GetExceptionMessage);
  end;
end;

function WaitForExit(const Dir: String; const SessionOnly: Boolean): Boolean;
var
  Waited: Integer;
begin
  Waited := 0;
  Result := not ProcessRunningUnder(Dir, SessionOnly);
  while (not Result) and (Waited < PerUserProcessWaitSeconds) do
  begin
    { The Settings card starts this installer and then quits the app; give it time. }
    Sleep(1000);
    Waited := Waited + 1;
    Result := not ProcessRunningUnder(Dir, SessionOnly);
  end;
end;

{ Desktop, daemon, core host and cores of the signed-in user's per-user install. Runs elevated
  on purpose: the per-user copy may own an elevated core host. }
function WaitForPerUserCopyToExit: Boolean;
begin
  Result := WaitForExit(PerUserInstallDir, False);
end;

procedure RemovePerUserCopy;
var
  Uninstaller: String;
  ResultCode: Integer;
begin
  { Migration from a per-user install: its data in %LOCALAPPDATA%\MultiCore stays.
    The uninstaller lives in a user-writable folder, so it never runs elevated. }
  if PerUserInstallDir = '' then
    exit;
  Uninstaller := PerUserInstallDir + '\unins000.exe';
  if not FileExists(Uninstaller) then
    exit;
  if not ExecAsOriginalUser(Uninstaller, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  if ResultCode <> 0 then
    Log('Per-user TerrieFlow uninstaller exited with ' + IntToStr(ResultCode));
end;

function LegacyEntryUninstaller(const Root: Integer; const Key, ExpectedDir: String;
  const RequireTerrieFlowBrand: Boolean): String;
var
  Uninstaller, DisplayName, Publisher: String;
  Branded: Boolean;
begin
  Result := '';
  if not RegQueryStringValue(Root, Key, 'UninstallString', Uninstaller) then
    exit;
  Uninstaller := RemoveQuotes(Uninstaller);
  if (CompareText(ExtractFilePath(Uninstaller), AddBackslash(ExpectedDir)) <> 0) or
     not FileExists(Uninstaller) then
    exit;
  Branded :=
    (RegQueryStringValue(Root, Key, 'DisplayName', DisplayName) and
      (Pos('terrieflow', AnsiLowercase(DisplayName)) = 1)) or
    (RegQueryStringValue(Root, Key, 'Publisher', Publisher) and
      (CompareText(Publisher, 'TerrieFlow') = 0));
  if (not RequireTerrieFlowBrand) or Branded then
    Result := Uninstaller;
end;

function LegacyServiceUninstaller: String;
begin
  Result := '';
  if Is64BitInstallMode then
    Result := LegacyEntryUninstaller(HKLM64, UninstallKey,
      ExpandConstant('{commonpf64}\MultiCore'), True)
  else
    Result := LegacyEntryUninstaller(HKLM32, UninstallKey,
      ExpandConstant('{commonpf32}\MultiCore'), True);
  { A native 64-bit installer also migrates the old x86 test build. }
  if (Result = '') and Is64BitInstallMode then
    Result := LegacyEntryUninstaller(HKLM32, UninstallKey,
      ExpandConstant('{commonpf32}\MultiCore'), True);
end;

function LegacyPerUserUninstaller: String;
begin
  Result := '';
  if LegacyPerUserInstallDir <> '' then
    Result := LegacyEntryUninstaller(UserHiveRoot, UserHiveKey(UninstallKey),
      LegacyPerUserInstallDir, True);
end;

function ForeignLegacyInstallPresent: Boolean;
var
  Candidate: String;
begin
  Result := False;
  if Is64BitInstallMode then
  begin
    Candidate := LegacyEntryUninstaller(HKLM64, UninstallKey,
      ExpandConstant('{commonpf64}\MultiCore'), False);
    if Candidate = '' then
      Candidate := LegacyEntryUninstaller(HKLM32, UninstallKey,
        ExpandConstant('{commonpf32}\MultiCore'), False);
  end
  else
    Candidate := LegacyEntryUninstaller(HKLM32, UninstallKey,
      ExpandConstant('{commonpf32}\MultiCore'), False);
  if (Candidate <> '') and (LegacyServiceUninstaller = '') then
  begin
    Result := True;
    exit;
  end;
  if LegacyPerUserInstallDir <> '' then
  begin
    Candidate := LegacyEntryUninstaller(UserHiveRoot, UserHiveKey(UninstallKey),
      LegacyPerUserInstallDir, False);
    Result := (Candidate <> '') and (LegacyPerUserUninstaller = '');
  end;
end;

function RemoveLegacyServiceInstall: String;
var
  LegacyUninstaller, InstallDir, AutostartValue: String;
  ResultCode, Waited: Integer;
begin
  Result := '';
  LegacyUninstaller := LegacyServiceUninstaller;
  if LegacyUninstaller = '' then
    exit;
  InstallDir := RemoveBackslash(ExtractFilePath(LegacyUninstaller));
  Log('Migrating the previous TerrieFlow service install from ' + InstallDir);
  MoveAutostartFromServiceInstall :=
    RegQueryStringValue(UserHiveRoot, UserHiveKey(RunKey), 'MultiCore', AutostartValue) and
    (CompareText(AutostartValue,
      '"' + InstallDir + '\current\MultiCore.exe" --background') = 0);
  StopService;
  if not WaitForExit(InstallDir, False) then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('StillRunning');
    exit;
  end;
  if not Exec(LegacyUninstaller, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_HIDE,
      ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  Waited := 0;
  while FileExists(LegacyUninstaller) and (Waited < ServiceUninstallWaitSeconds) do
  begin
    Sleep(1000);
    Waited := Waited + 1;
  end;
  if FileExists(LegacyUninstaller) then
  begin
    Log('Legacy service uninstaller exited with ' + IntToStr(ResultCode));
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('LegacyMigrationFailed');
  end;
end;

function RemoveLegacyPerUserInstall: String;
var
  Uninstaller, InstallDir, AutostartValue: String;
  ResultCode, Waited: Integer;
begin
  Result := '';
  Uninstaller := LegacyPerUserUninstaller;
  if Uninstaller = '' then
    exit;
  InstallDir := RemoveBackslash(ExtractFilePath(Uninstaller));
  Log('Migrating the previous TerrieFlow per-user install from ' + InstallDir);
  MoveAutostartFromServiceInstall := MoveAutostartFromServiceInstall or
    (RegQueryStringValue(UserHiveRoot, UserHiveKey(RunKey), 'MultiCore', AutostartValue) and
      (CompareText(AutostartValue,
        '"' + InstallDir + '\current\MultiCore.exe" --background') = 0));
  if not WaitForExit(InstallDir, False) then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('StillRunning');
    exit;
  end;
  if not ExecAsOriginalUser(Uninstaller, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '',
      SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  Waited := 0;
  while FileExists(Uninstaller) and (Waited < ServiceUninstallWaitSeconds) do
  begin
    Sleep(1000);
    Waited := Waited + 1;
  end;
  if FileExists(Uninstaller) then
  begin
    Log('Legacy per-user uninstaller exited with ' + IntToStr(ResultCode));
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('LegacyMigrationFailed');
  end;
end;

{ x64 or arm64 on 64-bit Windows: the uninstaller of an x86 service install (32-bit uninstall
  view, Program Files (x86)), or ''. The x86 installer reads that entry as its own, so never here. }
function X86ServiceUninstaller: String;
var
  X86Uninstaller: String;
begin
  Result := '';
  if not Is64BitInstallMode then
    exit;
  if RegQueryStringValue(HKLM32, UninstallKey, 'UninstallString', X86Uninstaller) then
  begin
    X86Uninstaller := RemoveQuotes(X86Uninstaller);
    { Only the x86 service install's own uninstaller in the administrators-only folder. }
    if (CompareText(ExtractFilePath(X86Uninstaller), ExpandConstant('{commonpf32}\TerrieFlow\')) = 0) and
       FileExists(X86Uninstaller) then
      Result := X86Uninstaller;
  end;
end;

{ The uninstaller of a service-mode (all users) install, or '' when there is none. }
function ServiceInstallUninstaller: String;
var
  Uninstaller: String;
  Found: Boolean;
begin
  Result := '';
  { Each flavour's uninstall entry lives in the registry view of its install mode. }
  if Is64BitInstallMode then
    Found := RegQueryStringValue(HKLM64, UninstallKey, 'UninstallString', Uninstaller)
  else
    Found := RegQueryStringValue(HKLM32, UninstallKey, 'UninstallString', Uninstaller);
  if Found then
  begin
    Uninstaller := RemoveQuotes(Uninstaller);
    if (CompareText(ExtractFilePath(Uninstaller), AddBackslash(ServiceInstallDir)) = 0) and
       FileExists(Uninstaller) then
      Result := Uninstaller;
  end;
  { x64/arm64 "Без службы" over an x86 service install removes it the same way. }
  if Result = '' then
    Result := X86ServiceUninstaller;
end;

{ "Без службы" over a service install would leave two installs. Remove the service install
  first: its uninstaller sits in Program Files (administrators only) and asks for elevation
  itself; /SILENT skips its "delete subscriptions?" question, so the user's data stays. }
function RemoveServiceInstall: String;
var
  ServiceUninstaller, ServiceDir, AutostartValue: String;
  ErrorCode, Waited: Integer;
begin
  Result := '';
  ServiceUninstaller := ServiceInstallUninstaller;
  if ServiceUninstaller = '' then
    exit;
  if SuppressibleMsgBox(CustomMessage('ServiceInstallPresent'),
       mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) <> IDYES then
  begin
    Result := CustomMessage('ServiceInstallKept');
    exit;
  end;
  ServiceDir := RemoveBackslash(ExtractFilePath(ServiceUninstaller));
  if not WaitForExit(ServiceDir, True) then
  begin
    Result := CustomMessage('StillRunning');
    exit;
  end;
  { Keep launch at sign-in: the service install's value is removed with it. }
  MoveAutostartFromServiceInstall :=
    RegQueryStringValue(HKEY_CURRENT_USER, RunKey, 'MultiCore', AutostartValue) and
    (CompareText(AutostartValue, '"' + ServiceDir + '\current\{#AppExeName}" --background') = 0);
  if ShellExec('', ServiceUninstaller, '/SILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_SHOWNORMAL, ewWaitUntilTerminated, ErrorCode) then
  begin
    Waited := 0;
    while (ServiceInstallUninstaller <> '') and (Waited < ServiceUninstallWaitSeconds) do
    begin
      Sleep(1000);
      Waited := Waited + 1;
    end;
  end
  else
    Log('Service-mode uninstaller did not run: ' + SysErrorMessage(ErrorCode));
  if ServiceInstallUninstaller <> '' then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('ServiceInstallRemoveFailed');
  end;
end;

{ x64/arm64 service mode over an x86 service install (installed by mistake on 64-bit Windows):
  stop the service, wait for its processes, run its own uninstaller (elevated: Program Files (x86)
  is administrators-only; /VERYSILENT keeps subscriptions and settings), then install. }
function RemoveX86ServiceInstall: String;
var
  X86Uninstaller, X86Dir, AutostartValue: String;
  ResultCode, Waited: Integer;
begin
  Result := '';
  X86Uninstaller := X86ServiceUninstaller;
  if X86Uninstaller = '' then
    exit;
  X86Dir := RemoveBackslash(ExtractFilePath(X86Uninstaller));
  Log('Replacing the x86 service install in ' + X86Dir);
  { Keep the signed-in user's launch at sign-in: the x86 uninstaller removes its value. }
  MoveAutostartFromServiceInstall :=
    RegQueryStringValue(UserHiveRoot, UserHiveKey(RunKey), 'MultiCore', AutostartValue) and
    (CompareText(AutostartValue, '"' + X86Dir + '\current\{#AppExeName}" --background') = 0);
  StopService;
  if not WaitForExit(X86Dir, False) then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('StillRunning');
    exit;
  end;
  if not Exec(X86Uninstaller, '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART', '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
    ResultCode := -1;
  Waited := 0;
  while (X86ServiceUninstaller <> '') and (Waited < ServiceUninstallWaitSeconds) do
  begin
    Sleep(1000);
    Waited := Waited + 1;
  end;
  if X86ServiceUninstaller <> '' then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := FmtMessage(CustomMessage('X86RemoveFailedCode'), [IntToStr(ResultCode)]);
  end;
end;

{ x64/arm64 on 64-bit Windows: the signed-in user's per-user copy is the x86 package. }
function X86PerUserCopyPresent: Boolean;
var
  Manifest: AnsiString;
begin
  Result := False;
  if not Is64BitInstallMode then
    exit;
  Result := (PerUserInstallDir <> '') and
    LoadStringFromFile(PerUserInstallDir + '\current\versions.json', Manifest) and
    (Pos('"platform": "windows-x86"', Manifest) > 0);
end;

{ x64/arm64 "Без службы" over an x86 per-user copy: same folder and entry, but a 32-bit-mode
  install. Remove it with its own uninstaller (silent: the data stays), then install. }
function RemoveX86PerUserCopy: String;
var
  AutostartValue: String;
  Waited: Integer;
begin
  Result := '';
  if not X86PerUserCopyPresent then
    exit;
  if not WaitForPerUserCopyToExit then
  begin
    Result := CustomMessage('StillRunning');
    exit;
  end;
  MoveAutostartFromServiceInstall :=
    RegQueryStringValue(HKEY_CURRENT_USER, RunKey, 'MultiCore', AutostartValue) and
    (CompareText(AutostartValue, '"' + PerUserInstallDir + '\current\{#AppExeName}" --background') = 0);
  RemovePerUserCopy;
  { Also wait for the old uninstaller to delete itself: in the same folder the new install
    would otherwise get unins001.exe, which RemovePerUserCopy (service migration) cannot find. }
  Waited := 0;
  while (X86PerUserCopyPresent or FileExists(PerUserInstallDir + '\unins000.exe')) and
        (Waited < ServiceUninstallWaitSeconds) do
  begin
    Sleep(1000);
    Waited := Waited + 1;
  end;
  if X86PerUserCopyPresent then
  begin
    MoveAutostartFromServiceInstall := False;
    Result := CustomMessage('X86RemoveFailed');
  end;
end;

{ The 64-bit installer made for this Windows: ARM64 on Windows on ARM, x64 elsewhere. }
function Native64BitSetupName: String;
begin
  if IsArm64 then
    Result := 'TerrieFlow-Client-Setup-arm64.exe'
  else
    Result := 'TerrieFlow-Client-Setup-x64.exe';
end;

{ The 32-bit installer (32-bit install mode) on 64-bit Windows: a 64-bit installer fits better. }
function IsX86SetupOn64BitWindows: Boolean;
begin
  Result := (not Is64BitInstallMode) and IsWin64;
end;

{ A 64-bit (x64 or ARM64) install found by the x86 installer: its service install (64-bit
  uninstall entry) or a per-user copy whose package manifest is a 64-bit one. }
function X64InstallPresent: Boolean;
var
  Manifest: AnsiString;
begin
  Result := False;
  if not IsX86SetupOn64BitWindows then
    exit;
  if RegKeyExists(HKLM64, UninstallKey) then
  begin
    Result := True;
    exit;
  end;
  if (PerUserInstallDir <> '') and
     LoadStringFromFile(PerUserInstallDir + '\current\versions.json', Manifest) and
     ((Pos('"platform": "windows-x64"', Manifest) > 0) or
      (Pos('"platform": "windows-arm64"', Manifest) > 0)) then
    Result := True;
end;

<event('InitializeSetup')>
function WarnX86SetupOn64BitWindows: Boolean;
begin
  Result := True;
  if not IsX86SetupOn64BitWindows then
    exit;
  { Silent installs (the app's own service migration) keep the 32-bit flavour. }
  Result := SuppressibleMsgBox(FmtMessage(CustomMessage('X86SetupOn64BitWindows'), [Native64BitSetupName]),
      mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDYES) = IDYES;
end;

{ The x64 installer on Windows on ARM: x64 runs there only emulated, the arm64 installer fits
  better. (The x86 and arm64 installers never ask this.) }
function IsX64SetupOnArm64: Boolean;
begin
  Result := ('{#Arch}' = 'x64') and IsArm64;
end;

{ An ARM64 install found by the x64 installer on Windows on ARM. Both flavours share the folders
  and the 64-bit uninstall entry, so only the package manifest of the service install or of the
  per-user copy tells them apart. }
function Arm64InstallPresent: Boolean;
var
  Manifest: AnsiString;
begin
  Result := False;
  if not IsX64SetupOnArm64 then
    exit;
  if (LoadStringFromFile(ExpandConstant('{commonpf64}\TerrieFlow\current\versions.json'), Manifest) or
      LoadStringFromFile(ExpandConstant('{commonpf64}\MultiCore\current\versions.json'), Manifest)) and
     (Pos('"platform": "windows-arm64"', Manifest) > 0) then
  begin
    Result := True;
    exit;
  end;
  Result := (PerUserInstallDir <> '') and
    LoadStringFromFile(PerUserInstallDir + '\current\versions.json', Manifest) and
    (Pos('"platform": "windows-arm64"', Manifest) > 0);
end;

<event('InitializeSetup')>
function WarnX64SetupOnArm64: Boolean;
begin
  Result := True;
  if not IsX64SetupOnArm64 then
    exit;
  { Silent installs (the app's own service migration) keep the x64 flavour. }
  Result := SuppressibleMsgBox(CustomMessage('X64SetupOnArm64'),
      mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDYES) = IDYES;
end;

function ShouldSkipPage(PageID: Integer): Boolean;
begin
  { Service mode has exactly one allowed location. }
#ifdef InternalTest
  Result := PageID = wpSelectDir;
#else
  Result := (PageID = wpSelectDir) and IsAdminInstallMode;
#endif
end;

#ifdef InternalTest
const
  TestServiceKey = 'SYSTEM\CurrentControlSet\Services\MultiCore';

function TestOwnsService: Boolean;
var
  ImagePath: String;
begin
  Result := RegQueryStringValue(HKLM, TestServiceKey, 'ImagePath', ImagePath) and
    (CompareText(ImagePath, '"' + ServiceBinaryPath + '" --service') = 0);
end;

function TestExistingX64(const Root: Integer; const Key, InstallDir: String): Boolean;
var
  InstalledVersion: String;
  Manifest: AnsiString;
begin
  Result := RegQueryStringValue(Root, Key, 'DisplayVersion', InstalledVersion) and
    (InstalledVersion = '{#AppVersion}') and
    (LegacyEntryUninstaller(Root, Key, InstallDir, True) <> '') and
    FileExists(InstallDir + '\current\{#AppExeName}') and
    LoadStringFromFile(InstallDir + '\current\versions.json', Manifest) and
    (Pos('"platform": "windows-x64"', Manifest) > 0);
end;

function CheckInternalTestInstall: String;
var
  ServiceDir, UserDir, TargetDir, UserUninstallKey: String;
  UserRoot: Integer;
  MachinePresent, UserPresent, ServicePresent: Boolean;
begin
  Result := CustomMessage('TestConflict');
  ServiceDir := ServiceInstallDir;
  UserDir := PerUserInstallDir;
  if UserDir = '' then
    exit;
  UserRoot := UserHiveRoot;
  UserUninstallKey := UserHiveKey(UninstallKey);
  if IsAdminInstallMode then
    TargetDir := ServiceDir
  else
    TargetDir := UserDir;
  if CompareText(RemoveBackslashUnlessRoot(ExpandConstant('{app}')), TargetDir) <> 0 then
    exit;

  { The internal build does not migrate legacy folders, architectures, or install modes. }
  if RegKeyExists(HKLM32, UninstallKey) or
     FileExists(ExpandConstant('{commonpf32}\TerrieFlow\current\TerrieFlow.exe')) or
     (LegacyServiceUninstaller <> '') or (LegacyPerUserUninstaller <> '') or ForeignLegacyInstallPresent then
    exit;
  MachinePresent := RegKeyExists(HKLM64, UninstallKey) or DirExists(ServiceDir);
  UserPresent := RegKeyExists(UserRoot, UserUninstallKey) or DirExists(UserDir);
  ServicePresent := RegKeyExists(HKLM, TestServiceKey);
  if IsAdminInstallMode then
  begin
    if UserPresent or (ServicePresent and ((not MachinePresent) or (not TestOwnsService))) then
      exit;
    if MachinePresent and (not TestExistingX64(HKLM64, UninstallKey, TargetDir)) then
      exit;
  end
  else
  begin
    if MachinePresent or ServicePresent then
      exit;
    if UserPresent and (not TestExistingX64(UserRoot, UserUninstallKey, TargetDir)) then
      exit;
  end;

  if MachinePresent or UserPresent then
  begin
    Result := CustomMessage('TestReplaceRejected');
    if WizardSilent then
      exit;
    if SuppressibleMsgBox(CustomMessage('TestReplace'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) <> IDYES then
      exit;
  end;
  Result := '';
end;
#endif

procedure LaunchAfterSilentMigration;
var
  ResultCode: Integer;
begin
  { The Settings card runs Setup with /SILENT /LAUNCH=1 after quitting TerrieFlow; the
    postinstall [Run] entry is skipped when silent, so start the app once the service runs. }
  if WizardSilent and (ExpandConstant('{param:LAUNCH|0}') = '1') then
    ExecAsOriginalUser(ExpandConstant('{app}\current\{#AppExeName}'), '',
      ExpandConstant('{app}\current'), SW_SHOWNORMAL, ewNoWait, ResultCode);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
#ifdef InternalTest
  Result := CheckInternalTestInstall;
  if Result <> '' then
    exit;
#endif
  { Never replace a 64-bit install with the 32-bit flavour. }
  if X64InstallPresent then
  begin
    Result := FmtMessage(CustomMessage('X64InstallPresent'), [Native64BitSetupName]);
    exit;
  end;
  { Never replace an ARM64 install with the emulated x64 flavour. }
  if Arm64InstallPresent then
  begin
    Result := CustomMessage('Arm64InstallPresent');
    exit;
  end;
  if ForeignLegacyInstallPresent then
  begin
    Result := CustomMessage('ForeignMultiCoreFound');
    exit;
  end;
  Result := RemoveLegacyServiceInstall;
  if Result <> '' then
    exit;
  Result := RemoveLegacyPerUserInstall;
  if Result <> '' then
    exit;
  if not IsAdminInstallMode then
  begin
    Result := RemoveServiceInstall;
    if Result = '' then
      Result := RemoveX86PerUserCopy;
    exit;
  end;
  if CompareText(RemoveBackslashUnlessRoot(ExpandConstant('{app}')), ServiceInstallDir) <> 0 then
  begin
    Result := FmtMessage(CustomMessage('ServiceDirOnly'), [ServiceInstallDir]);
    exit;
  end;
  Result := RemoveX86ServiceInstall;
  if Result <> '' then
    exit;
  if DirExists(PerUserInstallDir) and not WaitForPerUserCopyToExit then
  begin
    Result := CustomMessage('StillRunning');
    exit;
  end;
  { The running service holds files in the current folder; stop it before Setup checks for files in use. }
  StopService;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
    if IsAdminInstallMode then
    begin
      StopService;
      RemovePerUserCopy;
    end;
#ifdef AllowCleanData
    if WizardIsTaskSelected('cleandata') and (UserLocalAppData <> '') then
      SafeDelTree(UserLocalAppData + '\MultiCore');
#endif
  end;
  if CurStep = ssPostInstall then
  begin
    if IsAdminInstallMode then
    begin
      if WizardIsTaskSelected('autostart') or MoveAutostartFromServiceInstall then
        RegisterAutostartForUser;
      RegisterService;
    end
    else if MoveAutostartFromServiceInstall then
      RegWriteStringValue(HKEY_CURRENT_USER, RunKey, 'MultiCore', AutostartCommand);
#ifndef InternalTest
    LaunchAfterSilentMigration;
#endif
  end;
end;

{ Only the service install owns the service; an elevated uninstall of a per-user copy must not
  touch it. }
function IsServiceInstall: Boolean;
begin
  Result := IsAdminInstallMode and
    (CompareText(RemoveBackslashUnlessRoot(ExpandConstant('{app}')), ServiceInstallDir) = 0);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    DeleteAutostartValue(HKCU, RunKey);
    if IsServiceInstall then
    begin
      { The user signed in here, not the account that elevated this uninstaller. }
      DeleteAutostartValue(UserHiveRoot, UserHiveKey(RunKey));
      DeleteUserProtocolHandler;
#ifdef InternalTest
      if TestOwnsService then
      begin
#endif
        RunTool(ExpandConstant('{sys}\net.exe'), 'stop ' + ServiceName);
        RunSc('delete ' + ServiceName);
#ifdef InternalTest
      end;
#endif
    end;
#ifndef InternalTest
    if (not UninstallSilent) and
       (SuppressibleMsgBox(CustomMessage('DeleteDataPrompt'), mbConfirmation, MB_YESNO or MB_DEFBUTTON2, IDNO) = IDYES) and
       (UserLocalAppData <> '') then
      SafeDelTree(UserLocalAppData + '\MultiCore');
#endif
  end;
#ifndef InternalTest
  if (CurUninstallStep = usPostUninstall) and IsServiceInstall then
    SafeDelTree(ExpandConstant('{commonappdata}\MultiCore'));
#endif
end;
