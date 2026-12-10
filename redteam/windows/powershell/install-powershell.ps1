# Instaluje profil RedTeam dla PowerShella (pwsh 7 i Windows PowerShell 5.1). Bez admina.
# Uruchom:  pwsh -File install-powershell.ps1      (powtarzalne; kopie zapasowe *.bak-redteam)
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot

# 1) narzedzia (winget, portable, hash weryfikowany przez winget)
foreach ($p in @(@{ cmd = 'starship'; id = 'Starship.Starship' }, @{ cmd = 'fastfetch'; id = 'Fastfetch-cli.Fastfetch' }, @{ cmd = 'zoxide'; id = 'ajeetdsouza.zoxide' }, @{ cmd = 'bat'; id = 'sharkdp.bat' }, @{ cmd = 'fd'; id = 'sharkdp.fd' })) {
    if (-not (Get-Command $p.cmd -ErrorAction SilentlyContinue)) {
        "instaluje $($p.id)"
        winget install --id $p.id -e --silent --accept-package-agreements --accept-source-agreements
    }
}
if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) { "UWAGA: brak fzf (Ctrl+R wroci do zwyklego szukania). Instalacja: winget install junegunn.fzf" }

# 2) pliki
function Put($src, $dst) {
    New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
    if ((Test-Path $dst) -and ((Get-FileHash $src).Hash -ne (Get-FileHash $dst).Hash)) { Copy-Item $dst "$dst.bak-redteam" -Force }
    Copy-Item $src $dst -Force; "ok  $dst"
}
Put "$here\profile.ps1"       "$env:LOCALAPPDATA\RedTeam\profile.ps1"
Put "$here\starship.toml"     "$HOME\.config\starship.toml"
Put "$here\fastfetch.jsonc"   "$HOME\.config\fastfetch\config.jsonc"
Put "$here\..\..\wsl\fastfetch\thinkpad-logo.txt" "$HOME\.config\fastfetch\thinkpad-logo.txt"

# 3) blok w obu profilach (pwsh 7 i Windows PowerShell 5.1), dodawany tylko raz
$docs = [Environment]::GetFolderPath('MyDocuments')
$block = @'

# >>> redteam >>>
$rtProfile = Join-Path $env:LOCALAPPDATA 'RedTeam\profile.ps1'
if (Test-Path $rtProfile) { . $rtProfile }
# <<< redteam <<<
'@
foreach ($pf in @("$docs\PowerShell\Microsoft.PowerShell_profile.ps1", "$docs\WindowsPowerShell\Microsoft.PowerShell_profile.ps1")) {
    New-Item -ItemType Directory -Force -Path (Split-Path $pf) | Out-Null
    $cur = if (Test-Path $pf) { Get-Content $pf -Raw } else { '' }
    if ($cur -match '# >>> redteam >>>') { "profil juz ma blok redteam: $pf"; continue }
    if (Test-Path $pf) { Copy-Item $pf "$pf.bak-redteam" -Force }
    [IO.File]::WriteAllText($pf, $cur + $block, [Text.UTF8Encoding]::new($true))
    "dodano blok redteam: $pf"
}
"Gotowe. Otworz nowa karte terminala. Wylaczenie powitania: `$env:RT_NO_FETCH = 1"
