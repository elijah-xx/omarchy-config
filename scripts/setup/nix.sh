#!/usr/bin/env bash

set -euo pipefail

nix_config="/etc/nix/nix.conf"
nix_config_changed=false

# Install Nix through Omarchy/Arch.
omarchy pkg add nix

if [[ ! -f "$nix_config" ]]; then
  echo "Expected Nix config not found: $nix_config" >&2
  exit 1
fi

# Keep the Arch-provided multi-user build configuration and enable
# the modern Nix CLI and flakes.
if grep -Eq '^experimental-features[[:space:]]*=[[:space:]]*nix-command[[:space:]]+flakes[[:space:]]*$' "$nix_config"; then
  :
elif grep -q '^experimental-features[[:space:]]*=' "$nix_config"; then
  sudo sed -i \
    's/^experimental-features[[:space:]]*=.*/experimental-features = nix-command flakes/' \
    "$nix_config"
  nix_config_changed=true
else
  printf '\n# Enable the modern Nix CLI and flakes.\nexperimental-features = nix-command flakes\n' \
    | sudo tee -a "$nix_config" >/dev/null
  nix_config_changed=true
fi

# Use the Arch multi-user Nix daemon and reload it only when needed.
sudo systemctl enable nix-daemon.service

if systemctl is-active --quiet nix-daemon.service; then
  if [[ "$nix_config_changed" == true ]]; then
    sudo systemctl restart nix-daemon.service
  fi
else
  sudo systemctl start nix-daemon.service
fi

echo "Nix setup complete"
