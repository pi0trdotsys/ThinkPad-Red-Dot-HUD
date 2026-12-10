#!/usr/bin/env bash
# Odtwarza srodowisko Debiana (zsh, starship, fastfetch, tmux, zoxide). Uruchom:  bash install.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
put() { mkdir -p "$(dirname "$2")"; [ -e "$2" ] && cp "$2" "$2.bak-dotfiles"; cp "$1" "$2"; echo "ok  $2"; }
put "$here/zshrc"        ~/.zshrc
put "$here/starship.toml" ~/.config/starship.toml
put "$here/tmux.conf"    ~/.tmux.conf
for f in "$here"/fastfetch/*; do put "$f" ~/.config/fastfetch/"$(basename "$f")"; done
bash "$here/bin/install-zoxide.sh"
bash "$here/bin/install-atuin.sh"
put "$here/atuin/config.toml" ~/.config/atuin/config.toml
put "$here/atuin/themes/redteam.toml" ~/.config/atuin/themes/redteam.toml
echo "Brakuje jeszcze (sudo): apt install zsh tmux fzf zsh-autosuggestions zsh-syntax-highlighting fastfetch; starship/uv/bat/fd do ~/.local/bin"
echo "Opcjonalnie natywny Docker: bash $here/bin/install-docker-ce.sh"

# /etc/wsl.conf (wymaga roota i potem `wsl --shutdown` w PowerShell): wyłącza doklejanie PATH Windowsa
echo "Opcjonalnie: sudo cp $here/etc/wsl.conf /etc/wsl.conf   # potem w PowerShell: wsl --shutdown"
