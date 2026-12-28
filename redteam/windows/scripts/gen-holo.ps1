# Buduje skiny RedTeam\HoloT14s (uklad, wentylator i bateria na hologramie) i RedTeam\HoloClock (zegar nad projektorem).
# Wspolrzedne daje renderer tapety (plik .png.txt). Wynik: "nazwa;x;y" dla apply-layout.ps1.
# Oszczednie: male okna, a zegar i bateria rysuja sie tylko przy zmianie wartosci.
param([Parameter(Mandatory)][string]$Anchors, [double]$U = 1.3333, [string]$SkinsDir = 'C:\Users\piotr\OneDrive\Dokumenty\Rainmeter\Skins\RedTeam')
$ErrorActionPreference = 'Stop'
$ci = [Globalization.CultureInfo]::InvariantCulture
$an = @{}; foreach ($l in [IO.File]::ReadAllLines($Anchors)) { $k, $v = $l.Split('='); $an[$k] = [double[]]($v.Split(',') | ForEach-Object { [double]::Parse($_, $ci) }) }
function F([double]$v) { $v.ToString('0.##', $ci) }
$sb = New-Object Text.StringBuilder
function A([string]$t) { [void]$sb.Append($t + "`r`n") }
function Save([string]$n) { $d = Join-Path $SkinsDir $n; New-Item -ItemType Directory -Force $d | Out-Null; [IO.File]::WriteAllText("$d\$n.ini", $sb.ToString(), (New-Object Text.UnicodeEncoding($false, $true))); [void]$sb.Clear() }
function Head([string]$n, [int]$upd, [string]$info) { A '[Rainmeter]'; A "Update=$upd"; A 'AccurateText=1'; A ''; A '[Metadata]'; A "Name=RedTeam $n"; A 'Author=piotr'; A "Information=$info"; A 'Version=1.0'; A '' }

