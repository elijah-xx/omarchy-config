#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

distrobox_source="$repo_root/dotfiles/distrobox/.config/distrobox/distrobox.conf"
distrobox_target="$HOME/.config/distrobox/distrobox.conf"

if [[ ! -f "$distrobox_source" ]]; then
  echo "Expected repo-owned Distrobox config not found: $distrobox_source" >&2
  exit 1
fi

distrobox_config_dir="$(dirname "$distrobox_target")"
if [[ ! -d "$distrobox_config_dir" && ( -e "$distrobox_config_dir" || -L "$distrobox_config_dir" ) ]]; then
  echo "Distrobox config parent is not a directory: $distrobox_config_dir" >&2
  exit 1
fi
if [[ -L "$distrobox_target" ]]; then
  if [[ "$(readlink -f "$distrobox_target")" != "$(readlink -f "$distrobox_source")" ]]; then
    echo "Distrobox config already points somewhere else: $distrobox_target" >&2
    exit 1
  fi
elif [[ -e "$distrobox_target" ]]; then
  echo "Existing Distrobox config is not repo-managed: $distrobox_target" >&2
  exit 1
fi

omarchy pkg add podman distrobox
if [[ "$(podman info --format '{{.Host.Security.Rootless}}')" != "true" ]]; then
  echo "Expected Podman to operate rootlessly" >&2
  exit 1
fi

if [[ ! -L "$distrobox_target" ]]; then
  mkdir -p "$distrobox_config_dir"
  ln -s "$distrobox_source" "$distrobox_target"
fi

# Confirm Distrobox can use the configured backend.
distrobox list >/dev/null

echo "Container setup complete"
