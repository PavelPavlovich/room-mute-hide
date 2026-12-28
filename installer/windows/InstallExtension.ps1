param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('chrome', 'edge', 'brave', 'opera', 'vivaldi', 'yandex')]
    [string]$Browser,

    [Parameter(Mandatory = $true)]
    [string]$BrowserExe,

    [Parameter(Mandatory = $true)]
    [string]$ExtensionPath
)

$ErrorActionPreference = 'Stop'
$LogPath = Join-Path $PSScriptRoot 'InstallExtension.log'

function Write-InstallLog {
    param([string]$Message)
    try {
        Add-Content -LiteralPath $LogPath -Value ("[{0:yyyy-MM-dd HH:mm:ss.fff}] {1}" -f (Get-Date), $Message) -Encoding UTF8
    }
    catch {
        # Logging must never hide the original installer failure.
    }
}

try {
    Set-Content -LiteralPath $LogPath -Value ("[{0:yyyy-MM-dd HH:mm:ss.fff}] START" -f (Get-Date)) -Encoding UTF8
    Write-InstallLog "Параметры: Browser=$Browser; BrowserExe=$BrowserExe; ExtensionPath=$ExtensionPath"
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes

    if (-not ('RoomMuteHideWindowApi' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class RoomMuteHideWindowApi
{
    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);
}
'@
    }
}
catch {
    $initError = $_
    Write-InstallLog ("INIT ERROR: " + $initError.Exception.Message)
    Write-InstallLog ("INIT STACK: " + $initError.ScriptStackTrace)
    try {
        [System.Windows.Forms.MessageBox]::Show(
            ("Не удалось запустить компоненты помощника установки.`r`n`r`n" +
             $initError.Exception.Message + "`r`n`r`nЖурнал: " + $LogPath),
            'Room Mute & Hide — ошибка запуска помощника',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Error
        ) | Out-Null
    }
    catch {}
    exit 1
}

function Find-NamedElement {
    param(
        [System.Windows.Automation.AutomationElement]$Root,
        [string[]]$Names,
        [System.Windows.Automation.ControlType]$ControlType
    )

    foreach ($name in $Names) {
        $nameCondition = New-Object System.Windows.Automation.PropertyCondition(
            [System.Windows.Automation.AutomationElement]::NameProperty,
            $name,
            [System.Windows.Automation.PropertyConditionFlags]::IgnoreCase
        )

        $condition = $nameCondition
        if ($ControlType) {
            $typeCondition = New-Object System.Windows.Automation.PropertyCondition(
                [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
                $ControlType
            )
            $condition = New-Object System.Windows.Automation.AndCondition($nameCondition, $typeCondition)
        }

        try {
            $element = $Root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $condition)
            if ($element) { return $element }
        }
        catch {
            # Chromium can rebuild its accessibility tree while the page is loading.
        }
    }

    return $null
}

function Invoke-UIElement {
    param([System.Windows.Automation.AutomationElement]$Element)

    try {
        $pattern = $Element.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
        $pattern.Invoke()
        return
    }
    catch {
        # Toggle controls expose TogglePattern instead of InvokePattern.
    }

    try {
        $pattern = $Element.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        $pattern.Toggle()
        return
    }
    catch {
        throw 'Элемент интерфейса найден, но браузер не предоставил способ нажать его через UI Automation.'
    }
}

function Get-BrowserWindow {
    param([string[]]$ProcessNames, [int]$TimeoutSeconds = 30)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $processes = @(
            foreach ($name in $ProcessNames) {
                Get-Process -Name $name -ErrorAction SilentlyContinue
            }
        ) | Sort-Object Id -Unique
        $processIds = @($processes | ForEach-Object { [uint32]$_.Id })

        $foreground = [RoomMuteHideWindowApi]::GetForegroundWindow()
        if ($foreground -ne [IntPtr]::Zero) {
            [uint32]$foregroundPid = 0
            [void][RoomMuteHideWindowApi]::GetWindowThreadProcessId($foreground, [ref]$foregroundPid)
            if ($processIds -contains $foregroundPid) {
                try {
                    $element = [System.Windows.Automation.AutomationElement]::FromHandle($foreground)
                    if ($element) {
                        return @{ Handle = $foreground; Element = $element; ProcessId = $foregroundPid }
                    }
                }
                catch {}
            }
        }

        foreach ($process in ($processes | Where-Object { $_.MainWindowHandle -ne 0 } | Sort-Object StartTime -Descending)) {
            try {
                $handle = $process.MainWindowHandle
                $element = [System.Windows.Automation.AutomationElement]::FromHandle($handle)
                if ($element) {
                    return @{ Handle = $handle; Element = $element; ProcessId = [uint32]$process.Id }
                }
            }
            catch {}
        }

        Start-Sleep -Milliseconds 400
    }

    throw "Не удалось получить видимое окно процессов браузера '$($ProcessNames -join ', ')'."
}

