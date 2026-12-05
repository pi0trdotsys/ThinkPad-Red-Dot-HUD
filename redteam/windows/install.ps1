# Odtwarza wyglad i konfiguracje Windows (bez admina). Uruchom w pwsh 7:  pwsh -File install.ps1
# Kazdy nadpisywany plik dostaje kopie zapasowa *.bak-dotfiles.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot; $home_ = $env:USERPROFILE
function Put($src, $dst) {
  New-Item -ItemType Directory -Force -Path (Split-Path $dst) | Out-Null
  if (Test-Path $dst) { Copy-Item $dst "$dst.bak-dotfiles" -Force }
  Copy-Item $src $dst -Force; "ok  $dst"
}
Put "$here\komorebi.json" "$home_\komorebi.json"
Put "$here\whkdrc"        "$home_\.config\whkdrc"
Put "$here\.wslconfig"    "$home_\.wslconfig"
Put "$here\terminal\settings.json" "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"

# skrypty + skiny Rainmeter (skiny generuje scale-skins.ps1 ze skin-base, skala 1.5 = 150% DPI)
$rt = "$home_\RedTeam"; New-Item -ItemType Directory -Force -Path $rt | Out-Null
Copy-Item "$here\scripts\*" $rt -Recurse -Force
pwsh -NoProfile -File "$rt\scale-skins.ps1" -Scale 1.5
"PowerShell: pwsh -File $here\powershell\install-powershell.ps1"
"Dalej: Rainmeter -> aktywuj RedTeam\Fetch, Top, Sys; tapeta: $rt\wallpaper.png; ekran blokady: powershell.exe -File $rt\set-lockscreen.ps1"
"Czcionka: JetBrainsMono Nerd Font (instalacja per-user), komorebi + whkd: winget install LGUG2Z.komorebi LGUG2Z.whkd"