# ---------- T14s
$xs = @(); $ys = @()
foreach ($k in 'bat0', 'bat3', 'pkg') { for ($i = 0; $i -lt 8; $i += 2) { $xs += $an[$k][$i]; $ys += $an[$k][$i + 1] } }
$f = $an.fan; $r = 3.1; $ax = $f[2] - $f[0]; $ay = $f[3] - $f[1]; $bx = $f[4] - $f[0]; $by = $f[5] - $f[1]
$ex = $r * [math]::Sqrt($ax * $ax + $bx * $bx); $ey = $r * [math]::Sqrt($ay * $ay + $by * $by)
$xs += ($f[0] - $ex), ($f[0] + $ex), $an.cpu[0], ($an.cpu[0] + 92 * $U), $an.bat[0]; $ys += ($f[1] - $ey), ($f[1] + $ey), $an.cpu[1], ($an.cpu[1] + 18 * $U), ($an.bat[1] + 18 * $U)
$x0 = [math]::Floor(($xs | Measure-Object -Minimum).Minimum - 8); $y0 = [math]::Floor(($ys | Measure-Object -Minimum).Minimum - 8)
$w = [math]::Ceiling(($xs | Measure-Object -Maximum).Maximum + 8 - $x0); $h = [math]::Ceiling(($ys | Measure-Object -Maximum).Maximum + 8 - $y0)
Head 'HoloT14s' 1000 'Zywy hologram: obciazenie ukladu, temperatura (wentylator), bateria'
A '[Variables]'; A 'Txt=255,190,172'; A ''
A '[mCPU]'; A 'Measure=CPU'; A 'Processor=0'; A 'AverageSize=2'; A 'UpdateDivider=2'; A ''
A '[mTempK]'; A 'Measure=Plugin'; A 'Plugin=UsageMonitor'; A 'Category=Thermal Zone Information'; A 'Counter=Temperature'; A 'Index=1'; A 'UpdateDivider=4'; A ''
A '[mStep]'; A 'Measure=Calc'; A 'Formula=(mTempK < 333 ? 1 : (mTempK < 353 ? 2 : 3))'; A ''      # czujnika obrotow brak: tempo wynika z temperatury (60 i 80 stopni)
A '[mFan]'; A 'Measure=Calc'; A 'Formula=((mFan+mStep)%17)'; A ''
A '[mBat]'; A 'Measure=Plugin'; A 'Plugin=PowerPlugin'; A 'PowerState=Percent'; A 'UpdateDivider=10'; A 'OnChangeAction=[!UpdateMeter Bat][!UpdateMeter TxtBat]'; A ''
A '[mAC]'; A 'Measure=Plugin'; A 'Plugin=PowerPlugin'; A 'PowerState=ACLine'; A 'Substitute="1":"AC","0":"BAT"'; A 'UpdateDivider=2'; A 'OnChangeAction=[!UpdateMeter TxtBat]'; A ''
A '[Size]'; A 'Meter=Image'; A 'X=0'; A 'Y=0'; A "W=$w"; A "H=$h"; A 'SolidColor=0,0,0,0'; A 'UpdateDivider=-1'; A ''
function Quad([double[]]$q) { "$(F ($q[0]-$x0)),$(F ($q[1]-$y0)) | LineTo $(F ($q[2]-$x0)),$(F ($q[3]-$y0)) | LineTo $(F ($q[4]-$x0)),$(F ($q[5]-$y0)) | LineTo $(F ($q[6]-$x0)),$(F ($q[7]-$y0)) | ClosePath 1" }
# uklad: im wieksze obciazenie, tym jasniejszy
A '[Chip]'; A 'Meter=Shape'; A 'DynamicVariables=1'; A 'UpdateDivider=2'
A 'Shape=Path Pkg | Fill Color 255,42,31,(Round(10+[mCPU:]*1.7)) | StrokeWidth 0'
A 'Shape2=Path Die | Fill Color 255,225,205,(Round(20+[mCPU:]*2.3)) | StrokeWidth 0'
A "Shape3=Path Pkg | Fill Color 0,0,0,0 | StrokeWidth $(F (7*$U)) | Stroke Color 255,60,40,(Round([mCPU:]*0.9))"
A "Pkg=$(Quad $an.pkg)"; A "Die=$(Quad $an.die)"; A ''
# wentylator: glowica swiatla z warkoczem biegnaca po 17 lopatkach
A '[Fan]'; A 'Meter=Shape'; A 'DynamicVariables=1'
$al = 235, 165, 110, 65, 32
for ($i = 0; $i -lt 5; $i++) {
  $t = "(([mFan]-$i)*0.369599)"; $p = foreach ($q in @(@(0.9, 0), @(2.9, 0.5))) { $g = "($t+$(F $q[1]))"; "($(F ($f[0]-$x0))+$(F ($q[0]*$ax))*Cos$g+$(F ($q[0]*$bx))*Sin$g),($(F ($f[1]-$y0))+$(F ($q[0]*$ay))*Cos$g+$(F ($q[0]*$by))*Sin$g)" }
  A "Shape$(if ($i) { $i + 1 })=Line $($p -join ',') | StrokeWidth $(F ((2.6-$i*0.25)*$U)) | Stroke Color 255,$(150-$i*25),$(125-$i*22),$($al[$i])"
}
A ''
# bateria: cztery ogniwa wypelniaja sie po kolei, ponizej 20% bursztyn
A '[Bat]'; A 'Meter=Shape'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'
for ($i = 0; $i -lt 4; $i++) {
  $q = $an["bat$i"]; $k = "(Clamp(([mBat:]-$($i*25))/25,0,1))"; $n = if ($i) { $i + 1 } else { '' }
  A "Shape$n=Path Cell$i | Fill Color 255,([mBat:]<20?176:70),([mBat:]<20?0:50),([mBat:]>$($i*25)?120:0) | StrokeWidth 0"
  A "Cell$i=$(F ($q[0]-$x0)),$(F ($q[1]-$y0)) | LineTo ($(F ($q[0]-$x0))+$(F ($q[2]-$q[0]))*$k),($(F ($q[1]-$y0))+$(F ($q[3]-$q[1]))*$k) | LineTo ($(F ($q[6]-$x0))+$(F ($q[4]-$q[6]))*$k),($(F ($q[7]-$y0))+$(F ($q[5]-$q[7]))*$k) | LineTo $(F ($q[6]-$x0)),$(F ($q[7]-$y0)) | ClosePath 1"
}
A ''
A '[sTxt]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A "FontSize=$(F (9*$U))"; A 'FontColor=#Txt#'; A 'AntiAlias=1'; A 'DynamicVariables=1'; A ''
A '[TxtCpu]'; A 'Meter=String'; A 'MeterStyle=sTxt'; A "X=$(F ($an.cpu[0]-$x0))"; A "Y=$(F ($an.cpu[1]-$y0))"; A 'UpdateDivider=2'; A 'Text=[mCPU:0]% LOAD'; A ''
A '[TxtBat]'; A 'Meter=String'; A 'MeterStyle=sTxt'; A "X=$(F ($an.bat[0]-$x0))"; A "Y=$(F ($an.bat[1]-$y0))"; A 'UpdateDivider=-1'; A 'Text=[mBat:0]% [mAC]'
Save 'HoloT14s'; "HoloT14s;$x0;$y0"

