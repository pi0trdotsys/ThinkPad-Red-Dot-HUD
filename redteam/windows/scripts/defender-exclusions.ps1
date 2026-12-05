# Wyjatki Microsoft Defender dla katalogow projektow na dysku C: (przyspiesza buildy node/maven/npm).
# Sciezki czytane z defender-paths.txt obok skryptu (jedna na linie, # = komentarz). Plik jest w .gitignore.
# Uruchom jako Administrator.  Domyslnie tylko POKAZUJE plan;  -Apply dodaje wyjatki,  -Remove usuwa te same.
# UWAGA: pliki wewnatrz WSL (ext4) Defender i tak nie skanuje na biezaco, wyjatek ma sens tylko dla projektow na NTFS.
param([switch]$Apply, [switch]$Remove)
$list = Join-Path $PSScriptRoot 'defender-paths.txt'
if (-not (Test-Path $list)) { Write-Host "Brak $list. Skopiuj defender-paths.example.txt i wpisz swoje katalogi."; return }
$paths = Get-Content $list | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith('#') }
Write-Host "Obecne wyjatki sciezek:"; (Get-MpPreference).ExclusionPath | ForEach-Object { "  $_" }
Write-Host "`nPlan:"; $paths | ForEach-Object { "  $_" + $(if (Test-Path $_) { '' } else { '   (brak katalogu, pomijam)' }) }
if ($Apply)  { $paths | Where-Object { Test-Path $_ } | ForEach-Object { Add-MpPreference -ExclusionPath $_ }; Write-Host "`nDodano." }
elseif ($Remove) { $paths | ForEach-Object { Remove-MpPreference -ExclusionPath $_ -ErrorAction SilentlyContinue }; Write-Host "`nUsunieto." }
else { Write-Host "`nNic nie zmieniono. Dodaj -Apply, zeby zastosowac (albo -Remove, zeby cofnac)." }