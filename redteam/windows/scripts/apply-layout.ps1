# Dopasowuje skiny Rainmeter RedTeam i tapete do biezacych monitorow (rozszerzanie ekranu, zmiana rozdzielczosci / skalowania).
# Wolany przez skin RedTeam\Watch (przy zmianie ekranow i co 10 min), mozna tez recznie:
#   apply-layout.ps1                 - dopasuj, jesli cos sie zmienilo
#   apply-layout.ps1 -Force          - dopasuj zawsze
#   apply-layout.ps1 -Simulate -Fake 1366,768,96   - tylko wylicz uklad dla udawanego monitora glownego (szer,wys,dpi)
#   apply-layout.ps1 -ForceScale 1.0 - wymus skale skinow
# Skiny skaluja sie do DPI monitora glownego, ale nie wiecej niz miesci sie na ekranie; stoja na monitorze glownym:
# Top przy lewej krawedzi, Fetch i Sys przy prawej. Dla kazdego monitora powstaje tapeta w jego rozdzielczosci.
#   apply-layout.ps1 -Target largest - skiny na najwiekszym monitorze (np. ultrawide); -Target primary - na glownym; -Target 1 - na monitorze Rainmeter @1
param([switch]$Simulate, [string]$Fake = '', [double]$ForceScale = 0, [switch]$Force, [string]$Target = '', [switch]$Again)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$rm = 'C:\Program Files\Rainmeter\Rainmeter.exe'

Add-Type -TypeDefinition @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices;
public static class Mon {
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr v);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Auto)] public struct MI { public int cb; public RECT mon; public RECT work; public uint flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string dev; }
  delegate bool EnumProc(IntPtr h, IntPtr dc, ref RECT r, IntPtr d);
  [DllImport("user32.dll")] static extern bool EnumDisplayMonitors(IntPtr dc, IntPtr clip, EnumProc p, IntPtr d);
  [DllImport("user32.dll", CharSet = CharSet.Auto)] static extern bool GetMonitorInfo(IntPtr h, ref MI mi);
  [DllImport("shcore.dll")] static extern int GetDpiForMonitor(IntPtr h, int t, out uint x, out uint y);
  public static string[] List() {
    SetProcessDpiAwarenessContext(new IntPtr(-4));
    var res = new List<string>();
    EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, (IntPtr h, IntPtr dc, ref RECT r, IntPtr d) => {
      var mi = new MI(); mi.cb = Marshal.SizeOf(typeof(MI));
      GetMonitorInfo(h, ref mi);
      uint x = 96, y = 96; try { GetDpiForMonitor(h, 0, out x, out y); } catch { }
      res.Add(string.Join(",", mi.mon.L, mi.mon.T, mi.mon.R, mi.mon.B, mi.work.L, mi.work.T, mi.work.R, mi.work.B, (mi.flags & 1), x, mi.dev));
      return true; }, IntPtr.Zero);
    return res.ToArray();
  }
}
[ComImport, Guid("B92B56A9-8B55-4E14-9A89-0199BBB6F93B"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IDesktopWallpaper {
  void SetWallpaper([MarshalAs(UnmanagedType.LPWStr)] string monitorID, [MarshalAs(UnmanagedType.LPWStr)] string wallpaper);
  [return: MarshalAs(UnmanagedType.LPWStr)] string GetWallpaper([MarshalAs(UnmanagedType.LPWStr)] string monitorID);
  [return: MarshalAs(UnmanagedType.LPWStr)] string GetMonitorDevicePathAt(uint monitorIndex);
  uint GetMonitorDevicePathCount();
  [PreserveSig] int GetMonitorRECT([MarshalAs(UnmanagedType.LPWStr)] string monitorID, out Mon.RECT displayRect);
  void SetBackgroundColor(uint color);
  uint GetBackgroundColor();
  void SetPosition(int position);
  int GetPosition();
}
public static class Wp {
  static IDesktopWallpaper Create() { return (IDesktopWallpaper)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("C2CF3110-460E-4fc1-B9D0-8A1C0C9CC4BD"))); }
  public static string[] Monitors() {
    var w = Create(); uint n = w.GetMonitorDevicePathCount(); var l = new List<string>();
    for (uint i = 0; i < n; i++) { string id = w.GetMonitorDevicePathAt(i); Mon.RECT r; if (w.GetMonitorRECT(id, out r) != 0) continue; l.Add(id + "|" + (r.R - r.L) + "|" + (r.B - r.T)); }
    return l.ToArray(); }
  public static void Set(string id, string path) { Create().SetWallpaper(id, path); }
  public static void Fill() { Create().SetPosition(4); }
}
'@

