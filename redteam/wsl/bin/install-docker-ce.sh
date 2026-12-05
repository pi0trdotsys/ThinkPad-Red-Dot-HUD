#!/usr/bin/env bash
# Natywny Docker Engine w Debianie (WSL). Wymaga sudo. Nie rusza Docker Desktop.
# Uruchom:  bash /mnt/c/Users/piotr/dotfiles/wsl/bin/install-docker-ce.sh
set -euo pipefail
FPR="9DC858229FC7DD38854AE2D88D81803C0EBFCD88"   # oficjalny odcisk klucza Docker

sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
GOT=$(gpg --show-keys --with-colons /etc/apt/keyrings/docker.asc | awk -F: '/^fpr:/{print $10; exit}')
if [ "$GOT" != "$FPR" ]; then echo "ZLY ODCISK KLUCZA: $GOT"; sudo rm -f /etc/apt/keyrings/docker.asc; exit 1; fi
echo "Odcisk klucza zgodny: $GOT"

. /etc/os-release
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian $VERSION_CODENAME stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo usermod -aG docker "$USER"
echo
echo "Gotowe. Wyloguj sie z WSL (wsl --shutdown w PowerShell) i wejdz ponownie, potem:  docker run --rm hello-world"
