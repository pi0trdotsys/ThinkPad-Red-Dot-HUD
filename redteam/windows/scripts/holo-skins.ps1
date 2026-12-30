# Warstwa holo na skinach Top/Fetch/Sys: dziala na zainstalowanych plikach, zaraz po scale-skins.ps1. skin-base zostaje bez zmian.
# Kolory: ciemna czerwien -> czerwien -> goraca biel; bursztyn tylko dla alarmow.
# -Live: czesc danych pokazuja hologram, zegar i reaktor, wiec znikaja z paneli (kazda wartosc w jednym miejscu).
param([double]$Scale = 1.5, [switch]$Live)
$ErrorActionPreference = 'Stop'
function P([double]$v) { [int][math]::Round($v * $Scale) }
function SecRx([string]$n) { '(?ms)^\[' + [regex]::Escape($n) + '\]\r?\n(?:(?!^\[).)*' }
function Drop([string]$t, [string[]]$names) { foreach ($n in $names) { $t = [regex]::Replace($t, (SecRx $n), '') }; $t }
function Opt([string]$t, [string]$sec, [hashtable]$o) {      # zmienia (albo dopisuje) klucze w sekcji
  [regex]::Replace($t, (SecRx $sec), { param($m) $x = $m.Value.TrimEnd()
    foreach ($k in $o.Keys) { $v = "$k=$($o[$k])"; $rx = "(?m)^$k=[^\r\n]*"; $x = if ($x -match $rx) { [regex]::Replace($x, $rx, { param($q) $v }) } else { "$x`r`n$v" } }; $x + "`r`n`r`n" })
}
$skins = 'C:\Users\piotr\Documents\Rainmeter\Skins\RedTeam'
# sonda danych: kompilacja przy pierwszym uruchomieniu i po zmianie zrodla
$exe = "$PSScriptRoot\hud-probe.exe"; $src = "$PSScriptRoot\holo\HudProbe.cs", "$PSScriptRoot\holo\Sun.cs"
if (-not (Test-Path $exe) -or (Get-Item $exe).LastWriteTime -lt (Get-Item $src | Measure-Object LastWriteTime -Maximum).Maximum) { & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" -nologo -optimize+ -target:winexe -platform:x64 "-out:$exe" $src | Out-Null }
& $exe $PSScriptRoot | Out-Null
foreach ($n in 'Top', 'Fetch', 'Sys') {
  $f = "$skins\$n\$n.ini"; $t = [IO.File]::ReadAllText($f, [Text.Encoding]::Unicode)
  if ($t.Contains('[HoloCorners]')) { continue }
  # bateria: pelna = najjasniejsza (odwrotnie niz zajetosc)
  $t = [regex]::Replace($t, '(?m)^Shape\d*=.*\[mBat\].*$', { param($m) $m.Value.Replace('Fill Color #Red#', 'Fill Color 176,27,22').Replace('Fill Color #Amber#', 'Fill Color 255,42,31').Replace('Fill Color #Green#', 'Fill Color 255,176,150') })
  # paski (trzy strefy) i wykresy
  $t = $t.Replace('Fill Color #Red#', 'Fill Color 255,176,150').Replace('Fill Color #Amber#', 'Fill Color 255,42,31').Replace('Fill Color #Cyan#', 'Fill Color 176,27,22').Replace('Fill Color #Green#', 'Fill Color 176,27,22')
  $t = $t.Replace('0,229,255"', '255,205,190"')
  # zmienne palety
  $t = $t -replace '(?m)^Cyan=.*?(\r?)$', 'Cyan=255,205,190$1' -replace '(?m)^Amber=.*?(\r?)$', 'Amber=255,140,112$1' -replace '(?m)^Green=.*?(\r?)$', 'Green=255,84,58$1' -replace '(?m)^Dim=.*?(\r?)$', 'Dim=165,28,24$1' -replace '(?m)^Bone=.*?(\r?)$', 'Bone=255,225,215$1' -replace '(?m)^Red=.*?(\r?)$', 'Red=255,42,31$1'
  # szklo zamiast czerni
  $t = $t.Replace('Fill Color 10,7,8,228', 'Fill Color 14,4,6,176').Replace('Fill Color 38,10,12,255', 'Fill Color 92,12,12,150').Replace('Fill Color 24,8,10 ', 'Fill Color 40,8,9,170 ').Replace('SolidColor=24,8,10,255', 'SolidColor=40,8,9,120').Replace('LineColor=60,14,16,255', 'LineColor=120,20,18,110')
  if ($n -eq 'Fetch') {     # probki kolorow -> rampa hologramu
    $i = $t.IndexOf('[MeterColors]'); $j = $t.IndexOf("`n[", $i + 5); $k = 0
    $seg = [regex]::Replace($t.Substring($i, $j - $i), 'Fill Color \d+,\d+,\d+', { param($m) $q = $script:k++; $v = ($q % 8) / 7.0; $b = [math]::Floor($q / 8) * 0.18; 'Fill Color {0},{1},{2}' -f [int][math]::Min(255, 70 + 200 * $v + 120 * $b), [int][math]::Min(255, 10 + 190 * [math]::Pow($v, 2.2) + 90 * $b), [int][math]::Min(255, 10 + 170 * [math]::Pow($v, 2.2) + 80 * $b) })
    $t = $t.Substring(0, $i) + $seg + $t.Substring($j)
  }
  # odchudzenie: Update 100 ms -> 1000 ms, podzielniki /10 (te same odstepy); pisanie pierwszej linii robi ActionTimer i potem milknie
  $hide = [regex]::Match($t, '(?m)^Hide1=(\d+)').Groups[1].Value
  $t = [regex]::Replace($t, '(?m)^((?:Default)?UpdateDivider)=(\d+)', { param($m) $m.Groups[1].Value + '=' + [math]::Max(1, [int][math]::Floor([int]$m.Groups[2].Value / 10)) })
  $t = $t -replace '(?m)^Update=100(\r?)$', "Update=1000`r`nOnRefreshAction=[!CommandMeasure mType `"Execute 1`"]`$1"
  $steps = ([int]$hide - 1)..0      # gotowe wartosci w krokach: ActionTimer czyta #zmienne# tylko przy odswiezeniu miary
  $act = "[mType]`r`nMeasure=Plugin`r`nPlugin=ActionTimer`r`nActionList1=" + (($steps | ForEach-Object { "S$_" }) -join ' | Wait 100 | ') + "`r`n" + (($steps | ForEach-Object { "S$_=[!SetVariable Hide1 $_][!UpdateMeter MeterPrompt1][!Redraw]" }) -join "`r`n") + "`r`n"
  $t = [regex]::Replace($t, '(?s)\[mType\]\r?\n.*?(?=\r?\n\[)', { param($m) $act })
  # ---------- bez powtorzen i bez zewnetrznych procesow
  $t = Drop $t @('mClock', 'mBlink')
  $t = [regex]::Replace($t, (SecRx 'MeterCursor'), { param($m) ($m.Value -replace '(?m)^(MeasureName|UpdateDivider)=.*\r?\n', '' -replace '(?m)^Text=.*?(\r?)$', "Text=$([char]0x2588)`$1").TrimEnd() + "`r`n`r`n" })
  if ($n -eq 'Fetch') {      # wizytowka komputera: same stale dane i czas pracy
    $t = Drop $t @('mCPU', 'mRamUsedB', 'mRamTotalB', 'mRamUsed', 'mRamTotal', 'mRamPct', 'mNetIn', 'mNetOut', 'mNetInKB', 'mNetOutKB', 'mDiskUsedB', 'mDiskTotalB', 'mDiskUsed', 'mDiskTotal', 'mDiskPct', 'mBat', 'mAC')
    if ($Live) { $t = Drop $t @('mHM', 'mDate', 'ClockBig', 'ClockDate') }
    $ram = [math]::Round((Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum / 1GB); $d = Get-CimInstance Win32_DiskDrive | Where-Object Index -eq 0; $v = Get-CimInstance Win32_VideoController | Select-Object -First 1
    $vals = @("$ram GB RAM", "$([math]::Round($d.Size / 1e9)) GB NVMe SSD", ($v.Name -replace '\(TM\)', ''), "$($v.CurrentHorizontalResolution) x $($v.CurrentVerticalResolution), $($v.CurrentRefreshRate) Hz")
    $t = [regex]::Replace($t, '(?m)^Text=Windows 11[^\r\n]*', { param($m) $a = $m.Value -split '#CRLF#'; $a[3] = $a[3] -replace '\s+\[mCPU:0\]%', ''; for ($i = 0; $i -lt 4; $i++) { $a[4 + $i] = $vals[$i] }; $a -join '#CRLF#' })
    $net = [string][char]0xF1EB; $t = [regex]::Replace($t, (SecRx 'MeterKeys'), { param($m) $m.Value.Replace('Disk C ', 'Disk ').Replace("$net Net ", "$([char]0xF2DB) GPU ") -replace '\S Battery ', "$([char]0xF108) Display " })
    $t = Opt $t 'mUp' @{ Format = '%4!i!d %3!02i!h %2!02i!m' }
    $t = Opt $t 'MeterValues' @{ InlinePattern = '\d+d \d+h \d+m' }
    # kalendarz kontrybucji z GitHuba zamiast probek kolorow (obrazek i liczbe zapisuje hud-net.ps1; bez nich zostaja probki)
    if (-not (Test-Path "$PSScriptRoot\net-contrib.txt")) { & "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\hud-net.ps1" | Out-Null }
    if (Test-Path "$PSScriptRoot\net-contrib.txt") {
      $wk = [IO.File]::ReadAllLines("$PSScriptRoot\net-contrib.txt")[1].Length / 7; $gw = 316; $gh = [math]::Round($gw / $wk * 7, 1)
      $cg = '[mCg]', 'Measure=Plugin', 'Plugin=WebParser', "URL=file://$PSScriptRoot\net-contrib.txt", 'RegExp=^([^;]*);(\d+)', "UpdateRate=$(if ($Live) { 15 } else { 60 })", 'FinishAction=[!UpdateMeasure mCgImg][!UpdateMeasure mCgNum][!UpdateMeter Contrib][!UpdateMeter ContribTxt][!Redraw]', '', '[mCgImg]', 'Measure=Plugin', 'Plugin=WebParser', 'URL=[mCg]', 'StringIndex=1', 'OnChangeAction=[!UpdateMeter Contrib][!Redraw]', '', '[mCgNum]', 'Measure=Plugin', 'Plugin=WebParser', 'URL=[mCg]', 'StringIndex=2', 'OnChangeAction=[!UpdateMeter ContribTxt][!Redraw]', '' -join "`r`n"
      if (-not $Live) { $cg += "`r`n" + ('[mNet]', 'Measure=Plugin', 'Plugin=RunCommand', 'Program=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe', "Parameter=-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\hud-net.ps1`"", 'State=Hide', 'OutputType=ANSI', 'Timeout=60000', '', '[mNetTick]', 'Measure=Calc', 'Formula=1', 'UpdateDivider=360', 'OnUpdateAction=[!CommandMeasure mNet "Run"]', '' -join "`r`n") }
      $t = $t.Replace('[MeterBG]', "$cg`r`n[MeterBG]")
      $mt = '[Contrib]', 'Meter=Image', 'DynamicVariables=1', 'UpdateDivider=-1', "ImageName=$PSScriptRoot\[mCgImg]", "X=$(P (644 - $gw))", "Y=$(P 267)", "W=$(P $gw)", "H=$(P $gh)", '', '[ContribTxt]', 'Meter=String', 'MeterStyle=sText', 'UpdateDivider=-1', "X=$(P 644)", "Y=$(P 312)", 'StringAlign=Right', "FontSize=$([math]::Round(7.5 * $Scale, 1).ToString([Globalization.CultureInfo]::InvariantCulture))", 'FontColor=160,220,238', 'Text=[mCgNum] contributions in the last year', '' -join "`r`n"
      $t = [regex]::Replace($t, (SecRx 'MeterColors'), { param($m) "$mt`r`n" })
    }
    $t = $t -replace '(?m)^Update=1000', $(if ($Live) { 'Update=20000' } else { 'Update=5000' })
  }
  if ($n -eq 'Top') {
    # lista procesow z malej sondy (ok. 0,14 s procesora) zamiast powershell.exe (ok. 0,7 s); ta sama sonda zapisuje hud.txt dla Core i Sys
    $t = Opt $t 'mProcs' @{ Program = "$PSScriptRoot\hud-probe.exe"; Parameter = "`"$PSScriptRoot`" [mTempN:0]"; DynamicVariables = 1 }
    $t = $t.Replace('[mProcs]', (('[mTempK]', 'Measure=Plugin', 'Plugin=UsageMonitor', 'Category=Thermal Zone Information', 'Counter=Temperature', 'Index=1', 'UpdateDivider=5', '', '[mTempN]', 'Measure=Calc', 'Formula=mTempK', 'UpdateDivider=5', '') -join "`r`n") + "`r`n[mProcs]")
    $t = Opt $t 'mProcsTick' @{ UpdateDivider = 5 }; $t = Opt $t 'mWeb' @{ UpdateRate = 5 }
    foreach ($i in 1..8) { foreach ($q in 'ProcN', 'ProcM', 'ProcB') { $t = Opt $t "$q$i" @{ UpdateDivider = 5 } } }
    $t = Drop $t @('mNetIn', 'mNetOut', 'mNetInKB', 'mNetOutKB', 'LblNet', 'TxtNetVal')      # siec: Sys, chwilowe CPU: hologram, tu zostaje historia
    foreach ($q in 'LblGh1', 'LblGh2') { $t = Opt $t $q @{ Y = (P 258) } }
    $t = Opt $t 'GraphTop' @{ Y = (P 280); H = (P 52) }
    $t = $t -replace '(?m)^Update=1000', 'Update=2000'
  }
  if ($n -eq 'Sys') {
    $t = Drop $t @('mCPU', 'mRamUsedB', 'mRamTotalB', 'mRamUsed', 'mRamTotal', 'mRamPct', 'mWsl', 'mWslTick', 'LblGCpu', 'ValGCpu', 'GraphCpu', 'LblGRam', 'ValGRam', 'GraphRam')
    if ($Live) { $t = Drop $t @('mBat', 'mAc', 'LblBat', 'BarBat', 'TxtBat') }
    # stan WSL z hud.txt (sonda uruchamiana przez skin Top) zamiast powershell.exe co 10 s
    $wsl = '[mHud]', 'Measure=Plugin', 'Plugin=WebParser', "URL=file://$PSScriptRoot\hud.txt", 'RegExp=^(\d+);', 'UpdateRate=5', '', '[mVmMB]', 'Measure=Plugin', 'Plugin=WebParser', 'URL=[mHud]', 'StringIndex=1', '', '[mVm]', 'Measure=Calc', 'Formula=(mVmMB/1024)', 'IfCondition=(mVm > 0)', 'IfTrueAction=[!SetOption TxtWsl Text "UP   [*mVm:1*] GB RAM"]', 'IfFalseAction=[!SetOption TxtWsl Text "DOWN"]', '' -join "`r`n"
    $t = $t.Replace('[MeterBG]', "$wsl`r`n[MeterBG]")
    $t = [regex]::Replace($t, (SecRx 'TxtWsl'), { param($m) $m.Value -replace '(?m)^MeasureName=.*\r?\n', '' -replace '(?m)^Text=.*?(\r?)$', 'Text=DOWN$1' })
    $t = Opt $t 'TxtWsl' @{ UpdateDivider = 1 }
    $y = if ($Live) { 118 } else { 132 }; $gy = $y + 22
    $t = Opt $t 'LblGNet' @{ X = (P 16); Y = (P $y) }; $t = Opt $t 'ValGNet' @{ FontColor = '160,220,238'; Y = (P $y); Text = "$([char]0x2193) [mNetInKB:0] KB/s   $([char]0x2191) [mNetOutKB:0] KB/s" }
    $t = Opt $t 'GraphNet' @{ LineColor = '160,220,238'; LineColor2 = '84,140,162'; X = (P 16); Y = (P $gy); W = (P 628); H = (P (196 - $gy)) }
    if ($Live) { foreach ($q in @(@('LblDisk', 88), @('TxtDisk', 88), @('BarDisk', 91))) { $t = Opt $t $q[0] @{ Y = (P $q[1]) } } }
    $t = $t -replace '(?m)^Update=1000', 'Update=2000' -replace '(?m)^UpdateRate=600', 'UpdateRate=300'
  }
  # czytelnosc: numery watkow i dolne procesy byly za ciemne na szkle
  if ($n -eq 'Top') {
    foreach ($i in 1..16) { $t = Opt $t "LblC$i" @{ FontColor = '214,74,62' } }
    $t = [regex]::Replace($t, '(!SetOption "?LblC\d+"? FontColor "?)(?:#Dim#|165,28,24)', { param($m) $m.Groups[1].Value + '214,74,62' })
    $k = 4; foreach ($c in '222,70,60', '214,80,70', '206,88,78', '200,94,86', '194,100,92') { foreach ($q in 'ProcN', 'ProcM') { $t = Opt $t "$q$k" @{ FontColor = $c } }; $k++ }
  }
  # zamiast atrap _ [ ] x: podpis programu, ktory naprawde sie otwiera; podswietlenie takie jak w doku
  $go = @{ Top = 'taskmgr', 'taskmgr.exe', 'Menedżer zadań'; Fetch = 'github', 'https://github.com/pi0trdotsys', 'Twój profil na GitHubie'; Sys = 'settings', 'ms-settings:', 'Ustawienia Windows' }[$n]
  $t = Opt $t 'MeterButtons' @{ Text = "$($go[0]) $([char]0x2197)"; FontColor = '224,96,84' }
  $hits = @(, @('HitGo', "(#W#-$(P 112))", (P 3), (P 108), (P 20), $go[1], $go[2]))
  if ($n -eq 'Sys') {
    foreach ($q in @(@('LblWsl', '"wt.exe" -p Debian', 'Terminal Debian'), @('LblDisk', 'ms-settings:storagesense', 'Pamięć i miejsce na dysku'), @('LblGNet', 'ms-settings:network', 'Ustawienia sieci'))) {
      $y = [int][double][regex]::Match([regex]::Match($t, (SecRx $q[0])).Value, '(?m)^Y=([\d.]+)').Groups[1].Value
      $hits += , @("Hit$($q[0].Substring(3))", (P 8), ($y - (P 4)), "(#W#-$(P 16))", (P 23), $q[1], $q[2])
    }
  }
  foreach ($q in $hits) {
    $run = if ($q[5].StartsWith('"')) { $q[5] } else { "`"$($q[5])`"" }; $paint = { param($c) "[!SetOption $($q[0]) SolidColor `"$c`"][!UpdateMeter $($q[0])][!Redraw]" }
    $t = $t.TrimEnd() + "`r`n`r`n" + ("[$($q[0])]", 'Meter=Image', 'UpdateDivider=-1', "X=$($q[1])", "Y=$($q[2])", "W=$($q[3])", "H=$($q[4])", 'SolidColor=0,0,0,1', "ToolTipText=$($q[6])", "MouseOverAction=$(& $paint '160,220,238,34')", "MouseLeaveAction=$(& $paint '0,0,0,1')", "LeftMouseUpAction=[$run]" -join "`r`n")
  }
  $a = 26; $w = 3
  $c = @('0,0,{0},{1}', '0,0,{1},{0}', '(#W#-{0}),0,{0},{1}', '(#W#-{1}),0,{1},{0}', '0,(#H#-{1}),{0},{1}', '0,(#H#-{0}),{1},{0}', '(#W#-{0}),(#H#-{1}),{0},{1}', '(#W#-{1}),(#H#-{0}),{1},{0}')
  $t = $t.TrimEnd() + "`r`n`r`n[HoloCorners]`r`nMeter=Shape`r`nX=0`r`nY=0`r`nUpdateDivider=-1`r`n"
  for ($q = 0; $q -lt 8; $q++) { $t += "Shape$(if ($q) { $q + 1 })=Rectangle " + ($c[$q] -f $a, $w) + " | Fill Color 255,42,31 | StrokeWidth 0`r`n" }
  # ramki, etykiety i inne metry bez danych rysuja sie raz: nie licz ich od nowa co sekunde (!UpdateMeter dziala mimo to)
  $t = [regex]::Replace($t, '(?ms)^\[[^\]\r\n]+\]\r?\n(?:(?!^\[).)*', { param($m) $x = $m.Value
      if ($x -match '(?m)^Meter=(String|Shape|Image)\r?$' -and $x -notmatch '(?m)^(MeasureName|UpdateDivider|DynamicVariables)\d*=' -and ($x -replace '^\[[^\]]+\]', '') -notmatch '\[m[A-Z]' -and $x -notmatch '#Hide1#') { $x -replace '(?m)^(Meter=\w+)(\r?)$', "`$1`r`nUpdateDivider=-1`$2" } else { $x } })
  [IO.File]::WriteAllText($f, $t, [Text.UnicodeEncoding]::new($false, $true))
  "${n}: holo"
}