# --- monitory
$monList = [Mon]::List(); $monSig = $monList -join ';'
$mons = foreach ($l in $monList) {
  $p = $l.Split(',')
  $q = $p[0..9] | ForEach-Object { [int]$_ }
  $num = if ($p[10] -match '(\d+)$') { [int]$Matches[1] } else { 0 }
  [pscustomobject]@{ L = $q[0]; T = $q[1]; W = $q[2] - $q[0]; H = $q[3] - $q[1]; WorkH = $q[7] - $q[5]; Primary = ($q[8] -eq 1); Dpi = $q[9]; N = $num }
}
$primary = $mons | Where-Object Primary | Select-Object -First 1
if (-not $primary) { $primary = $mons | Select-Object -First 1 }

# --- na ktorym monitorze stoja skiny: primary (domyslnie) | largest (najwiekszy wg liczby pikseli) | numer monitora Rainmeter (@N)
$cfgFile = Join-Path $root 'layout-config.json'
$cfg = [pscustomobject]@{ target = 'primary' }
if (Test-Path $cfgFile) { try { $cfg = Get-Content $cfgFile -Raw | ConvertFrom-Json } catch { } }
if ($Target) { $cfg = [pscustomobject]@{ target = $Target }; if (-not $Simulate) { $cfg | ConvertTo-Json | Set-Content $cfgFile -Encoding ASCII } }
$prim = $primary
switch -Regex ([string]$cfg.target) {
  '^largest$' { $prim = $mons | Sort-Object { $_.W * $_.H } -Descending | Select-Object -First 1 }
  '^\d+$'     { $c = $mons | Where-Object { $_.N -eq [int]$cfg.target } | Select-Object -First 1; if ($c) { $prim = $c } }
}
if ($Fake) { $f = $Fake.Split(',') | ForEach-Object { [double]$_ }; $prim = [pscustomobject]@{ L = 0; T = 0; W = [int]$f[0]; H = [int]$f[1]; WorkH = [int]$f[1]; Primary = $true; Dpi = [int]$f[2]; N = 1 } }
$at = if ($prim.Primary) { '' } else { "@$($prim.N)" }    # sufiks monitora w pozycji okna Rainmetera

# --- skala: DPI monitora, ale nie wiecej niz miesci sie na ekranie (uklad bazowy 1x: 1280 x 668 z marginesami)
$BW = 1280.0; $BH = 668.0
$dpiScale = $prim.Dpi / 96.0
$fit = [math]::Min($prim.W / $BW, $prim.WorkH / $BH)
$s = [math]::Min($dpiScale, $fit)
$theme = 'classic'; try { $theme = (Get-Content (Join-Path $root 'theme-state.json') -Raw -ErrorAction Stop | ConvertFrom-Json).theme } catch { }
# holo na zwyklym ekranie (16:9, 16:10): panele zajmuja 5/8 szerokosci, a po bokach zostaje miejsce na hologram, miasto i reaktor
$ultra = $prim.W / [double]$prim.H -ge 2.0
$full = $theme -eq 'holo' -and ($ultra -or $prim.W -ge 1600)
if ($full -and -not $ultra) { $s = [math]::Min($s, $prim.W * 0.625 / 1200) }
if ($ForceScale -gt 0) { $s = $ForceScale }
$s = [math]::Max(0.6, [math]::Floor($s * 20 + 0.0001) / 20)
$inv = [Globalization.CultureInfo]::InvariantCulture

