#!/usr/bin/env bash
# atuin z GitHub releases (musl, x86_64) do ~/.local/bin, z weryfikacja sumy SHA-256.
set -euo pipefail
J=$(curl -fsSL https://api.github.com/repos/atuinsh/atuin/releases/latest)
V=${J#*\"tag_name\":}; V=${V#*\"}; V=${V%%\"*}   # czysty bash, bez potokow (SIGPIPE przy pipefail)
A="atuin-x86_64-unknown-linux-musl.tar.gz"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; cd "$T"
curl -fsSLO "https://github.com/atuinsh/atuin/releases/download/$V/$A"
if curl -fsSLO "https://github.com/atuinsh/atuin/releases/download/$V/$A.sha256"; then
  sha256sum -c "$A.sha256" || { echo "ZLA SUMA KONTROLNA"; exit 1; }
else
  echo "UWAGA: brak pliku .sha256 dla $V, pomijam weryfikacje" >&2
fi
tar xzf "$A"
mkdir -p ~/.local/bin
install -m755 "$(find . -name atuin -type f | head -1)" ~/.local/bin/atuin
~/.local/bin/atuin --version
