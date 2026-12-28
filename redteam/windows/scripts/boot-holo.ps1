# Sekwencja startowa hologramu: reaktor rozpedza sie na srodku ekranu, log po lewej, SYSTEM ONLINE, wygaszenie.
# Osobny skin RedTeam\BootHolo; klasyczny Boot zostaje. Wolany przez boot.ps1, gdy motyw = holo. Test: boot-holo.ps1 -NoWait
param([switch]$NoWait, [int]$OffsetX = 0)   # OffsetX: przesuniecie okna (test poza ekranem)
$inv = [Globalization.CultureInfo]::InvariantCulture
$rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'
$skins = Join-Path $env:USERPROFILE 'OneDrive\Dokumenty\Rainmeter\Skins\RedTeam'
if (-not (Test-Path "$skins\Core\core-bg.png")) { exit 1 }
if (-not $NoWait) { for ($i = 0; $i -lt 40 -and -not (Get-Process Rainmeter -ErrorAction SilentlyContinue); $i++) { Start-Sleep 1 }; Start-Sleep 4 }
if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { exit 1 }
$w = 1920; $h = 1080; $at = ''; $prof = 'mobile'
try { $p = (Get-Content "$PSScriptRoot\layout-state.json" -Raw | ConvertFrom-Json).skin.Split('|'); $d = $p[0].Split('x'); $w = [int]$d[0]; $h = [int]$d[1]; if ($p.Count -gt 2) { $at = $p[2] } } catch {}
try { $prof = (Get-Content "$PSScriptRoot\profile-state.json" -Raw | ConvertFrom-Json).mode } catch {}
Add-Type -AssemblyName System.Drawing
$im = [Drawing.Image]::FromFile("$skins\Core\core-bg.png"); $px = $im.Width; $im.Dispose()
$S = $px / 540.0; $hAll = $h; $wAll = $w; $h = $px + 80; $w = [int][math]::Min($w, $px + 700 * $S); $xWin = [int](($wAll - $w) / 2); $yWin = [int](($hAll - $h) / 2); $x0 = [int](($w - $px) / 2); $y0 = [int](($h - $px) / 2); $half = $px / 2
function N([double]$v) { ($v * $S).ToString('0.##', $inv) }
$sb = New-Object Text.StringBuilder
function A([string]$t) { [void]$sb.Append($t + "`r`n") }
$END = 104; $FADE = 84
A '[Rainmeter]'; A 'Update=80'; A 'OnRefreshAction=[!ZPos 2][!SetClickThrough 1][!Draggable 0][!KeepOnScreen 0]'; A ''
A '[Metadata]'; A 'Name=RedTeam BootHolo'; A 'Author=piotr'; A 'Version=1.0'; A ''
A '[Variables]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A ''
A '[mTick]'; A 'Measure=Calc'; A 'Formula=(mTick+1.334)'; A "IfCondition=(mTick >= $END)"; A 'IfTrueAction=[!DeactivateConfig]'; A "IfCondition2=(mTick >= $FADE)"; A 'IfTrueAction2=[!FadeDuration 900][!HideFade]'; A ''
# postep z wyhamowaniem: 0..100 w ok. 95 klatek
A '[mP]'; A 'Measure=Calc'; A 'Formula=(Round(100*(1-((1-Min(mTick/64,1))**2.2))))'; A 'MinValue=0'; A 'MaxValue=100'; A ''
A '[mSpin]'; A 'Measure=Calc'; A 'Formula=((mTick*mTick*0.07) % 360)'; A 'MinValue=0'; A 'MaxValue=360'; A ''
A '[Bg]'; A 'Meter=Shape'; A 'DynamicVariables=1'; A "Shape=Rectangle 0,0,$w,$h | Fill Color 7,3,5,238 | StrokeWidth 0"; A "Shape4=Rectangle 0,0,$w,3 | Fill Color 255,42,31 | StrokeWidth 0"; A "Shape5=Rectangle 0,$($h-3),$w,3 | Fill Color 255,42,31 | StrokeWidth 0"
A "Shape2=Line 0,$([int]($h/2)),($x0*Min([mTick]/9,1)),$([int]($h/2)) | Stroke Color 255,42,31 | StrokeWidth 2"
A "Shape3=Line $w,$([int]($h/2)),($w-$x0*Min([mTick]/9,1)),$([int]($h/2)) | Stroke Color 255,42,31 | StrokeWidth 2"; A ''
A '[Core]'; A 'Meter=Image'; A 'ImageName=#SKINSPATH#RedTeam\Core\core-bg.png'; A "X=$x0"; A "Y=$y0"; A ''
A '[Rot]'; A 'Meter=Rotator'; A 'MeasureName=mSpin'; A 'ImageName=#SKINSPATH#RedTeam\Core\core-rot.png'; A "X=$x0"; A "Y=$y0"; A "W=$px"; A "H=$px"; A "OffsetX=$half"; A "OffsetY=$half"; A 'RotationAngle=6.2832'; A ''
$i = 0; foreach ($r in @(@(222, 206, '255,42,31'), @(198, 184, '255,84,58'), @(176, 164, '226,35,26'), @(156, 146, '255,140,112'))) {
  A "[Arc$i]"; A 'Meter=Roundline'; A 'MeasureName=mP'; A "X=$x0"; A "Y=$y0"; A "W=$px"; A "H=$px"; A 'StartAngle=4.71239'; A 'RotationAngle=4.71239'; A 'Solid=1'; A 'AntiAlias=1'; A "LineStart=$(N $r[1])"; A "LineLength=$(N $r[0])"; A "LineColor=$($r[2])"; A ''; $i++ }