# ---------- zegar: cyfry z obrazkow, os doby, po lewej data, po prawej stan komputera, na dole haslo (teksty z hud.txt pisze sonda)
$dir = Join-Path $SkinsDir 'HoloClock'; New-Item -ItemType Directory -Force $dir | Out-Null
Add-Type -Path "$PSScriptRoot\holo\HoloDigits.cs", "$PSScriptRoot\holo\Sun.cs" -ReferencedAssemblies System.Drawing
$cf = "$PSScriptRoot\hud-city.txt"; if (-not (Test-Path $cf)) { [IO.File]::WriteAllText($cf, 'WARSAW;52.23;21.01') }; $city = [IO.File]::ReadAllText($cf).Trim().Split(';')
$top = $an.clock[1]; $free = $an.clock[3] - $top; $cw = [int](1160 * $U); $ch = [int]$free; $mid = $cw / 2; $dw = [int](420 * $U)
$dh = [math]::Min(72 * $U, $free * 0.42); $c1, $gh, $pad, $c2 = [HoloDigits]::Make($dir, $dh, $U, "$env:LOCALAPPDATA\Microsoft\Windows\Fonts\JetBrainsMonoNerdFontMono-Regular.ttf", $dw, [double]::Parse($city[1], $ci), [double]::Parse($city[2], $ci)).Split(';') | ForEach-Object { [int]$_ }
$adv = $c1 - 2 * $pad + 11 * $U; $cadv = 30 * $U; $tot = 4 * $adv + $cadv; $gy = 4 * $U; $yMid = $gy + $gh / 2; $yRul = $gy + $gh + 1 * $U; $side = $tot / 2 + 34 * $U
Head 'HoloClock' 1000 'Zegar jako hologram: rysuje sie raz na minute i przy zmianie stanu komputera'
A '[Variables]'; A 'Hide=99'; A ''
A '[mTime]'; A 'Measure=Time'; A 'Format=%H%M'; A ''
foreach ($i in 1..4) { A "[mD$i]"; A 'Measure=String'; A 'String=[mTime]'; A 'DynamicVariables=1'; A 'RegExpSubstitute=1'; A "Substitute=`"^.{$($i-1)}(.).*$`":`"\1`""; if ($i -eq 4) { A 'OnChangeAction=[!UpdateMeterGroup Min][!Redraw]' }; A '' }
A '[mAbs]'; A 'Measure=Time'; A ''
A '[mDay]'; A 'Measure=Calc'; A 'Formula=((mAbs % 86400)/86400)'; A 'MinValue=0'; A 'MaxValue=1'; A ''
A '[mDoy]'; A 'Measure=Time'; A 'Format=%#j'; A ''
A '[mFort]'; A 'Measure=Calc'; A 'Formula=(Trunc((mDoy-1)/14))'; A ''
# swiat: sonda sklada hud-world.txt z zapisanych danych, hud-net.ps1 pobiera nowe po starcie, co 30 min i po powrocie sieci
A '[mWorld]'; A 'Measure=Plugin'; A 'Plugin=WebParser'; A "URL=file://$PSScriptRoot\hud-world.txt"; A "RegExp=^(\d)$(';([^;\n]*)' * 8)"; A 'UpdateRate=10'; A ''
$k = 0; foreach ($q in 'mOn', 'mWc', 'mWd1', 'mWt', 'mWs', 'mGc', 'mGd', 'mGt', 'mGs') { $k++; A "[$q]"; A 'Measure=Plugin'; A 'Plugin=WebParser'; A 'URL=[mWorld]'; A "StringIndex=$k"; if ($k -gt 1) { A 'OnChangeAction=[!UpdateMeterGroup World][!Redraw]' }; A '' }
A '[mNet]'; A 'Measure=Plugin'; A 'Plugin=RunCommand'; A 'Program=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe'; A "Parameter=-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\hud-net.ps1`""; A 'State=Hide'; A 'OutputType=ANSI'; A 'Timeout=60000'; A ''
A '[mNetTick]'; A 'Measure=Calc'; A 'Formula=1'; A 'UpdateDivider=1800'; A 'OnUpdateAction=[!CommandMeasure mNet "Run"]'; A ''
A '[mOnN]'; A 'Measure=Calc'; A 'Formula=mOn'; A 'IfCondition=(mOnN = 0)'; A 'IfFalseAction=[!CommandMeasure mNet "Run"]'; A ''
A '[mWd]'; A 'Measure=Time'; A 'Format=%A'; A ''
A '[mDt]'; A 'Measure=Time'; A 'Format=%#d %B'; A ''
A '[mHud]'; A 'Measure=Plugin'; A 'Plugin=WebParser'; A "URL=file://$PSScriptRoot\hud.txt"; A 'RegExp=^\d+;\d+;\d+;\d+;(\d);([^;]*);([^;]*);([^;\n]*)'; A 'UpdateRate=10'; A ''
$k = 0; foreach ($q in 'mLv', 'mS1', 'mS2', 'mPhr') { $k++; A "[$q]"; A 'Measure=Plugin'; A 'Plugin=WebParser'; A 'URL=[mHud]'; A "StringIndex=$k"
  if ($q -eq 'mPhr') { A 'OnChangeAction=[!CommandMeasure mType "Execute 1"]' } elseif ($q -ne 'mLv') { A 'OnChangeAction=[!UpdateMeterGroup Stat][!Redraw]' }; A '' }
A '[mLvN]'; A 'Measure=Calc'; A 'Formula=mLv'
A 'IfCondition=(mLvN = 0)'; A 'IfTrueAction=[!SetOption S1 FontColor "255,214,200"][!UpdateMeterGroup Stat][!Redraw]'
A 'IfCondition2=(mLvN > 0)'; A 'IfTrueAction2=[!SetOption S1 FontColor "255,176,0"][!UpdateMeterGroup Stat][!Redraw]'; A ''
# haslo pojawia sie po kawalku, potem skin milknie
A '[mType]'; A 'Measure=Plugin'; A 'Plugin=ActionTimer'; $st = 0..14
A ('ActionList1=' + (($st | ForEach-Object { "T$_" }) -join ' | Wait 45 | ')); foreach ($i in $st) { A "T$i=[!SetVariable Hide $(if ($i -eq 14) { 99 } else { $i * 3 })][!UpdateMeter Phrase][!Redraw]" }; A ''
A '[Size]'; A 'Meter=Image'; A 'X=0'; A 'Y=0'; A "W=$cw"; A "H=$ch"; A 'SolidColor=0,0,0,0'; A 'UpdateDivider=-1'; A ''
$x = $mid - $tot / 2
foreach ($i in 1..4) { $gx = $x + $adv / 2 - $c1 / 2; A "[D$i]"; A 'Meter=Image'; A 'Group=Min'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; A "ImageName=$(if ($i -le 2) { 'h' } else { 'm' })[mD$i].png"; A "X=$([int]$gx)"; A "Y=$([int]$gy)"; A ''; $x += $adv
  if ($i -eq 2) { A '[Col]'; A 'Meter=Image'; A 'UpdateDivider=-1'; A 'ImageName=col.png'; A "X=$([int]($x + $cadv / 2 - $c2 / 2))"; A "Y=$([int]$gy)"; A ''; $x += $cadv } }
A '[DayOff]'; A 'Meter=Image'; A 'UpdateDivider=-1'; A 'Group=Min'; A 'DynamicVariables=1'; A 'ImageName=day-off-[mFort:0].png'; A "X=$([int]($mid - $dw / 2))"; A "Y=$([int]$yRul)"; A ''
A '[DayOn]'; A 'Meter=Bar'; A 'Group=Min'; A 'UpdateDivider=-1'; A 'MeasureName=mDay'; A 'DynamicVariables=1'; A 'BarImage=day-on-[mFort:0].png'; A 'BarOrientation=Horizontal'; A "X=$([int]($mid - $dw / 2))"; A "Y=$([int]$yRul)"; A "W=$dw"; A "H=$([int](16 * $U))"; A ''
A '[Now]'; A 'Meter=Shape'; A 'Group=Min'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; $nx = "($(F ($mid - $dw / 2))+[mDay:4]*$dw)"; $ny = F ($yRul + 20 * $U)
A "Shape=Ellipse $nx,$ny,$(F (7 * $U)) | Fill Color 255,42,31,70 | StrokeWidth 0"; A "Shape2=Ellipse $nx,$ny,$(F (2.6 * $U)) | Fill Color 255,232,222 | StrokeWidth 0"; A ''
A '[sT]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A 'AntiAlias=1'; A 'StringCase=Upper'; A 'UpdateDivider=-1'; A 'DynamicVariables=1'; A ''
$g1 = F ($yMid - 11 * $U); $g2 = F ($yMid + 12 * $U)
foreach ($r in @(@('W1', 'Right', -1, $g1, 14, '255,214,200', '[mWd]', 'Min'), @('W2', 'Right', -1, $g2, 10.5, '255,110,90', '[mDt]', 'Min'), @('S1', 'Left', 1, $g1, 14, '255,214,200', '[mS1]', 'Stat'), @('S2', 'Left', 1, $g2, 10.5, '255,110,90', '[mS2]', 'Stat'))) {
  A "[$($r[0])]"; A 'Meter=String'; A 'MeterStyle=sT'; A "Group=$($r[7])"; A "StringAlign=$($r[1])Center"; A "X=$(F ($mid + $r[2] * ($side + 12 * $U)))"; A "Y=$($r[3])"; A "FontSize=$(F ($r[4] * 0.75 * $U))"; A "FontColor=$($r[5])"; A "Text=$($r[6])"; if ($r[4] -gt 12) { A 'StringStyle=Bold' }; A '' }
# swiat: pogoda po lewej, GitHub po prawej; kolor podaje sonda (blekit = swieze, szary = zapisane, bursztyn = problem)
$out = $side + 196 * $U
foreach ($r in @(@('Wt', 'Right', -1, $g1, 14, 'mWc', 'mWt'), @('Ws', 'Right', -1, $g2, 10.5, 'mWd1', 'mWs'), @('Gt', 'Left', 1, $g1, 14, 'mGc', 'mGt'), @('Gs', 'Left', 1, $g2, 10.5, 'mGd', 'mGs'))) {
  A "[$($r[0])]"; A 'Meter=String'; A 'MeterStyle=sT'; A 'Group=World'; A "StringAlign=$($r[1])Center"; A "X=$(F ($mid + $r[2] * ($out + 12 * $U)))"; A "Y=$($r[3])"; A "FontSize=$(F ($r[4] * 0.75 * $U))"; A "FontColor=[$($r[5])]"; A "Text=[$($r[6])]"; if ($r[4] -gt 12) { A 'StringStyle=Bold' }; A '' }
A '[Side2]'; A 'Meter=Shape'; A 'Group=World'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; $k = 0
foreach ($s in -1, 1) { $sx = $mid + $s * $out; $k++; A "Shape$(if ($k -gt 1) { $k })=Line $(F $sx),$(F ($yMid - 24 * $U)),$(F $sx),$(F ($yMid + 24 * $U)) | StrokeWidth $(F (1.6 * $U)) | Stroke Color [$(if ($s -lt 0) { 'mWd1' } else { 'mGd' })]" }
A ''
A '[Side]'; A 'Meter=Shape'; A 'UpdateDivider=-1'; $k = 0
foreach ($s in -1, 1) { $sx = $mid + $s * $side; foreach ($q in @(@(0, -24, 0, 24), @(0, -24, 8, -24), @(0, 24, 8, 24))) { $k++; A "Shape$(if ($k -gt 1) { $k })=Line $(F ($sx + $s * $q[0] * $U)),$(F ($yMid + $q[1] * $U)),$(F ($sx + $s * $q[2] * $U)),$(F ($yMid + $q[3] * $U)) | StrokeWidth $(F (1.6 * $U)) | Stroke Color 255,42,31,210" } }
A ''
A '[Phrase]'; A 'Meter=String'; A 'MeterStyle=sT'; A 'StringAlign=CenterCenter'; A "X=$(F $mid)"; A "Y=$(F ($yRul + 43 * $U))"; A "FontSize=$(F (9.5 * $U))"; A 'FontColor=255,150,128'; A 'Text=[mPhr]'; A 'InlineSetting=Color | 0,0,0,0'; A 'InlinePattern=(?<=^.{#Hide#}).*$'
Save 'HoloClock'; "HoloClock;$([int]($an.clock[0]-$cw/2));$([int]$top)"