function Focus-BrowserWindow {
    param($Window)

    [void][RoomMuteHideWindowApi]::ShowWindowAsync($Window.Handle, 9)
    [void][RoomMuteHideWindowApi]::SetForegroundWindow($Window.Handle)
    Start-Sleep -Milliseconds 500

    $foreground = [RoomMuteHideWindowApi]::GetForegroundWindow()
    if ($foreground -ne $Window.Handle) {
        [void][RoomMuteHideWindowApi]::SetForegroundWindow($Window.Handle)
        Start-Sleep -Milliseconds 500
    }

    $foreground = [RoomMuteHideWindowApi]::GetForegroundWindow()
    if ($foreground -ne $Window.Handle) {
        throw 'Не удалось перевести выбранное окно браузера на передний план. Ввод с клавиатуры остановлен, чтобы не отправить команды в другое приложение.'
    }
}

function Find-FolderPicker {
    param([int]$TimeoutSeconds = 20)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $titlePattern = '(?i)(select|choose|browse).*(folder|directory|extension)|folder.*(select|browse)|browse for folder|выберите.*(папк|каталог)|выбор.*(папк|каталог)|папка расширения'

    while ((Get-Date) -lt $deadline) {
        $windows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
            [System.Windows.Automation.TreeScope]::Children,
            [System.Windows.Automation.Condition]::TrueCondition
        )

        foreach ($window in $windows) {
            try {
                if ($window.Current.Name -match $titlePattern) {
                    return $window
                }
            }
            catch {}
        }

        Start-Sleep -Milliseconds 300
    }

    $topWindows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
        [System.Windows.Automation.TreeScope]::Children,
        [System.Windows.Automation.Condition]::TrueCondition
    )
    $names = @()
    foreach ($candidate in $topWindows) {
        try {
            $names += ("'{0}' (class={1}, pid={2})" -f $candidate.Current.Name, $candidate.Current.ClassName, $candidate.Current.ProcessId)
        }
        catch {}
    }
    Write-InstallLog ("Окна верхнего уровня при поиске диалога: " + ($names -join '; '))
    throw 'Не удалось распознать системный диалог выбора папки. Список доступных окон записан в журнал.'
}

