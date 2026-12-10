# Generator skinow RedTeam (Top, Sys, Fetch) w wersji bazowej 1x. Potem: scale-skins.ps1 skaluje je x1.5.
# Plik jest czysto ASCII (znaki specjalne i ikony Nerd Font skladane z kodow).
$ErrorActionPreference = 'Stop'
$out = 'C:\Users\piotr\RedTeam\skin-base'
$enc = [Text.UTF8Encoding]::new($false)
function C([int]$cp) { [char]::ConvertFromUtf32($cp) }

# --- ikony Nerd Font + znaki
$IC = @{
  os = C 0xF17A; host = C 0xF109; linux = C 0xF17C; cpu = C 0xF2DB; ram = C 0xF035B; disk = C 0xF0A0
  net = C 0xF1EB; bat = C 0xF240; up = C 0xF017; term = C 0xF120; wsl = C 0xF17C
}
$UP = C 0x2580; $DN = C 0x2584; $FULL = C 0x2588; $DOT = C 0x25CF
$ARROW = C 0x25B8; $PROMPT = C 0x276F; $CORNER = (C 0x2570) + (C 0x2500)
$ARRD = C 0x2193; $ARRU = C 0x2191; $MID = C 0xB7
$USER = 'piotr@ThinkPad-T14s-Piotr'

# ------------------------------------------------------------ wspolne czesci

