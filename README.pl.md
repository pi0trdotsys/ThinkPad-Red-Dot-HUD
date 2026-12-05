# ThinkPad Red Dot HUD (ThinkPad-Red-Dot-HUD)

**Red-and-black Rainmeter HUD skins for ThinkPad · Czerwono-czarne skiny HUD Rainmeter dla ThinkPada**

[🇬🇧 English](README.md) · 🇵🇱 Polski

[![License](https://img.shields.io/github/license/pi0trdotsys/ThinkPad-Red-Dot-HUD)](LICENSE)

Czerwono-czarny, surowy wygląd dla ThinkPada: Rainmeter, Windows Terminal, WSL (zsh + starship + fastfetch + tmux) i tiling komorebi. Kolor przewodni: ThinkPad red `#E2231A`.

## Zrzuty (v2, na żywo)

![fastfetch](redteam/docs/screenshots/fetch.png)
![htop](redteam/docs/screenshots/top.png)
![status](redteam/docs/screenshots/sys.png)

## Funkcje

Dwa pokolenia w jednym repo:

| Katalog / pliki | Co to jest |
|---|---|
| `RedDotHUD.ini`, `ThinkPadRedBlack.ini`, `README.txt` | v1: skiny HUD "Stark-style" (radialne wskaźniki, zegar, pogoda) |
| `redteam/` | v2: terminalowy wygląd na żywo (fastfetch, htop, status systemu), całe środowisko do odtworzenia |

- `redteam/windows/`: komorebi + whkd, Windows Terminal (quake: Win+`), `.wslconfig`, skiny Rainmeter (źródła w `scripts/skin-base`), skrypty
- `redteam/wsl/`: zshrc, starship, fastfetch, tmux, zoxide, instalator docker-ce
- Skiny Rainmeter v2 (Fetch, Top, Sys) są zapisane w skali 1x i skalowane skryptem `scale-skins.ps1` (domyślnie 150% DPI)

## Technologie

Rainmeter, Windows Terminal, skrypty PowerShell, WSL (Debian) z zsh, starship, fastfetch, tmux i zoxide, komorebi + whkd.

## Jak zacząć

- Skiny v1: zob. instrukcję w `README.txt`; skopiuj `RedDotHUD.ini` (albo prostszy `ThinkPadRedBlack.ini`) do folderu skina w Rainmeterze.
- Środowisko v2: `pwsh -File redteam\windows\install.ps1`, potem w Debianie `bash redteam/wsl/install.sh`.

Skrypty wymagające admina (Defender, docker-ce) niczego nie robią po cichu. Ścieżki w skryptach zakładają użytkownika `piotr`; dostosuj je do siebie.

## Status projektu

Aktywny

## Licencja

MIT - zob. [LICENSE](LICENSE)