$mx = [int][math]::Round(40 * $s); $my = $mx; $gap = [int][math]::Round(20 * $s)
$rightW = [int][math]::Round(660 * $s); $fetchH = [int][math]::Round(336 * $s)
$topW = [int][math]::Round(520 * $s)
# zwykly ekran (16:9, 16:10): Top przy lewej, Fetch/Sys przy prawej krawedzi; ultrawide (>= 2:1): cala grupa wysrodkowana
if ($ultra -or $full) {
  $off = [int][math]::Round(($prim.W - ($topW + $gap + $rightW)) / 2.0)
  $x1 = $off; $x2 = $off + $topW + $gap
} else { $x1 = $mx; $x2 = $prim.W - $mx - $rightW }
$pos = [ordered]@{
  Top   = @($x1, $my)
  Fetch = @($x2, $my)
  Sys   = @($x2, ($my + $fetchH + $gap))
}
$skinKey = '{0}x{1}x{2}|{3}|{4}' -f $prim.W, $prim.WorkH, $prim.Dpi, $s.ToString('0.##', $inv), $at
$wpKey = ($mons | ForEach-Object { '{0},{1},{2}x{3}' -f $_.L, $_.T, $_.W, $_.H }) -join ';'

# --- motyw (theme.ps1): holo dodaje tapete 3D i skin Core w wolnym pasie po prawej (ultrawide oraz 16:9 od 1600 px)
$coreS = 0
if ($theme -eq 'holo') {
  $skinKey += '|holo12'; $wpKey += '|holo9'
  $zoneL = $x2 + $rightW; $zoneW = $prim.W - 14 * $prim.H / 1080 - $zoneL
  if ($full) { $coreS = [math]::Min($prim.H / 1080.0, ($zoneW - $(if ($ultra) { 40 } else { 10 * $prim.H / 1080 })) / 540.0); if ($coreS -lt 0.55) { $coreS = 0 } }
}

if ($Simulate) {
  "monitor docelowy ${at}: $($prim.W)x$($prim.H) (obszar roboczy h=$($prim.WorkH)), DPI $($prim.Dpi) -> skala skinow $($s.ToString('0.##', $inv))"
  $pos.GetEnumerator() | ForEach-Object { '  {0,-6} x={1} y={2}' -f $_.Key, $_.Value[0], $_.Value[1] }
  'monitory: ' + (($mons | ForEach-Object { "$($_.W)x$($_.H)@$($_.Dpi)" }) -join ', ')
  return
}

# tapeta holo: na monitorze ze skinami ma miejsce na panele (Slot), a na ultrawide takze plik .txt ze wspolrzednymi dla skinow na hologramie
function HoloPath([int]$w, [int]$h) { $tag = if ($w -eq $prim.W -and $h -eq $prim.H) { '-s' + $s.ToString('0.##', $inv) } else { '' }; Join-Path $root "wallpapers\holo9-${w}x${h}$tag.png" }
function HoloImage([int]$w, [int]$h) {
  $img = HoloPath $w $h; $slot = ''
  if ($w -eq $prim.W -and $h -eq $prim.H) { $slot = "$x1,$my,$($x2 + $rightW - $x1),$($fetchH + $gap + [int][math]::Round(232 * $s))" }
  if (-not (Test-Path $img)) { & (Join-Path $root 'make-wallpaper-holo.ps1') -Width $w -Height $h -Out $img -Slot $slot -Layout $(if ($slot -and $coreS -gt 0) { 'wide' } else { '' }) | Out-Null }
  $img
}

$stateFile = Join-Path $root 'layout-state.json'
$st = $null
if (Test-Path $stateFile) { try { $st = Get-Content $stateFile -Raw | ConvertFrom-Json } catch { } }

