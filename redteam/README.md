# dotfiles: ThinkPad T14s, czerwony terminal

Surowy, hakerski wyglad z motywem przewodnim ThinkPad red (#E2231A) i Windows + WSL Debian.

    windows/   komorebi + whkd, Windows Terminal, .wslconfig, skiny Rainmeter (zrodla w scripts/skin-base), skrypty
    wsl/       zshrc, starship, fastfetch, tmux, zoxide, instalator docker-ce

Odtworzenie: `pwsh -File windows\install.ps1`, potem w Debianie `bash wsl/install.sh`.
Skrypty z uprawnieniami administratora (Defender, docker-ce) uruchamiane sa recznie i niczego nie robia po cichu.

Zasada: w repo nie ma sekretow (tokeny i hasla trzymamy w KeePassXC, nie tutaj).

## Zrzuty

Skiny Rainmeter dzialaja na zywo (dane odswiezane co sekunde).

![fastfetch](docs/screenshots/fetch.png)
![htop](docs/screenshots/top.png)
![status](docs/screenshots/sys.png)

Tapeta: [`windows/scripts/wallpaper.png`](windows/scripts/wallpaper.png)

## PowerShell (odpowiednik zsh z Debiana)

`windows/powershell/` — wspolny profil dla pwsh 7 i Windows PowerShell 5.1: starship z ta sama paleta i naglowkiem
`IP | pub | ping | vpn` (cache odswiezany w tle), fastfetch w pierwszej powloce okna, zoxide (`z`, `zi`), Ctrl+R przez fzf,
predykcja historii i kolory PSReadLine w palecie ThinkPad, aliasy `ll`, `gs`, `gl`, `..`, `e`.
Instalacja: `pwsh -File windows\powershell\install-powershell.ps1`. Wylaczenie powitania: `$env:RT_NO_FETCH = 1`.
