#include "version.issinc"

[Setup]
AppId={{A8F0D8C1-6F4A-4E28-9D8B-2D2A5E9A41C7}
AppName=Room Mute & Hide
AppVersion={#AppVersion}
AppPublisher=Room Mute & Hide
DefaultDirName={localappdata}\Programs\Room Mute & Hide
DefaultGroupName=Room Mute & Hide
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=Room-Mute-Hide-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\..\dist\room-mute-hide.ico
UninstallDisplayIcon={app}\room-mute-hide.ico
Uninstallable=yes
CloseApplications=no
ArchitecturesInstallIn64BitMode=x64

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[InstallDelete]
Type: filesandordirs; Name: "{app}\browsers"

[UninstallDelete]
; Explicitly remove the runtime-created diagnostic log during uninstall.
Type: files; Name: "{app}\InstallExtension.log"

[Files]
Source: "..\..\dist\room-mute-hide.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\installer-payload\chrome\*"; DestDir: "{app}\browsers\chrome"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('chrome')
Source: "..\..\installer-payload\edge\*"; DestDir: "{app}\browsers\edge"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('edge')
Source: "..\..\installer-payload\brave\*"; DestDir: "{app}\browsers\brave"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('brave')
Source: "..\..\installer-payload\opera\*"; DestDir: "{app}\browsers\opera"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('opera')
Source: "..\..\installer-payload\vivaldi\*"; DestDir: "{app}\browsers\vivaldi"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('vivaldi')
Source: "..\..\installer-payload\yandex\*"; DestDir: "{app}\browsers\yandex"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('yandex')

Source: "..\..\installer-payload\firefox\room-mute-hide-firefox.xpi"; DestDir: "{app}\browsers\firefox"; Flags: ignoreversion; Check: IsBrowserSelected('firefox')
Source: "InstallExtension.ps1"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\\..\\installer-payload\\firefox\\firefox-signed.marker"; DestDir: "{app}\\browsers\\firefox"; Flags: ignoreversion skipifsourcedoesntexist; Check: IsBrowserSelected('firefox')
[Code]
var
  BrowserPage: TInputOptionWizardPage;
  BrowserKeys: TArrayOfString;
  BrowserPaths: TArrayOfString;
  SelectedBrowser: String;
  SelectedBrowserExe: String;
  ExistingInstall: Boolean;

function ExistingFile(Path: String): String;
begin
  Result := '';
  if FileExists(Path) then Result := Path;
end;

function RegistryAppPath(ExeName: String): String;
var
  Candidate: String;
  Key: String;
begin
  Result := '';
  Key := 'Software\Microsoft\Windows\CurrentVersion\App Paths\' + ExeName;
  if RegQueryStringValue(HKCU, Key, '', Candidate) and FileExists(Candidate) then Result := Candidate;
  if (Result = '') and RegQueryStringValue(HKLM, Key, '', Candidate) and FileExists(Candidate) then Result := Candidate;
  if (Result = '') and RegQueryStringValue(HKLM32, Key, '', Candidate) and FileExists(Candidate) then Result := Candidate;
end;

function FindBrowserPath(Key: String): String;
var
  Candidate: String;
  Local: String;
  PF: String;
  PF86: String;
begin
  Result := '';
  Local := ExpandConstant('{localappdata}');
  PF := ExpandConstant('{autopf}');
  PF86 := ExpandConstant('{autopf32}');

  if Key = 'chrome' then begin
    Result := RegistryAppPath('chrome.exe');
    if Result = '' then Result := ExistingFile(Local + '\Google\Chrome\Application\chrome.exe');
    if Result = '' then Result := ExistingFile(PF + '\Google\Chrome\Application\chrome.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Google\Chrome\Application\chrome.exe');
  end else if Key = 'edge' then begin
    Result := RegistryAppPath('msedge.exe');
    if Result = '' then Result := ExistingFile(PF + '\Microsoft\Edge\Application\msedge.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Microsoft\Edge\Application\msedge.exe');
    if Result = '' then Result := ExistingFile(Local + '\Microsoft\Edge\Application\msedge.exe');
  end else if Key = 'brave' then begin
    Result := RegistryAppPath('brave.exe');
    if Result = '' then Result := ExistingFile(Local + '\BraveSoftware\Brave-Browser\Application\brave.exe');
    if Result = '' then Result := ExistingFile(PF + '\BraveSoftware\Brave-Browser\Application\brave.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\BraveSoftware\Brave-Browser\Application\brave.exe');
  end else if Key = 'opera' then begin
    Result := RegistryAppPath('launcher.exe');
    if Result = '' then Result := ExistingFile(Local + '\Programs\Opera\launcher.exe');
    if Result = '' then Result := ExistingFile(Local + '\Programs\Opera\opera.exe');
    if Result = '' then Result := ExistingFile(PF + '\Opera\launcher.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Opera\launcher.exe');
    if Result = '' then Result := ExistingFile(Local + '\Programs\Opera GX\launcher.exe');
    if Result = '' then Result := ExistingFile(PF + '\Opera GX\launcher.exe');
  end else if Key = 'vivaldi' then begin
    Result := RegistryAppPath('vivaldi.exe');
    if Result = '' then Result := ExistingFile(Local + '\Vivaldi\Application\vivaldi.exe');
    if Result = '' then Result := ExistingFile(Local + '\Programs\Vivaldi\Application\vivaldi.exe');
    if Result = '' then Result := ExistingFile(PF + '\Vivaldi\Application\vivaldi.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Vivaldi\Application\vivaldi.exe');
  end else if Key = 'firefox' then begin
    Result := RegistryAppPath('firefox.exe');
    if Result = '' then Result := ExistingFile(Local + '\Mozilla Firefox\firefox.exe');
    if Result = '' then Result := ExistingFile(PF + '\Mozilla Firefox\firefox.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Mozilla Firefox\firefox.exe');
  end else if Key = 'yandex' then begin
    Result := RegistryAppPath('browser.exe');
    if Result = '' then Result := ExistingFile(Local + '\Yandex\YandexBrowser\Application\browser.exe');
    if Result = '' then Result := ExistingFile(Local + '\Programs\Yandex\YandexBrowser\Application\browser.exe');
    if Result = '' then Result := ExistingFile(Local + '\YandexBrowser\Application\browser.exe');
    if Result = '' then Result := ExistingFile(PF + '\Yandex\YandexBrowser\Application\browser.exe');
    if Result = '' then Result := ExistingFile(PF86 + '\Yandex\YandexBrowser\Application\browser.exe');
  end;
end;

procedure AddDetectedBrowser(Key, DisplayName: String);
var
  Path: String;
  N: Integer;
begin
  Path := FindBrowserPath(Key);
  if Path <> '' then begin
    N := GetArrayLength(BrowserKeys);
    SetArrayLength(BrowserKeys, N + 1);
    SetArrayLength(BrowserPaths, N + 1);
    BrowserKeys[N] := Key;
    BrowserPaths[N] := Path;
    BrowserPage.Add(DisplayName);
  end;
end;

procedure InitializeWizard;
var
  Description: String;
begin
  ExistingInstall := False;
  BrowserPage := CreateInputOptionPage(wpSelectDir,
    'Выбор браузера',
    'Выберите браузер, в который нужно установить Room Mute & Hide.',
    'Установщик проверяет реестр Windows и стандартные каталоги установки. Обнаруженные браузеры:',
    True, False);

  AddDetectedBrowser('yandex', 'Яндекс Браузер');
  AddDetectedBrowser('firefox', 'Mozilla Firefox');
  AddDetectedBrowser('chrome', 'Google Chrome');
  AddDetectedBrowser('edge', 'Microsoft Edge');
  AddDetectedBrowser('brave', 'Brave');
  AddDetectedBrowser('opera', 'Opera');
  AddDetectedBrowser('vivaldi', 'Vivaldi');

  if GetArrayLength(BrowserKeys) > 0 then
    BrowserPage.SelectedValueIndex := 0;

  BrowserPage.Description := 'После выбора браузера установщик подготовит файлы расширения.';
end;

procedure CurPageChanged(CurPageID: Integer);
var
  Description: String;
begin
  if (BrowserPage <> nil) and (CurPageID = BrowserPage.ID) then begin
    ExistingInstall := FileExists(ExpandConstant('{app}\browsers\' + SelectedBrowser + '\manifest.json')) or FileExists(ExpandConstant('{app}\browsers\firefox\room-mute-hide-firefox.xpi'));
    if ExistingInstall then
      Description := 'Найдена ранее подготовленная папка расширения. При продолжении установщик обновит её файлы до версии ' + '{#AppVersion}' + '.'
    else
      Description := 'После выбора браузера установщик подготовит файлы расширения.';
    BrowserPage.Description := Description;
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (BrowserPage <> nil) and (CurPageID = BrowserPage.ID) then begin
    if GetArrayLength(BrowserKeys) = 0 then begin
      MsgBox('Поддерживаемые браузеры не обнаружены. Проверьте установку браузера или переустановите его в стандартный каталог.', mbError, MB_OK);
      Result := False;
    end else begin
      SelectedBrowser := BrowserKeys[BrowserPage.SelectedValueIndex];
      SelectedBrowserExe := BrowserPaths[BrowserPage.SelectedValueIndex];
      ExistingInstall := FileExists(ExpandConstant('{app}\browsers\' + SelectedBrowser + '\manifest.json')) or
        FileExists(ExpandConstant('{app}\browsers\firefox\room-mute-hide-firefox.xpi'));
      if ExistingInstall then
        Result := MsgBox('Обнаружена существующая установка Room Mute & Hide.' + #13#10 +
          'Обновить файлы расширения до версии ' + '{#AppVersion}' + '?', mbConfirmation, MB_YESNO) = IDYES;
    end;
  end;
end;

function IsBrowserSelected(Key: String): Boolean;
begin
  Result := (SelectedBrowser <> '') and (SelectedBrowser = Key);
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ErrorCode: Integer;
  PageUrl: String;
  LaunchParams: String;
  PowerShellParams: String;
  HelperPath: String;
  LogPath: String;
  CommandLine: String;
  CmdPath: String;
begin
  if CurStep = ssPostInstall then begin
    if SelectedBrowser = 'firefox' then begin
      PageUrl := 'about:addons';
      LaunchParams := '-new-tab "' + PageUrl + '"';
      if not ShellExec('', SelectedBrowserExe, LaunchParams, '', SW_SHOWNORMAL, ewNoWait, ErrorCode) then
        MsgBox('Не удалось запустить Firefox. Код ошибки: ' + IntToStr(ErrorCode), mbError, MB_OK);
      if FileExists(ExpandConstant('{app}\browsers\firefox\firefox-signed.marker')) then
        MsgBox('Пакет Firefox подписан Mozilla. В Firefox откройте меню дополнений, выберите «Установить дополнение из файла…», укажите:' + #13#10 +
          ExpandConstant('{app}\browsers\firefox\room-mute-hide-firefox.xpi') + #13#10 +
          'и подтвердите установку. Автоматический выбор XPI в Firefox пока не реализован.',
          mbInformation, MB_OK)
      else
        MsgBox('Пакет Firefox не подписан Mozilla, поэтому обычная постоянная установка недоступна. Сейчас доступна только временная загрузка через about:debugging.' + #13#10 +
          'Для постоянной установки настройте AMO_JWT_ISSUER и AMO_JWT_SECRET в GitHub Actions и пересоберите установщик.',
          mbInformation, MB_OK);
    end else begin
      HelperPath := ExpandConstant('{app}\InstallExtension.ps1');
      LogPath := ExpandConstant('{app}\InstallExtension.log');
      CmdPath := ExpandConstant('{sys}\cmd.exe');
      PowerShellParams := '-NoLogo -NoProfile -ExecutionPolicy Bypass -STA -File "' + HelperPath + '"' +
        ' -Browser "' + SelectedBrowser + '"' +
        ' -BrowserExe "' + SelectedBrowserExe + '"' +
        ' -ExtensionPath "' + ExpandConstant('{app}\browsers\' + SelectedBrowser) + '"';
      CommandLine := '/D /S /C ""powershell.exe" ' + PowerShellParams +
        ' >> "' + LogPath + '" 2>&1"';
      SaveStringToFile(LogPath,
        '[' + GetDateTimeString('yyyy-mm-dd hh:nn:ss', '-', ':') + '] INSTALLER: запуск PowerShell helper' + #13#10, True);
      if not ShellExec('', CmdPath, CommandLine, ExpandConstant('{app}'), SW_HIDE, ewWaitUntilTerminated, ErrorCode) then begin
        SaveStringToFile(LogPath,
          'INSTALLER ERROR: не удалось запустить cmd.exe для PowerShell helper; code=' + IntToStr(ErrorCode) + #13#10, True);
        MsgBox('Не удалось запустить помощник автоматической установки. Код ошибки: ' + IntToStr(ErrorCode), mbError, MB_OK);
      end else begin
        SaveStringToFile(LogPath,
          'INSTALLER: PowerShell завершился; exit code=' + IntToStr(ErrorCode) + #13#10, True);
        if ErrorCode <> 0 then
          MsgBox('Помощник автоматической установки завершился с ошибкой.' + #13#10 + 'Журнал: ' + LogPath, mbError, MB_OK);
      end;
    end;
  end;
end;
