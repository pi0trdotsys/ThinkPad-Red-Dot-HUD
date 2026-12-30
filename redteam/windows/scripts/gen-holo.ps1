# Buduje skiny RedTeam\HoloT14s (uklad, wentylator i bateria na hologramie), RedTeam\HoloClock (zegar nad projektorem),
# HoloSkyL/R (slonce, ksiezyc), HoloRainL/R (opady), HoloAudio i HoloPulseL/C/R (muzyka). Opady i muzyka sa zaladowane tylko wtedy, gdy trwaja.
# Wspolrzedne daje renderer tapety (plik .png.txt). Wynik: "nazwa;x;y" dla apply-layout.ps1.
# Oszczednie: male okna, a zegar i bateria rysuja sie tylko przy zmianie wartosci.
param([Parameter(Mandatory)][string]$Anchors, [double]$U = 1.3333, [int]$ScreenW = 3440, [int]$ScreenH = 1440, [string]$At = '', [int]$OffX = 0, [int]$OffY = 0, [switch]$NoRain, [string]$SkinsDir = 'C:\Users\piotr\Documents\Rainmeter\Skins\RedTeam')
$ErrorActionPreference = 'Stop'
$ci = [Globalization.CultureInfo]::InvariantCulture
$an = @{}; foreach ($l in [IO.File]::ReadAllLines($Anchors)) { $k, $v = $l.Split('='); $an[$k] = [double[]]($v.Split(',') | ForEach-Object { [double]::Parse($_, $ci) }) }
function F([double]$v) { $v.ToString('0.##', $ci) }
$sb = New-Object Text.StringBuilder
function A([string]$t) { [void]$sb.Append($t + "`r`n") }
function Save([string]$n) { $d = Join-Path $SkinsDir $n; New-Item -ItemType Directory -Force $d | Out-Null; [IO.File]::WriteAllText("$d\$n.ini", $sb.ToString(), (New-Object Text.UnicodeEncoding($false, $true))); [void]$sb.Clear() }
function Head([string]$n, [int]$upd, [string]$info) { A '[Rainmeter]'; A "Update=$upd"; A 'AccurateText=1'; A ''; A '[Metadata]'; A "Name=RedTeam $n"; A 'Author=piotr'; A "Information=$info"; A 'Version=1.0'; A '' }