# --- profil dock/mobile (plan zasilania, skin Top, uklad komorebi), przed skinami, zeby Top pojawil sie od razu; nie dotyczy trybow testowych
function ProfileMode { try { (Get-Content (Join-Path $root 'profile-state.json') -Raw -ErrorAction Stop | ConvertFrom-Json).mode } catch { '' } }
if (-not $Fake) {
  $was = ProfileMode; & (Join-Path $root 'profile.ps1') -Quiet
  # Rainmeter pomija pozycje niezaladowanego skina, wiec ustawiamy ja dopiero po wlaczeniu
  if ((ProfileMode) -ne $was) { Start-Sleep 1; & $rm '!SetWindowPosition' "$($pos.Top[0])$at" "$($pos.Top[1])$at" '0' '0' 'RedTeam\Top' }
}

# --- skiny
if ($Force -or $ForceScale -gt 0 -or -not $st -or $st.skin -ne $skinKey) {
  & (Join-Path $root 'scale-skins.ps1') -Scale $s | Out-Null
  $liveSkins = @(); $noRain = [bool]@($mons | Where-Object { ($_.L -ne $prim.L -or $_.T -ne $prim.T) -and $_.L -lt $prim.L + $prim.W -and $_.L + $_.W -gt $prim.L }).Count      # okna opadow wystaja nad i pod ekran, wiec nie przy monitorach ustawionych pionowo
  if ($theme -eq 'holo') {
    if ($coreS -gt 0) { HoloImage $prim.W $prim.H | Out-Null; $liveSkins = @(& (Join-Path $root 'gen-holo.ps1') -Anchors "$(HoloPath $prim.W $prim.H).txt" -U ($prim.H / 1080.0) -ScreenW $prim.W -ScreenH $prim.H -At $at -OffX $prim.L -OffY $prim.T -NoRain:$noRain) }
    & (Join-Path $root 'holo-skins.ps1') -Scale $s -Live:($coreS -gt 0) | Out-Null
  }
  foreach ($n in 'Fetch', 'Top', 'Sys') { & $rm '!Refresh' "RedTeam\$n"; Start-Sleep -Milliseconds 700 }
  Start-Sleep 1
  foreach ($e in $pos.GetEnumerator()) { & $rm '!SetWindowPosition' "$($e.Value[0])$at" "$($e.Value[1])$at" '0' '0' "RedTeam\$($e.Key)"; & $rm '!Draggable' $(if ($theme -eq 'holo') { '0' } else { '1' }) "RedTeam\$($e.Key)"; Start-Sleep -Milliseconds 300 }
  if ($theme -eq 'holo') {
    if ($coreS -gt 0) {
      $coreIni = Join-Path $env:USERPROFILE 'Documents\Rainmeter\Skins\RedTeam\Core\Core.ini'; $isNew = -not (Test-Path $coreIni) -or -not (Test-Path (Join-Path $root 'live-installed.txt'))
      & (Join-Path $root 'gen-core.ps1') -Scale $coreS | Out-Null
      if (-not $isNew) { $isNew = (Get-Content (Join-Path $root 'live-installed.txt') -Raw) -notmatch 'HoloTraf' }
      if ($isNew) { & $rm '!RefreshApp'; Start-Sleep 4; Set-Content (Join-Path $root 'live-installed.txt') 'Core, HoloT14s, HoloClock, HoloSky, HoloTraf' }
      foreach ($n in 'HoloTrafL', 'HoloTrafR', 'HoloAudio', 'HoloRainL', 'HoloRainR', 'HoloRainL2', 'HoloRainR2') { & $rm '!DeactivateConfig' "RedTeam\$n"; if ($n -like 'HoloRain*') { & $rm '!WriteKeyValue' "RedTeam\$n" 'SavePosition' '0' "$env:APPDATA\Rainmeter\Rainmeter.ini" } }      # HoloSkyL wlaczy je sam, gdy pada albo gra muzyka
      foreach ($e in @($liveSkins | Where-Object { $_ -like 'HoloSky*' })) { $n = $e.Split(';')[0]; & $rm '!ActivateConfig' "RedTeam\$n" "$n.ini"; & $rm '!Refresh' "RedTeam\$n"; & $rm '!WriteKeyValue' "RedTeam\$n" 'LoadOrder' '5' "$env:APPDATA\Rainmeter\Rainmeter.ini"; Start-Sleep -Milliseconds 400 }
      & $rm '!ActivateConfig' 'RedTeam\Core' 'Core.ini'; & $rm '!Refresh' 'RedTeam\Core'; Start-Sleep -Milliseconds 700
      $cw = 540 * $coreS; $cx = [int]($zoneL + ($zoneW - $cw) / 2); $cy = [int]($prim.H * $(if ($ultra) { 0.385 } else { 0.42 }) - $cw / 2)
      & $rm '!SetWindowPosition' "$cx$at" "$cy$at" '0' '0' 'RedTeam\Core'; & $rm '!ZPos' '-2' 'RedTeam\Core'; & $rm '!Draggable' '0' 'RedTeam\Core'
      foreach ($e in @($liveSkins | Where-Object { $_ -notlike 'HoloSky*' })) { $n, $lx, $ly = $e.Split(';'); & $rm '!ActivateConfig' "RedTeam\$n" "$n.ini"; & $rm '!Refresh' "RedTeam\$n"; Start-Sleep -Milliseconds 500
        & $rm '!SetWindowPosition' "$lx$at" "$ly$at" '0' '0' "RedTeam\$n"; & $rm '!ZPos' '-2' "RedTeam\$n"; & $rm '!ClickThrough' $(if ($n -eq 'HoloClock') { '0' } else { '1' }) "RedTeam\$n"; & $rm '!Draggable' '0' "RedTeam\$n" }
      foreach ($n in 'HoloSkyL', 'HoloSkyR') { & $rm '!ZPos' '-2' "RedTeam\$n" }      # niebo na samym spodzie
    } else { foreach ($n in 'Core', 'HoloT14s', 'HoloClock', 'HoloSkyL', 'HoloSkyR', 'HoloRainL', 'HoloRainR', 'HoloRainL2', 'HoloRainR2', 'HoloAudio', 'HoloPulseL', 'HoloPulseC', 'HoloPulseR', 'HoloTrafL', 'HoloTrafR') { & $rm '!DeactivateConfig' "RedTeam\$n" } }
  }
  $skinDone = $skinKey
} else { $skinDone = $st.skin }

