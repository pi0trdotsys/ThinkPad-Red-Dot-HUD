$ErrorActionPreference='Stop'
$n=(Get-CimInstance Win32_Processor | Measure-Object NumberOfLogicalProcessors -Sum).Sum
$half=[int][math]::Ceiling($n/2)
$sb=[Text.StringBuilder]::new()
function A([string]$s){ [void]$sb.AppendLine($s) }

A @'
[Rainmeter]
Update=1000
AccentColor=226,35,26

[Metadata]
Name=RedTeam Top
Author=piotr
Information=htop na zywo (watki CPU, pamiec, siec, top procesow)
Version=1.0

[Variables]
FontFace=Consolas
FontSize=10
Red=226,35,26
Hot=255,42,31
Dim=122,18,16
Bone=217,217,217
Amber=255,176,0
W=520
H=468

[sText]
FontFace=#FontFace#
FontSize=#FontSize#
FontColor=#Bone#
AntiAlias=1
DynamicVariables=1

[mCPU]
Measure=CPU
Processor=0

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

[mSwapUsedB]
Measure=SwapMemory

[mSwapTotalB]
Measure=SwapMemory
Total=1

[mSwapUsed]
Measure=Calc
Formula=mSwapUsedB/1073741824

[mSwapTotal]
Measure=Calc
Formula=mSwapTotalB/1073741824

[mSwapPct]
Measure=Calc
Formula=mSwapUsedB/mSwapTotalB*100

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

[mBlink]
Measure=Calc
Formula=(Counter % 2)
Substitute="0":"█","1":"▁"

[mProcs]
Measure=Plugin
Plugin=RunCommand
Program=C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe
Parameter=-NoProfile -ExecutionPolicy Bypass -File "C:\Users\piotr\RedTeam\top-procs.ps1"
State=Hide
OutputType=ANSI
Timeout=8000
FinishAction=[!UpdateMeter ProcList][!Redraw]

[mProcsTick]
Measure=Calc
Formula=1
UpdateDivider=10
OnUpdateAction=[!CommandMeasure mProcs "Run"]

[MeterBG]
Meter=Shape
Shape=Rectangle 0,0,#W#,#H# | Fill Color 10,7,8,228 | StrokeWidth 1 | Stroke Color #Dim#
Shape2=Rectangle 0,0,#W#,24 | Fill Color 38,10,12,255 | StrokeWidth 0

[MeterTitle]
Meter=String
MeterStyle=sText
X=10
Y=4
FontColor=#Hot#
Text=piotr@ThinkPad-T14s-Piotr: ~ (htop)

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
Text=piotr@ThinkPad-T14s-Piotr:~$ htop

'@

# słupki wątków CPU (dwie kolumny)
for($i=1;$i -le $n;$i++){
  $col=[int](($i-1) -ge $half); $row=($i-1) % $half
  $x0=16+$col*250; $y=62+$row*18
  A "[mC$i]"
  A "Measure=CPU"
  A "Processor=$i"
  A ""
  A "[LblC$i]"
  A "Meter=String"
  A "MeterStyle=sText"
  A "X=$x0"
  A "Y=$y"
  A "FontColor=#Dim#"
  A ("Text={0:D2}" -f $i)
  A ""
  A "[BarC$i]"
  A "Meter=Shape"
  A "X=$($x0+22)"
  A "Y=$($y+3)"
  A "DynamicVariables=1"
  A "Shape=Rectangle 0,0,140,10 | Fill Color 24,8,10 | StrokeWidth 1 | Stroke Color #Dim#"
  A "Shape2=Rectangle 1,1,([mC${i}]*1.38),8 | Fill Color #Red# | StrokeWidth 0"
  A ""
  A "[PctC$i]"
  A "Meter=String"
  A "MeterStyle=sText"
  A "X=$($x0+228)"
  A "Y=$y"
  A "StringAlign=Right"
  A "Text=[mC${i}:0]%"
  A ""
}
$yMem = 62 + $half*18 + 8
A @"
[LblMem]
Meter=String
MeterStyle=sText
X=16
Y=$yMem
FontColor=#Red#
Text=Mem

[BarMem]
Meter=Shape
X=52
Y=$($yMem+3)
DynamicVariables=1
Shape=Rectangle 0,0,300,10 | Fill Color 24,8,10 | StrokeWidth 1 | Stroke Color #Dim#
Shape2=Rectangle 1,1,([mRamPct]*2.98),8 | Fill Color #Red# | StrokeWidth 0

[TxtMem]
Meter=String
MeterStyle=sText
X=362
Y=$yMem
Text=[mRamUsed:1]/[mRamTotal:1]G ([mRamPct:0]%)

[LblSwp]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+18)
FontColor=#Red#
Text=Cmt

[BarSwp]
Meter=Shape
X=52
Y=$($yMem+21)
DynamicVariables=1
Shape=Rectangle 0,0,300,10 | Fill Color 24,8,10 | StrokeWidth 1 | Stroke Color #Dim#
Shape2=Rectangle 1,1,([mSwapPct]*2.98),8 | Fill Color #Amber# | StrokeWidth 0

[TxtSwp]
Meter=String
MeterStyle=sText
X=362
Y=$($yMem+18)
Text=[mSwapUsed:1]/[mSwapTotal:1]G ([mSwapPct:0]%)

[TxtNet]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+42)
FontColor=#Red#
Text=net
[TxtNetVal]
Meter=String
MeterStyle=sText
X=52
Y=$($yMem+42)
Text=down [mNetInKB:0] KB/s    up [mNetOutKB:0] KB/s    cpu [mCPU:0]%

[ProcHead]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+68)
FontColor=#Hot#
Text=PROCESS                      MEM

[ProcSep]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+84)
FontColor=#Dim#
Text=---------------------------------

[ProcList]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+100)
MeasureName=mProcs
Text=%1

[MeterP2a]
Meter=String
MeterStyle=sText
X=16
Y=$($yMem+100+7*16+14)
FontColor=#Dim#
Text=╰─

[MeterP2b]
Meter=String
MeterStyle=sText
X=0R
Y=$($yMem+100+7*16+14)
FontColor=#Red#
Text=piotr@ThinkPad-T14s-Piotr

[MeterP2c]
Meter=String
MeterStyle=sText
X=8R
Y=$($yMem+100+7*16+14)
Text=[~]

[MeterP2d]
Meter=String
MeterStyle=sText
X=8R
Y=$($yMem+100+7*16+14)
FontColor=#Red#
Text=❯

[MeterCursor]
Meter=String
MeterStyle=sText
X=8R
Y=$($yMem+100+7*16+14)
FontColor=#Hot#
MeasureName=mBlink
Text=%1
"@

$text=$sb.ToString()
$base = Join-Path $PSScriptRoot 'skin-base'
[IO.File]::WriteAllText((Join-Path $base 'Top.ini'),$text,[Text.UTF8Encoding]::new($false))
"skin-base\Top.ini zapisany: $n wątków, kolumny po $half, yMem=$yMem. Dalej: pwsh -File scale-skins.ps1 -Scale 1.5"
