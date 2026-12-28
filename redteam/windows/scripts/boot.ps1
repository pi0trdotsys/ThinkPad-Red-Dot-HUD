param([switch]$NoWait)
# Animacja "boot log" po zalogowaniu: pelnoekranowy, przezroczysty dla myszy skin Boot na monitorze docelowym.
# Skin sam sie wylacza po ok. 8 s (plynne wygaszenie). Uruchamiany z zadania logowania "RedTeam Boot", reczny test: boot.ps1
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
try { if ((Get-Content (Join-Path $root 'theme-state.json') -Raw -ErrorAction Stop | ConvertFrom-Json).theme -eq 'holo') { & (Join-Path $root 'boot-holo.ps1') -NoWait:$NoWait; exit } } catch { }   # motyw holo ma wlasna sekwencje
$rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'
$skinDir = Join-Path $env:USERPROFILE 'OneDrive\Dokumenty\Rainmeter\Skins\RedTeam\Boot'
if (-not (Test-Path $skinDir)) { $skinDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Rainmeter\Skins\RedTeam\Boot' }
if (-not $NoWait) { for ($i = 0; $i -lt 40 -and -not (Get-Process Rainmeter -ErrorAction SilentlyContinue); $i++) { Start-Sleep 1 }; Start-Sleep 4 }
if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { exit 1 }

# --- parametry z layout-state: "3440x1440x144|1.5|@1" (rozdzielczosc x dpi | skala | monitor)
$w = 1920; $h = 1080; $s = '1'; $at = ''
$ls = Join-Path $root 'layout-state.json'
if (Test-Path $ls) {
  try {
    $p = (Get-Content $ls -Raw | ConvertFrom-Json).skin.Split('|'); $d = $p[0].Split('x')
    $w = [int]$d[0]; $h = [int]$d[1]; $s = $p[1]; if ($p.Count -gt 2) { $at = $p[2] }
  } catch {}
}
$prof = 'mobile'; $ps = Join-Path $root 'profile-state.json'
if (Test-Path $ps) { try { $prof = (Get-Content $ps -Raw | ConvertFrom-Json).mode } catch {} }

$cpuName = ((Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0').ProcessorNameString -replace '\s+',' ' -replace ' with Radeon Graphics','').Trim()
# --- linie logu: znacznik OK + tekst; pojawiaja sie kolejno
$lines = @(
  @('hdr', 'RED FACET firmware 1.0 : ThinkPad T14s Gen1'),
  @('ok', ('cpu      ' + $cpuName)),
  @('ok', 'mem      [mRam:1] GiB'),
  @('ok', 'disk c:  [mDf:0] GB free'),
  @('ok', "display  ${w}x${h}  scale $s"),
  @('ok', 'wsl2     debian  net=mirrored'),
  @('ok', 'rainmeter  fetch sys top watch'),
  @('ok', "profile  $prof"),
  @('login', 'piotr@ThinkPad-T14s-Piotr login: ')
)
$sb = New-Object Text.StringBuilder
function A([string]$t) { [void]$sb.Append($t + "`r`n") }
A '[Rainmeter]'; A 'Update=40'; A 'DefaultUpdateDivider=1'; A 'AccentColor=226,35,26'
A 'OnRefreshAction=[!ZPos 2][!SetClickThrough 1][!Draggable 0][!KeepOnScreen 0]'; A ''
A '[Metadata]'; A 'Name=RedTeam Boot'; A 'Author=piotr'; A 'Information=Animacja boot log po zalogowaniu'; A 'Version=1.0'; A ''
A '[Variables]'; A 'FontFace=JetBrainsMono Nerd Font Mono'; A "S=$s"; A "W=$w"; A "H=$h"; A ''
A '[mTick]'; A 'Measure=Calc'; A 'Formula=(mTick+1)'; A 'DynamicVariables=1'
A 'IfCondition=(mTick >= 235)'; A 'IfTrueAction=[!DeactivateConfig]'; A ''
# alfa: pelna do 170, potem liniowo do 0 przy 230
A '[mA]'; A 'Measure=Calc'; A 'Formula=(mTick < 170 ? 255 : Clamp(255 - (mTick-170)*4.3, 0, 255))'; A 'DynamicVariables=1'; A ''
A '[mCpu]'; A 'Measure=Registry'; A 'RegHKey=HKEY_LOCAL_MACHINE'; A 'RegSubKey=HARDWARE\DESCRIPTION\System\CentralProcessor\0'; A 'RegValue=ProcessorNameString'
A 'UpdateDivider=-1'; A ''
A '[mRam]'; A 'Measure=PhysicalMemory'; A 'Total=1'; A 'UpdateDivider=-1'; A ''
A '[mRamG]'; A 'Measure=Calc'; A 'Formula=(mRam/1073741824)'; A 'UpdateDivider=-1'; A ''
A '[mDfB]'; A 'Measure=FreeDiskSpace'; A 'Drive=C:'; A 'UpdateDivider=-1'; A ''
A '[mDf]'; A 'Measure=Calc'; A 'Formula=(mDfB/1073741824)'; A 'UpdateDivider=-1'; A ''
A '[MeterBG]'; A 'Meter=Shape'; A 'DynamicVariables=1'
A 'Shape=Rectangle 0,0,#W#,#H# | Fill Color 7,4,6,[mA] | StrokeWidth 0'
A 'Shape2=Rectangle 0,0,#W#,(3*#S#) | Fill Color 255,42,31,[mA] | StrokeWidth 0'; A ''
A '[sBoot]'; A 'FontFace=#FontFace#'; A 'FontSize=(13*#S#)'; A 'AntiAlias=1'; A 'DynamicVariables=1'; A 'FontColor=217,217,217,[mA]'; A ''
$y0 = 70; $dy = 26; $i = 0
foreach ($l in $lines) {
  $y = "(($y0 + $i * $dy) * #S#)"; $t0 = 18 + $i * 14
  switch ($l[0]) {
    'ok' {
      A "[Tag$i]"; A 'Meter=String'; A 'MeterStyle=sBoot'; A "X=(48*#S#)"; A "Y=$y"; A 'FontColor=0,230,118,[mA]'; A "Hidden=([mTick] < $t0)"; A 'Text=[  OK  ]'; A ''
      A "[Line$i]"; A 'Meter=String'; A 'MeterStyle=sBoot'; A "X=(48*#S#+100*#S#)"; A "Y=$y"; A "Hidden=([mTick] < $t0)"; A "Text=$($l[1])"; A ''
      # miejsce (o jedna kolumne dalej) dla tekstu: nazwa rejestru liczona z measure, wiec cpu/mem/disk dostaja wartosci przez bracket
    }
    'hdr' {
      A "[Line$i]"; A 'Meter=String'; A 'MeterStyle=sBoot'; A "X=(48*#S#)"; A "Y=$y"; A 'FontColor=255,42,31,[mA]'; A "Hidden=([mTick] < $t0)"; A "Text=$($l[1])"; A ''
    }
    'login' {
      A "[Line$i]"; A 'Meter=String'; A 'MeterStyle=sBoot'; A "X=(48*#S#)"; A "Y=(($y0 + $i * $dy + 14) * #S#)"; A "Hidden=([mTick] < $t0)"
      A "Text=$($l[1])"; A ''
      A "[Cur$i]"; A 'Meter=String'; A 'MeterStyle=sBoot'; A "X=0R"; A "Y=0r"; A 'FontColor=255,42,31,[mA]'
      A "Hidden=(([mTick] < $t0) || (Trunc([mTick]/12) % 2 = 0))"; A ('Text=' + [char]0x2588); A ''
    }
  }
  $i++
}
$sb.ToString() | Out-Null
$ini = $sb.ToString().Replace('[mRam:1]', '[mRamG:1]')
if (-not (Test-Path $skinDir)) { New-Item -ItemType Directory $skinDir -Force | Out-Null; $new = $true } else { $new = $false }
[IO.File]::WriteAllText((Join-Path $skinDir 'Boot.ini'), $ini, (New-Object Text.UnicodeEncoding($false, $true)))
if ($new) { & $rm '!RefreshApp'; Start-Sleep 4 }
& $rm '!DeactivateConfig' 'RedTeam\Boot'; Start-Sleep -Milliseconds 400
& $rm '!ActivateConfig' 'RedTeam\Boot' 'Boot.ini'; Start-Sleep -Milliseconds 800
& $rm '!SetWindowPosition' "0$at" "0$at" '0' '0' 'RedTeam\Boot'