# --- tapety: osobna dla kazdego monitora, w jego rozdzielczosci
$wpDone = if ($st) { $st.wp } else { '' }
if ($Force -or -not $st -or $st.wp -ne $wpKey) {
  foreach ($m in [Wp]::Monitors()) {
    if ($m.StartsWith('ERR')) { Write-Warning "tapeta: $m"; continue }
    $p = $m.Split('|'); $id = $p[0]; $w = [int]$p[1]; $h = [int]$p[2]
    if ($theme -eq 'holo') {
      $img = HoloImage $w $h
    } else {
      $img = Join-Path $root "wallpapers\redteam-${w}x${h}.png"
      if (-not (Test-Path $img)) { & (Join-Path $root 'make-wallpaper.ps1') -Width $w -Height $h -Out $img | Out-Null }
    }
    [Wp]::Set($id, $img)
  }
  [Wp]::Fill()    # 4 = wypelnij (Fill)
  $wpDone = $wpKey
}

@{ skin = $skinDone; wp = $wpDone; updated = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content $stateFile -Encoding ASCII
'Uklad zastosowany: skala {0}' -f $s.ToString('0.##', $inv)

# --- monitor podlaczony albo odlaczony w trakcie pracy: popraw uklad od razu, nie dopiero za minute
if (-not $Again -and -not $Fake -and ([Mon]::List() -join ';') -ne $monSig) { & $PSCommandPath -Again }
