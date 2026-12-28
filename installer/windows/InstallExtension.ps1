param(
 [Parameter(Mandatory=$true)][ValidateSet('chrome','edge','brave','opera','vivaldi','yandex','firefox')][string]$Browser,
 [Parameter(Mandatory=$true)][string]$BrowserExe,
 [Parameter(Mandatory=$true)][string]$ExtensionPath,
 [switch]$SelfTest
)
$ErrorActionPreference='Stop'
$LogPath=Join-Path $PSScriptRoot 'InstallExtension.log'
function Write-InstallLog([string]$Message) {
 try { [Console]::Out.WriteLine(("[{0:yyyy-MM-dd HH:mm:ss.fff}] {1}" -f (Get-Date),$Message)); [Console]::Out.Flush() } catch {}
}
function Get-BrowserInfo {
 switch ($Browser) {
  'chrome' { return @{Name='Google Chrome';Url='chrome://extensions/';Kind='chromium'} }
  'edge' { return @{Name='Microsoft Edge';Url='edge://extensions/';Kind='chromium'} }
  'brave' { return @{Name='Brave';Url='brave://extensions/';Kind='chromium'} }
  'opera' { return @{Name='Opera';Url='opera://extensions/';Kind='chromium'} }
  'vivaldi' { return @{Name='Vivaldi';Url='vivaldi://extensions/';Kind='chromium'} }
  'yandex' { return @{Name='Яндекс Браузер';Url='browser://extensions/';Kind='chromium'} }
  'firefox' { return @{Name='Mozilla Firefox';Url='about:addons';Kind='firefox'} }
 }
}
try {
 Write-InstallLog 'HELPER START'
 Write-InstallLog "Browser=$Browser; BrowserExe=$BrowserExe; ExtensionPath=$ExtensionPath"
 Add-Type -AssemblyName System.Windows.Forms
 Add-Type -AssemblyName System.Drawing
 if ($SelfTest) { if ($PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1) { throw ('Self-test requires Windows PowerShell 5.1; found ' + $PSVersionTable.PSVersion) }; Write-InstallLog ('SELF-TEST: Windows PowerShell ' + $PSVersionTable.PSVersion + '; WinForms dependencies loaded.'); exit 0 }
 if (-not (Test-Path -LiteralPath $BrowserExe -PathType Leaf)) { throw "Исполняемый файл браузера не найден: $BrowserExe" }
 if (-not (Test-Path -LiteralPath $ExtensionPath -PathType Container)) { throw "Папка пакета расширения не найдена: $ExtensionPath" }
 $info=Get-BrowserInfo
 $desktop=[Environment]::GetFolderPath([Environment+SpecialFolder]::DesktopDirectory)
 if ([string]::IsNullOrWhiteSpace($desktop)) { throw 'Не удалось определить Рабочий стол.' }
 $targetRoot=Join-Path $desktop 'Room Mute & Hide'
 $targetPath=Join-Path $targetRoot $Browser
 New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
 if (Test-Path -LiteralPath $targetPath) { Remove-Item -LiteralPath $targetPath -Recurse -Force }
 New-Item -ItemType Directory -Path $targetPath -Force | Out-Null
 $nl=[Environment]::NewLine
 $steps=New-Object 'System.Collections.Generic.List[object]'
 $steps.Add(@{Title='Файлы расширения подготовлены';Body=("Пакет скопирован в папку на Рабочем столе:"+$nl+$targetPath+$nl+$nl+'Не перемещайте и не удаляйте эту папку, пока используете расширение.')})
 if ($Browser -eq 'firefox') {
  $xpi=Join-Path $ExtensionPath 'room-mute-hide-firefox.xpi'
  if (-not (Test-Path -LiteralPath $xpi -PathType Leaf)) { throw "Не найден Firefox XPI: $xpi" }
  Copy-Item -LiteralPath $xpi -Destination (Join-Path $targetPath 'room-mute-hide-firefox.xpi') -Force
  if (Test-Path -LiteralPath (Join-Path $ExtensionPath 'firefox-signed.marker')) {
   $steps.Add(@{Title='Откройте дополнения Firefox';Body='На странице about:addons откройте меню управления дополнениями и выберите «Установить дополнение из файла…».'})
   $steps.Add(@{Title='Выберите файл расширения';Body=("Выберите файл:"+$nl+(Join-Path $targetPath 'room-mute-hide-firefox.xpi')+$nl+$nl+'Подтвердите установку, если Firefox покажет запрос.')})
   $steps.Add(@{Title='Проверьте установку';Body='Убедитесь, что Room Mute & Hide появился в списке расширений и включён.'})
  } else {
   $manifest=Join-Path $ExtensionPath 'manifest.json'
   if (Test-Path -LiteralPath $manifest) { Copy-Item -LiteralPath $manifest -Destination (Join-Path $targetPath 'manifest.json') -Force }
   $steps.Add(@{Title='Откройте отладку дополнений';Body='Откройте about:debugging#/runtime/this-firefox и нажмите «Загрузить временное дополнение…».'})
   $steps.Add(@{Title='Выберите manifest.json';Body=("Выберите файл room-mute-hide-firefox.xpi в папке:"+$nl+$targetPath+$nl+$nl+'Важно: неподписанный пакет загружается временно и отключается после перезапуска Firefox. Это ограничение Firefox.')})
   $steps.Add(@{Title='Проверьте временную установку';Body='Убедитесь, что Room Mute & Hide появился в списке временных дополнений. После перезапуска его потребуется загрузить снова.'})
  }
 } else {
  Get-ChildItem -LiteralPath $ExtensionPath -Force | Copy-Item -Destination $targetPath -Recurse -Force
  $steps.Add(@{Title='Откройте страницу расширений';Body=("Открыта страница "+$info.Url+". Перейдите на эту вкладку, если браузер открыл её в фоне.")})
  $steps.Add(@{Title='Включите режим разработчика';Body='Найдите переключатель «Режим разработчика» / Developer mode и включите его.'})
  $steps.Add(@{Title='Загрузите распакованное расширение';Body=("Нажмите «Загрузить распакованное» / «Load unpacked» и выберите папку:"+$nl+$targetPath+$nl+$nl+'Выберите папку, внутри которой находится manifest.json.')})
  $steps.Add(@{Title='Проверьте установку';Body='Убедитесь, что карточка Room Mute & Hide появилась на странице расширений и расширение включено. Если появилась ошибка, сохраните её текст для диагностики.'})
 }
 $form=New-Object System.Windows.Forms.Form
 $form.Text='Room Mute & Hide — мастер установки'
 $form.StartPosition='CenterScreen';$form.Size=New-Object Drawing.Size(720,570);$form.MinimumSize=New-Object Drawing.Size(720,570)
 $form.FormBorderStyle=[Windows.Forms.FormBorderStyle]::FixedDialog;$form.MaximizeBox=$false;$form.ControlBox=$false;$form.BackColor=[Drawing.Color]::FromArgb(245,247,250)
 $form.Font=New-Object Drawing.Font('Segoe UI',10)
 $header=New-Object Windows.Forms.Label;$header.Text="Установка для $($info.Name)";$header.Font=New-Object Drawing.Font('Segoe UI',17,[Drawing.FontStyle]::Bold)
 $header.Location=New-Object Drawing.Point(28,20);$header.Size=New-Object Drawing.Size(650,40);$form.Controls.Add($header)
 $subtitle=New-Object Windows.Forms.Label;$subtitle.Text='Выполняйте шаги по порядку. Мастер не нажимает кнопки браузера вместо вас.'
 $subtitle.Location=New-Object Drawing.Point(30,65);$subtitle.Size=New-Object Drawing.Size(650,28);$form.Controls.Add($subtitle)
 $bar=New-Object Windows.Forms.ProgressBar;$bar.Location=New-Object Drawing.Point(30,105);$bar.Size=New-Object Drawing.Size(650,12);$bar.Maximum=$steps.Count;$form.Controls.Add($bar)
 $count=New-Object Windows.Forms.Label;$count.Location=New-Object Drawing.Point(30,128);$count.Size=New-Object Drawing.Size(650,24);$form.Controls.Add($count)
 $heading=New-Object Windows.Forms.Label;$heading.Location=New-Object Drawing.Point(30,160);$heading.Size=New-Object Drawing.Size(650,34)
 $heading.Font=New-Object Drawing.Font('Segoe UI',14,[Drawing.FontStyle]::Bold);$form.Controls.Add($heading)
 $picture=New-Object Windows.Forms.PictureBox;$picture.Location=New-Object Drawing.Point(30,205);$picture.Size=New-Object Drawing.Size(650,125)
 $picture.BackColor=[Drawing.Color]::FromArgb(230,237,246);$picture.SizeMode=[Windows.Forms.PictureBoxSizeMode]::CenterImage
 $bmp=New-Object Drawing.Bitmap(620,105);$g=[Drawing.Graphics]::FromImage($bmp);$g.Clear([Drawing.Color]::FromArgb(230,237,246))
 $font=New-Object Drawing.Font('Segoe UI',18,[Drawing.FontStyle]::Bold);$brush=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(48,103,166))
 $g.DrawString('ROOM MUTE & HIDE',$font,$brush,28,18);$small=New-Object Drawing.Font('Segoe UI',11);$g.DrawString('ПОШАГОВАЯ УСТАНОВКА  •  '+$info.Name,$small,$brush,30,58)
 $g.Dispose();$font.Dispose();$small.Dispose();$brush.Dispose();$picture.Image=$bmp;$form.Controls.Add($picture)
 $body=New-Object Windows.Forms.TextBox;$body.Location=New-Object Drawing.Point(30,345);$body.Size=New-Object Drawing.Size(650,105)
 $body.Multiline=$true;$body.ReadOnly=$true;$body.BorderStyle=[Windows.Forms.BorderStyle]::None;$body.BackColor=$form.BackColor
 $body.Font=New-Object Drawing.Font('Segoe UI',10);$body.ScrollBars=[Windows.Forms.ScrollBars]::Vertical;$form.Controls.Add($body)
 $back=New-Object Windows.Forms.Button;$back.Text='← Назад';$back.Location=New-Object Drawing.Point(30,480);$back.Size=New-Object Drawing.Size(120,38);$back.Enabled=$false;$form.Controls.Add($back)
 $next=New-Object Windows.Forms.Button;$next.Text='Выполнил →';$next.Location=New-Object Drawing.Point(535,480);$next.Size=New-Object Drawing.Size(145,38)
 $next.BackColor=[Drawing.Color]::FromArgb(42,112,190);$next.ForeColor=[Drawing.Color]::White;$next.FlatStyle=[Windows.Forms.FlatStyle]::Flat;$form.Controls.Add($next)
 $script:stepIndex=0
 $render={
  $s=$steps[$script:stepIndex];$count.Text="ШАГ $($script:stepIndex+1) ИЗ $($steps.Count)";$heading.Text=$s.Title;$body.Text=$s.Body
  $bar.Value=$script:stepIndex;$back.Enabled=($script:stepIndex -gt 0)
  if ($script:stepIndex -eq ($steps.Count-1)) {$next.Text='Завершить ✓'} else {$next.Text='Выполнил →'}
  $newBitmap=New-Object Drawing.Bitmap(620,105)
  $canvas=[Drawing.Graphics]::FromImage($newBitmap)
  $canvas.Clear([Drawing.Color]::FromArgb(230,237,246))
  $accent=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(42,112,190))
  $textBrush=New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(39,53,70))
  $numberFont=New-Object Drawing.Font('Segoe UI',22,[Drawing.FontStyle]::Bold)
  $stepFont=New-Object Drawing.Font('Segoe UI',13,[Drawing.FontStyle]::Bold)
  $canvas.FillEllipse($accent,18,22,58,58)
  $canvas.DrawString([string]($script:stepIndex+1),$numberFont,[Drawing.Brushes]::White,34,32)
  $canvas.DrawString('ИНСТРУКЦИЯ ДЛЯ '+$info.Name.ToUpperInvariant(),$stepFont,$accent,96,24)
  $canvas.DrawString($s.Title,$stepFont,$textBrush,96,55)
  $canvas.Dispose();$accent.Dispose();$textBrush.Dispose();$numberFont.Dispose();$stepFont.Dispose()
  $oldImage=$picture.Image;$picture.Image=$newBitmap;if($oldImage){$oldImage.Dispose()}
 }
 $back.Add_Click({if($script:stepIndex -gt 0){$script:stepIndex--;&$render}})
 $next.Add_Click({
  Write-InstallLog ("WIZARD: step {0}/{1} confirmed" -f ($script:stepIndex+1),$steps.Count)
  if($script:stepIndex -lt ($steps.Count-1)){$script:stepIndex++;&$render}else{$form.DialogResult=[Windows.Forms.DialogResult]::OK;$form.Close()}
 })
 $render.Invoke()
 if ($Browser -ne 'firefox') {
  $arguments=$info.Url
  if ($Browser -eq 'opera') { $arguments=$info.Url }
  Start-Process -FilePath $BrowserExe -ArgumentList $arguments | Out-Null
 } else {
  $firefoxUrl=if (Test-Path -LiteralPath (Join-Path $ExtensionPath 'firefox-signed.marker')) {'about:addons'} else {'about:debugging#/runtime/this-firefox'}
  Start-Process -FilePath $BrowserExe -ArgumentList $firefoxUrl | Out-Null
 }
 Write-InstallLog "WIZARD: browser=$Browser; target=$targetPath; steps=$($steps.Count)"
 $null=$form.ShowDialog()
 if($picture.Image){$picture.Image.Dispose()};$form.Dispose()
 Write-InstallLog 'WIZARD: closed.'
 exit 0
} catch {
 Write-InstallLog ("ERROR: "+$_.Exception.Message);Write-InstallLog ("STACK: "+$_.ScriptStackTrace)
 try {[Windows.Forms.MessageBox]::Show(("Не удалось запустить мастер установки."+[Environment]::NewLine+[Environment]::NewLine+$_.Exception.Message+[Environment]::NewLine+"Журнал: "+$LogPath),'Room Mute & Hide — ошибка',[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Error)|Out-Null} catch {}
 exit 1
}