A '[Mask]'; A 'Meter=Image'; A 'ImageName=#SKINSPATH#RedTeam\Core\core-mask.png'; A "X=$x0"; A "Y=$y0"; A ''
A '[sM]'; A 'FontFace=#FontFace#'; A 'AntiAlias=1'; A 'DynamicVariables=1'; A 'StringAlign=CenterCenter'; A "X=$([int]($w/2))"; A ''
A '[Pct]'; A 'Meter=String'; A 'MeterStyle=sM'; A 'MeasureName=mP'; A "Y=$([int]($h/2 - 4*$S))"; A "FontSize=$(N 36)"; A 'StringStyle=Bold'; A 'FontColor=255,205,190'; A 'Text=%1%'; A ''
A '[St1]'; A 'Meter=String'; A 'MeterStyle=sM'; A "Y=$([int]($h/2 + 52*$S))"; A "FontSize=$(N 9)"; A 'FontColor=255,42,31'; A 'Text=INITIALIZING'; A 'Hidden=([mTick] >= 64)'; A ''
A '[St2]'; A 'Meter=String'; A 'MeterStyle=sM'; A "Y=$([int]($h/2 + 52*$S))"; A "FontSize=$(N 9)"; A 'FontColor=255,205,190'; A 'Text=SYSTEM ONLINE'; A 'Hidden=([mTick] < 64)'; A ''
$cpu = ([string][Microsoft.Win32.Registry]::GetValue('HKEY_LOCAL_MACHINE\HARDWARE\DESCRIPTION\System\CentralProcessor\0', 'ProcessorNameString', 'CPU') -replace '\s+', ' ' -replace ' with Radeon Graphics', '').Trim()
$free = [int]((Get-PSDrive C).Free / 1GB)
$log = @('reactor core', $cpu, 'memory bank 16 GB', "storage $free GB free", "display ${wAll}x$hAll", 'wsl2 debian link', "profile $prof", 'operator piotr')
$lx = [int][math]::Max(40, $x0 - 300 * $S); $ly = [int]($h / 2 - 4 * 30 * $S + 7 * $S)
A '[sL]'; A 'FontFace=#FontFace#'; A 'AntiAlias=1'; A 'DynamicVariables=1'; A "FontSize=$(N 9)"; A "X=$lx"; A ''
$k = 0; foreach ($l in $log) { A "[L$k]"; A 'Meter=String'; A 'MeterStyle=sL'; A "Y=$([int]($ly + $k*30*$S))"; A 'FontColor=255,84,58'; A "Hidden=([mTick] < $(6 + $k*6))"; A "Text=$($l.ToUpper())"; A ''; $k++ }
$dir = "$skins\BootHolo"; $new = -not (Test-Path $dir); New-Item -ItemType Directory -Force $dir | Out-Null
[IO.File]::WriteAllText("$dir\BootHolo.ini", $sb.ToString(), (New-Object Text.UnicodeEncoding($false, $true)))
if ($new) { & $rm '!RefreshApp'; Start-Sleep 4 }
& $rm '!DeactivateConfig' 'RedTeam\BootHolo'; Start-Sleep -Milliseconds 300
& $rm '!ActivateConfig' 'RedTeam\BootHolo' 'BootHolo.ini'; Start-Sleep -Milliseconds 100
& $rm '!SetWindowPosition' "$($xWin + $OffsetX)$at" "$yWin$at" '0' '0' 'RedTeam\BootHolo'
