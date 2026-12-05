#!/usr/bin/env bash
# zoxide z GitHub releases (musl, x86_64) do ~/.local/bin
set -euo pipefail
J=$(curl -fsSL https://api.github.com/repos/ajeetdsouza/zoxide/releases/latest)
V=$(printf "%s" "$J" | grep -m1 "\"tag_name\"" | cut -d"\"" -f4)
T=$(mktemp -d); cd "$T"
curl -fsSLO "https://github.com/ajeetdsouza/zoxide/releases/download/$V/zoxide-${V#v}-x86_64-unknown-linux-musl.tar.gz"
tar xzf zoxide-*.tar.gz zoxide
mkdir -p ~/.local/bin && install -m755 zoxide ~/.local/bin/zoxide
~/.local/bin/zoxide --version
