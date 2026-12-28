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

# ---------- zegar
$top = $an.clock[1]; $free = $an.clock[3] - $top; $cw = [int](560 * $U); $ch = [int]$free; $px = [math]::Min(96 * $U, $free * 0.62)
Head 'HoloClock' 1000 'Zegar jako hologram nad srodkowym projektorem; rysuje sie raz na minute'
A '[mTime]'; A 'Measure=Time'; A 'Format=%H:%M'; A 'OnChangeAction=[!UpdateMeter Time][!UpdateMeter Date][!Redraw]'; A ''
A '[mDate]'; A 'Measure=Time'; A 'Format=%A  %d.%m.%Y'; A ''
A '[Size]'; A 'Meter=Image'; A 'X=0'; A 'Y=0'; A "W=$cw"; A "H=$ch"; A 'SolidColor=0,0,0,0'; A 'UpdateDivider=-1'; A ''
A '[sMid]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A 'StringAlign=CenterCenter'; A 'AntiAlias=1'; A "X=$(F ($cw/2))"; A 'UpdateDivider=-1'; A ''
A '[Time]'; A 'Meter=String'; A 'MeterStyle=sMid'; A 'MeasureName=mTime'; A "Y=$(F ($free*0.40))"; A "FontSize=$(F ($px*0.75))"; A 'FontColor=255,214,200'; A "InlineSetting=Shadow | 0 | 0 | $(F (9*$U)) | 255,42,31,255"; A 'Text=%1'; A ''
A '[Date]'; A 'Meter=String'; A 'MeterStyle=sMid'; A 'MeasureName=mDate'; A "Y=$(F ($free*0.80))"; A "FontSize=$(F (12*$U))"; A 'FontColor=255,110,90'; A 'StringCase=Upper'; A 'Text=%1'
Save 'HoloClock'; "HoloClock;$([int]($an.clock[0]-$cw/2));$([int]$top)"