function Head([string]$name, [string]$info, [int]$w, [int]$h, [int]$hide) {
@"
[Rainmeter]
Update=100
DefaultUpdateDivider=10
AccentColor=226,35,26

[Metadata]
Name=RedTeam $name
Author=piotr
Information=$info
Version=2.0

[Variables]
FontFace=JetBrainsMono Nerd Font Mono
FontSize=10
Red=226,35,26
Hot=255,42,31
Dim=122,18,16
Bone=217,217,217
Amber=255,176,0
Cyan=0,229,255
Green=0,230,118
W=$w
H=$h
Hide1=$hide

[sText]
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#Bone#
AntiAlias=1
DynamicVariables=1

; synchroniczne miganie kursora (zegar scienny) i efekt pisania pierwszej linii
[mClock]
Measure=Time
UpdateDivider=5

[mBlink]
Measure=Calc
Formula=(Trunc(mClock) % 2)
Substitute="0":"$FULL","1":"$DN"
UpdateDivider=5

[mType]
Measure=Calc
Formula=1
UpdateDivider=1
DynamicVariables=1
IfCondition=(#Hide1#>0)
IfTrueAction=[!SetVariable Hide1 "(#Hide1#-1)"][!UpdateMeter MeterPrompt1][!Redraw]
IfConditionMode=1
IfFalseAction=[!DisableMeasure mType]

"@
}

function Frame([string]$title, [string]$cmd) {
@"
[MeterBG]
Meter=Shape
Shape=Rectangle 0,0,#W#,#H# | Fill Color 10,7,8,228 | StrokeWidth 1 | Stroke Color #Dim#
Shape2=Rectangle 0,0,#W#,24 | Fill Color 38,10,12,255 | StrokeWidth 0
Shape3=Rectangle 0,0,#W#,2 | Fill Color #Hot# | StrokeWidth 0
Shape4=Rectangle 0,24,#W#,1 | Fill Color #Dim# | StrokeWidth 0

[MeterTitle]
Meter=String
MeterStyle=sText
X=10
Y=4
FontColor=#Hot#
Text=$title

[MeterButtons]
Meter=String
MeterStyle=sText
X=(#W#-10)
Y=4
StringAlign=Right
FontColor=#Dim#
Text=_    [ ]    x

[MeterPrompt1]
Meter=String
MeterStyle=sText
X=16
Y=36
Text=$cmd
InlineSetting=Color | 0,0,0,0
InlinePattern=.{#Hide1#}`$

"@
}

function Prompt2([int]$y) {
@"
[MeterP2a]
Meter=String
MeterStyle=sText
X=16
Y=$y
FontColor=#Dim#
Text=$CORNER

[MeterP2b]
Meter=String
MeterStyle=sText
X=0R
Y=$y
FontColor=#Red#
Text=$USER

[MeterP2c]
Meter=String
MeterStyle=sText
X=8R
Y=$y
FontColor=#Cyan#
Text=[~]

[MeterP2d]
Meter=String
MeterStyle=sText
X=8R
Y=$y
FontColor=#Amber#
Text=$PROMPT

[MeterCursor]
Meter=String
MeterStyle=sText
X=8R
Y=$y
FontColor=#Hot#
MeasureName=mBlink
Text=%1
UpdateDivider=5

"@
}

function Txt([string]$n, $x, $y, [string]$text, [string]$color = '', [switch]$right) {
  $s = "[$n]`r`nMeter=String`r`nMeterStyle=sText`r`nX=$x`r`nY=$y`r`n"
  if ($right) { $s += "StringAlign=Right`r`n" }
  if ($color) { $s += "FontColor=#$color#`r`n" }
  $s + "Text=$text`r`n`r`n"
}

# pasek segmentowy: 3 prostokaty (zimny / ostrzegawczy / alarm) zaleznie od wartosci
function Bar([string]$n, $x, $y, [int]$w, [string]$m, [double]$t1, [double]$t2, [string[]]$cols) {
  $k = ($w - 2) / 100.0
  $kk = $k.ToString('0.###', [Globalization.CultureInfo]::InvariantCulture)
  $v = "[$m]"; $d = $t2 - $t1
  $xx = "(($v-$t1)+Abs($v-$t1))/2"
  $w1 = "((($v+$t1-Abs($v-$t1))/2)*$kk)"
  $w2 = "((($xx+$d-Abs($xx-$d))/2)*$kk)"
  $w3 = "((($v-$t2)+Abs($v-$t2))/2*$kk)"
  "[$n]`r`nMeter=Shape`r`nX=$x`r`nY=$y`r`nDynamicVariables=1`r`n" +
  "Shape=Rectangle 0,0,$w,10 | Fill Color 24,8,10 | StrokeWidth 1 | Stroke Color #Dim#`r`n" +
  "Shape2=Rectangle 1,1,$w1,8 | Fill Color #$($cols[0])# | StrokeWidth 0`r`n" +
  "Shape3=Rectangle (1+$t1*$kk),1,$w2,8 | Fill Color #$($cols[1])# | StrokeWidth 0`r`n" +
  "Shape4=Rectangle (1+$t2*$kk),1,$w3,8 | Fill Color #$($cols[2])# | StrokeWidth 0`r`n`r`n"
}
$HEAT = @('Cyan', 'Amber', 'Red')

function Graph([string]$n, $x, $y, $w, $h, [string]$m, [string]$col, [string]$m2 = '', [string]$col2 = '', [switch]$auto) {
  $s = "[$n]`r`nMeter=Line`r`nMeasureName=$m`r`n"
  if ($m2) { $s += "MeasureName2=$m2`r`n" }
  $s += "X=$x`r`nY=$y`r`nW=$w`r`nH=$h`r`n"
  if ($auto) { $s += "AutoScale=1`r`n" } else { $s += "AutoScale=0`r`nMaxValue=100`r`n" }
  $s += "LineColor=#$col#`r`n"
  if ($m2) { $s += "LineColor2=#$col2#`r`n" }
  $s += "SolidColor=24,8,10,255`r`nHorizontalLines=1`r`nHorizontalLineColor=60,14,16,255`r`nLineWidth=1`r`n`r`n"
  $s
}

# wspolne pomiary
$mRam = @"
[mRamUsedB]
Measure=PhysicalMemory

[mRamTotalB]
Measure=PhysicalMemory
Total=1

[mRamUsed]
Measure=Calc
Formula=mRamUsedB/1073741824

[mRamTotal]
Measure=Calc
Formula=mRamTotalB/1073741824

[mRamPct]
Measure=Calc
Formula=mRamUsedB/mRamTotalB*100


"@
$mNet = @"
[mNetIn]
Measure=NetIn

[mNetOut]
Measure=NetOut

[mNetInKB]
Measure=Calc
Formula=mNetIn/1024

[mNetOutKB]
Measure=Calc
Formula=mNetOut/1024


"@

# ============================================================ TOP
function Gen-Top {
  $W = 520; $H = 588
  $cmd = "$USER`:~`$ htop"
  $s = Head 'Top' 'htop na zywo (watki CPU, pamiec, siec, historia, top procesow)' $W $H $cmd.Length
  $s += "[mCPU]`r`nMeasure=CPU`r`nProcessor=0`r`n`r`n" + $mRam + $mNet
  $s += "[mSwapUsedB]`r`nMeasure=SwapMemory`r`n`r`n[mSwapTotalB]`r`nMeasure=SwapMemory`r`nTotal=1`r`n`r`n"
  $s += "[mSwapUsed]`r`nMeasure=Calc`r`nFormula=mSwapUsedB/1073741824`r`n`r`n[mSwapTotal]`r`nMeasure=Calc`r`nFormula=mSwapTotalB/1073741824`r`n`r`n"
  $s += "[mSwapPct]`r`nMeasure=Calc`r`nFormula=mSwapUsedB/mSwapTotalB*100`r`n`r`n"
  # lista procesow: skrypt top-procs.ps1 ustawia zmienne P1N.. przez Rainmeter.exe
  $s += "[mProcs]`r`nMeasure=Plugin`r`nPlugin=RunCommand`r`nProgram=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`r`n" +
        "Parameter=-NoProfile -ExecutionPolicy Bypass -File `"C:\Users\piotr\RedTeam\top-procs.ps1`"`r`nState=Hide`r`nOutputType=ANSI`r`nTimeout=8000`r`n`r`n"
  $s += "[mProcsTick]`r`nMeasure=Calc`r`nFormula=1`r`nUpdateDivider=100`r`nOnUpdateAction=[!CommandMeasure mProcs `"Run`"]`r`n`r`n"
  $rx = ((1..8 | ForEach-Object { '([^;\n]*);([^;\n]*);([^\n]*)\n' }) -join '')
  $s += "[mWeb]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=file://C:\Users\piotr\RedTeam\procs.txt`r`nRegExp=$rx`r`nUpdateRate=10`r`n`r`n"
  for ($i = 1; $i -le 8; $i++) {
    $s += "[mPN$i]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=[mWeb]`r`nStringIndex=$(3*$i-2)`r`n`r`n"
    $s += "[mPM$i]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=[mWeb]`r`nStringIndex=$(3*$i-1)`r`n`r`n"
    $s += "[mPP$i]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=[mWeb]`r`nStringIndex=$(3*$i)`r`n`r`n"
  }
  # rdzenie
  for ($i = 1; $i -le 16; $i++) {
    $s += "[mC$i]`r`nMeasure=CPU`r`nProcessor=$i`r`nIfCondition=mC$i>80`r`nIfTrueAction=[!SetOption LblC$i FontColor `"#Hot#`"][!UpdateMeter LblC$i][!Redraw]`r`n" +
          "IfFalseAction=[!SetOption LblC$i FontColor `"#Dim#`"][!UpdateMeter LblC$i][!Redraw]`r`n`r`n"
  }
  # zmienne procesow (domyslne)
  $s += "; ------------------------------------------------------------ okno`r`n"
  $s += Frame "$USER`: ~ (htop)" $cmd
  for ($i = 1; $i -le 16; $i++) {
    $col = if ($i -le 8) { 0 } else { 1 }
    $row = ($i - 1) % 8
    $lx = 16 + 250 * $col; $bx = 38 + 250 * $col; $px = 244 + 250 * $col; $y = 62 + 18 * $row
    $s += Txt "LblC$i" $lx $y ('{0:00}' -f $i) 'Dim'
    $s += Bar "BarC$i" $bx ($y + 3) 140 "mC$i" 50 80 $HEAT
    $s += Txt "PctC$i" $px $y "[mC$i`:0]%" 'Cyan' -right
  }
  $s += Txt 'LblMem' 16 214 "$($IC.ram) mem" 'Red'
  $s += Bar 'BarMem' 76 217 276 'mRamPct' 50 80 $HEAT
  $s += Txt 'TxtMem' 362 214 "[mRamUsed:1]/[mRamTotal:1]G ([mRamPct:0]%)" 'Cyan'
  $s += Txt 'LblSwp' 16 232 "$($IC.disk) cmt" 'Red'
  $s += Bar 'BarSwp' 76 235 276 'mSwapPct' 50 80 $HEAT
  $s += Txt 'TxtSwp' 362 232 "[mSwapUsed:1]/[mSwapTotal:1]G ([mSwapPct:0]%)" 'Cyan'
  $s += Txt 'LblNet' 16 256 "$($IC.net) net" 'Red'
  $s += Txt 'TxtNetVal' 76 256 "$ARRD [mNetInKB:0] KB/s   $ARRU [mNetOutKB:0] KB/s   cpu [mCPU:0]%" 'Cyan'
  $s += Txt 'LblGh1' 16 278 "$UP$UP cpu" 'Cyan'
  $s += Txt 'LblGh2' 76 278 "$UP$UP ram" 'Amber'
  $s += Graph 'GraphTop' 16 296 488 36 'mCPU' 'Cyan' 'mRamPct' 'Amber'
  $s += Txt 'ProcHead' 16 344 "$($IC.term) PROCESS" 'Hot'
  $s += Txt 'ProcHeadMem' 504 344 'MEM' 'Hot' -right
  $s += Txt 'ProcSep' 16 360 ('-' * 61) 'Dim'
  $nameCols = '255,42,31', '235,45,38', '215,52,45', '195,60,54', '175,66,60', '160,70,66', '150,74,70', '140,76,72'
  $barCols = '255,42,31', '226,35,26', '196,30,24', '168,26,22', '142,22,20', '122,18,16', '104,16,14', '90,14,12'
  for ($i = 1; $i -le 8; $i++) {
    $y = 378 + 20 * ($i - 1)
    $s += "[ProcN$i]`r`nMeter=String`r`nMeterStyle=sText`r`nX=16`r`nY=$y`r`nFontColor=$($nameCols[$i-1])`r`nMeasureName=mPN$i`r`nText=%1`r`n`r`n"
    $s += "[ProcB$i]`r`nMeter=Shape`r`nX=176`r`nY=$($y + 3)`r`nDynamicVariables=1`r`n" +
          "Shape=Rectangle 0,0,240,10 | Fill Color 24,8,10 | StrokeWidth 1 | Stroke Color #Dim#`r`n" +
          "Shape2=Rectangle 1,1,([mPP$i]*2.38),8 | Fill Color $($barCols[$i-1]) | StrokeWidth 0`r`n`r`n"
    $s += "[ProcM$i]`r`nMeter=String`r`nMeterStyle=sText`r`nX=504`r`nY=$y`r`nStringAlign=Right`r`nFontColor=$($nameCols[$i-1])`r`nMeasureName=mPM$i`r`nText=%1 MB`r`n`r`n"
  }
  $s += Prompt2 556
  [IO.File]::WriteAllText("$out\Top.ini", $s, $enc)
}

# ============================================================ SYS
function Gen-Sys {
  $W = 660; $H = 232
  $cmd = "$USER`:~`$ status --live"
  $s = Head 'Sys' 'Status na zywo: WSL, dysk C:, bateria, historia CPU/RAM/siec' $W $H $cmd.Length
  $s += "[mCPU]`r`nMeasure=CPU`r`nProcessor=0`r`n`r`n" + $mRam + $mNet
  $s += "[mWsl]`r`nMeasure=Plugin`r`nPlugin=RunCommand`r`nProgram=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`r`n" +
        "Parameter=-NoProfile -ExecutionPolicy Bypass -File `"C:\Users\piotr\RedTeam\wsl-status.ps1`"`r`nState=Hide`r`nOutputType=ANSI`r`nTimeout=8000`r`nFinishAction=[!UpdateMeter TxtWsl][!Redraw]`r`n`r`n"
  $s += "[mWslTick]`r`nMeasure=Calc`r`nFormula=1`r`nUpdateDivider=100`r`nOnUpdateAction=[!CommandMeasure mWsl `"Run`"]`r`n`r`n"
  $s += "[mDiskFreeB]`r`nMeasure=FreeDiskSpace`r`nDrive=C:`r`nUpdateDivider=50`r`n`r`n[mDiskTotalB]`r`nMeasure=FreeDiskSpace`r`nDrive=C:`r`nTotal=1`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mDiskFree]`r`nMeasure=Calc`r`nFormula=mDiskFreeB/1073741824`r`nUpdateDivider=50`r`n`r`n[mDiskTotal]`r`nMeasure=Calc`r`nFormula=mDiskTotalB/1073741824`r`nUpdateDivider=50`r`n`r`n"
  # alert miejsca na C:: czerwony tekst < 10 GB, bursztynowy < 25 GB, napis !! przy < 10 GB
  $s += "[mDiskAlert]`r`nMeasure=Calc`r`nFormula=mDiskFree`r`nUpdateDivider=50`r`n" +
        "IfCondition=(mDiskAlert < 10)`r`nIfTrueAction=[!SetOption TxtDisk FontColor `"255,42,31`"][!UpdateMeter TxtDisk][!Redraw]`r`n" +
        "IfCondition2=(mDiskAlert >= 10) && (mDiskAlert < 25)`r`nIfTrueAction2=[!SetOption TxtDisk FontColor `"255,176,0`"][!UpdateMeter TxtDisk][!Redraw]`r`n" +
        "IfCondition3=(mDiskAlert >= 25)`r`nIfTrueAction3=[!SetOption TxtDisk FontColor `"0,229,255`"][!UpdateMeter TxtDisk][!Redraw]`r`n`r`n"
  $s += "[mDiskFlag]`r`nMeasure=Calc`r`nFormula=(mDiskFree < 10)`r`nSubstitute=`"1`":`"!!`",`"0`":`"`"`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mDiskUsedPct]`r`nMeasure=Calc`r`nFormula=(mDiskTotalB-mDiskFreeB)/mDiskTotalB*100`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mBat]`r`nMeasure=Plugin`r`nPlugin=PowerPlugin`r`nPowerState=PERCENT`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mAc]`r`nMeasure=Plugin`r`nPlugin=PowerPlugin`r`nPowerState=ACLINE`r`nSubstitute=`"0`":`"na baterii`",`"1`":`"zasilacz`"`r`nUpdateDivider=50`r`n`r`n"
  # podsumowanie sprzatania (maintenance.ps1 -> maint.txt: data;zwolnione GB;C: wolne GB;limit WSL GB;VHDX GB)
  $s += "[mMaint]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=file://C:\Users\piotr\RedTeam\maint.txt`r`nRegExp=(?s)^([^;]*);([^;]*);([^;]*);([^;]*);([^;]*)`r`nUpdateRate=600`r`n`r`n"
  $mi = 0; foreach ($k in 'D', 'F', 'C', 'L', 'V') { $mi++; $s += "[mMt$k]`r`nMeasure=Plugin`r`nPlugin=WebParser`r`nURL=[mMaint]`r`nStringIndex=$mi`r`n`r`n" }
  $s += Frame "$USER`: ~ (sys)" $cmd
  $s += Txt 'TxtMaint' ($W - 16) 206 "[mMtD]  +[mMtF]G  lim [mMtL]G  vhdx [mMtV]G" 'Amber' -right
  $s += Txt 'LblWsl' 16 62 "$($IC.wsl) wsl" 'Red'
  $s += Txt 'TxtWsl' 92 62 '%1' 'Cyan' ; $s = $s -replace '(\[TxtWsl\]\r\n)', "`$1MeasureName=mWsl`r`n"
  $s += Txt 'LblDisk' 16 84 "$($IC.disk) C:" 'Red'
  $s += Bar 'BarDisk' 92 87 300 'mDiskUsedPct' 70 90 $HEAT
  $s += Txt 'TxtDisk' 404 84 '[mDiskFree:0] GB wolne z [mDiskTotal:0] ([mDiskUsedPct:0]%) [mDiskFlag]' 'Cyan'
  $s += Txt 'LblBat' 16 106 "$($IC.bat) bat" 'Red'
  $s += Bar 'BarBat' 92 109 300 'mBat' 20 50 @('Red', 'Amber', 'Green')
  $s += Txt 'TxtBat' 404 106 '[mBat:0]% ([mAc])' 'Cyan'
  # trzy wykresy obok siebie (1 punkt = 1 s)
  $gx = 16, 230, 444
  $s += Txt 'LblGCpu' $gx[0] 132 "$($IC.cpu) cpu" 'Red'
  $s += Txt 'ValGCpu' ($gx[0] + 200) 132 '[mCPU:0]%' 'Cyan' -right
  $s += Txt 'LblGRam' $gx[1] 132 "$($IC.ram) ram" 'Red'
  $s += Txt 'ValGRam' ($gx[1] + 200) 132 '[mRamUsed:1]/[mRamTotal:1]G' 'Amber' -right
  $s += Txt 'LblGNet' $gx[2] 132 "$($IC.net) net" 'Red'
  $s += Txt 'ValGNet' ($gx[2] + 200) 132 "[mNetInKB:0]$ARRD [mNetOutKB:0]$ARRU" 'Cyan' -right
  $s += Graph 'GraphCpu' $gx[0] 152 200 40 'mCPU' 'Cyan'
  $s += Graph 'GraphRam' $gx[1] 152 200 40 'mRamPct' 'Amber'
  $s += Graph 'GraphNet' $gx[2] 152 200 40 'mNetIn' 'Cyan' 'mNetOut' 'Hot' -auto
  $s += Prompt2 206
  [IO.File]::WriteAllText("$out\Sys.ini", $s, $enc)
}

