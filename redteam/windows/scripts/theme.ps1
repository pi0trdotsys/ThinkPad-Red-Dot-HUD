# Przelacznik motywu RedTeam.  theme.ps1 holo | classic | status      (uruchamiac w zwyklym terminalu)
# holo    = tapeta 3D, skin Core, shader terminala, kursory Holo, sekwencja startowa z reaktorem
# classic = stan "v1 Red Facet": dokladnie to, co bylo wczesniej (tapeta, kursory z kopii, bez shadera i Core)
param([ValidateSet('holo', 'classic', 'status')][string]$Mode = 'status', [switch]$NoLockScreen)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot; $stateFile = "$root\theme-state.json"; $bk = "$root\backup-v1-red-facet"
$ps5 = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"; $rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'
$cur = 'classic'; if (Test-Path $stateFile) { $cur = (Get-Content $stateFile -Raw | ConvertFrom-Json).theme }
if ($Mode -eq 'status') { "Motyw: $cur"; return }
$holo = $Mode -eq 'holo'
@{ theme = $Mode } | ConvertTo-Json | Set-Content $stateFile -Encoding ASCII

# --- terminal: jeden wpis w profiles.defaults, reszta pliku bez zmian
$ts = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
if (Test-Path $ts) {
  $t = [IO.File]::ReadAllText($ts)
  $t2 = [regex]::Replace($t, '(?m)^[ \t]*"experimental\.pixelShaderPath"[^\r\n]*\r?\n', '')
  if ($holo) { $v = ("$root\holo\holo.hlsl" | ConvertTo-Json); $t2 = [regex]::Replace($t2, '("defaults"\s*:\s*\{[ \t]*\r?\n)', { param($m) $m.Groups[1].Value + '            "experimental.pixelShaderPath": ' + $v + ",`r`n" }, 1) }
  $null = $t2 | ConvertFrom-Json                      # nie zapisuj uszkodzonego pliku
  if ($t2 -ne $t) { [IO.File]::WriteAllText($ts, $t2, [Text.UTF8Encoding]::new($false)) }
  'terminal: shader ' + $(if ($holo) { 'wlaczony' } else { 'wylaczony' })
}

# --- kursory
$ck = 'HKCU:\Control Panel\Cursors'
$old = if (Test-Path "$bk\cursors.json") { Get-Content "$bk\cursors.json" -Raw | ConvertFrom-Json } else { [pscustomobject]@{} }
if ($holo) {
  $cd = "$env:LOCALAPPDATA\Cursors\RedTeamHolo"
  if (-not (Test-Path "$cd\arrow.cur")) { New-Item -ItemType Directory -Force $cd | Out-Null; Copy-Item "$root\holo\cursors\*" $cd -Force }
  $map = [ordered]@{ Arrow = 'arrow.cur'; Help = 'help.cur'; AppStarting = 'working.ani'; Wait = 'busy.ani'; Crosshair = 'cross.cur'; IBeam = 'beam.cur'; NWPen = 'pen.cur'; No = 'no.cur'; SizeNS = 'size_ns.cur'; SizeWE = 'size_we.cur'; SizeNWSE = 'size_nwse.cur'; SizeNESW = 'size_nesw.cur'; SizeAll = 'move.cur'; UpArrow = 'alt.cur'; Hand = 'link.cur' }
  foreach ($e in $map.GetEnumerator()) { Set-ItemProperty $ck $e.Key "$cd\$($e.Value)" }
  Set-ItemProperty $ck '(default)' 'RedTeam Holo'
  if (-not (Test-Path "$ck\Schemes")) { New-Item "$ck\Schemes" | Out-Null }
  Set-ItemProperty "$ck\Schemes" 'RedTeam Holo' (($map.Values | ForEach-Object { "$cd\$_" }) -join ',')
} else {
  foreach ($p in $old.PSObject.Properties) { if ($p.Value -is [string]) { Set-ItemProperty $ck $p.Name $p.Value } }
}
Add-Type -Name Spi -Namespace RT -MemberDefinition '[DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, IntPtr c, uint d);'
[void][RT.Spi]::SystemParametersInfo(0x57, 0, [IntPtr]::Zero, 3)
"kursory: $((Get-ItemProperty $ck).Arrow)"

# --- skin Core, pozycje i tapeta (apply-layout czyta theme-state.json)
if (Get-Process Rainmeter -ErrorAction SilentlyContinue) {
  if (-not $holo) { foreach ($n in 'Core', 'HoloT14s', 'HoloClock', 'HoloSkyL', 'HoloSkyR', 'HoloRainL', 'HoloRainR', 'HoloRainL2', 'HoloRainR2', 'HoloAudio', 'HoloPulseL', 'HoloPulseC', 'HoloPulseR', 'HoloTrafL', 'HoloTrafR') { & $rm '!DeactivateConfig' "RedTeam\$n" } }
}
& $ps5 -NoProfile -ExecutionPolicy Bypass -File "$root\apply-layout.ps1" -Force

# --- ekran blokady
if (-not $NoLockScreen) {
  $img = if ($holo) { "$root\wallpapers\holo4-lock.png" } else { "$root\wallpaper.png" }
  if ($holo -and -not (Test-Path $img)) { & "$root\make-wallpaper-holo.ps1" -Width 1920 -Height 1080 -Out $img | Out-Null }
  try { & $ps5 -NoProfile -ExecutionPolicy Bypass -File "$root\set-lockscreen.ps1" -Image $img } catch { "ekran blokady: $($_.Exception.Message)" }
}
"Motyw: $Mode"
