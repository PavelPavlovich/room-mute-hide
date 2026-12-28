param(
 [Parameter(Mandatory=$true)][ValidateSet('chrome','edge','brave','opera','vivaldi','yandex','firefox')][string]$Browser,
 [Parameter(Mandatory=$true)][string]$BrowserExe,
 [Parameter(Mandatory=$true)][string]$ExtensionPath,
 [string]$PackageVersion='unknown',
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
 $targetPath=[System.IO.Path]::GetFullPath($ExtensionPath)
 if ($Browser -eq 'firefox') {
  if (-not (Test-Path -LiteralPath (Join-Path $targetPath 'room-mute-hide-firefox.xpi') -PathType Leaf)) { throw "Не найден Firefox XPI в выбранной папке: $targetPath" }
 } elseif (-not (Test-Path -LiteralPath (Join-Path $targetPath 'manifest.json') -PathType Leaf)) {
  throw "В выбранной папке не найден manifest.json: $targetPath"
 }
 $nl=[Environment]::NewLine
 $steps=New-Object 'System.Collections.Generic.List[object]'
 $steps.Add(@{Title='Папка расширения подготовлена';Body=("Файлы находятся в выбранной папке установки:"+$nl+$targetPath+$nl+$nl+'Это фактический путь, выбранный на предыдущем шаге установщика. Мастер не создаёт вторую копию на Рабочем столе.')})
 if ($Browser -eq 'firefox') {
  $steps.Add(@{Title='Откройте Firefox вручную';Body=('Сначала самостоятельно запустите Firefox. Мастер не запускает браузер и не открывает вкладки автоматически.'+$nl+$nl+'Когда Firefox будет открыт, вернитесь в это окно мастера и нажмите «Выполнил». На следующем шаге вы вручную откроете страницу дополнений.')})
  $xpi=Join-Path $ExtensionPath 'room-mute-hide-firefox.xpi'
  if (-not (Test-Path -LiteralPath $xpi -PathType Leaf)) { throw "Не найден Firefox XPI: $xpi" }
  if (Test-Path -LiteralPath (Join-Path $ExtensionPath 'firefox-signed.marker')) {
   $steps.Add(@{Title='Откройте дополнения Firefox';Body='На странице about:addons откройте меню управления дополнениями и выберите «Установить дополнение из файла…».'})
   $steps.Add(@{Title='Выберите файл расширения';Body=("Выберите файл:"+$nl+(Join-Path $targetPath 'room-mute-hide-firefox.xpi')+$nl+$nl+'Подтвердите установку, если Firefox покажет запрос.')})
   $steps.Add(@{Title='Проверьте установку';Body='Убедитесь, что Room Mute & Hide появился в списке расширений и включён.'})
   $steps.Add(@{Title='Обновите страницу Whereby';Body='Вернитесь на вкладку с комнатой Whereby и нажмите Ctrl+R. После обновления расширение начнёт работать.'})
  } else {
   $steps.Add(@{Title='Откройте отладку дополнений';Body='Откройте about:debugging#/runtime/this-firefox и нажмите «Загрузить временное дополнение…».'})
   $steps.Add(@{Title='Выберите файл XPI';Body=("В окне выбора укажите файл расширения:"+$nl+(Join-Path $targetPath 'room-mute-hide-firefox.xpi')+$nl+$nl+'Неподписанное дополнение загружается временно и отключается после перезапуска Firefox. Это ограничение Firefox.')})
   $steps.Add(@{Title='Проверьте временную установку';Body='Убедитесь, что Room Mute & Hide появился в списке временных дополнений. После перезапуска его потребуется загрузить снова.'})
   $steps.Add(@{Title='Обновите страницу Whereby';Body='Обязательно вернитесь на вкладку с открытой комнатой Whereby и обновите страницу клавишей Ctrl+R или кнопкой обновления браузера. Только после этого АнтиРыжий начнёт работать в текущей комнате.'})
  }
 } else {
  $steps.Add(@{Title='Откройте браузер вручную';Body=('Самостоятельно запустите '+$info.Name+'. Если браузер уже открыт, переключитесь на его окно.'+$nl+$nl+'Важно: мастер не запускает браузер и не открывает вкладки автоматически. После запуска браузера вернитесь в это окно мастера и нажмите «Выполнил».')})
 $steps.Add(@{Title='Вручную откройте страницу расширений';Body=("Выполните действия по порядку — мастер не откроет страницу за вас:"+$nl+$nl+'1. Нажмите синюю кнопку «СКОПИРОВАТЬ АДРЕС» внизу этого окна.'+$nl+'2. Переключитесь в браузер и откройте новую вкладку: Ctrl+T или кнопка «+».'+$nl+'3. Перейдите в адресную строку: Ctrl+L или щёлкните по ней мышью.'+$nl+'4. Вставьте адрес: Ctrl+V или щёлкните правой кнопкой мыши в адресной строке и выберите «Вставить».'+$nl+'5. Нажмите Enter и дождитесь загрузки страницы расширений.'+$nl+'6. Вернитесь в мастер и только после этого нажмите «Выполнил».'+$nl+$nl+'Адрес этого браузера: '+$info.Url)})
  $steps.Add(@{Title='Включите режим разработчика';Body='Найдите переключатель «Режим разработчика» / Developer mode и включите его.'})
  $steps.Add(@{Title='Выберите папку установки расширения';Body=("Если карточка Room Mute & Hide уже загружена именно из этой папки, нажмите на карточке кнопку перезагрузки (значок круглой стрелки)."+$nl+$nl+"Если карточки нет или она загружена из другого места, удалите только старую карточку, затем нажмите «Загрузить распакованное» / «Load unpacked»."+$nl+$nl+"В окне выбора папки последовательно перейдите по фактическому пути ниже. Откройте именно конечную папку браузера, не ZIP и не родительскую папку:"+$nl+$targetPath+$nl+$nl+"В выбранной папке должен непосредственно находиться manifest.json. Выделите эту папку и нажмите «Выбор папки» / «Select Folder». Не выбирайте папку другого браузера и не оставляйте две карточки одной версии.")})
  $steps.Add(@{Title='Проверьте версию и включение';Body=("Убедитесь, что Room Mute & Hide включено. Откройте настройки через правый щелчок по значку АнтиРыжего и пункт «Открыть настройки АнтиРыжего»: под названием должна отображаться версия "+$PackageVersion+". Если указана другая версия, браузер всё ещё загружает другую папку. Сверьте путь и перезагрузите правильную карточку. Если появилась ошибка, сохраните её текст для диагностики. Левый щелчок по значку на панели включает или выключает расширение: цветной значок с красным знаком STOP означает, что оно включено; серый значок без перечёркивания — выключено.")})
  $steps.Add(@{Title='Обновите страницу Whereby';Body='Обязательно вернитесь на вкладку с открытой комнатой Whereby и обновите страницу клавишей Ctrl+R или кнопкой обновления браузера. Только после этого АнтиРыжий начнёт работать в текущей комнате.'})
 }
 $form=New-Object System.Windows.Forms.Form
 $form.Text='Room Mute & Hide — мастер установки'
 $form.StartPosition='CenterScreen';$form.Size=New-Object Drawing.Size(940,720)
 $form.MinimumSize=New-Object Drawing.Size(940,720);$form.FormBorderStyle=[Windows.Forms.FormBorderStyle]::FixedDialog
 $form.MaximizeBox=$false;$form.BackColor=[Drawing.Color]::FromArgb(245,245,247)
 $form.Font=New-Object Drawing.Font('Segoe UI',10)
 $sidebar=New-Object Windows.Forms.Panel
 $sidebar.Location=New-Object Drawing.Point(0,0);$sidebar.Size=New-Object Drawing.Size(218,680)
 $sidebar.BackColor=[Drawing.Color]::FromArgb(29,29,31);$form.Controls.Add($sidebar)
 $brand=New-Object Windows.Forms.Label
 $brand.Text='АнтиРыжий';$brand.ForeColor=[Drawing.Color]::White
 $brand.Font=New-Object Drawing.Font('Segoe UI',19,[Drawing.FontStyle]::Bold)
 $brand.Location=New-Object Drawing.Point(25,34);$brand.Size=New-Object Drawing.Size(175,40);$sidebar.Controls.Add($brand)
 $brandSub=New-Object Windows.Forms.Label
 $brandSub.Text='INSTALLATION WIZARD';$brandSub.ForeColor=[Drawing.Color]::FromArgb(174,174,178)
 $brandSub.Font=New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
 $brandSub.Location=New-Object Drawing.Point(27,108);$brandSub.Size=New-Object Drawing.Size(175,22);$sidebar.Controls.Add($brandSub)
 $sideTitle=New-Object Windows.Forms.Label
 $sideTitle.Text='ПЛАН УСТАНОВКИ';$sideTitle.ForeColor=[Drawing.Color]::FromArgb(174,174,178)
 $sideTitle.Font=New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold)
 $sideTitle.Location=New-Object Drawing.Point(27,178);$sideTitle.Size=New-Object Drawing.Size(175,22);$sidebar.Controls.Add($sideTitle)
 $sideSteps=New-Object Windows.Forms.Label
 $sideSteps.Text=('01   Подготовка файлов'+[Environment]::NewLine+[Environment]::NewLine+'02   Запуск браузера'+[Environment]::NewLine+[Environment]::NewLine+'03   Страница расширений'+[Environment]::NewLine+[Environment]::NewLine+'04   Режим разработчика'+[Environment]::NewLine+[Environment]::NewLine+'05   Обновление / загрузка'+[Environment]::NewLine+[Environment]::NewLine+'06   Проверка версии'+[Environment]::NewLine+[Environment]::NewLine+'07   Обновление Whereby')
 $sideSteps.ForeColor=[Drawing.Color]::FromArgb(245,245,247);$sideSteps.Font=New-Object Drawing.Font('Segoe UI',9)
 $sideSteps.Location=New-Object Drawing.Point(27,216);$sideSteps.Size=New-Object Drawing.Size(178,240);$sidebar.Controls.Add($sideSteps)
 $sideNote=New-Object Windows.Forms.Label
 $sideNote.Text=('Установка бесплатная.'+[Environment]::NewLine+[Environment]::NewLine+'Мастер показывает действия,'+[Environment]::NewLine+'а управление браузером остаётся у вас.')
 $sideNote.ForeColor=[Drawing.Color]::FromArgb(174,174,178);$sideNote.Font=New-Object Drawing.Font('Segoe UI',8)
 $sideNote.Location=New-Object Drawing.Point(27,555);$sideNote.Size=New-Object Drawing.Size(178,90);$sidebar.Controls.Add($sideNote)
 $contentX=250
 $header=New-Object Windows.Forms.Label
 $header.Text="Установка для $($info.Name)";$header.Font=New-Object Drawing.Font('Segoe UI',21,[Drawing.FontStyle]::Bold)
 $header.ForeColor=[Drawing.Color]::FromArgb(29,29,31);$header.Location=New-Object Drawing.Point($contentX,30)
 $header.Size=New-Object Drawing.Size(650,42);$form.Controls.Add($header)
 $subtitle=New-Object Windows.Forms.Label
 $subtitle.Text='Пять минут — и расширение готово. Следуйте подсказкам на каждом шаге.'
 $subtitle.ForeColor=[Drawing.Color]::FromArgb(110,110,115);$subtitle.Location=New-Object Drawing.Point($contentX,78)
 $subtitle.Size=New-Object Drawing.Size(650,28);$form.Controls.Add($subtitle)
 $count=New-Object Windows.Forms.Label
 $count.ForeColor=[Drawing.Color]::FromArgb(0,122,255);$count.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold)
 $count.Location=New-Object Drawing.Point($contentX,125);$count.Size=New-Object Drawing.Size(210,24);$form.Controls.Add($count)
 $bar=New-Object Windows.Forms.ProgressBar
 $bar.Location=New-Object Drawing.Point($contentX,151);$bar.Size=New-Object Drawing.Size(650,7)
 $bar.Style=[Windows.Forms.ProgressBarStyle]::Continuous;$bar.Maximum=$steps.Count;$bar.Minimum=0;$form.Controls.Add($bar)
 $heading=New-Object Windows.Forms.Label
 $heading.Location=New-Object Drawing.Point($contentX,181);$heading.Size=New-Object Drawing.Size(650,36)
 $heading.Font=New-Object Drawing.Font('Segoe UI',16,[Drawing.FontStyle]::Bold);$heading.ForeColor=[Drawing.Color]::FromArgb(29,29,31);$form.Controls.Add($heading)
 $picture=New-Object Windows.Forms.Panel
 $picture.Location=New-Object Drawing.Point($contentX,226);$picture.Size=New-Object Drawing.Size(650,245)
 $picture.BackColor=[Drawing.Color]::FromArgb(255,255,255);$picture.BorderStyle=[Windows.Forms.BorderStyle]::FixedSingle;$form.Controls.Add($picture)
 $body=New-Object Windows.Forms.TextBox
 $body.Location=New-Object Drawing.Point($contentX,488);$body.Size=New-Object Drawing.Size(650,91)
 $body.Multiline=$true;$body.ReadOnly=$true;$body.BorderStyle=[Windows.Forms.BorderStyle]::None
 $body.BackColor=[Drawing.Color]::FromArgb(245,245,247);$body.ForeColor=[Drawing.Color]::FromArgb(29,29,31)
 $body.Font=New-Object Drawing.Font('Segoe UI',10);$body.ScrollBars=[Windows.Forms.ScrollBars]::Vertical;$form.Controls.Add($body)
 $browserHint=New-Object Windows.Forms.Label
 $browserHint.Location=New-Object Drawing.Point($contentX,585);$browserHint.Size=New-Object Drawing.Size(650,28)
 $browserHint.ForeColor=[Drawing.Color]::FromArgb(110,110,115);$browserHint.Font=New-Object Drawing.Font('Segoe UI',8);$form.Controls.Add($browserHint)
 $copyUrl=New-Object Windows.Forms.Button
 $copyUrl.Text='▣  СКОПИРОВАТЬ АДРЕС';$copyUrl.Location=New-Object Drawing.Point($contentX,620)
 $copyUrl.Size=New-Object Drawing.Size(178,38);$copyUrl.FlatStyle=[Windows.Forms.FlatStyle]::Flat
 $copyUrl.FlatAppearance.BorderSize=0;$copyUrl.BackColor=[Drawing.Color]::FromArgb(0,122,255)
 $copyUrl.ForeColor=[Drawing.Color]::White;$copyUrl.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold);$form.Controls.Add($copyUrl)
 $addressBox=New-Object Windows.Forms.TextBox
 $addressBox.Location=New-Object Drawing.Point(438,620);$addressBox.Size=New-Object Drawing.Size(260,38)
 $addressBox.Text=[string]$info.Url;$addressBox.ReadOnly=$true;$addressBox.TabStop=$true
 $addressBox.BorderStyle=[Windows.Forms.BorderStyle]::FixedSingle;$addressBox.BackColor=[Drawing.Color]::FromArgb(232,240,254)
 $addressBox.ForeColor=[Drawing.Color]::FromArgb(20,55,100);$addressBox.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold);$form.Controls.Add($addressBox)
 $back=New-Object Windows.Forms.Button
 $back.Text='←  Назад';$back.Location=New-Object Drawing.Point(706,620);$back.Size=New-Object Drawing.Size(88,38)
 $back.Enabled=$false;$back.FlatStyle=[Windows.Forms.FlatStyle]::Flat;$back.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(210,210,215)
 $back.BackColor=[Drawing.Color]::White;$back.ForeColor=[Drawing.Color]::FromArgb(29,29,31);$form.Controls.Add($back)
 $next=New-Object Windows.Forms.Button
 $next.Text='Выполнил  →';$next.Location=New-Object Drawing.Point(802,620);$next.Size=New-Object Drawing.Size(98,38)
 $next.BackColor=[Drawing.Color]::FromArgb(0,122,255);$next.ForeColor=[Drawing.Color]::White
 $next.FlatStyle=[Windows.Forms.FlatStyle]::Flat;$next.FlatAppearance.BorderSize=0
 $next.Font=New-Object Drawing.Font('Segoe UI',9,[Drawing.FontStyle]::Bold);$form.Controls.Add($next)
 $script:stepIndex=0;$script:visualType='files';$script:browserLabel=$info.Name;$script:browserUrl=$info.Url;$script:browserKey=$Browser
 $picture.Add_Paint({
  param($sender,$e)
  $g=$e.Graphics;$g.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.Clear([Drawing.Color]::FromArgb(240,240,242))
  $white=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(255,255,255));$navy=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(29,29,31))
  $muted=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(110,110,115));$blue=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(0,122,255))
  $pale=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(232,232,237));$green=[Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(52,199,89))
  $line=[Drawing.Pen]::new([Drawing.Color]::FromArgb(210,210,215),1)
  $f8=[Drawing.Font]::new('Segoe UI',8);$f9=[Drawing.Font]::new('Segoe UI',9)
  $f10=[Drawing.Font]::new('Segoe UI',10,[Drawing.FontStyle]::Bold);$f12=[Drawing.Font]::new('Segoe UI',12,[Drawing.FontStyle]::Bold)
  $g.FillRectangle($white,18,16,614,211);$g.DrawRectangle($line,18,16,614,211)
  $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(250,245,238)),19,17,612,30)
  $g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(204,112,84)),31,28,8,8)
  $g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(222,166,91)),45,28,8,8)
  $g.FillEllipse([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(174,145,91)),59,28,8,8)
  $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(238,226,211)),94,23,420,17)
  $g.DrawString([string]$script:browserUrl,$f8,$muted,103,25);$g.DrawString([string]$script:browserLabel,$f10,$navy,36,61)
  switch($script:visualType){
   'files' {
    $g.FillRectangle($pale,42,94,550,111)
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(224,166,91)),72,121,73,48)
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(239,193,123)),72,112,37,15)
    $g.DrawString('Room Mute & Hide',$f12,$navy,165,116);$g.DrawString('Папка подготовлена на Рабочем столе',$f9,$muted,165,143)
    $g.FillRectangle($white,165,166,260,23);$g.DrawString('manifest.json  •  файлы расширения',$f8,$muted,174,170)
   }
   'extensions' {
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245,245,247)),30,91,128,124)
    $g.DrawString('Расширения',$f10,$navy,42,103);$g.DrawString('Управление',$f8,$muted,42,129)
    $g.DrawString('Сочетания',$f8,$muted,42,149);$g.DrawString('Сведения',$f8,$muted,42,169)
    $g.FillRectangle($white,170,91,444,124);$g.DrawString('Установленные расширения',$f10,$navy,188,102)
    $g.FillRectangle($pale,188,135,405,61);$g.FillRectangle($blue,202,148,34,34)
    $g.DrawString('АР',$f9,$white,209,157);$g.DrawString('Room Mute & Hide',$f10,$navy,250,145)
    $g.DrawString('Загрузка распакованного расширения',$f8,$muted,250,166)
   }
   'developer' {
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245,245,247)),30,91,584,124)
    $g.DrawString('Режим разработчика',$f12,$navy,54,112);$g.DrawString('Включите переключатель в правой части страницы',$f9,$muted,54,143)
    $g.FillRectangle($blue,502,108,76,34);$g.FillEllipse($white,545,113,24,24)
    $g.DrawRectangle([Drawing.Pen]::new([Drawing.Color]::FromArgb(0,122,255),2),496,102,88,46);$g.DrawString('ВКЛ',$f8,$blue,515,153)
   }
   'folder' {
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(245,245,247)),30,91,584,124)
    $g.DrawString('Выберите папку расширения',$f10,$navy,48,103)
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(224,166,91)),55,145,48,34)
    $g.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(239,193,123)),55,137,25,12)
    $g.DrawString('Room Mute & Hide',$f10,$navy,120,139)
    $g.DrawString('Рабочий стол  ›  Room Mute & Hide  ›  '+$script:browserKey,$f8,$muted,120,164)
    $g.DrawRectangle([Drawing.Pen]::new([Drawing.Color]::FromArgb(0,122,255),2),43,127,550,67)
   }
   'done' {
    $g.FillEllipse($pale,250,86,118,118);$g.FillEllipse($green,274,110,70,70)
    $cp=[Drawing.Pen]::new([Drawing.Color]::White,6);$cp.StartCap=[Drawing.Drawing2D.LineCap]::Round;$cp.EndCap=[Drawing.Drawing2D.LineCap]::Round
    $g.DrawLines($cp,[Drawing.Point[]]@([Drawing.Point]::new(291,145),[Drawing.Point]::new(307,160),[Drawing.Point]::new(331,131)))
    $g.DrawString('Готово!',$f12,$navy,390,119);$g.DrawString('Расширение добавлено в браузер',$f9,$muted,390,146)
   }
  }
  if($script:visualType -eq 'refresh'){$g.FillEllipse($pale,250,86,118,118);$g.FillEllipse($green,274,110,70,70);$g.DrawString('↻',$f12,$white,294,128);$g.DrawString('Готово!',$f12,$navy,390,119);$g.DrawString('Обновите вкладку Whereby',$f9,$muted,390,146)}
  $g.DrawString('АНТИРЫЖИЙ  •  '+[string]$script:browserLabel,$f8,$muted,34,205)
  foreach($o in @($white,$navy,$muted,$blue,$pale,$green,$line,$f8,$f9,$f10,$f12)){if($o){$o.Dispose()}}
 })
 $render={
  $s=$steps[$script:stepIndex];$count.Text=('ШАГ {0} ИЗ {1}' -f ($script:stepIndex+1),$steps.Count)
  $heading.Text=$s.Title;$body.Text=$s.Body;$bar.Value=$script:stepIndex+1;$back.Enabled=($script:stepIndex -gt 0)
  if($script:stepIndex -eq ($steps.Count-1)){$next.Text='Завершить  ✓'}else{$next.Text='Выполнил  →'}
  if($Browser -eq 'firefox'){
   if($script:stepIndex -eq 0){$script:visualType='extensions'}elseif($script:stepIndex -eq 1){$script:visualType='extensions'}elseif($script:stepIndex -eq 2){$script:visualType='folder'}elseif($script:stepIndex -eq 3){$script:visualType='done'}else{$script:visualType='refresh'}
  }else{switch($script:stepIndex){0{$script:visualType='files'} 1{$script:visualType='extensions'} 2{$script:visualType='extensions'} 3{$script:visualType='developer'} 4{$script:visualType='folder'} 5{$script:visualType='done'} default{$script:visualType='refresh'}}}
  $picture.Invalidate()
 }
 $copyUrl.Add_Click({try{[Windows.Forms.Clipboard]::SetText([string]$info.Url);$browserHint.Text='АДРЕС СКОПИРОВАН. В браузере откройте новую вкладку (Ctrl+T), вставьте его (Ctrl+V) и нажмите Enter.';$copyUrl.Text='✓  АДРЕС СКОПИРОВАН';$addressBox.SelectAll()}catch{$browserHint.Text='Не удалось скопировать автоматически. Выделите адрес справа, нажмите Ctrl+C и продолжите вручную.';$addressBox.Focus();$addressBox.SelectAll()}})
 $back.Add_Click({if($script:stepIndex -gt 0){$script:stepIndex--;&$render}})
 $next.Add_Click({
  Write-InstallLog ("WIZARD: step {0}/{1} confirmed" -f ($script:stepIndex+1),$steps.Count)
  if($script:stepIndex -lt ($steps.Count-1)){$script:stepIndex++;&$render}else{$form.DialogResult=[Windows.Forms.DialogResult]::OK;$form.Close()}
 })
 $render.Invoke()
$null=$form.ShowDialog()
 $picture.Dispose();$form.Dispose()
 Write-InstallLog 'WIZARD: closed.'
 exit 0

} catch {
 Write-InstallLog ("ERROR: "+$_.Exception.Message);Write-InstallLog ("STACK: "+$_.ScriptStackTrace)
 try {[Windows.Forms.MessageBox]::Show(("Не удалось запустить мастер установки."+[Environment]::NewLine+[Environment]::NewLine+$_.Exception.Message+[Environment]::NewLine+"Журнал: "+$LogPath),'Room Mute & Hide — ошибка',[Windows.Forms.MessageBoxButtons]::OK,[Windows.Forms.MessageBoxIcon]::Error)|Out-Null} catch {}
 exit 1
}
