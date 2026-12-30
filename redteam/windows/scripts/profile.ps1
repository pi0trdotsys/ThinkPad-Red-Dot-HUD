param(
  [ValidateSet('auto', 'dock', 'mobile')][string]$Mode = 'auto',
  [switch]$Quiet
)
# Profile RedTeam: dock (podlaczony drugi monitor) i mobile (sam laptop).
# Zmienia: plan zasilania, skiny Rainmeter i (jesli zainstalowane) uklad komorebi.
# Wywolywany z apply-layout.ps1 przy zmianie zestawu monitorow. Reczny wymus: profile.ps1 -Mode dock|mobile
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$stateFile = Join-Path $root 'profile-state.json'

Add-Type -AssemblyName System.Windows.Forms
if ($Mode -eq 'auto') {
  # dock = podlaczony zewnetrzny monitor (rowniez przy zamknietej klapie, gdy laptopowy panel jest wylaczony).
  # VideoOutputTechnology: 0x80000000 = wewnetrzny panel, 11 = eDP; wszystko inne to zewnetrzne wyjscie.
  $ext = $null
  try {
    $ext = @(Get-CimInstance -Namespace root\wmi -ClassName WmiMonitorConnectionParams -ErrorAction Stop |
      Where-Object { $_.Active -and $_.VideoOutputTechnology -ne 2147483648 -and $_.VideoOutputTechnology -ne -2147483648 -and $_.VideoOutputTechnology -ne 11 }).Count
  } catch {}
  if ($null -eq $ext) { $ext = [System.Windows.Forms.Screen]::AllScreens.Count - 1 }
  $Mode = if ($ext -gt 0) { 'dock' } else { 'mobile' }
}

$last = $null; if (Test-Path $stateFile) { try { $last = Get-Content $stateFile -Raw | ConvertFrom-Json } catch {} }

# --- plany zasilania: kopie planu Zrownowazonego, wspolne GUID-y ustawien procesora
$SUB = '54533251-82be-4824-96c1-47b60b740d00'
$BOOST = 'be337238-0d82-4146-a960-4f3749d470c7'   # tryb boost procesora (0 wylaczony, 2 agresywny, 4 wydajny agresywny)
$MAXP = 'bc5038f7-23e0-4960-96da-33abaf5935ec'    # maksymalny stan procesora %
$EPP = '36687f9e-e3a5-4dbf-b1dc-15eb381c6863'    # preferencja energetyczna (0 wydajnosc ... 100 oszczedzanie)
$VID = '7516b95f-f776-4464-8c53-06167f40cc99'; $DISP = '3c0bc021-c8a8-4e07-a973-6b14cbcb2b7e'   # wygaszenie ekranu (s)

function Get-RtScheme([string]$name) {
  $line = powercfg /list | Where-Object { $_ -match [regex]::Escape("($name)") } | Select-Object -First 1
  if ($line -match '([0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12})') { return $Matches[1] }
  return $null
}
function New-RtScheme([string]$name, [scriptblock]$cfg) {
  $g = Get-RtScheme $name
  if (-not $g) {
    $base = (Get-RtScheme 'Zrównoważony'); if (-not $base) { $base = '381b4222-f694-41f0-9685-ff5bb260df2e' }
    $out = powercfg /duplicatescheme $base
    if ("$out" -match '([0-9a-fA-F]{8}-([0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12})') { $g = $Matches[1] } else { Write-Warning "plan $name nie powstal: $out"; return $null }
    powercfg /changename $g $name 2>&1 | Out-Null
  }
  & $cfg $g     # ustawienia sa idempotentne, wiec zawsze dopasowujemy
  return $g
}

$gDock = New-RtScheme 'RedTeam Dock' {
  param($g)
  powercfg /setacvalueindex $g $SUB $BOOST 2   | Out-Null   # na zasilaczu boost agresywny
  powercfg /setacvalueindex $g $SUB $MAXP 100  | Out-Null
  powercfg /setacvalueindex $g $SUB $EPP 25    | Out-Null
  powercfg /setdcvalueindex $g $SUB $BOOST 1   | Out-Null   # na baterii nadal rozsadnie
  powercfg /setdcvalueindex $g $SUB $MAXP 100  | Out-Null
  powercfg /setdcvalueindex $g $SUB $EPP 50    | Out-Null
  powercfg /setacvalueindex $g $VID $DISP 1200 | Out-Null
}
$gMobile = New-RtScheme 'RedTeam Mobile' {
  param($g)
  powercfg /setacvalueindex $g $SUB $BOOST 1   | Out-Null   # zasilacz: boost wlaczony, bez agresji
  powercfg /setacvalueindex $g $SUB $MAXP 100  | Out-Null
  powercfg /setacvalueindex $g $SUB $EPP 50    | Out-Null
  # bateria: pelna szybkosc jak w RedTeam Dock; chlodniej i dluzej, ale o polowe wolniej (1,35 zamiast 2,7 GHz): boost 0, max 85, EPP 75
  powercfg /setdcvalueindex $g $SUB $BOOST 1   | Out-Null
  powercfg /setdcvalueindex $g $SUB $MAXP 100  | Out-Null
  powercfg /setdcvalueindex $g $SUB $EPP 50    | Out-Null
  powercfg /setdcvalueindex $g $VID $DISP 180  | Out-Null
  powercfg /setacvalueindex $g $VID $DISP 600  | Out-Null
}
$target = if ($Mode -eq 'dock') { $gDock } else { $gMobile }
if ($target) { powercfg /setactive $target 2>&1 | Out-Null }

# --- skiny: te same panele w docku i na samym laptopie; Top wlaczamy tylko przy zmianie profilu, wiec recznie zamkniety nie wraca co minute
$rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'
if ((Test-Path $rm) -and (Get-Process Rainmeter -ErrorAction SilentlyContinue)) {
  if (-not $last -or $last.mode -ne $Mode) {
    & $rm '!ActivateConfig' 'RedTeam\Top' 'Top.ini'
  }
}

# --- komorebi (opcjonalnie): uklad okien wg profilu
$kc = (Get-Command komorebic -ErrorAction SilentlyContinue).Source
if ($kc -and (-not $last -or $last.mode -ne $Mode)) {
  $lay = if ($Mode -eq 'dock') { 'bsp' } else { 'vertical-stack' }
  & $kc workspace-layout 0 0 $lay 2>&1 | Out-Null
  & $kc retile 2>&1 | Out-Null
}

@{ mode = $Mode; plan = $target; updated = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content $stateFile -Encoding ASCII
if (-not $Quiet) { "Profil: $Mode (plan $target)" }
