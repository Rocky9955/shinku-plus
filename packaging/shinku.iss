; Shinku per-user installer (Inno Setup 6 or 7) — follows the Handcut Windows installer standard
; (see handcut-sh/.github/templates/handcut-windows.iss).
; packaging/windows.ps1 runs ISCC with /DVersion=<version> and /O<release>.
[Setup]
AppId={{6F0B0C1E-5B0B-4B43-9C0A-3D2A6C7E51F4}
AppName=Shinku
AppVerName=Shinku {#Version}
AppVersion={#Version}
AppPublisher=Handcut
AppPublisherURL=https://github.com/handcut-sh/shinku
AppSupportURL=https://github.com/handcut-sh/shinku/issues
AppUpdatesURL=https://github.com/handcut-sh/shinku/releases
VersionInfoVersion={#Version}
; Per-user install under %LOCALAPPDATA%\Programs\Shinku; never asks for elevation.
PrivilegesRequired=lowest
UsePreviousPrivileges=no
DefaultDirName={userpf}\Shinku
DefaultGroupName=Shinku
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
SetupIconFile=..\assets\shinku.ico
UninstallDisplayIcon={app}\Shinku.exe
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
OutputBaseFilename=Shinku-{#Version}-windows-x64-setup

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Tasks]
Name: desktopicon; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "..\dist\*"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{userprograms}\Shinku"; Filename: "{app}\Shinku.exe"; WorkingDir: "{app}"
Name: "{userdesktop}\Shinku"; Filename: "{app}\Shinku.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{app}\Shinku.exe"; Description: "{cm:LaunchProgram,Shinku}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; Left behind by the in-app updater (src/update/install.blood).
Type: files; Name: "{app}\Shinku.exe.update-old"
Type: filesandordirs; Name: "{app}\Shinku.exe.update"

[Code]
procedure StopShinku();
var
  Code: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM Shinku.exe', '', SW_HIDE, ewWaitUntilTerminated, Code);
  Sleep(2000);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/IM Shinku.exe /F', '', SW_HIDE, ewWaitUntilTerminated, Code);
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then StopShinku();
end;
