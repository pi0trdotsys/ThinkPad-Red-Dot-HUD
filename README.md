<div align="center">

# ThinkPad Red Dot HUD

**A raw red-and-black look for a ThinkPad: live gauges on the desktop, a matching terminal and tiling windows.**

🇬🇧 English · [🇵🇱 Polski](README.pl.md)

[![CI](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/actions/workflows/ci.yml/badge.svg)](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/actions/workflows/ci.yml)
![Windows 11](https://img.shields.io/badge/Windows-11-0078D4)
![Rainmeter 4+](https://img.shields.io/badge/Rainmeter-4%2B-19519B?logo=rainmeter&logoColor=white)
[![License](https://img.shields.io/github/license/pi0trdotsys/ThinkPad-Red-Dot-HUD)](LICENSE)

[Install](#getting-started) · [Shortcuts](#keyboard-shortcuts) · [Report a problem](https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD/issues)

</div>

There are two versions to choose from. The first is a single Rainmeter skin that you add in a few minutes. The second, called `redteam`, restyles the whole computer: desktop, Windows Terminal, PowerShell, Debian in WSL and window tiling. The signature colour is ThinkPad red, `#E2231A`.

## Screenshots

| System details | Processor, memory, network |
|:---:|:---:|
| <img src="redteam/docs/screenshots/fetch.png" alt="Fetch skin styled as a terminal: ThinkPad logo, Windows version, model, processor, memory, disk, network, battery and uptime" width="400"> | <img src="redteam/docs/screenshots/top.png" alt="Top skin styled as htop: bars for sixteen processor threads, memory and network speed" width="400"> |
| **WSL, disk, battery** | **Wallpaper** |
| <img src="redteam/docs/screenshots/sys.png" alt="Sys skin: WSL state, free disk space, battery level and battery history" width="400"> | <img src="redteam/windows/scripts/wallpaper.png" alt="Almost black wallpaper with a thin red frame, a dot grid and a faint red glow" width="400"> |

The pictures show the second version at work. The current skins have a few more rows, for example the programs that use the most memory.

## Features

- **Live numbers on the desktop.** Processor threads, memory, disk, network, battery and uptime, styled as terminal windows.
- **WSL at a glance.** One skin shows whether WSL and Docker Desktop are running and how much memory WSL takes. It never starts them by itself.
- **One palette everywhere:** Windows Terminal, PowerShell, zsh, tmux, fastfetch and window borders.
- **Terminal on one key.** `Win` and the backtick key slide it down from the top of the screen.
- **Useful line above the prompt** with your IP addresses, ping and VPN state, in both PowerShell and zsh.
- **Tiling windows** with komorebi: five workspaces and Vim-style keys.
- **Fits your monitor.** A script scales the skins, puts them in place and draws a wallpaper in the right resolution.
- **Docked and mobile mode** with separate power plans.
- **Simple version for a quick start:** round gauges, clock, uptime, battery and weather in one file.

## Getting started

### Single skin

1. Install [Rainmeter](https://www.rainmeter.net/) 4.0 or newer.
2. Copy [`RedDotHUD.ini`](RedDotHUD.ini) to `Documents\Rainmeter\Skins\RedDotHUD\`. Create the last folder yourself.
3. Open the file in Notepad and set `WeatherLocation` to your city. Use plain letters and `+` instead of a space, for example `New+York`.
4. Right-click the Rainmeter icon, choose **Manage**, find `RedDotHUD` and double-click `RedDotHUD.ini`.

[`ThinkPadRedBlack.ini`](ThinkPadRedBlack.ini) is a plainer skin with straight bars and no weather. You add it the same way. [README.txt](README.txt) (in Polish) also covers the Windows accent colour, an animated wallpaper, the taskbar and icons.

### Whole look

You need Windows 11 with Debian in WSL, PowerShell 7, Git, Rainmeter and the JetBrainsMono Nerd Font.

> [!IMPORTANT]
> These files were made for one laptop. Before you install, check the table below.

| What to change | Where |
|---|---|
| the path `C:\Users\piotr` | twelve files in `redteam\windows\scripts`, above all `scale-skins.ps1` (your Rainmeter folder), `skin-base\Top.ini` and `skin-base\Sys.ini` |
| 9 GB of memory and 12 threads for WSL | `redteam\windows\.wslconfig`, chosen for 16 GB and 16 threads |
| the name shown in window titles | `skin-base\*.ini` |

In PowerShell 7:

```powershell
winget install LGUG2Z.komorebi LGUG2Z.whkd junegunn.fzf
git clone https://github.com/pi0trdotsys/ThinkPad-Red-Dot-HUD.git
cd ThinkPad-Red-Dot-HUD
# make the changes from the table now
pwsh -File redteam\windows\install.ps1
pwsh -File redteam\windows\powershell\install-powershell.ps1
```

The last script also installs starship, fastfetch, zoxide, bat and fd with winget. Then turn on the skins `RedTeam\Fetch`, `RedTeam\Top` and `RedTeam\Sys` in Rainmeter. The wallpaper is in the `RedTeam` folder in your user folder.

To turn on window tiling and its shortcuts, open a new terminal and run `komorebic start --whkd`. If they should start with Windows, run `komorebic enable-autostart --whkd` once.

In Debian, in the same folder:

```bash
sudo apt install -y zsh tmux fzf zsh-autosuggestions zsh-syntax-highlighting fastfetch curl
bash redteam/wsl/install.sh
```

Put [starship](https://starship.rs) in `~/.local/bin` for the prompt. `bat`, `fd` and `uv` are optional. Themes for btop and lazygit are in `redteam/wsl`; copy them yourself if you use these programs.

### Update

Run `git pull` and both installers again.

> [!WARNING]
> The installers save a copy of every file they replace, with the ending `.bak-dotfiles` or `.bak-redteam`. A second run can overwrite the first copy, so move your original files somewhere safe.

### Going back

Restore the `.bak-dotfiles` and `.bak-redteam` copies. `revert-look.ps1` turns transparency back on and removes the colour from the taskbar. `revert-packageA.ps1` brings back normal window borders, desktop icons and a taskbar that does not hide, and turns off the Top skin.

## Holo theme

![Holo wallpaper: exploded ThinkPad hologram, projectors and a red wire-frame landscape](redteam/windows/scripts/holo/preview-wallpaper.jpg)

An optional second look on top of `redteam`: a 3D wallpaper with projectors lined up with the dashboards, recoloured skins, the Core reactor skin, a terminal shader, cursors, a start-up sequence and a lock screen.

```powershell
pwsh -File $HOME\RedTeam\theme.ps1 holo
```

Use `classic` to go back. The script restores cursors only from `backup-v1-red-facet\cursors.json`, which is not in this repository, so note your cursor scheme first. `make-avatar.ps1` draws a [matching avatar](redteam/windows/scripts/avatar/redteam-avatar.png).

On ultrawide monitors and on 16:9 screens at least 1600 px wide, such as the laptop itself, the hologram is live: the chip brightens with the CPU load, the battery cells fill to the real level and the fan light moves faster as the temperature rises (there is no fan speed sensor). The reactor turns faster under load and glows towards white at 80 °C with a small amber warning, back to normal below 75 °C. The clock floats above the middle projector with a 24-hour scale, the state of the computer and a line that depends on the day and hour (edit the texts in `holo\HudProbe.cs`), and each value is shown in one place only. On a 16:9 screen the panels are smaller, so that the hologram, the reactor and the city fit beside them. On smaller screens the panels keep their size, the clock and the battery.

Parts of the desktop open things: the labels in the title bars (`taskmgr`, `github`, `settings`), the WSL, disk and network rows, and the weather, computer state and GitHub fields next to the clock. They light up blue under the cursor. Change the targets in `holo-skins.ps1` (panels) and `gen-holo.ps1` (clock), starting with the GitHub profile address and the forecast page.

The data for GPU, disk, processes and WSL comes from `hud-probe.exe`, a small program that `holo-skins.ps1` compiles from `holo\HudProbe.cs` with the compiler built into Windows. It runs every 10 seconds and exits.

Blue marks data from the outside world. `hud-net.ps1` fetches a 14-day forecast from Open-Meteo (no key; only the coordinates from `hud-city.txt` are sent, change them to your city) and, through your signed-in `gh`, the CI state, open pull requests and contribution calendar of your account. It runs at start, every 30 minutes and when the connection comes back. Everything is stored on disk: without internet the data stays in use for 24 hours, then turns grey and shows its age. Sunrise and sunset on the day scale are calculated locally.

The sun and the moon ride a tracked orbit at the top of the screen. Their position, height and moon phase are calculated locally. Rain, snow and lightning follow the saved forecast for the current hour, so they work offline too. When something is playing, the hologram screen shows its spectrum and the projectors follow the bass. Rain and music run only on AC power and only while the desktop is visible; otherwise their skins are not loaded. The probe checks sound levels without opening an audio stream, and nothing is recorded.

A city stands behind the mountains. Its windows and neon signs light up after sunset and go dark late at night, and air traffic is densest at rush hour. The traffic runs under the same conditions as rain and music.

## Keyboard shortcuts

| Keys | Action |
|---|---|
| `Win` + `` ` `` | drop-down terminal |
| `Alt` + `Enter` | new terminal window |
| `Alt` + `H` `J` `K` `L` | go to the window on the left, below, above or on the right |
| `Alt` + `Shift` + `H` `J` `K` `L` | move the window |
| `Alt` + `1` to `5` | switch workspace |
| `Alt` + `Shift` + `1` to `5` | send the window to a workspace |
| `Alt` + `M` | show only this window |
| `Alt` + `Shift` + `F` | let the window float |
| `Alt` + `T` | arrange the windows again |
| `Alt` + `Shift` + `Q` | close the window |
| `Alt` + `Shift` + `R` | reload the komorebi settings |

Both shells also have `z` to jump to a folder, `Ctrl` + `R` to search the history and the short commands `ll`, `gs`, `gl`, `..` and `e` (opens Explorer here). To hide the PowerShell greeting, set `$env:RT_NO_FETCH = 1`.

## More scripts

The Windows installer copies the PowerShell scripts to the `RedTeam` folder in your user folder. None of them runs on a schedule until you set that up.

| Script | What it does |
|---|---|
| `apply-layout.ps1` | fits the skins and wallpapers to your monitors. The `Watch.ini` skin can run it whenever you plug one in |
| `scale-skins.ps1` | changes the size of the skins. The default is 1.5, for 150% display scaling |
| `theme.ps1` | switches between the `holo` and `classic` looks |
| `profile.ps1` | switches between docked and mobile mode |
| `boot.ps1` | plays a short start-up log on the desktop |
| `maintenance.ps1` | removes unused Docker data and temporary files older than 7 days, and adjusts the WSL memory limit. Start with `-DryRun`, which only shows the plan |
| `set-lockscreen.ps1` | puts the wallpaper on the lock screen. Run it in Windows PowerShell 5.1 |
| `defender-exclusions.ps1` | stops Microsoft Defender from scanning your project folders. It only shows the plan until you add `-Apply` as an administrator |
| `redteam/wsl/bin/install-docker-ce.sh` | installs Docker Engine in Debian. It asks for `sudo` |

## Troubleshooting

These notes are about `RedDotHUD.ini`. The full list is in [README.txt](README.txt) (in Polish).

- **Gauges are empty or grey:** check that you have Rainmeter 4.0 or newer.
- **No weather:** the city name must not contain spaces or Polish letters. The free service wttr.in is also down from time to time.
- **The charging label is wrong:** swap the `Hidden` formulas in `[MeterBattCharging]` and `[MeterBattOnBattery]`.
- **Nothing helps:** use `ThinkPadRedBlack.ini`, which needs only basic Rainmeter functions.

## Privacy

- `RedDotHUD.ini` sends the name of your city to [wttr.in](https://wttr.in) to get the weather. `ThinkPadRedBlack.ini` does not connect to anything.
- The line above the prompt asks `ifconfig.me` for your public IP address and pings `1.1.1.1`. Both your IP addresses are then visible in the terminal, so be careful with screenshots.
- The zsh history search (atuin) keeps everything on your computer. Synchronisation is off.

## Tech stack

- Rainmeter skins and PowerShell scripts
- Windows Terminal, komorebi and whkd
- Debian in WSL with zsh, starship, fastfetch, tmux, zoxide and atuin

## Development

```
RedDotHUD.ini, ThinkPadRedBlack.ini   first version: single Rainmeter skins
redteam/windows/                      komorebi, whkd, Windows Terminal, WSL limits
redteam/windows/powershell/           PowerShell profile and its installer
redteam/windows/scripts/              scripts, wallpaper, skin sources in skin-base
redteam/wsl/                          zsh, starship, fastfetch, tmux, atuin, btop, lazygit
```

Edit the skins in `skin-base`, where they are kept at normal size, and run `scale-skins.ps1`. [CI](.github/workflows/ci.yml) checks the syntax of all PowerShell and shell scripts. It does not run them.

## Project status

Active. The second version is a personal setup for a ThinkPad T14s Gen 1 with Windows 11 and Debian 13, so other computers need the changes listed above.

## License

[MIT](LICENSE)
