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

[InstallDelete]
Type: filesandordirs; Name: "{app}\browsers"

[Files]
Source: "..\..\installer-payload\chrome\*"; DestDir: "{app}\browsers\chrome"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('chrome')
Source: "..\..\installer-payload\edge\*"; DestDir: "{app}\browsers\edge"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('edge')
Source: "..\..\installer-payload\brave\*"; DestDir: "{app}\browsers\brave"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('brave')
Source: "..\..\installer-payload\opera\*"; DestDir: "{app}\browsers\opera"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('opera')
Source: "..\..\installer-payload\vivaldi\*"; DestDir: "{app}\browsers\vivaldi"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('vivaldi')
Source: "..\..\installer-payload\yandex\*"; DestDir: "{app}\browsers\yandex"; Flags: ignoreversion recursesubdirs createallsubdirs; Check: IsBrowserSelected('yandex')

Source: "..\..\installer-payload\firefox\room-mute-hide-firefox.xpi"; DestDir: "{app}\browsers\firefox"; Flags: ignoreversion; Check: IsBrowserSelected('firefox')
Source: "..\..\installer-payload\firefox\firefox-signing-status.txt"; DestDir: "{app}\browsers\firefox"; Flags: ignoreversion; Check: IsBrowserSelected('firefox')
[Code]
var
  BrowserPage: TInputOptionWizardPage;
  BrowserKeys: TArrayOfString;
  BrowserPaths: TArrayOfString;
  SelectedBrowser: String;
  SelectedBrowserExe: String;
  ExistingInstall: Boolean;
  FirefoxSigningStatus: String;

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
  ActionText: String;
begin
  if CurStep = ssPostInstall then begin
    PageUrl := 'chrome://extensions';
    if SelectedBrowser = 'edge' then PageUrl := 'edge://extensions';
    if SelectedBrowser = 'brave' then PageUrl := 'brave://extensions';
    if SelectedBrowser = 'opera' then PageUrl := 'opera://extensions';
    if SelectedBrowser = 'vivaldi' then PageUrl := 'vivaldi://extensions';
    if SelectedBrowser = 'yandex' then PageUrl := 'browser://extensions';
    if SelectedBrowser = 'firefox' then PageUrl := 'about:addons';

    // Chromium browsers receive an explicit new-window switch; Firefox uses -new-tab.
    if SelectedBrowser = 'firefox' then
      LaunchParams := '-new-tab "' + PageUrl + '"'
    else
      LaunchParams := '--new-window "' + PageUrl + '"';

    if not ShellExec('', SelectedBrowserExe, LaunchParams, '', SW_SHOWNORMAL, ewNoWait, ErrorCode) then
      MsgBox('Не удалось запустить выбранный браузер. Код ошибки: ' + IntToStr(ErrorCode) + #13#10 + 'Откройте страницу расширений вручную: ' + PageUrl, mbError, MB_OK);

    if ExistingInstall then
      ActionText := 'Файлы расширения обновлены.'
    else
      ActionText := 'Файлы расширения подготовлены.';

    if SelectedBrowser = 'firefox' then begin
      FirefoxSigningStatus := 'UNSIGNED';
      LoadStringFromFile(ExpandConstant('{app}\browsers\firefox\firefox-signing-status.txt'), FirefoxSigningStatus);
      if Pos('SIGNED_BY_MOZILLA', FirefoxSigningStatus) > 0 then
        MsgBox(ActionText + #13#10 + #13#10 +
          'Пакет Firefox подписан Mozilla и подходит для обычной постоянной установки.' + #13#10 +
          'В открытом Firefox выберите «Установить дополнение из файла…», укажите:' + #13#10 +
          ExpandConstant('{app}\browsers\firefox\room-mute-hide-firefox.xpi') + #13#10 +
          'и подтвердите добавление дополнения.',
          mbInformation, MB_OK)
      else
        MsgBox(ActionText + #13#10 + #13#10 +
          'Пакет Firefox пока не подписан Mozilla.' + #13#10 +
          'Обычная постоянная установка недоступна. Этот XPI можно использовать только для временной загрузки через about:debugging.' + #13#10 +
          'Чтобы получить постоянную установку, настройте секреты AMO_JWT_ISSUER и AMO_JWT_SECRET в GitHub Actions и пересоберите установщик.',
          mbInformation, MB_OK);
    end else begin
      MsgBox(ActionText + #13#10 + #13#10 +
        'Открыта страница расширений выбранного браузера.' + #13#10 +
        'Включите «Режим разработчика» и нажмите «Загрузить распакованное расширение» (Load unpacked).' + #13#10 +
        'В окне выбора папки укажите:' + #13#10 +
        ExpandConstant('{app}\browsers\' + SelectedBrowser) + #13#10 + #13#10 +
        'Установщик больше не открывает рядом отдельное окно Проводника.',
        mbInformation, MB_OK);
    end;
  end;
end;