$uArt, $uLab = $an.units      # jednostka hologramu i jego podpisow (na ekranie 16:9 mniejsze niz $U)
# ---------- T14s
$xs = @(); $ys = @()
foreach ($k in 'bat0', 'bat3', 'pkg') { for ($i = 0; $i -lt 8; $i += 2) { $xs += $an[$k][$i]; $ys += $an[$k][$i + 1] } }
$f = $an.fan; $r = 3.1; $ax = $f[2] - $f[0]; $ay = $f[3] - $f[1]; $bx = $f[4] - $f[0]; $by = $f[5] - $f[1]
$ex = $r * [math]::Sqrt($ax * $ax + $bx * $bx); $ey = $r * [math]::Sqrt($ay * $ay + $by * $by)
$xs += ($f[0] - $ex), ($f[0] + $ex), $an.cpu[0], ($an.cpu[0] + 92 * $uLab), $an.bat[0]; $ys += ($f[1] - $ey), ($f[1] + $ey), $an.cpu[1], ($an.cpu[1] + 18 * $uLab), ($an.bat[1] + 18 * $uLab)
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
A "Shape3=Path Pkg | Fill Color 0,0,0,0 | StrokeWidth $(F (7*$uArt)) | Stroke Color 255,60,40,(Round([mCPU:]*0.9))"
A "Pkg=$(Quad $an.pkg)"; A "Die=$(Quad $an.die)"; A ''
# wentylator: glowica swiatla z warkoczem biegnaca po 17 lopatkach
A '[Fan]'; A 'Meter=Shape'; A 'DynamicVariables=1'
$al = 235, 165, 110, 65, 32
for ($i = 0; $i -lt 5; $i++) {
  $t = "(([mFan]-$i)*0.369599)"; $p = foreach ($q in @(@(0.9, 0), @(2.9, 0.5))) { $g = "($t+$(F $q[1]))"; "($(F ($f[0]-$x0))+$(F ($q[0]*$ax))*Cos$g+$(F ($q[0]*$bx))*Sin$g),($(F ($f[1]-$y0))+$(F ($q[0]*$ay))*Cos$g+$(F ($q[0]*$by))*Sin$g)" }
  A "Shape$(if ($i) { $i + 1 })=Line $($p -join ',') | StrokeWidth $(F ((2.6-$i*0.25)*$uArt)) | Stroke Color 255,$(150-$i*25),$(125-$i*22),$($al[$i])"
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
A '[sTxt]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A "FontSize=$(F (9*$uLab))"; A 'FontColor=#Txt#'; A 'AntiAlias=1'; A 'DynamicVariables=1'; A ''
A '[TxtCpu]'; A 'Meter=String'; A 'MeterStyle=sTxt'; A "X=$(F ($an.cpu[0]-$x0))"; A "Y=$(F ($an.cpu[1]-$y0))"; A 'UpdateDivider=2'; A 'Text=[mCPU:0]% LOAD'; A ''
A '[TxtBat]'; A 'Meter=String'; A 'MeterStyle=sTxt'; A "X=$(F ($an.bat[0]-$x0))"; A "Y=$(F ($an.bat[1]-$y0))"; A 'UpdateDivider=-1'; A 'Text=[mBat:0]% [mAC]'
Save 'HoloT14s'; "HoloT14s;$x0;$y0"

# ---------- zegar: cyfry z obrazkow, os doby, po lewej data, po prawej stan komputera, na dole haslo (teksty z hud.txt pisze sonda)
$dir = Join-Path $SkinsDir 'HoloClock'; New-Item -ItemType Directory -Force $dir | Out-Null
Add-Type -Path "$PSScriptRoot\holo\HoloDigits.cs", "$PSScriptRoot\holo\Sun.cs" -ReferencedAssemblies System.Drawing
$cf = "$PSScriptRoot\hud-city.txt"; if (-not (Test-Path $cf)) { [IO.File]::WriteAllText($cf, 'WARSAW;52.23;21.01') }; $city = [IO.File]::ReadAllText($cf).Trim().Split(';')
$top = $an.clock[1]; $free = $an.clock[3] - $top; $cw = [int](1160 * $U); $ch = [int]$free; $mid = $cw / 2; $dw = [int](420 * $U)
$dh = [math]::Min(72 * $U, $free * 0.42); $c1, $gh, $pad, $c2 = [HoloDigits]::Make($dir, $dh, $U, "$env:LOCALAPPDATA\Microsoft\Windows\Fonts\JetBrainsMonoNerdFontMono-Regular.ttf", $dw, [double]::Parse($city[1], $ci), [double]::Parse($city[2], $ci)).Split(';') | ForEach-Object { [int]$_ }
$adv = $c1 - 2 * $pad + 11 * $U; $cadv = 30 * $U; $tot = 4 * $adv + $cadv; $gy = 4 * $U + [math]::Max(0, [math]::Min(20 * $U, ($free - $gh - 60 * $U) * 0.3)); $sm = $(if ($U -lt 1.2) { 11.5 } else { 10.5 }); $yMid = $gy + $gh / 2; $yRul = $gy + $gh + 1 * $U; $side = $tot / 2 + 34 * $U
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
foreach ($r in @(@('W1', 'Right', -1, $g1, 14, '255,214,200', '[mWd]', 'Min'), @('W2', 'Right', -1, $g2, $sm, '255,128,108', '[mDt]', 'Min'), @('S1', 'Left', 1, $g1, 14, '255,214,200', '[mS1]', 'Stat'), @('S2', 'Left', 1, $g2, $sm, '255,128,108', '[mS2]', 'Stat'))) {
  A "[$($r[0])]"; A 'Meter=String'; A 'MeterStyle=sT'; A "Group=$($r[7])"; A "StringAlign=$($r[1])Center"; A "X=$(F ($mid + $r[2] * ($side + 12 * $U)))"; A "Y=$($r[3])"; A "FontSize=$(F ($r[4] * 0.75 * $U))"; A "FontColor=$($r[5])"; A "Text=$($r[6])"; if ($r[4] -gt 12) { A 'StringStyle=Bold' }; A '' }
# swiat: pogoda po lewej, GitHub po prawej; kolor podaje sonda (blekit = swieze, szary = zapisane, bursztyn = problem)
$out = $side + 196 * $U
foreach ($r in @(@('Wt', 'Right', -1, $g1, 14, 'mWc', 'mWt'), @('Ws', 'Right', -1, $g2, $sm, 'mWd1', 'mWs'), @('Gt', 'Left', 1, $g1, 14, 'mGc', 'mGt'), @('Gs', 'Left', 1, $g2, $sm, 'mGd', 'mGs'))) {
  A "[$($r[0])]"; A 'Meter=String'; A 'MeterStyle=sT'; A 'Group=World'; A "StringAlign=$($r[1])Center"; A "X=$(F ($mid + $r[2] * ($out + 12 * $U)))"; A "Y=$($r[3])"; A "FontSize=$(F ($r[4] * 0.75 * $U))"; A "FontColor=[$($r[5])]"; A "Text=[$($r[6])]"; if ($r[4] -gt 12) { A 'StringStyle=Bold' }; A '' }
A '[Side2]'; A 'Meter=Shape'; A 'Group=World'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; $k = 0
foreach ($s in -1, 1) { $sx = $mid + $s * $out; $k++; A "Shape$(if ($k -gt 1) { $k })=Line $(F $sx),$(F ($yMid - 24 * $U)),$(F $sx),$(F ($yMid + 24 * $U)) | StrokeWidth $(F (1.6 * $U)) | Stroke Color [$(if ($s -lt 0) { 'mWd1' } else { 'mGd' })]" }
A ''
A '[Side]'; A 'Meter=Shape'; A 'UpdateDivider=-1'; $k = 0
foreach ($s in -1, 1) { $sx = $mid + $s * $side; foreach ($q in @(@(0, -24, 0, 24), @(0, -24, 8, -24), @(0, 24, 8, 24))) { $k++; A "Shape$(if ($k -gt 1) { $k })=Line $(F ($sx + $s * $q[0] * $U)),$(F ($yMid + $q[1] * $U)),$(F ($sx + $s * $q[2] * $U)),$(F ($yMid + $q[3] * $U)) | StrokeWidth $(F (1.6 * $U)) | Stroke Color 255,42,31,210" } }
A ''
A '[Phrase]'; A 'Meter=String'; A 'MeterStyle=sT'; A 'StringAlign=CenterCenter'; A "X=$(F $mid)"; A "Y=$(F ($yRul + 43 * $U))"; A "FontSize=$(F (9.5 * $U))"; A 'FontColor=255,150,128'; A 'Text=[mPhr]'; A 'InlineSetting=Color | 0,0,0,0'; A 'InlinePattern=(?<=^.{#Hide#}).*$'
# klikalne pola: prawie przezroczyste tlo, po najechaniu podswietlenie takie jak w doku
foreach ($r in @(@('HitW', ($mid - $out - 164 * $U), 160, 'https://meteo.imgw.pl/', 'Prognoza IMGW'), @('HitS', ($mid + $side + 4 * $U), 186, 'taskmgr.exe', "Mened$([char]0x17C)er zada$([char]0x144)"), @('HitG', ($mid + $out + 4 * $U), 160, 'https://github.com/pulls', 'Twoje pull requesty'))) {
  A "[$($r[0])]"; A 'Meter=Image'; A 'UpdateDivider=-1'; A "X=$([int]$r[1])"; A "Y=$([int]($yMid - 26 * $U))"; A "W=$([int]($r[2] * $U))"; A "H=$([int](52 * $U))"; A 'SolidColor=0,0,0,1'; A "ToolTipText=$($r[4])"
  A "MouseOverAction=[!SetOption $($r[0]) SolidColor `"160,220,238,34`"][!UpdateMeter $($r[0])][!Redraw]"; A "MouseLeaveAction=[!SetOption $($r[0]) SolidColor `"0,0,0,1`"][!UpdateMeter $($r[0])][!Redraw]"; A "LeftMouseUpAction=[`"$($r[3])`"]"; A '' }
Save 'HoloClock';"HoloClock;$([int]($an.clock[0]-$cw/2));$([int]$top)"

# ---------- niebo, pogoda i muzyka: skiny same ustawiaja sie na miejscu
Add-Type -Path "$PSScriptRoot\holo\HoloSky.cs" -ReferencedAssemblies System.Drawing
$W0 = $ScreenW; $H0 = $ScreenH; $zl = [int]$an.zones[0]; $zr = [int][math]::Ceiling($an.zones[1]); $wall = $Anchors -replace '\.txt$', ''
$rain = 'HoloRainL', 'HoloRainR', 'HoloRainL2', 'HoloRainR2'
function Cfg([bool]$on, [string[]]$names) { ($names | ForEach-Object { if ($on) { '[!ActivateConfig "RedTeam\' + $_ + '" "' + $_ + '.ini"]' } else { '[!DeactivateConfig "RedTeam\' + $_ + '"]' } }) -join '' }
function Place([int]$x, [int]$y) { "[!SetWindowPosition `"$x$At`" `"$y$At`" `"0`" `"0`"][!ZPos -2][!ClickThrough 1][!Draggable 0]" }
function HeadP([string]$n, [int]$upd, [string]$info, [string]$onRefresh, [string]$onClose) { A '[Rainmeter]'; A "Update=$upd"; A 'AccurateText=1'; A "OnRefreshAction=$onRefresh"; if ($onClose) { A "OnCloseAction=$onClose" }; A ''; A '[Metadata]'; A "Name=RedTeam $n"; A 'Author=piotr'; A "Information=$info"; A 'Version=1.0'; A '' }
function SkyData([string[]]$use, [int]$rate, [string]$chg) {      # pola hud-sky.txt
  A '[mSky]'; A 'Measure=Plugin'; A 'Plugin=WebParser'; A "URL=file://$PSScriptRoot\hud-sky.txt"; A "RegExp=^(\d);(\d);(\d);(\d)$(';([^;\n]*)' * 13)"; A "UpdateRate=$rate"; A ''
  $k = 0; foreach ($q in 'Anim', 'Aud', 'Kind', 'Storm', 'SunX', 'SunY', 'SunA', 'MoonX', 'MoonY', 'MoonA', 'Phase', 'DuskL', 'DuskR', 'SunT', 'MoonT', 'City', 'Traf') { $k++; if ($q -notin $use) { continue }; A "[s$q]"; A 'Measure=Plugin'; A 'Plugin=WebParser'; A 'URL=[mSky]'; A "StringIndex=$k"; if ($chg) { A "OnChangeAction=$chg" }; A '' }
}
foreach ($d in 'HoloSkyL', 'HoloSkyR', 'HoloRainL', 'HoloRainR', 'HoloRainL2', 'HoloRainR2', 'HoloAudio', 'HoloPulseL', 'HoloPulseC', 'HoloPulseR', 'HoloTrafL', 'HoloTrafR') { New-Item -ItemType Directory -Force (Join-Path $SkinsDir $d) | Out-Null }
$pts = foreach ($q in @(@(40, 60), @(40, ($H0 * 0.55)), @(($zl - 60), ($H0 * 0.9)), @(($W0 - 40), 60), @(($W0 - 40), ($H0 * 0.55)), @(($zr + 60), ($H0 * 0.9)), @(($W0 / 2), ($H0 * 0.88)))) { "$([int]($OffX + $q[0])),$([int]($OffY + $q[1]))" }
[IO.File]::WriteAllText("$PSScriptRoot\hud-zones.txt", ($pts -join ';'))      # tu sonda sprawdza, czy widac pulpit
foreach ($s in 'L', 'R') {
  $x0 = if ($s -eq 'L') { 0 } else { $zr }; $zw = if ($s -eq 'L') { $zl } else { $W0 - $zr }; $n = "HoloSky$s"; $dir = Join-Path $SkinsDir $n
  Copy-Item "$wall.mask$s.png" "$dir\mask.png" -Force; $mi = [Drawing.Image]::FromFile("$dir\mask.png"); $zh = $mi.Height; $mi.Dispose()
  $lb = for ($i = 0; $i + 3 -lt $an.labels.Count; $i += 4) { if (($an.labels[$i] -lt $W0 / 2) -eq ($s -eq 'L')) { ($an.labels[$i] - $x0), $an.labels[$i + 1], $an.labels[$i + 2], $an.labels[$i + 3] } }
  [HoloSky]::Labels = [float[]]@($lb); [HoloSky]::Disc = if ($s -eq 'R') { [float[]]@(($an.core[0] - $x0), $an.core[1], $an.core[2]) } else { $null }; [HoloSky]::Shade("$dir\mask.png", $U)
  $sunS, $moonS = [HoloSky]::Sky($dir, $U, $zw, $zh).Split(';') | ForEach-Object { [int]$_ }
  [HoloSky]::City($dir, $U, $zw, $zh, $(if ($s -eq 'L') { -1 } else { 1 }))
  HeadP $n 1000 'Slonce i ksiezyc za gorami; rysuje sie tylko przy zmianie' (Place $x0 0) ''
  $use = 'SunX', 'SunY', 'SunA', 'MoonX', 'MoonY', 'MoonA', 'Phase', "Dusk$s", 'SunT', 'MoonT', 'City'; if ($s -eq 'L') { $use += 'Anim', 'Aud', 'Kind' }; $use += 'Storm'; if ($s -eq 'R') { $use += 'Anim' }
  SkyData $use 5 '[!UpdateMeterGroup Sky][!Redraw]'
  if ($s -eq 'L') {      # lewy skin wlacza i wylacza opady oraz muzyke
    A '[mRain]'; A 'Measure=Calc'; A "Formula=(sAnim*sKind*$(if ($NoRain) { 0 } else { 1 }))"; A 'IfCondition=(mRain > 0)'; A "IfTrueAction=$(Cfg $true $rain)"; A "IfFalseAction=$(Cfg $false $rain)"; A ''
    A '[mFly]'; A 'Measure=Calc'; A 'Formula=sAnim'; A 'IfCondition=(mFly > 0)'; A "IfTrueAction=$(Cfg $true 'HoloTrafL', 'HoloTrafR')"; A "IfFalseAction=$(Cfg $false 'HoloTrafL', 'HoloTrafR')"; A ''
    A '[mMusic]'; A 'Measure=Calc'; A 'Formula=(sAnim*sAud)'; A 'IfCondition=(mMusic > 0)'; A 'IfTrueAction=[!ActivateConfig "RedTeam\HoloAudio" "HoloAudio.ini"]'; A 'IfFalseAction=[!DeactivateConfig "RedTeam\HoloAudio"]'; A ''
  }
  A '[mPick]'; A 'Measure=Calc'; A 'Formula=Random'; A 'UpdateRandom=1'; A 'LowBound=0'; A 'HighBound=2'; A ''
  A '[mDice]'; A 'Measure=Calc'; A 'Formula=(sStorm*sAnim > 0 ? Random : 0)'; A 'UpdateRandom=1'; A 'LowBound=1'; A 'HighBound=16'; A 'IfCondition=(mDice = 7)'; A 'IfTrueAction=[!CommandMeasure mBolt "Execute 1"]'; A ''
  A '[mBolt]'; A 'Measure=Plugin'; A 'Plugin=ActionTimer'; A 'ActionList1=B0 | Wait 5 | B1 | Wait 70 | B2 | Wait 60 | B3 | Wait 90 | B4 | Wait 90 | B5'; A "B0=[!SetOption Bolt ImageName `"$SkinsDir\HoloRain$s\bolt[mPick:0].png`"]"; $k = 0; foreach ($q in 230, 60, 255, 90, 0) { $k++; A "B$k=[!SetOption Bolt ImageAlpha $q][!UpdateMeter Bolt][!Redraw]" }; A ''
  A '[Bolt]'; A 'Meter=Image'; A 'UpdateDivider=-1'; A "ImageName=$SkinsDir\HoloRain$s\bolt0.png"; A 'ImageAlpha=0'; A ''
  A '[Mask]'; A 'Meter=Image'; A 'ImageName=mask.png'; A 'UpdateDivider=-1'; A ''
  A '[sSky]'; A 'Group=Sky'; A 'Container=Mask'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; A ''
  A '[Dusk]'; A 'Meter=Image'; A 'MeterStyle=sSky'; A 'ImageName=dusk.png'; A "ImageAlpha=(0+[sDusk$s])"; A ''
  # miasto: sylwetki zawsze, okna w trzech partiach i neony po zmroku
  A '[City]'; A 'Meter=Image'; A 'Container=Mask'; A 'UpdateDivider=-1'; A 'ImageName=city.png'; A ''
  foreach ($q in 0, 1, 2) { A "[Lit$q]"; A 'Meter=Image'; A 'MeterStyle=sSky'; A "ImageName=lit$q.png"; A "ImageAlpha=(Clamp((0+[sCity])-$q,0,1)*255)"; A '' }
  A '[Neon]'; A 'Meter=Image'; A 'MeterStyle=sSky'; A 'ImageName=neon.png'; A 'ImageAlpha=(Clamp((0+[sCity])*1.25,0,1)*255)'; A ''
  # orbita: ten sam wzor co w sondzie (Place)
  $op = for ($i = 0; $i -le 24; $i++) { $ox = $x0 + $zw * $i / 24; "$(F ($ox - $x0)),$(F ($H0 * (0.064 + 0.016 * [math]::Pow(2 * $ox / $W0 - 1, 4))))" }
  A '[Orbit]'; A 'Meter=Shape'; A 'Container=Mask'; A 'UpdateDivider=-1'; A "Shape=Path P | StrokeWidth $(F (1.2 * $U)) | Stroke Color 255,90,80,120 | Fill Color 0,0,0,0 | StrokeDashes 3,5"; A "P=$($op -join ' | LineTo ')"; A ''
  $tag = if ($s -eq 'L') { 1 } else { -1 }
  foreach ($q in @(@('Moon', 'moon[sPhase]', $moonS, '214,140,240', 54), @('Sun', 'sun', $sunS, '255,146,92', 59))) {
    $bx = "((0+[s$($q[0])X])*$W0-$x0"; $by = "((0+[s$($q[0])Y])*$H0"
    A "[$($q[0])]"; A 'Meter=Image'; A 'MeterStyle=sSky'; A "ImageName=$($q[1]).png"; A "ImageAlpha=(0+[s$($q[0])A])"; A "X=$bx-$($q[2]/2))"; A "Y=$by-$($q[2]/2))"; A ''
    A "[$($q[0])T]"; A 'Meter=String'; A 'MeterStyle=sSky'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A 'AntiAlias=1'; A "StringAlign=$(if ($tag -gt 0) { 'Left' } else { 'Right' })Center"; A "FontSize=$(F (9 * $U))"; A "FontColor=$($q[3]),(0+[s$($q[0])A])"; A "X=$bx+$(F ($tag * $q[4] * $U)))"; A "Y=$by-$(F (11 * $U)))"; A "Text=[s$($q[0])T]"; A '' }
  if ($s -eq 'L') { $tr = $an.trace; A '[Trace]'; A 'Meter=Shape'; A 'UpdateDivider=-1'; A "Shape=Path P | StrokeWidth $(F (1.5 * $U)) | Stroke Color 255,190,170,235 | Fill Color 0,0,0,0"; A ("P=$(F $tr[0]),$(F $tr[1])" + ((1..($tr.Count / 2 - 1) | ForEach-Object { " | LineTo $(F $tr[2*$_]),$(F $tr[2*$_+1])" }) -join '')) }
  Save $n; "$n;$x0;0"

  # ruch powietrzny: waski pasek z maska, wiec pojazdy znikaja za gorami i hologramem; liczba pasow zalezy od pory dnia
  $n = "HoloTraf$s"; $ty = [int](464 * $U); $th = [int](42 * $U); $lanes = @(@(1, $true, 0.8, 1, 2), @(2, $false, 1, 14, 3), @(3, $true, 1.25, 29, 4))      # pas, w prawo, wielkosc, polozenie, piksele na klatke
  foreach ($q in $lanes) { [HoloSky]::Lane((Join-Path $SkinsDir $n), $U, $zw, $q[0], $q[1], $q[2]) }
  HeadP $n 50 'Pojazdy nad miastem; zaladowany tylko, gdy widac pulpit' (Place $x0 $ty) ''
  SkyData @('Traf') 200 '[!UpdateMeterGroup Lane]'
  A '[Mask]'; A 'Meter=Image'; A "ImageName=$dir\mask.png"; A "ImageCrop=0,$ty,$zw,$th,1"; A 'UpdateDivider=-1'; A ''
  foreach ($q in $lanes) { A "[mX$($q[0])]"; A 'Measure=Calc'; A "Formula=((mX$($q[0])+$($q[4]))%$zw)"; A ''
    foreach ($o in 0, 1) { A "[L$($q[0])$o]"; A 'Meter=Image'; A 'Group=Lane'; A 'Container=Mask'; A 'DynamicVariables=1'; A "ImageName=lane$($q[0]).png"; A "ImageAlpha=((0+[sTraf]) >= $($q[0]) ? 255 : 0)"; A "Y=$(F ($q[3] * $U))"; A "X=($(if ($q[1]) { '' } else { '-' })[mX$($q[0]):0]$(if ($q[1]) { "-$($o * $zw)" } else { "+$($o * $zw)" }))"; A '' } }
  Save $n
  # opady: kazda warstwa to okno wysokosci dwoch ekranow, narysowane raz i przesuwane w dol; przesuwanie robi karta graficzna, wiec procesor prawie nie pracuje
  $img = Join-Path $SkinsDir "HoloRain$s"; [HoloSky]::Rain($img, $U, $zw, $H0, $(if ($s -eq 'L') { -1 } else { 1 }))
  foreach ($q in @(@('', 'near', 3, 13, 19, 25, 2), @('2', 'far', 2, 9, 12, 16, 1))) {      # nazwa, obrazek, zapas; piksele na klatke: mzawka, deszcz, ulewa, snieg
    $n = "HoloRain$s$($q[0])"; HeadP $n 33 'Deszcz albo snieg z prognozy; zaladowany tylko, gdy pada' "[!KeepOnScreen 0][!SnapEdges 0][!Move $($OffX + $x0) $($OffY - $H0)][!ZPos -2][!ClickThrough 1][!Draggable 0]" ''
    A '[Variables]'; A 'Img=rain'; A 'V=0'; A 'Al=0'; A ''
    SkyData @('Kind') 150 ''
    A '[mK]'; A 'Measure=Calc'; A 'Formula=sKind'; $k = 0
    foreach ($z in @(@(1, 'rain', $q[3], 190), @(2, 'rain', $q[4], 230), @(3, 'rain', $q[5], 255), @(4, 'snow', $q[6], 235))) { $k++; $c = if ($k -gt 1) { $k }; A "IfCondition$c=(mK = $($z[0]))"; A "IfTrueAction$c=[!SetVariable Img $($z[1])][!SetVariable V $($z[2])][!SetVariable Al $($z[3])][!UpdateMeterGroup Fall][!Redraw]" }; A ''
    A '[mY]'; A 'Measure=Calc'; A 'DynamicVariables=1'; A "Formula=((mY+#V#)%$H0)"; A "OnChangeAction=[!Move $($OffX + $x0) ([mY:0]$(('{0:+0;-0;+0}' -f ($OffY - $H0))))]"; A ''
    foreach ($o in 0, 1) { A "[R$o]"; A 'Meter=Image'; A 'Group=Fall'; A 'DynamicVariables=1'; A 'UpdateDivider=-1'; A "ImageName=$img\#Img#-$($q[1]).png"; A 'ImageAlpha=#Al#'; A 'X=0'; A "Y=$($o * $H0)"; A '' }
    Save $n }
}# muzyka: 17 pasm od basu w srodku ekranu hologramu po wysokie tony na brzegach, bas porusza projektorami
$pr = @(@('L', $an.projL, 48), @('C', $an.projC, 34), @('R', $an.projR, 48))
foreach ($q in $pr) { $n = "HoloPulse$($q[0])"; $pw, $ph = [HoloSky]::Pulse((Join-Path $SkinsDir $n), $U, $q[1][2], $q[2] * $U).Split(';') | ForEach-Object { [int]$_ }
  HeadP $n -1 'Projektor w rytm basu, steruje nim HoloAudio' (Place ([int]($q[1][0] - $pw / 2)) ([int]($q[1][1] - $q[2] * $U))) ''
  A '[Glow]'; A 'Meter=Image'; A 'ImageName=pulse.png'; A 'ImageAlpha=0'; Save $n }
$wv = $an.wave; $xs = @(); $ys = @(); for ($i = 0; $i -lt $wv.Count; $i += 4) { foreach ($k in -4, 5) { $xs += $wv[$i] + $k * $wv[$i+2]; $ys += $wv[$i+1] + $k * $wv[$i+3] } }
$x0 = [int](($xs | Measure-Object -Minimum).Minimum - 8); $y0 = [int](($ys | Measure-Object -Minimum).Minimum - 8); $w = [int](($xs | Measure-Object -Maximum).Maximum + 8 - $x0); $h = [int](($ys | Measure-Object -Maximum).Maximum + 8 - $y0)
$on = Cfg $true 'HoloPulseL', 'HoloPulseC', 'HoloPulseR'; $off = Cfg $false 'HoloPulseL', 'HoloPulseC', 'HoloPulseR'
HeadP 'HoloAudio' 66 'Widmo dzwieku na ekranie hologramu; zaladowany tylko, gdy cos gra' "$(Place $x0 $y0)[!HideMeter Trace `"RedTeam\HoloSkyL`"][!Redraw `"RedTeam\HoloSkyL`"]$on" "[!ShowMeter Trace `"RedTeam\HoloSkyL`"][!Redraw `"RedTeam\HoloSkyL`"]$off"
A '[mAudio]'; A 'Measure=Plugin'; A 'Plugin=AudioLevel'; A 'Port=Output'; A 'FFTSize=2048'; A 'FFTOverlap=0'; A 'FFTAttack=10'; A 'FFTDecay=170'; A 'Bands=18'; A 'FreqMin=45'; A 'FreqMax=9000'; A 'Sensitivity=42'; A ''
foreach ($i in 0..16) { A "[mB$i]"; A 'Measure=Plugin'; A 'Plugin=AudioLevel'; A 'Parent=mAudio'; A 'Type=Band'; A "BandIdx=$i"; A '' }
A '[mBass]'; A 'Measure=Calc'; A 'Formula=(Round(Clamp(((mB1+mB2+mB3)/3-0.3)*1.9,0,1)*5)*50)'
A ('OnChangeAction=' + (('L', 'C', 'R' | ForEach-Object { '[!SetOption Glow ImageAlpha "[mBass:0]" "RedTeam\HoloPulse#"][!UpdateMeter Glow "RedTeam\HoloPulse#"][!Redraw "RedTeam\HoloPulse#"]'.Replace('#', $_) }) -join '')); A ''
A '[Size]'; A 'Meter=Image'; A "W=$w"; A "H=$h"; A 'SolidColor=0,0,0,0'; A 'UpdateDivider=-1'; A ''
$p = for ($i = 0; $i -le 32; $i++) { $b = [math]::Abs($i - 16); $amp = if ($i % 2) { -3.4 } else { 4.4 }; $env = [math]::Pow([math]::Cos($b / 16 * [math]::PI / 2), 0.35) * $amp; "($(F ($wv[4*$i]-$x0))+$(F ($wv[4*$i+2]*$env))*[mB${b}:3]),($(F ($wv[4*$i+1]-$y0))+$(F ($wv[4*$i+3]*$env))*[mB${b}:3])" }
A '[Wave]'; A 'Meter=Shape'; A 'DynamicVariables=1'; A "Shape=Path P | StrokeWidth $(F (5 * $U)) | Stroke Color 255,60,60,80 | Fill Color 0,0,0,0 | StrokeLineJoin Round"; A "Shape2=Path P | StrokeWidth $(F (1.6 * $U)) | Stroke Color 255,214,200,245 | Fill Color 0,0,0,0 | StrokeLineJoin Round"; A "P=$($p -join ' | LineTo ')"
Save 'HoloAudio'