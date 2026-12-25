; Orbit-Setup.exe - Installer fuer Orbit (Inno Setup 6), gebaut von .github/workflows/orbit-exe.yml
; Installiert fuer den angemeldeten Benutzer (ohne Administratorrechte) nach %LOCALAPPDATA%\Programs\Orbit,
; also an dieselbe Stelle wie das alte "Orbit installieren.bat". Deine Einstellungen in %LOCALAPPDATA%\Orbit bleiben erhalten.

#ifndef AppVer
  #define AppVer "3.7.1"
#endif
#define Src "..\build\Orbit"

[Setup]
AppId={{8C6E2B1F-5D3A-4E7B-9A21-0F4C3D2B1A90}
AppName=Orbit
AppVersion={#AppVer}
AppVerName=Orbit {#AppVer}
AppPublisher=Orbit
AppPublisherURL=https://nohent-ops.github.io/Orbit/
AppSupportURL=https://nohent-ops.github.io/Orbit/
DefaultDirName={localappdata}\Programs\Orbit
DisableDirPage=yes
DisableProgramGroupPage=yes
DisableReadyPage=yes
PrivilegesRequired=lowest
OutputDir=..\out
OutputBaseFilename=Orbit-Setup
SetupIconFile={#Src}\Orbit.ico
UninstallDisplayIcon={app}\Orbit.exe
UninstallDisplayName=Orbit
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=no
VersionInfoVersion={#AppVer}.0
VersionInfoProductName=Orbit

[Languages]
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "..\build\Orbit.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#Src}\*"; DestDir: "{app}"; Excludes: "Orbit-Setup.ps1,Orbit installieren.bat,Orbit-Entfernen.ps1"; Flags: ignoreversion recursesubdirs

[InstallDelete]
; Reste des alten Installers (PowerShell), die der neue Installer nicht mehr braucht
Type: files; Name: "{app}\Orbit-Setup.ps1"
Type: files; Name: "{app}\Orbit installieren.bat"
Type: files; Name: "{app}\Orbit-Entfernen.ps1"

[Icons]
Name: "{userprograms}\Orbit"; Filename: "{app}\Orbit.exe"; WorkingDir: "{app}"; Comment: "Orbit"
Name: "{userdesktop}\Orbit"; Filename: "{app}\Orbit.exe"; WorkingDir: "{app}"; Comment: "Orbit"; Tasks: desktopicon

[Registry]
; Eintrag des alten Installers unter Einstellungen > Apps entfernen, sonst stuende Orbit dort zweimal
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Uninstall\Orbit"; ValueType: none; Flags: deletekey dontcreatekey

[Run]
Filename: "{app}\Orbit.exe"; Description: "{cm:LaunchProgram,Orbit}"; Flags: nowait postinstall

[UninstallRun]
Filename: "{sysnative}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command ""{code:StopCmd}"""; Flags: runhidden waituntilterminated; RunOnceId: "StopOrbit"

[UninstallDelete]
; Autostart-Verknuepfung von Orbit (zeigt sonst ins Leere)
Type: files; Name: "{userstartup}\Orbit.lnk"

[Code]
{ Laufenden Orbit-Server (PowerShell mit Orbit.ps1, notfalls der auf Port 8888) beenden, damit die neue Version startet. Andere Programme auf dem Port bleiben unberuehrt. }
function StopCmd(Param: String): String;
begin
  Result := 'Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq ''powershell.exe'' -and $_.ProcessId -ne $PID -and $_.CommandLine -like ''*-File*Orbit.ps1*'' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }; ' +
            'try { Get-NetTCPConnection -LocalPort 8888 -State Listen -ErrorAction Stop | ForEach-Object { $p = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue; if ($p -and $p.ProcessName -like ''powershell*'') { Stop-Process -Id $p.Id -Force } } } catch {}';
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  R: Integer;
begin
  Exec(ExpandConstant('{sysnative}\WindowsPowerShell\v1.0\powershell.exe'), '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "' + StopCmd('') + '"', '', SW_HIDE, ewWaitUntilTerminated, R);
  Sleep(400);
  Result := '';
end;
