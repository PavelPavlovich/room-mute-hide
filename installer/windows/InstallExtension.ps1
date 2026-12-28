param(
 [string]$Browser,
 [string]$BrowserExe,
 [string]$ExtensionPath
)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName System.Windows.Forms

function FindNamed($root,[string[]]$names,$type) {
 foreach($name in $names) {
  $c=New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::NameProperty,$name,[System.Windows.Automation.PropertyConditionFlags]::IgnoreCase)
  if($type) {
   $t=New-Object System.Windows.Automation.PropertyCondition([System.Windows.Automation.AutomationElement]::ControlTypeProperty,$type)
   $c=New-Object System.Windows.Automation.AndCondition($c,$t)
  }
  $e=$root.FindFirst([System.Windows.Automation.TreeScope]::Descendants,$c)
  if($e){return $e}
 }
 return $null
}
function ClickUI($e) {
 try {$e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke();return} catch {}
 try {$e.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern).Toggle();return} catch {}
 throw "Элемент интерфейса не поддерживает нажатие через UI Automation."
}
function GetWindow($name) {
 $until=(Get-Date).AddSeconds(35)
 while((Get-Date) -lt $until) {
  foreach($p in @(Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object {$_.MainWindowHandle -ne 0})) {
   try {$e=[System.Windows.Automation.AutomationElement]::FromHandle($p.MainWindowHandle);if($e){return @{P=$p;E=$e}}}catch{}
  }
  Start-Sleep -Milliseconds 500
 }
 throw "Не удалось обнаружить окно выбранного браузера."
}
try {
 if(!(Test-Path -LiteralPath $BrowserExe -PathType Leaf)){throw "Файл браузера не найден."}
 if(!(Test-Path -LiteralPath $ExtensionPath -PathType Container)){throw "Папка расширения не найдена."}
 if(!(Test-Path -LiteralPath (Join-Path $ExtensionPath 'manifest.json') -PathType Leaf)){throw "В папке расширения отсутствует manifest.json."}
 $urls=@{chrome='chrome://extensions';edge='edge://extensions';brave='brave://extensions';opera='opera://extensions';vivaldi='vivaldi://extensions';yandex='browser://extensions'}
 if(!$urls.ContainsKey($Browser)){throw "Для этого браузера автоматизация пока не реализована."}
 $procName=[IO.Path]::GetFileNameWithoutExtension($BrowserExe)
 Start-Process -FilePath $BrowserExe -ArgumentList @('--new-window',$urls[$Browser]) | Out-Null
 $w=GetWindow $procName
 $root=[System.Windows.Automation.AutomationElement]::FromHandle($w.P.MainWindowHandle)
 $devNames=@('Developer mode','Режим разработчика','Mode développeur','Entwicklermodus')
 $dev=$null
 $deadline=(Get-Date).AddSeconds(25)
 while((Get-Date) -lt $deadline -and !$dev) {
  $root=[System.Windows.Automation.AutomationElement]::FromHandle($w.P.MainWindowHandle)
  $dev=FindNamed $root $devNames ([System.Windows.Automation.ControlType]::CheckBox)
  if(!$dev){$dev=FindNamed $root $devNames ([System.Windows.Automation.ControlType]::Button)}
  if(!$dev){Start-Sleep -Milliseconds 500}
 }
 if(!$dev){throw "Не найден переключатель «Режим разработчика». Браузер мог изменить интерфейс или не предоставить его через UI Automation."}
 try {
  $state=$dev.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern).Current.ToggleState
  if($state -ne [System.Windows.Automation.ToggleState]::On){ClickUI $dev}
 } catch {ClickUI $dev}
 Start-Sleep -Seconds 2
 $root=[System.Windows.Automation.AutomationElement]::FromHandle($w.P.MainWindowHandle)

 $loadNames=@('Load unpacked','Загрузить распакованное расширение','Загрузить распакованное','Загрузить расширение из папки')
 $load=FindNamed $root $loadNames ([System.Windows.Automation.ControlType]::Button)
 if(!$load){throw "Не найдена кнопка «Загрузить распакованное расширение»."}
 ClickUI $load

 $dialog=$null
 $until=(Get-Date).AddSeconds(15)
 while((Get-Date) -lt $until -and !$dialog) {
  $wins=[System.Windows.Automation.AutomationElement]::RootElement.FindAll([System.Windows.Automation.TreeScope]::Children,[System.Windows.Automation.Condition]::TrueCondition)
  foreach($candidate in $wins) {
   try {if($candidate.Current.Name -match 'Select.*(folder|directory)|Выбор папки|Выберите папку|Выбор каталога'){$dialog=$candidate;break}}catch{}
  }
  if(!$dialog){Start-Sleep -Milliseconds 400}
 }
 if(!$dialog){throw "Браузер не открыл системное окно выбора папки."}

 $dialog.SetFocus()
 [System.Windows.Forms.SendKeys]::SendWait('^l')
 Start-Sleep -Milliseconds 300
 [System.Windows.Forms.SendKeys]::SendWait($ExtensionPath)
 [System.Windows.Forms.SendKeys]::SendWait('{ENTER}')
 Start-Sleep -Seconds 1
 $select=FindNamed $dialog @('Select Folder','Выбрать папку','Выбрать каталог','Открыть') ([System.Windows.Automation.ControlType]::Button)
 if($select){ClickUI $select}else{[System.Windows.Forms.SendKeys]::SendWait('{ENTER}')}
 Start-Sleep -Seconds 2
 [System.Windows.Forms.MessageBox]::Show("Папка расширения передана браузеру. Если браузер покажет запрос подтверждения, проверьте и подтвердите установку.","Room Mute & Hide") | Out-Null
 exit 0
} catch {
 $nl=[Environment]::NewLine
 [System.Windows.Forms.MessageBox]::Show("Автоматическая установка не завершилась:"+$nl+$nl+$($_.Exception.Message)+$nl+$nl+"Откройте страницу расширений и повторите попытку. Установщик не обходил защиту браузера.","Room Mute & Hide — установка") | Out-Null
 exit 1
}
