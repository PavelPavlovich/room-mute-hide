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
Uninstallable=yes
CloseApplications=no
ArchitecturesInstallIn64BitMode=x64

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Files]
Source: "..\..\installer-payload\chrome\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('chrome')
Source: "..\..\installer-payload\edge\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('edge')
Source: "..\..\installer-payload\brave\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('brave')
Source: "..\..\installer-payload\opera\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('opera')
Source: "..\..\installer-payload\vivaldi\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('vivaldi')
Source: "..\..\installer-payload\yandex\*"; DestDir: "{app}\extension"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('yandex')

[Code]
var
  BrowserPage: TInputOptionWizardPage;
  BrowserKeys: TArrayOfString;
  BrowserPaths: TArrayOfString;
  SelectedBrowser: String;
  SelectedBrowserExe: String;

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
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe', '', Candidate) then Result := Candidate;
    if (Result = '') and RegQueryStringValue(HKLM, 'Software\Microsoft\Windows\CurrentVersion\App Paths\chrome.exe', '', Candidate) then Result := Candidate;
    if Result = '' then begin
      Candidate := Local + '\Google\Chrome\Application\chrome.exe';
      if FileExists(Candidate) then Result := Candidate;
      Candidate := PF + '\Google\Chrome\Application\chrome.exe';
      if (Result = '') and FileExists(Candidate) then Result := Candidate;
    end;
  end else if Key = 'edge' then begin
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe', '', Candidate) then Result := Candidate;
    if (Result = '') and RegQueryStringValue(HKLM, 'Software\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe', '', Candidate) then Result := Candidate;
    if Result = '' then begin
      Candidate := PF + '\Microsoft\Edge\Application\msedge.exe';
      if FileExists(Candidate) then Result := Candidate;
      Candidate := PF86 + '\Microsoft\Edge\Application\msedge.exe';
      if (Result = '') and FileExists(Candidate) then Result := Candidate;
    end;
  end else if Key = 'brave' then begin
    if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\App Paths\brave.exe', '', Candidate) then Result := Candidate;
    if (Result = '') and RegQueryStringValue(HKLM, 'Software\Microsoft\Windows\CurrentVersion\App Paths\brave.exe', '', Candidate) then Result := Candidate;
    if Result = '' then begin
      Candidate := Local + '\BraveSoftware\Brave-Browser\Application\brave.exe';
      if FileExists(Candidate) then Result := Candidate;
      Candidate := PF + '\BraveSoftware\Brave-Browser\Application\brave.exe';
      if (Result = '') and FileExists(Candidate) then Result := Candidate;
    end;
  end else if Key = 'opera' then begin
    Candidate := Local + '\Programs\Opera\opera.exe';
    if FileExists(Candidate) then Result := Candidate;
    Candidate := PF + '\Opera\launcher.exe';
    if (Result = '') and FileExists(Candidate) then Result := Candidate;
  end else if Key = 'vivaldi' then begin
    Candidate := Local + '\Vivaldi\Application\vivaldi.exe';
    if FileExists(Candidate) then Result := Candidate;
    Candidate := PF + '\Vivaldi\Application\vivaldi.exe';
    if (Result = '') and FileExists(Candidate) then Result := Candidate;
  end else if Key = 'yandex' then begin
    Candidate := Local + '\Yandex\YandexBrowser\Application\browser.exe';
    if FileExists(Candidate) then Result := Candidate;
    Candidate := Local + '\YandexBrowser\Application\browser.exe';
    if (Result = '') and FileExists(Candidate) then Result := Candidate;
    Candidate := PF + '\Yandex\YandexBrowser\Application\browser.exe';
    if (Result = '') and FileExists(Candidate) then Result := Candidate;
    if Result = '' then
      if RegQueryStringValue(HKCU, 'Software\Microsoft\Windows\CurrentVersion\App Paths\browser.exe', '', Candidate) then Result := Candidate;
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
begin
  BrowserPage := CreateInputOptionPage(wpSelectDir,
    'Выбор браузера',
    'Выберите браузер, в который нужно установить Room Mute & Hide.',
    'Установщик автоматически нашёл следующие браузеры на этом компьютере:',
    True, False);
  AddDetectedBrowser('yandex', 'Яндекс Браузер');
  AddDetectedBrowser('chrome', 'Google Chrome');
  AddDetectedBrowser('edge', 'Microsoft Edge');
  AddDetectedBrowser('brave', 'Brave');
  AddDetectedBrowser('opera', 'Opera');
  AddDetectedBrowser('vivaldi', 'Vivaldi');
  if GetArrayLength(BrowserKeys) > 0 then
    BrowserPage.SelectedValueIndex := 0;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (BrowserPage <> nil) and (CurPageID = BrowserPage.ID) then begin
    if GetArrayLength(BrowserKeys) = 0 then begin
      MsgBox('Поддерживаемые Chromium-браузеры не обнаружены. Установите браузер и запустите установщик снова.', mbError, MB_OK);
      Result := False;
    end else begin
      SelectedBrowser := BrowserKeys[BrowserPage.SelectedValueIndex];
      SelectedBrowserExe := BrowserPaths[BrowserPage.SelectedValueIndex];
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
begin
  if CurStep = ssPostInstall then begin
    PageUrl := 'chrome://extensions';
    if SelectedBrowser = 'edge' then PageUrl := 'edge://extensions';
    if SelectedBrowser = 'brave' then PageUrl := 'brave://extensions';
    if SelectedBrowser = 'opera' then PageUrl := 'opera://extensions';
    if SelectedBrowser = 'vivaldi' then PageUrl := 'vivaldi://extensions';
    if SelectedBrowser = 'yandex' then PageUrl := 'browser://extensions';

    ShellExec('', SelectedBrowserExe, '--new-window "' + PageUrl + '"', '', SW_SHOWNORMAL, ewNoWait, ErrorCode);
    ShellExec('open', ExpandConstant('{app}\extension'), '', '', SW_SHOWNORMAL, ewNoWait, ErrorCode);
    MsgBox('Файлы расширения подготовлены. Остался один обязательный шаг в браузере:' + #13#10 + #13#10 +
      '1. Включите «Режим разработчика» на открывшейся странице.' + #13#10 +
      '2. Нажмите «Загрузить распакованное расширение».' + #13#10 +
      '3. Выберите открытую папку extension.' + #13#10 + #13#10 +
      'Это ограничение безопасности браузеров; установщик не может выполнить этот шаг вместо вас.',
      mbInformation, MB_OK);
  end;
end;
