param([switch]$DryRun, [switch]$Quiet, [switch]$SampleOnly)
# Cotygodniowe sprzatanie RedTeam (bez uprawnien administratora):
#  - docker system prune (bez wolumenow), tylko gdy Debian juz dziala
#  - pliki tymczasowe Windows starsze niz 7 dni (z pominieciem folderu 'claude')
#  - dopasowanie limitu pamieci WSL do tego, ile realnie zajmuje reszta Windowsa (obowiazuje od nastepnego wsl --shutdown)
#  - podsumowanie do maint.txt (czyta je skin Sys); kompaktowanie VHDX wymaga admina: compact-wsl-disks.ps1, tu tylko podpowiedz
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$inv = [Globalization.CultureInfo]::InvariantCulture
$freedMB = 0.0; $notes = New-Object Collections.Generic.List[string]

# --- 1. docker
$running = $false
if (-not $SampleOnly) { $running = [bool]((wsl -l --running 2>$null | ForEach-Object { $_ -replace "`0", '' }) -match 'Debian') }
if ($running) {
  if ($DryRun) { $notes.Add('docker: dry-run') }
  else {
    $j = Start-Job { wsl -d Debian -- bash -c 'command -v docker >/dev/null && timeout 120 docker system prune -f 2>&1 | tail -1' 2>&1 }
    if (Wait-Job $j -Timeout 150) {
      $o = (Receive-Job $j | ForEach-Object { $_ -replace "`0", '' }) -join ' '
      if ($o -match 'reclaimed space:\s*([\d\.]+)\s*(B|kB|MB|GB)') {
        $v = [double]::Parse($Matches[1], $inv); $freedMB += switch ($Matches[2]) { 'GB' { $v * 1024 } 'MB' { $v } 'kB' { $v / 1024 } default { 0 } }
      }
      $notes.Add("docker: $o")
    } else { Stop-Job $j; $notes.Add('docker: timeout') }
    Remove-Job $j -Force
  }
} else { $notes.Add('docker: WSL wylaczony, pomijam') }

# --- 2. pliki tymczasowe Windows (> 7 dni), bez katalogu claude (sesje agenta)
$tmp = $env:TEMP; $cut = (Get-Date).AddDays(-7)
if (-not $SampleOnly) {
  $files = @(); $top = Get-ChildItem $tmp -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'claude' }
  foreach ($t in $top) {
    if ($t.PSIsContainer) { $files += Get-ChildItem $t.FullName -Recurse -File -Force -ErrorAction SilentlyContinue 2>$null }
    else { $files += $t }
  }
  $files = @($files | Where-Object { $_.LastWriteTime -lt $cut })
  $sz = ($files | Measure-Object Length -Sum).Sum
  if ($DryRun) { $notes.Add(('temp: {0} plikow, {1:N0} MB do usuniecia' -f $files.Count, ($sz / 1MB))) }
  else {
    $n = 0; foreach ($f in $files) { try { Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $n++ } catch {} }
    $freedMB += $sz / 1MB; $notes.Add(('temp: usunieto {0} plikow' -f $n))
  }
}

# --- 3. limit pamieci WSL: mediana z ostatnich pomiarow "ile zajmuje reszta Windowsa"
$os = Get-CimInstance Win32_OperatingSystem
$totalGB = $os.TotalVisibleMemorySize / 1MB; $freeGB = $os.FreePhysicalMemory / 1MB
$vm = (Get-Process vmmemWSL, vmmem -ErrorAction SilentlyContinue | Measure-Object WorkingSet64 -Sum).Sum / 1GB
$winOther = [math]::Max(0, $totalGB - $freeGB - $vm)
$stF = Join-Path $root 'maint-state.json'; $hist = @()
if (Test-Path $stF) { try { $hist = @((Get-Content $stF -Raw | ConvertFrom-Json).samples) } catch {} }
$hist = @($hist + [math]::Round($winOther, 2)) | Select-Object -Last 8
$med = ($hist | Sort-Object)[[math]::Floor($hist.Count / 2)]
$rec = [math]::Min(10, [math]::Max(5, [math]::Floor($totalGB - $med - 2)))   # 2 GB zapasu dla Windowsa
$cfg = Join-Path $HOME '.wslconfig'; $cur = $null
if ((Test-Path $cfg) -and ((Get-Content $cfg -Raw) -match '(?m)^memory=(\d+)GB')) { $cur = [int]$Matches[1] }
if (-not $SampleOnly -and $hist.Count -ge 3 -and $cur -and [math]::Abs($cur - $rec) -ge 1) {
  if ($DryRun) { $notes.Add("wsl memory: $cur -> $rec GB (dry-run)") }
  else {
    if (-not (Test-Path "$cfg.bak-redteam")) { Copy-Item $cfg "$cfg.bak-redteam" }
    (Get-Content $cfg -Raw) -replace '(?m)^memory=\d+GB', "memory=${rec}GB" | Set-Content $cfg -Encoding ASCII -NoNewline
    $notes.Add("wsl memory: $cur -> $rec GB (od nastepnego wsl --shutdown)"); $cur = $rec
  }
}
if (-not $DryRun) { @{ samples = $hist; updated = (Get-Date).ToString('s') } | ConvertTo-Json | Set-Content $stF -Encoding ASCII }

# --- 4. podsumowanie dla skina Sys
$vhdx = Join-Path $env:LOCALAPPDATA 'Packages\TheDebianProject.DebianGNULinux_76v4gfsz19hv4\LocalState\ext4.vhdx'
$vGB = if (Test-Path $vhdx) { (Get-Item $vhdx).Length / 1GB } else { 0 }
$cFree = (Get-PSDrive C).Free / 1GB
$line = '{0};{1:N1};{2:N1};{3};{4:N1}' -f (Get-Date -Format 'MM-dd'), ($freedMB / 1024), $cFree, $(if ($cur) { $cur } else { '-' }), $vGB
if (-not $DryRun) { [IO.File]::WriteAllText((Join-Path $root 'maint.txt'), $line, [Text.Encoding]::ASCII) }
if (-not $Quiet) { $notes; "wynik: data;zwolnione GB;C: wolne GB;limit WSL GB;VHDX GB = $line" }