try {
    Write-InstallLog 'Инициализация завершена; проверка браузера и пакета.'
    if (-not (Test-Path -LiteralPath $BrowserExe -PathType Leaf)) {
        throw "Исполняемый файл браузера не найден: $BrowserExe"
    }

    if (-not (Test-Path -LiteralPath $ExtensionPath -PathType Container)) {
        throw "Папка расширения не найдена: $ExtensionPath"
    }

    $manifestPath = Join-Path $ExtensionPath 'manifest.json'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        throw "В выбранной папке нет manifest.json: $ExtensionPath"
    }

    $urls = @{
        chrome  = 'chrome://extensions/'
        edge    = 'edge://extensions/'
        brave   = 'brave://extensions/'
        opera   = 'opera://extensions/'
        vivaldi = 'vivaldi://extensions/'
        yandex  = 'browser://extensions/'
    }
    $extensionsUrl = $urls[$Browser]
    $processNames = switch ($Browser) {
        'chrome'  { @('chrome') }
        'edge'    { @('msedge') }
        'brave'   { @('brave') }
        'opera'   { @('opera', 'launcher') }
        'vivaldi' { @('vivaldi') }
        'yandex'  { @('browser') }
    }
    if (-not $processNames -or $processNames.Count -eq 0) {
        throw "Не задано имя процесса для браузера '$Browser'."
    }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $extensionDisplayName = [string]$manifest.name
    if ([string]::IsNullOrWhiteSpace($extensionDisplayName)) {
        throw "В manifest.json отсутствует имя расширения: $manifestPath"
    }

    Write-InstallLog "Проверки пройдены; процессы браузера: $($processNames -join ', '); запускаю: $BrowserExe -> $extensionsUrl"
    # First ask the selected browser to open a fresh window at its extension manager.
    # A Chromium single-instance process may forward this request to an already-running
    # browser and exit, so the process returned by Start-Process is not used as the window.
    Start-Process -FilePath $BrowserExe -ArgumentList @('--new-window', $extensionsUrl) | Out-Null

    $window = Get-BrowserWindow -ProcessNames $processNames
    Write-InstallLog "Окно браузера найдено; HWND=$($window.Handle); PID=$($window.ProcessId)"
    Focus-BrowserWindow -Window $window

    # Explicitly navigate the selected browser's foreground window. This also covers
    # the single-instance case where the initial launcher process immediately exits.
    [System.Windows.Forms.SendKeys]::SendWait('^l')
    Start-Sleep -Milliseconds 150
    [System.Windows.Forms.SendKeys]::SendWait($extensionsUrl)
    [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
    Start-Sleep -Seconds 4
    Write-InstallLog "Переход на страницу расширений выполнен: $extensionsUrl"

    $window = Get-BrowserWindow -ProcessNames $processNames
    Focus-BrowserWindow -Window $window
    $root = [System.Windows.Automation.AutomationElement]::FromHandle($window.Handle)

    $developerNames = @(
        'Developer mode',
        'Режим разработчика',
        'Mode développeur',
        'Entwicklermodus'
    )

    $developer = $null
    $deadline = (Get-Date).AddSeconds(25)
    while ((Get-Date) -lt $deadline -and -not $developer) {
        $root = [System.Windows.Automation.AutomationElement]::FromHandle($window.Handle)
        $developer = Find-NamedElement -Root $root -Names $developerNames -ControlType ([System.Windows.Automation.ControlType]::CheckBox)
        if (-not $developer) {
            $developer = Find-NamedElement -Root $root -Names $developerNames -ControlType ([System.Windows.Automation.ControlType]::Button)
        }
        if (-not $developer) {
            $developer = Find-NamedElement -Root $root -Names $developerNames
        }
        if (-not $developer) { Start-Sleep -Milliseconds 500 }
    }

    if (-not $developer) {
        throw "Страница $extensionsUrl открыта, но переключатель «Режим разработчика» не найден в UI Automation."
    }
    Write-InstallLog 'Переключатель режима разработчика найден.'

    $isEnabled = $false
    try {
        $togglePattern = $developer.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
        $isEnabled = ($togglePattern.Current.ToggleState -eq [System.Windows.Automation.ToggleState]::On)
    }
    catch {
        # If the control does not expose its state, use its click action once.
    }

    if (-not $isEnabled) {
        Invoke-UIElement -Element $developer
        Start-Sleep -Seconds 2
    }

    $root = [System.Windows.Automation.AutomationElement]::FromHandle($window.Handle)
    $loadNames = @(
        'Load unpacked',
        'Загрузить распакованное расширение',
        'Загрузить распакованное',
        'Загрузить расширение из папки'
    )

    $loadButton = Find-NamedElement -Root $root -Names $loadNames -ControlType ([System.Windows.Automation.ControlType]::Button)
    if (-not $loadButton) {
        $loadButton = Find-NamedElement -Root $root -Names $loadNames
    }
    if (-not $loadButton) {
        throw "На странице $extensionsUrl не найдена кнопка «Загрузить распакованное расширение»."
    }

    Write-InstallLog 'Кнопка загрузки расширения найдена; нажимаю.'
    Invoke-UIElement -Element $loadButton

    $dialog = Find-FolderPicker -TimeoutSeconds 20
    Write-InstallLog "Системный диалог выбора папки найден: $($dialog.Current.Name)"
    $dialog.SetFocus()
    Start-Sleep -Milliseconds 250

    # Clipboard paste avoids SendKeys interpreting characters such as %, + or braces
    # in a Windows username or installation path as keyboard modifiers.
    [System.Windows.Forms.Clipboard]::SetText($ExtensionPath)
    [System.Windows.Forms.SendKeys]::SendWait('^l')
    Start-Sleep -Milliseconds 250
    [System.Windows.Forms.SendKeys]::SendWait('^v')
    Start-Sleep -Milliseconds 250
    [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
    Start-Sleep -Seconds 1

    $selectNames = @(
        'Select Folder',
        'Select folder',
        'Выбрать папку',
        'Выбрать каталог',
        'Открыть'
    )
    $selectButton = Find-NamedElement -Root $dialog -Names $selectNames -ControlType ([System.Windows.Automation.ControlType]::Button)
    if ($selectButton) {
        Invoke-UIElement -Element $selectButton
    }
    else {
        # In some Windows folder pickers Enter confirms the current folder.
        [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
    }

    # Leave the browser visible on its extensions page; do not replace the requested
    # browser workflow with a success/instruction popup.
    Start-Sleep -Seconds 3
    $window = Get-BrowserWindow -ProcessNames $processNames
    Focus-BrowserWindow -Window $window

    # A closed folder picker is not proof of installation. Confirm that the browser
    # actually exposes the extension card before reporting success.
    $installed = $false
    $verifyDeadline = (Get-Date).AddSeconds(25)
    while ((Get-Date) -lt $verifyDeadline -and -not $installed) {
        $root = [System.Windows.Automation.AutomationElement]::FromHandle($window.Handle)
        $card = Find-NamedElement -Root $root -Names @($extensionDisplayName, 'Room Mute & Hide')
        if ($card) { $installed = $true; break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $installed) {
        throw "Папка была выбрана, но карточка расширения '$extensionDisplayName' не появилась на странице браузера. Установка не подтверждена."
    }

    Write-InstallLog "SUCCESS: браузер показал карточку расширения '$extensionDisplayName'; сценарий завершён."
    exit 0
}
catch {
    Write-InstallLog ("ERROR: " + $_.Exception.Message)
    Write-InstallLog ("STACK: " + $_.ScriptStackTrace)
    $message = @(
        'Автоматическая установка не завершилась.',
        '',
        $_.Exception.Message,
        '',
        "Браузер: $Browser",
        "Страница расширений: $($urls[$Browser])",
        "Папка расширения: $ExtensionPath",
        "Журнал: $LogPath",
        '',
        'Защита браузера не обходилась. Исправьте указанную проблему и повторите установку.'
    ) -join [Environment]::NewLine

    [System.Windows.Forms.MessageBox]::Show(
        $message,
        'Room Mute & Hide — установка',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    ) | Out-Null
    exit 1
}
