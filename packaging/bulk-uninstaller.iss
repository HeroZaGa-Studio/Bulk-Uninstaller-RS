#ifndef AppVersion
  #define AppVersion "1.5.0"
#endif
#ifndef Arch
  #define Arch "x64"
#endif
#ifndef UniversalMode
  #define UniversalMode "0"
#endif
#ifndef InstalledBy
  #define InstalledBy "Standalone"
#endif

#define MyAppGuid "{9C6D8A41-2E4F-4B18-8E3A-7F12D5E0A101}"
#define MyAppId "{" + MyAppGuid
#define MyAppName "BUninstaller RS"
#define MyDefaultDir "{autopf}\BUninstaller RS"
#define MyUiExe "BUninstaller-RS.exe"
#define MyAutoExe "BURS-Automatizer.exe"
#define MyCliExe "BURS-CLI.exe"

[Setup]
AppId={#MyAppId}
AppName={#MyAppName}
AppVersion={#AppVersion}
AppVerName={#MyAppName} {#AppVersion}
AppPublisher=Yishian Labs
VersionInfoVersion={#AppVersion}.0
VersionInfoProductVersion={#AppVersion}
VersionInfoCompany=Yishian Labs
VersionInfoDescription={#MyAppName} Setup
DefaultDirName={#MyDefaultDir}
DefaultGroupName={#MyAppName}
UsePreviousAppDir=yes
DisableDirPage=auto
DisableProgramGroupPage=yes
AllowNoIcons=yes
PrivilegesRequired=admin
#if UniversalMode == "1"
ArchitecturesAllowed=x64compatible x86 arm64
ArchitecturesInstallIn64BitMode=x64compatible arm64
#elif Arch == "arm64"
ArchitecturesAllowed=arm64
ArchitecturesInstallIn64BitMode=arm64
#elif Arch == "x86"
ArchitecturesAllowed=x86os
ArchitecturesInstallIn64BitMode=
#else
ArchitecturesAllowed=x64os
ArchitecturesInstallIn64BitMode=x64compatible
#endif
WizardStyle=modern dynamic
WizardResizable=no
#ifdef WizardImage
  #if WizardImage != ""
WizardImageFile={#WizardImage}
WizardImageFileDynamicDark={#WizardImage}
WizardSmallImageFile={#WizardImage}
WizardSmallImageFileDynamicDark={#WizardImage}
  #else
WizardImageFile=..\assets\inno\WizardImageFile.png
WizardImageFileDynamicDark=..\assets\inno\WizardImageFileDynamicDark.png
WizardSmallImageFile=..\assets\inno\WizardSmallImageFile.png
WizardSmallImageFileDynamicDark=..\assets\inno\WizardSmallImageFileDynamicDark.png
  #endif
#else
WizardImageFile=..\assets\inno\WizardImageFile.png
WizardImageFileDynamicDark=..\assets\inno\WizardImageFileDynamicDark.png
WizardSmallImageFile=..\assets\inno\WizardSmallImageFile.png
WizardSmallImageFileDynamicDark=..\assets\inno\WizardSmallImageFileDynamicDark.png
#endif
Compression=lzma2/ultra64
SolidCompression=yes
#ifdef SetupIcon
  #if SetupIcon != ""
SetupIconFile={#SetupIcon}
  #else
SetupIconFile=..\assets\icons\app\setup.ico
  #endif
#else
SetupIconFile=..\assets\icons\app\setup.ico
#endif
Uninstallable=yes
UninstallDisplayIcon={app}\{#MyUiExe},1
UninstallDisplayName={#MyAppName}
OutputDir={#OutputDir}
OutputBaseFilename={#OutputBaseFilename}
ShowLanguageDialog=yes
UsePreviousLanguage=yes
CloseApplications=yes
CloseApplicationsFilter=BUninstaller-RS*.exe,BURS-CLI*.exe,BURS-Automatizer*.exe,bcu-ui*.exe,bcu-cli*.exe,bcu-automatizer*.exe

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"
Name: "german"; MessagesFile: "compiler:Languages\German.isl"
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "portuguese"; MessagesFile: "compiler:Languages\Portuguese.isl"
Name: "brazilianportuguese"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[CustomMessages]
english.UpdatePrompt=An older version (%1 v%2) is already installed.%nDo you want to update to version %3?
spanish.UpdatePrompt=Ya hay una versión anterior instalada (%1 v%2).%n¿Deseas actualizar a la versión %3?
german.UpdatePrompt=Eine ältere Version (%1 v%2) ist bereits installiert.%nMöchten Sie auf Version %3 aktualisieren?
french.UpdatePrompt=Une version antérieure (%1 v%2) est déjà installée.%nVoulez-vous mettre à jour vers la version %3 ?
portuguese.UpdatePrompt=Já existe uma versão anterior instalada (%1 v%2).%nPretende atualizar para a versão %3?
brazilianportuguese.UpdatePrompt=Já há uma versão anterior instalada (%1 v%2).%nDeseja atualizar para a versão %3?

english.ReinstallPrompt=%1 v%2 is already installed on this PC.%nDo you want to reinstall or repair the current installation?
spanish.ReinstallPrompt=%1 v%2 ya está instalado en este equipo.%n¿Deseas reinstalar o reparar la instalación actual?
german.ReinstallPrompt=%1 v%2 ist bereits auf diesem PC installiert.%nMöchten Sie die aktuelle Installation neu installieren oder reparieren?
french.ReinstallPrompt=%1 v%2 est déjà installé sur cet ordinateur.%nVoulez-vous réinstaller ou réparer l'installation actuelle ?
portuguese.ReinstallPrompt=%1 v%2 já está instalado neste computador.%nPretende reinstalar ou reparar a instalação atual?
brazilianportuguese.ReinstallPrompt=%1 v%2 já está instalado neste computador.%nDeseja reinstalar ou reparar a instalação atual?

english.DowngradePrompt=A newer version (%1 v%2) is already installed.%nDo you want to continue anyway with version %3?
spanish.DowngradePrompt=Ya tienes instalada una versión más reciente (%1 v%2).%n¿Deseas continuar de todas formas con la versión %3?
german.DowngradePrompt=Eine neuere Version (%1 v%2) ist bereits installiert.%nMöchten Sie trotzdem mit Version %3 fortfahren?
french.DowngradePrompt=Une version plus récente (%1 v%2) est déjà installée.%nVoulez-vous tout de même continuer avec la version %3 ?
portuguese.DowngradePrompt=Já está instalada uma versão mais recente (%1 v%2).%nPretende continuar mesmo assim com a versão %3?
brazilianportuguese.DowngradePrompt=Já há uma versão mais recente instalada (%1 v%2).%nDeseja continuar mesmo assim com a versão %3?

english.UninstallExePrefix=Uninstall
spanish.UninstallExePrefix=Desinstalar
german.UninstallExePrefix=Deinstallieren
french.UninstallExePrefix=Désinstaller
portuguese.UninstallExePrefix=Desinstalar
brazilianportuguese.UninstallExePrefix=Desinstalar

[Files]
#if UniversalMode == "1"
Source: "{#PayloadUiExeArm64}"; DestDir: "{app}"; DestName: "{#MyUiExe}"; Check: IsArm64; Flags: ignoreversion
Source: "{#PayloadAutoExeArm64}"; DestDir: "{app}"; DestName: "{#MyAutoExe}"; Check: IsArm64; Flags: ignoreversion
Source: "{#PayloadCliExeArm64}"; DestDir: "{app}"; DestName: "{#MyCliExe}"; Check: IsArm64; Flags: ignoreversion

Source: "{#PayloadUiExeX64}"; DestDir: "{app}"; DestName: "{#MyUiExe}"; Check: IsX64Compatible and not IsArm64; Flags: ignoreversion
Source: "{#PayloadAutoExeX64}"; DestDir: "{app}"; DestName: "{#MyAutoExe}"; Check: IsX64Compatible and not IsArm64; Flags: ignoreversion
Source: "{#PayloadCliExeX64}"; DestDir: "{app}"; DestName: "{#MyCliExe}"; Check: IsX64Compatible and not IsArm64; Flags: ignoreversion

Source: "{#PayloadUiExeX86}"; DestDir: "{app}"; DestName: "{#MyUiExe}"; Check: not IsX64Compatible; Flags: ignoreversion
Source: "{#PayloadAutoExeX86}"; DestDir: "{app}"; DestName: "{#MyAutoExe}"; Check: not IsX64Compatible; Flags: ignoreversion
Source: "{#PayloadCliExeX86}"; DestDir: "{app}"; DestName: "{#MyCliExe}"; Check: not IsX64Compatible; Flags: ignoreversion
#else
Source: "{#PayloadUiExe}"; DestDir: "{app}"; DestName: "{#MyUiExe}"; Flags: ignoreversion
Source: "{#PayloadAutoExe}"; DestDir: "{app}"; DestName: "{#MyAutoExe}"; Flags: ignoreversion
Source: "{#PayloadCliExe}"; DestDir: "{app}"; DestName: "{#MyCliExe}"; Flags: ignoreversion
#endif

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Icons]
Name: "{autoprograms}\{#MyAppName}\{#MyAppName}"; Filename: "{app}\{#MyUiExe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyUiExe}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyUiExe}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[Registry]
Root: HKA; Subkey: "Software\Yishian Labs\Bulk Uninstaller RS"; ValueType: string; ValueName: "InstalledBy"; ValueData: "{#InstalledBy}"; Flags: uninsdeletekey
Root: HKA; Subkey: "Software\Yishian Labs\Bulk Uninstaller RS"; ValueType: string; ValueName: "Version"; ValueData: "{#AppVersion}"

[Code]
#ifdef UNICODE
  #define AW "W"
#else
  #define AW "A"
#endif

function SetFileAttributes(lpFileName: string; dwFileAttributes: DWORD): BOOL;
  external 'SetFileAttributes{#AW}@kernel32.dll stdcall';

procedure RunHiddenCmd(const FileName, Params: string);
var
  ResultCode: Integer;
begin
  Exec(ExpandConstant(FileName), Params, '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure StopRunningTargets;
begin
  RunHiddenCmd('{sys}\taskkill.exe', '/IM BUninstaller-RS.exe /F');
  RunHiddenCmd('{sys}\taskkill.exe', '/IM BURS-Automatizer.exe /F');
  RunHiddenCmd('{sys}\taskkill.exe', '/IM BURS-CLI.exe /F');
  RunHiddenCmd('{sys}\taskkill.exe', '/IM bcu-ui.exe /F');
  RunHiddenCmd('{sys}\taskkill.exe', '/IM bcu-automatizer.exe /F');
  RunHiddenCmd('{sys}\taskkill.exe', '/IM bcu-cli.exe /F');
  Sleep(250);
end;

function CompareVersions(const V1, V2: string): Integer;
var
  A, B: string;
  P, N1, N2: Integer;
begin
  A := V1;
  B := V2;
  Result := 0;
  while (Result = 0) and ((A <> '') or (B <> '')) do
  begin
    P := Pos('.', A);
    if P > 0 then begin
      N1 := StrToIntDef(Copy(A, 1, P - 1), 0);
      Delete(A, 1, P);
    end else begin
      N1 := StrToIntDef(A, 0);
      A := '';
    end;

    P := Pos('.', B);
    if P > 0 then begin
      N2 := StrToIntDef(Copy(B, 1, P - 1), 0);
      Delete(B, 1, P);
    end else begin
      N2 := StrToIntDef(B, 0);
      B := '';
    end;

    if N1 < N2 then Result := -1
    else if N1 > N2 then Result := 1;
  end;
end;

function InitializeSetup(): Boolean;
var
  SubKey, InstalledVer, Msg: string;
  Cmp, Resp: Integer;
begin
  Result := True;
  if WizardSilent() then Exit;

  SubKey := 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{#MyAppGuid}_is1';
  InstalledVer := '';
  if not RegQueryStringValue(HKCU, SubKey, 'DisplayVersion', InstalledVer) then
  begin
    if not RegQueryStringValue(HKLM, SubKey, 'DisplayVersion', InstalledVer) then
      InstalledVer := '';
  end;
  if InstalledVer = '' then Exit;

  Cmp := CompareVersions(InstalledVer, '{#AppVersion}');
  if Cmp < 0 then
  begin
    Msg := FmtMessage(CustomMessage('UpdatePrompt'), ['{#MyAppName}', InstalledVer, '{#AppVersion}']);
    Resp := MsgBox(Msg, mbConfirmation, MB_YESNO);
    if Resp <> IDYES then Result := False;
  end
  else if Cmp = 0 then
  begin
    Msg := FmtMessage(CustomMessage('ReinstallPrompt'), ['{#MyAppName}', '{#AppVersion}']);
    Resp := MsgBox(Msg, mbConfirmation, MB_YESNO or MB_DEFBUTTON2);
    if Resp <> IDYES then Result := False;
  end
  else
  begin
    Msg := FmtMessage(CustomMessage('DowngradePrompt'), ['{#MyAppName}', InstalledVer, '{#AppVersion}']);
    Resp := MsgBox(Msg, mbError, MB_YESNO or MB_DEFBUTTON2);
    if Resp <> IDYES then Result := False;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  OldExe, NewExe, OldDat, NewDat, OldMsg, NewMsg, RegKey, UninstName: String;
begin
  if CurStep = ssInstall then
  begin
    StopRunningTargets;
  end
  else if CurStep = ssPostInstall then
  begin
    UninstName := CustomMessage('UninstallExePrefix') + ' {#MyAppName}';

    OldExe := ExpandConstant('{app}\unins000.exe');
    NewExe := ExpandConstant('{app}\') + UninstName + '.exe';
    OldDat := ExpandConstant('{app}\unins000.dat');
    NewDat := ExpandConstant('{app}\') + UninstName + '.dat';
    OldMsg := ExpandConstant('{app}\unins000.msg');
    NewMsg := ExpandConstant('{app}\') + UninstName + '.msg';

    if FileExists(OldExe) and FileExists(OldDat) then
    begin
      if FileExists(NewExe) then DeleteFile(NewExe);
      if FileExists(NewDat) then DeleteFile(NewDat);
      if FileExists(NewMsg) then DeleteFile(NewMsg);

      if RenameFile(OldExe, NewExe) and RenameFile(OldDat, NewDat) then
      begin
        // $2 = FILE_ATTRIBUTE_HIDDEN | $4 = FILE_ATTRIBUTE_SYSTEM
        SetFileAttributes(NewDat, $2 or $4);

        if FileExists(OldMsg) and RenameFile(OldMsg, NewMsg) then
        begin
          SetFileAttributes(NewMsg, $2 or $4);
        end;

        RegKey := 'Software\Microsoft\Windows\CurrentVersion\Uninstall\{#MyAppGuid}_is1';
        RegWriteStringValue(HKA, RegKey, 'UninstallString', '"' + NewExe + '"');
        RegWriteStringValue(HKA, RegKey, 'QuietUninstallString', '"' + NewExe + '" /SILENT');
      end;
    end;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
begin
  if CurUninstallStep = usUninstall then
  begin
    StopRunningTargets;
  end;
end;
