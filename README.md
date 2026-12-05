# thinkpad-red-dot-hud

Czerwono-czarny, surowy wyglad dla ThinkPada: Rainmeter, Windows Terminal, WSL (zsh + starship + fastfetch + tmux) i tiling komorebi. Kolor przewodni: ThinkPad red `#E2231A`.

## Dwa pokolenia

| Katalog / pliki | Co to jest |
|---|---|
| `RedDotHUD.ini`, `ThinkPadRedBlack.ini`, `README.txt` | v1: skiny HUD "Stark-style" (radialne wskazniki, zegar, pogoda) |
| `redteam/` | v2: terminalowy wyglad na zywo (fastfetch, htop, status systemu), cale srodowisko do odtworzenia |

## redteam/

    windows/   komorebi + whkd, Windows Terminal (quake: Win+`), .wslconfig, skiny Rainmeter (zrodla w scripts/skin-base), skrypty
    wsl/       zshrc, starship, fastfetch, tmux, zoxide, instalator docker-ce

Odtworzenie: `pwsh -File redteam\windows\install.ps1`, potem w Debianie `bash redteam/wsl/install.sh`.

Skiny Rainmeter v2 (Fetch, Top, Sys) sa zapisane w skali 1x i skalowane skryptem `scale-skins.ps1` (domyslnie 150% DPI). Skrypty wymagajace admina (Defender, docker-ce) niczego nie robia po cichu.
Sciezki w skryptach zakladaja uzytkownika `piotr`; dostosuj je do siebie.

## Zrzuty (v2, na zywo)

![fastfetch](redteam/docs/screenshots/fetch.png)
![htop](redteam/docs/screenshots/top.png)
![status](redteam/docs/screenshots/sys.png)
