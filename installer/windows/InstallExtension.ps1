param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('chrome', 'edge', 'brave', 'opera', 'vivaldi', 'yandex')]
    [string]$Browser,

    [Parameter(Mandatory = $true)]
    [string]$BrowserExe,

    [Parameter(Mandatory = $true)]
    [string]$ExtensionPath,

    [switch]$SelfTest
)

$ErrorActionPreference = 'Stop'
$LogPath = Join-Path $PSScriptRoot 'InstallExtension.log'

function Write-InstallLog {
    param([string]$Message)
    try {
        # cmd.exe already redirects this process's stdout/stderr to InstallExtension.log.
        # Avoid opening that same file again with Add-Content: the inherited redirection
        # handle can block a second writer and silently hide every helper diagnostic.
        [Console]::Out.WriteLine(("[{0:yyyy-MM-dd HH:mm:ss.fff}] {1}" -f (Get-Date), $Message))
        [Console]::Out.Flush()
    }
    catch {
        # Logging must never hide the original installer failure.
    }
}

try {
    Write-InstallLog 'HELPER START'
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

    [DllImport("user32.dll")]
    public static extern bool IsWindow(IntPtr hWnd);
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

function Find-NamedElementInBrowserProcesses {
    param(
        [string[]]$ProcessNames,
        [string[]]$Names,
        [System.Windows.Automation.ControlType]$ControlType
    )

    # Chromium/Yandex renderers can expose page controls under renderer HWNDs,
    # not beneath the top-level browser HWND returned by Get-BrowserWindow.
    # Search the desktop UIA tree, restricted to processes belonging to the
    # selected browser executable (including its renderer processes).
    $browserProcesses = @(
        foreach ($processName in $ProcessNames) {
            Get-Process -Name $processName -ErrorAction SilentlyContinue
        }
    ) | Sort-Object Id -Unique

    foreach ($process in $browserProcesses) {
        $processCondition = New-Object System.Windows.Automation.PropertyCondition(
            [System.Windows.Automation.AutomationElement]::ProcessIdProperty,
            [int]$process.Id
        )

        foreach ($name in $Names) {
            $nameCondition = New-Object System.Windows.Automation.PropertyCondition(
                [System.Windows.Automation.AutomationElement]::NameProperty,
                $name,
                [System.Windows.Automation.PropertyConditionFlags]::IgnoreCase
            )

            $condition = New-Object System.Windows.Automation.AndCondition($processCondition, $nameCondition)
            if ($ControlType) {
                $typeCondition = New-Object System.Windows.Automation.PropertyCondition(
                    [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
                    $ControlType
                )
                $condition = New-Object System.Windows.Automation.AndCondition($condition, $typeCondition)
            }

            try {
                $element = [System.Windows.Automation.AutomationElement]::RootElement.FindFirst(
                    [System.Windows.Automation.TreeScope]::Descendants,
                    $condition
                )
                if ($element) { return $element }
            }
            catch {
                # A renderer can disappear while Chromium rebuilds its UIA tree.
            }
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

function Get-TopLevelWindowHandles {
    $result = @()
    $windows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
        [System.Windows.Automation.TreeScope]::Children,
        [System.Windows.Automation.Condition]::TrueCondition
    )
    foreach ($candidate in $windows) {
        try {
            $handle = [int]$candidate.Current.NativeWindowHandle
            if ($handle -ne 0) { $result += $handle }
        }
        catch {}
    }
    return ,$result
}

function Find-FolderPicker {
    param(
        [int]$BrowserProcessId,
        [IntPtr]$BrowserHandle,
        [int[]]$KnownHandles = @(),
        [int]$TimeoutSeconds = 25
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    $titlePattern = '(?i)(select|choose|browse).*(folder|directory|extension)|folder.*(select|browse)|browse for folder|выберите.*(папк|каталог)|выбор.*(папк|каталог)|папка расширения'
    while ((Get-Date) -lt $deadline) {
        $windows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
            [System.Windows.Automation.TreeScope]::Children,
            [System.Windows.Automation.Condition]::TrueCondition
        )
        $foreground = [RoomMuteHideWindowApi]::GetForegroundWindow()
        foreach ($candidate in $windows) {
            try {
                $handle = [int]$candidate.Current.NativeWindowHandle
                # $PID is a read-only automatic PowerShell variable (case-insensitive).
                # Never use $pid for a window's process ID.
                $windowProcessId = [int]$candidate.Current.ProcessId
                $className = [string]$candidate.Current.ClassName
                $title = [string]$candidate.Current.Name
                if ($handle -eq 0 -or $handle -eq [int]$BrowserHandle) { continue }

                $isNew = $KnownHandles -notcontains $handle
                $titleMatch = ($title -match $titlePattern)
                $nativeDialogMatch = ($isNew -and $windowProcessId -eq $BrowserProcessId -and $className -eq '#32770')
                $foregroundDialogMatch = ($isNew -and $foreground -eq [IntPtr]$handle -and $className -match '(?i)(#32770|dialog|window)')
                if ($titleMatch -or $nativeDialogMatch -or $foregroundDialogMatch) {
                    Write-InstallLog ("Диалог-кандидат: title='$title'; class='$className'; pid=$windowProcessId; hwnd=$handle; new=$isNew; foreground=$($foreground -eq [IntPtr]$handle)")
                    return $candidate
                }
            }
            catch {}
        }
        Start-Sleep -Milliseconds 250
    }

    $topWindows = [System.Windows.Automation.AutomationElement]::RootElement.FindAll(
        [System.Windows.Automation.TreeScope]::Children,
        [System.Windows.Automation.Condition]::TrueCondition
    )
    $names = @()
    foreach ($candidate in $topWindows) {
        try {
            $names += ("'{0}' (class={1}, pid={2}, hwnd={3})" -f $candidate.Current.Name, $candidate.Current.ClassName, $candidate.Current.ProcessId, $candidate.Current.NativeWindowHandle)
        }
        catch {}
    }
    Write-InstallLog ("Окна верхнего уровня при поиске диалога: " + ($names -join '; '))
    throw 'После нажатия «Загрузить распакованное» не появилось распознаваемое новое окно выбора папки.'
}
try {
    if ($SelfTest) {
        Write-InstallLog 'SELF-TEST: Windows PowerShell startup and UI Automation assemblies loaded.'
        exit 0
    }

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
    
    # Yandex documents local CRX3 installation through browser://tune and drag-and-drop.
    # Do not automate its Chromium developer-mode UI: its accessibility tree is not
    # exposed reliably and the previous UIA loop wasted up to 50 seconds before failing.
    if ($Browser -eq 'yandex') {
        $crxPath = Join-Path $ExtensionPath 'room-mute-hide-yandex.crx'
        if (-not (Test-Path -LiteralPath $crxPath -PathType Leaf)) {
            throw "Подписанный пакет CRX3 для Яндекс Браузера не найден: $crxPath"
        }

        $crxHeader = [System.IO.File]::ReadAllBytes($crxPath)
        if ($crxHeader.Length -lt 12 -or
            [System.Text.Encoding]::ASCII.GetString($crxHeader, 0, 4) -ne 'Cr24' -or
            [BitConverter]::ToUInt32($crxHeader, 4) -ne 3) {
            throw "Файл Яндекс Браузера не является корректным контейнером CRX3: $crxPath"
        }

        Write-InstallLog "Yandex CRX3 проверен: $crxPath"
        Write-InstallLog 'Открываю browser://tune и выделяю CRX3 в Проводнике.'
        Start-Process -FilePath $BrowserExe -ArgumentList 'browser://tune' | Out-Null
        Start-Sleep -Seconds 2

        $explorerPath = Join-Path $env:WINDIR 'explorer.exe'
        $selectArgument = '/select,"' + $crxPath + '"'
        Start-Process -FilePath $explorerPath -ArgumentList $selectArgument | Out-Null

        [System.Windows.Forms.MessageBox]::Show(
            ("Яндекс Браузер открыт на странице browser://tune, а файл расширения выделен в Проводнике.`r`n`r`n" +
             "Перетащите файл room-mute-hide-yandex.crx из Проводника в окно Яндекс Браузера и подтвердите установку в самом браузере.`r`n`r`n" +
             "Это штатный способ установки локального CRX3, описанный Яндексом. Установка завершится только после подтверждения браузера."),
            'Room Mute & Hide — завершение установки в Яндекс Браузере',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Information
        ) | Out-Null

        Write-InstallLog 'Yandex: browser://tune открыт; CRX3 выделен; требуется штатное перетаскивание и подтверждение пользователя.'
        exit 0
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
        if (-not $developer) {
            $developer = Find-NamedElementInBrowserProcesses -ProcessNames $processNames -Names $developerNames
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
        $loadButton = Find-NamedElementInBrowserProcesses -ProcessNames $processNames -Names $loadNames -ControlType ([System.Windows.Automation.ControlType]::Button)
    }
    if (-not $loadButton) {
        $loadButton = Find-NamedElementInBrowserProcesses -ProcessNames $processNames -Names $loadNames
    }
    if (-not $loadButton) {
        throw "На странице $extensionsUrl не найдена кнопка «Загрузить распакованное расширение»."
    }

    # Snapshot desktop windows BEFORE invoking Load unpacked. The picker is
    # created by that single click; clicking the stale browser element twice can
    # dismiss or replace the picker before we detect it.
    $knownWindowHandles = @(Get-TopLevelWindowHandles)
    $browserProcessId = [int]$window.ProcessId
    $browserHandle = [IntPtr]$window.Handle

    Write-InstallLog 'Кнопка загрузки расширения найдена; нажимаю один раз.'
    Invoke-UIElement -Element $loadButton

    $dialog = Find-FolderPicker -BrowserProcessId $browserProcessId -BrowserHandle $browserHandle -KnownHandles $knownWindowHandles -TimeoutSeconds 25
    $dialogHandle = [IntPtr]$dialog.Current.NativeWindowHandle
    if ($dialogHandle -eq [IntPtr]::Zero) {
        throw 'Окно выбора папки найдено, но Windows не предоставила его HWND.'
    }

    # Never type into the desktop based only on SetFocus(). Confirm the native
    # picker itself is the foreground window before every keyboard operation.
    [void][RoomMuteHideWindowApi]::ShowWindowAsync($dialogHandle, 9)
    [void][RoomMuteHideWindowApi]::SetForegroundWindow($dialogHandle)
    try { $dialog.SetFocus() } catch {}
    Start-Sleep -Milliseconds 350
    if ([RoomMuteHideWindowApi]::GetForegroundWindow() -ne $dialogHandle) {
        throw 'Окно выбора папки найдено, но не стало активным. Ввод остановлен, чтобы не отправить путь в другое приложение.'
    }
    Write-InstallLog "Диалог выбора папки активен: '$($dialog.Current.Name)'; HWND=$dialogHandle"

    # Ctrl+L focuses the location field in the Windows folder picker. Clipboard
    # paste preserves special characters in the installation path.
    [System.Windows.Forms.Clipboard]::SetText($ExtensionPath)
    if ([RoomMuteHideWindowApi]::GetForegroundWindow() -ne $dialogHandle) {
        throw 'Фокус окна выбора папки потерян перед вводом пути.'
    }
    [System.Windows.Forms.SendKeys]::SendWait('^l')
    Start-Sleep -Milliseconds 200
    if ([RoomMuteHideWindowApi]::GetForegroundWindow() -ne $dialogHandle) {
        throw 'Фокус окна выбора папки потерян перед вставкой пути.'
    }
    [System.Windows.Forms.SendKeys]::SendWait('^v')
    Start-Sleep -Milliseconds 250
    if ([RoomMuteHideWindowApi]::GetForegroundWindow() -ne $dialogHandle) {
        throw 'Фокус окна выбора папки потерян до перехода по пути.'
    }
    [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
    Start-Sleep -Seconds 2

    if (-not [RoomMuteHideWindowApi]::IsWindow($dialogHandle)) {
        throw 'Окно выбора папки закрылось при переходе по пути. Невозможно подтвердить, что выбрана нужная папка.'
    }
    if ([RoomMuteHideWindowApi]::GetForegroundWindow() -ne $dialogHandle) {
        throw 'После перехода по пути окно выбора папки потеряло фокус. Подтверждение остановлено.'
    }

    $dialog = [System.Windows.Automation.AutomationElement]::FromHandle($dialogHandle)
    $selectNames = @(
        'Select Folder',
        'Select folder',
        'Select directory',
        'Choose Folder',
        'Выбрать папку',
        'Выбрать каталог',
        'Выбрать папку расширения',
        'Открыть'
    )
    $selectButton = $null
    $buttonDeadline = (Get-Date).AddSeconds(8)
    while ((Get-Date) -lt $buttonDeadline -and -not $selectButton) {
        $selectButton = Find-NamedElement -Root $dialog -Names $selectNames -ControlType ([System.Windows.Automation.ControlType]::Button)
        if (-not $selectButton) { Start-Sleep -Milliseconds 300 }
    }
    if (-not $selectButton) {
        Write-InstallLog 'Кнопка финального подтверждения не представлена в UI Automation; диалог оставлен открытым для ручного нажатия.'
    }
    else {
        Write-InstallLog ("Путь вставлен. Кнопка финального подтверждения найдена: '$($selectButton.Current.Name)'. Ожидаю нажатия пользователем.")
    }

    # The user performs exactly one final confirmation click in the browser-owned
    # picker. Do not synthesize Enter/click here: that previously risked sending a
    # second Enter to the browser after the dialog had already closed.
    $confirmDeadline = (Get-Date).AddSeconds(120)
    while ((Get-Date) -lt $confirmDeadline -and [RoomMuteHideWindowApi]::IsWindow($dialogHandle)) {
        Start-Sleep -Milliseconds 250
    }
    if ([RoomMuteHideWindowApi]::IsWindow($dialogHandle)) {
        throw 'Окно выбора папки осталось открытым. Подтверди выбор папки в самом окне; автоматизация не будет нажимать кнопку за тебя.'
    }
    Write-InstallLog 'Пользователь подтвердил выбор папки; окно выбора закрылось.'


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
        if (-not $card) {
            $card = Find-NamedElementInBrowserProcesses -ProcessNames $processNames -Names @($extensionDisplayName, 'Room Mute & Hide')
        }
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
