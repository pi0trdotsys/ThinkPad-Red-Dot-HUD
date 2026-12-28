# ThinkPad Red Dot HUD (ThinkPad-Red-Dot-HUD)

**Red-and-black Rainmeter HUD skins for ThinkPad · Czerwono-czarne skiny HUD Rainmeter dla ThinkPada**

🇬🇧 English · [🇵🇱 Polski](README.pl.md)

[![License](https://img.shields.io/github/license/pi0trdotsys/ThinkPad-Red-Dot-HUD)](LICENSE)

A raw red-and-black look for a ThinkPad: Rainmeter, Windows Terminal, WSL (zsh + starship + fastfetch + tmux) and komorebi tiling. Signature colour: ThinkPad red `#E2231A`.

## Screenshots (v2, live)

![fastfetch](redteam/docs/screenshots/fetch.png)
![htop](redteam/docs/screenshots/top.png)
![status](redteam/docs/screenshots/sys.png)

## Features

Two generations live in this repo:

| Directory / files | What it is |
|---|---|
| `RedDotHUD.ini`, `ThinkPadRedBlack.ini`, `README.txt` | v1: "Stark-style" HUD skins (radial gauges, clock, weather) |
| `redteam/` | v2: live terminal-style look (fastfetch, htop, system status), a whole environment you can recreate |

- `redteam/windows/`: komorebi + whkd, Windows Terminal (quake mode: Win+`), `.wslconfig`, Rainmeter skins (sources in `scripts/skin-base`), scripts
- `redteam/wsl/`: zshrc, starship, fastfetch, tmux, zoxide, docker-ce installer
- v2 Rainmeter skins (Fetch, Top, Sys) are stored at 1x scale and scaled by the `scale-skins.ps1` script (default 150% DPI)

## Tech stack

Rainmeter, Windows Terminal, PowerShell scripts, WSL (Debian) with zsh, starship, fastfetch, tmux and zoxide, komorebi + whkd.

## Getting started

- v1 skins: see the (Polish) instructions in `README.txt`; copy `RedDotHUD.ini` (or the simpler `ThinkPadRedBlack.ini`) into a skin folder in Rainmeter.
- v2 environment: run `pwsh -File redteam\windows\install.ps1`, then in Debian `bash redteam/wsl/install.sh`.

Scripts that need admin rights (Defender, docker-ce) do nothing silently. Paths in the scripts assume the user `piotr`; adjust them to your own.

## Project status

Active

## License

MIT - see [LICENSE](LICENSE)

## Holo theme

`redteam/windows/scripts/theme.ps1 holo|classic|status` switches the whole look: 3D wallpaper with projectors aligned to the dashboards, Core reactor skin, terminal shader, cursors, boot sequence and lock screen. `classic` restores the previous look from a local backup. The avatar is rendered by `make-avatar.ps1`.

![Holo wallpaper](redteam/windows/scripts/holo/preview-wallpaper.jpg)