# ============================================================ FETCH
function Gen-Fetch {
  $W = 660; $H = 336
  $cmd = "$USER`:~`$ fastfetch"
  $s = Head 'Fetch' 'Terminalowy fastfetch na zywo (ThinkPad T14s, czerwony motyw)' $W $H $cmd.Length
  $s += "[mCPU]`r`nMeasure=CPU`r`nProcessor=0`r`n`r`n" + $mRam + $mNet
  $s += "[mDiskUsedB]`r`nMeasure=FreeDiskSpace`r`nDrive=C:`r`nInvertMeasure=1`r`nUpdateDivider=50`r`n`r`n[mDiskTotalB]`r`nMeasure=FreeDiskSpace`r`nDrive=C:`r`nTotal=1`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mDiskUsed]`r`nMeasure=Calc`r`nFormula=mDiskUsedB/1073741824`r`nUpdateDivider=50`r`n`r`n[mDiskTotal]`r`nMeasure=Calc`r`nFormula=mDiskTotalB/1073741824`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mDiskPct]`r`nMeasure=Calc`r`nFormula=mDiskUsedB/mDiskTotalB*100`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mBat]`r`nMeasure=Plugin`r`nPlugin=PowerPlugin`r`nPowerState=Percent`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mAC]`r`nMeasure=Plugin`r`nPlugin=PowerPlugin`r`nPowerState=ACLine`r`nSubstitute=`"Online`":`"AC`",`"Offline`":`"BAT`",`"1`":`"AC`",`"0`":`"BAT`"`r`nUpdateDivider=50`r`n`r`n"
  $s += "[mUp]`r`nMeasure=Uptime`r`nFormat=%4!i!d %3!02i!h %2!02i!m %1!02i!s`r`n`r`n"
  $s += "[mHM]`r`nMeasure=Time`r`nFormat=%H:%M`r`nUpdateDivider=10`r`n`r`n[mDate]`r`nMeasure=Time`r`nFormat=%a %d.%m.%Y`r`nUpdateDivider=50`r`n`r`n"
  $s += Frame "$USER`: ~" $cmd
  # duzy zegar w rogu
  $s += "[ClockBig]`r`nMeter=String`r`nMeterStyle=sText`r`nX=(#W#-16)`r`nY=36`r`nStringAlign=Right`r`nFontSize=28`r`nFontColor=#Hot#`r`nMeasureName=mHM`r`nText=%1`r`n`r`n"
  $s += Txt 'ClockDate' '(#W#-16)' 84 '[mDate]' 'Cyan' -right
  # logo ThinkPad z polblokow (4 wiersze) + podpis
  $L = [ordered]@{
    T = @("$UP$FULL$UP", " $FULL ", " $FULL ", " $UP ")
    h = @("$FULL  ", "$FULL$UP$DN", "$FULL $FULL", "$UP $UP")
    i = @("$DOT", "$FULL", "$FULL", "$UP")
    n = @("   ", "$FULL$UP$DN", "$FULL $FULL", "$UP $UP")
    k = @("$FULL  ", "$FULL $FULL", "$FULL$UP$DN", "$UP $UP")
    P = @("$FULL$UP$DN", "$FULL$DN$UP", "$FULL  ", "$UP  ")
    a = @("   ", "$DN$UP$DN", "$FULL$DN$FULL", "$UP $UP")
    d = @("  $FULL", "$DN$DN$FULL", "$FULL $FULL", "$UP$UP$UP")
  }
  $rows = for ($r = 0; $r -lt 4; $r++) { ($L.Values | ForEach-Object { $_[$r] }) -join ' ' }
  $width = $rows[0].Length
  $sub = "T 1 4 s  $MID  G E N  1"
  $subPad = ' ' * [math]::Max(0, [int](($width - $sub.Length) / 2))
  $logo = ($rows + @('', "$subPad$sub", '', 'root@night-city:~# _')) -join '#CRLF#'
  $s += "[MeterLogo]`r`nMeter=String`r`nMeterStyle=sText`r`nX=16`r`nY=98`r`nFontColor=#Red#`r`nInlineSetting=Color | #Bone#`r`nInlinePattern=$DOT`r`nText=$logo`r`n`r`n"
  $ix = 16 + ($width + 3) * 8
  $s += Txt 'MeterUser' $ix 66 $USER 'Hot'
  $s += Txt 'MeterSep' $ix 82 ('-' * 25) 'Dim'
  $keys = @("$($IC.os) OS", "$($IC.host) Host", "$($IC.wsl) WSL", "$($IC.cpu) CPU", "$($IC.ram) Memory", "$($IC.disk) Disk C", "$($IC.net) Net", "$($IC.bat) Battery", "$($IC.up) Uptime") | ForEach-Object { "$_ $ARROW" }
  $s += Txt 'MeterKeys' $ix 98 ($keys -join '#CRLF#') 'Red'
  $vals = @(
    'Windows 11 Pro 26300', 'ThinkPad T14s Gen 1', 'Debian 13 (trixie) on WSL2', 'AMD Ryzen 7 PRO 4750U  [mCPU:0]%',
    '[mRamUsed:1] / [mRamTotal:1] GiB ([mRamPct:0]%)', '[mDiskUsed:1] / [mDiskTotal:1] GiB ([mDiskPct:0]%)',
    "down [mNetInKB:0] KB/s   up [mNetOutKB:0] KB/s", '[mBat:0]% [mAC]', '[mUp]')
  $pat = '\d+(?:\.\d+)?(?: GiB| KB/s|%)|\d+(?:\.\d+)?(?= /)|\d+d \d+h \d+m \d+s'
  $s += "[MeterValues]`r`nMeter=String`r`nMeterStyle=sText`r`nX=$($ix + 104)`r`nY=98`r`nInlineSetting=Color | #Cyan#`r`nInlinePattern=$pat`r`nText=$($vals -join '#CRLF#')`r`n`r`n"
  # paleta Red Facet (RGB)
  $top = '43,26,33', '232,40,62', '111,191,138', '227,182,95', '111,143,224', '179,127,214', '95,196,201', '217,205,208'
  $bot = '107,84,91', '255,84,104', '143,217,166', '242,203,124', '142,169,242', '205,155,235', '134,218,223', '255,244,246'
  $sh = @(); $n = 1
  foreach ($r in 0, 1) { $cols = if ($r -eq 0) { $top } else { $bot }
    for ($c = 0; $c -lt 8; $c++) { $nm = if ($n -eq 1) { 'Shape' } else { "Shape$n" }; $sh += "$nm=Rectangle $($c * 26),$($r * 12),26,12 | Fill Color $($cols[$c]) | StrokeWidth 0"; $n++ } }
  $s += "[MeterColors]`r`nMeter=Shape`r`nX=$ix`r`nY=270`r`n" + ($sh -join "`r`n") + "`r`n`r`n"
  $s += Prompt2 306
  [IO.File]::WriteAllText("$out\Fetch.ini", $s, $enc)
}

Gen-Top; Gen-Sys; Gen-Fetch
'Wygenerowano: Top, Sys, Fetch -> ' + $out
