# Buduje skin Rainmeter RedTeam\Core (reaktor: temperatura, taktowanie, GPU, dysk I/O, procesy). Uzycie: gen-core.ps1 -Scale 1.333
# Odswiezanie raz na sekunde, bez uruchamiania zewnetrznych procesow.
param([double]$Scale = 1.333, [string]$SkinsDir = 'C:\Users\piotr\OneDrive\Dokumenty\Rainmeter\Skins\RedTeam')
$ErrorActionPreference = 'Stop'
$inv = [Globalization.CultureInfo]::InvariantCulture
if ($PSVersionTable.PSEdition -eq 'Core') {
  & "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath -Scale $Scale.ToString($inv) -SkinsDir $SkinsDir; exit $LASTEXITCODE
}
Add-Type -Path "$PSScriptRoot\holo\HoloCore.cs" -ReferencedAssemblies System.Drawing
$dir = Join-Path $SkinsDir 'Core'; New-Item -ItemType Directory -Force $dir | Out-Null
[HoloCore]::Make($Scale, $dir)

function N([double]$v) { ($v * $Scale).ToString('0.##', $inv) }
$px = [int][math]::Round(540 * $Scale); $c = $px / 2
$sb = New-Object Text.StringBuilder
function A([string]$t) { [void]$sb.Append($t + "`r`n") }
A '[Rainmeter]'; A 'Update=2000'; A 'AccurateText=1'; A 'LeftMouseDoubleClickAction=["taskmgr.exe"]'; A ''
A '[Metadata]'; A 'Name=RedTeam Core'; A 'Author=piotr'; A 'Information=Reaktor: temperatura, taktowanie, GPU, dysk I/O, procesy'; A 'Version=1.0'; A ''
A '[Variables]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A 'Red=255,42,31'; A 'Hot=255,205,190'; A 'Amber=255,176,0'; A 'Acc=255,42,31'; A ''
# Celowo bez CPU, RAM, dysku, baterii i zegara: te sa juz w skinach Top, Fetch i Sys.
function Um([string]$n, [string]$cat, [string]$cnt, [string]$inst, [double]$max, [int]$div) {
  A "[$n]"; A 'Measure=Plugin'; A 'Plugin=UsageMonitor'; A "Category=$cat"; A "Counter=$cnt"; if ($inst) { A "Name=$inst" } else { A 'Index=1' }; A 'MinValue=0'; A "MaxValue=$($max.ToString($inv))"; A "UpdateDivider=$div"; A '' }
Um 'mPerf' 'Processor Information' '% Processor Performance' '_Total' 241 2
A '[mGHz]'; A 'Measure=Calc'; A 'Formula=(mPerf*0.017)'; A 'UpdateDivider=2'; A 'MinValue=0'; A 'MaxValue=4.1'; A ''
# GPU, dysk i liczba procesow z hud.txt (sonda hud-probe.exe co 10 s): liczniki Windows dla GPU sa wielokrotnie drozsze
A '[mHud]'; A 'Measure=Plugin'; A 'Plugin=WebParser'; A "URL=file://$PSScriptRoot\hud.txt"; A 'RegExp=^\d+;(\d+);(\d+);(\d+)'; A 'UpdateRate=5'; A ''
$k = 0; foreach ($q in 'mPrcr', 'mGPUr', 'mIOr') { $k++; A "[$q]"; A 'Measure=Plugin'; A 'Plugin=WebParser'; A 'URL=[mHud]'; A "StringIndex=$k"; A '' }
foreach ($q in @(@('mGPU', 100), @('mIO', 100), @('mPrc', 500))) { A "[$($q[0])]"; A 'Measure=Calc'; A "Formula=(Min($($q[0])r,$($q[1])))"; A 'MinValue=0'; A "MaxValue=$($q[1])"; A '' }   # UsageMonitor oddaje tekst, Calc liczbe
A '[mSec]'; A 'Measure=Time'; A 'Format=%S'; A 'MinValue=0'; A 'MaxValue=60'; A ''
A '[mCPU]'; A 'Measure=CPU'; A 'Processor=0'; A ''      # tylko tempo pierscienia, wartosc pokazuje hologram
A '[mSpin]'; A 'Measure=Calc'; A 'Formula=((mSpin+Clamp(Round(mCPU/10),1,6))%120)'; A 'MinValue=0'; A 'MaxValue=120'; A ''
Um 'mTempK' 'Thermal Zone Information' 'Temperature' '' 400 2
A '[mTemp]'; A 'Measure=Calc'; A 'Formula=(mTempK > 200 ? mTempK-273 : 0)'; A 'UpdateDivider=1'
A ''

$arcs = @(@('Clk', 'mGHz', 222, 206, '255,42,31', 'CLK %1G', 1), @('Gpu', 'mGPU', 198, 184, '255,84,58', 'GPU %1%', 0), @('Io', 'mIO', 176, 164, '226,35,26', 'I/O %1%', 0), @('Prc', 'mPrc', 156, 146, '255,140,112', 'PRC %1', 0))
# alarm z histereza (80 w gore, 75 w dol): caly reaktor przechodzi w bursztyn; bangi ida tylko przy zmianie stanu
A '[mHot]'; A 'Measure=Calc'; A 'Formula=(mTemp >= 90 ? 2 : (mTemp >= 80 ? 1 : (mTemp < 75 ? 0 : (mHot > 0 ? 1 : 0))))'
$amb = '255,176,0', '255,196,70', '232,150,0', '255,214,140'
function Look([string]$acc, [string]$g, [string]$state, [string]$temp, [bool]$hot) {
  $s = "[!SetVariable Acc `"$acc`"][!SetOption State Text `"$state`"][!SetOptionGroup Lab FontColor `"$acc`"][!SetOption Temp FontColor `"$temp`"][!SetOption Temp FontEffectColor `"$acc,90`"][!SetOption ArcSec LineColor `"$acc,190`"]"
  for ($i = 0; $i -lt 4; $i++) { $s += "[!SetOption Arc$($arcs[$i][0]) LineColor `"$(if ($hot) { $amb[$i] } else { $arcs[$i][4] })`"]" }
  foreach ($m in 'Bg', 'Mask') { $s += "[!SetOption $m ColorMatrix1 `"1;$g;0;0;0`"][!UpdateMeter $m]" }
  $s + '[!UpdateMeterGroup Lab][!UpdateMeter Temp][!Redraw]'
}
A 'IfCondition=(mHot = 0)'; A "IfTrueAction=$(Look '255,42,31' '0' 'NOMINAL' '255,205,190' $false)"
A 'IfCondition2=(mHot = 1)'; A "IfTrueAction2=$(Look '255,176,0' '0.6' 'HOT' '255,225,170' $true)"
A 'IfCondition3=(mHot = 2)'; A "IfTrueAction3=$(Look '255,176,0' '0.6' 'OVERHEAT' '255,176,0' $true)"; A ''
A '[Bg]'; A 'Meter=Image'; A 'ImageName=core-bg.png'; A 'UpdateDivider=-1'; A ''
. "$PSScriptRoot\holo-ring.ps1"; foreach ($l in (Get-HoloRing $c $c $Scale '([mSpin]*0.05235988)' '#Acc#')) { A $l }
A '[sArc]'; A "X=0"; A 'Y=0'; A "W=$px"; A "H=$px"; A 'StartAngle=4.71239'; A 'RotationAngle=4.71239'; A 'Solid=1'; A 'AntiAlias=1'; A ''
foreach ($r in $arcs) { A "[Arc$($r[0])]"; A 'Meter=Roundline'; A 'MeterStyle=sArc'; A "MeasureName=$($r[1])"; A "LineStart=$(N $r[3])"; A "LineLength=$(N $r[2])"; A "LineColor=$($r[4])"; A '' }
A '[ArcSec]'; A 'Meter=Roundline'; A 'MeterStyle=sArc'; A 'MeasureName=mSec'; A 'RotationAngle=6.28319'; A "LineStart=$(N 126)"; A "LineLength=$(N 132)"; A 'LineColor=255,42,31,190'; A ''
A '[Mask]'; A 'Meter=Image'; A 'ImageName=core-mask.png'; A 'UpdateDivider=-1'; A 'X=0'; A 'Y=0'; A ''
A '[sTxt]'; A 'FontFace=#FontFace#'; A 'AntiAlias=1'; A 'FontColor=#Hot#'; A 'StringAlign=RightCenter'; A "FontSize=$(N 8.2)"; A "X=$(N 262)"; A ''
foreach ($r in $arcs) { A "[Txt$($r[0])]"; A 'Meter=String'; A 'MeterStyle=sTxt'; A "MeasureName=$($r[1])"; A "NumOfDecimals=$($r[6])"; A "Y=$(N (270 - ($r[2] + $r[3]) / 2))"; A "Text=$($r[5])"; A '' }
A '[sMid]'; A 'FontFace=#FontFace#'; A 'AntiAlias=1'; A 'StringAlign=CenterCenter'; A "X=$(N 270)"; A ''
A '[Lbl]';   A 'Meter=String'; A 'Group=Lab'; A 'UpdateDivider=-1'; A 'MeterStyle=sMid'; A "Y=$(N 214)"; A "FontSize=$(N 9)"; A 'FontColor=#Red#'; A 'Text=CORE TEMP'; A ''
A '[Temp]';  A 'Meter=String'; A 'MeterStyle=sMid'; A 'MeasureName=mTemp'; A "Y=$(N 266)"; A "FontSize=$(N 40)"; A 'FontColor=#Hot#'; A 'StringStyle=Bold'; A 'StringEffect=Border'; A 'FontEffectColor=255,42,31,90'; A 'NumOfDecimals=0'; A ('Text=%1' + [char]0xB0); A ''
A '[State]'; A 'Meter=String'; A 'Group=Lab'; A 'UpdateDivider=-1'; A 'MeterStyle=sMid'; A "Y=$(N 322)"; A "FontSize=$(N 9)"; A 'FontColor=#Red#'; A 'Text=NOMINAL'
[IO.File]::WriteAllText((Join-Path $dir 'Core.ini'), $sb.ToString(), (New-Object Text.UnicodeEncoding($false, $true)))
"Core: ${px}x$px (skala $($Scale.ToString('0.###', $inv)))"
