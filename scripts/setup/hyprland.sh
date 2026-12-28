#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

hypr_overrides_source="$repo_root/dotfiles/hypr/.config/hypr/personal.lua"
hypr_overrides_target="$HOME/.config/hypr/personal.lua"
hypr_private_source="$HOME/.local/share/omarchy-config-private/live/dotfiles/hypr/.config/hypr/personal.lua"
hypr_bindings_source="$repo_root/dotfiles/hypr/.config/hypr/bindings.lua"
hypr_bindings_target="$HOME/.config/hypr/bindings.lua"
hypr_stock_bindings="${OMARCHY_PATH:-/usr/share/omarchy}/config/hypr/bindings.lua"
hyprland_config="$HOME/.config/hypr/hyprland.lua"
hypr_overrides_import='require("hypr.personal")'

if [[ ! -f "$hypr_overrides_source" ]]; then
  echo "Expected repo-owned Hyprland overrides not found: $hypr_overrides_source" >&2
  exit 1
fi

if [[ ! -f "$hypr_bindings_source" ]]; then
  echo "Expected repo-owned Hyprland bindings not found: $hypr_bindings_source" >&2
  exit 1
fi

if [[ ! -f "$hyprland_config" ]]; then
  echo "Expected Omarchy Hyprland user config not found: $hyprland_config" >&2
  exit 1
fi

if [[ -L "$hypr_overrides_target" ]]; then
  # The private hardware module takes the place of the portable fallback.
  if [[ ! -f "$hypr_overrides_target" ]] ||
    [[ ! "$hypr_overrides_target" -ef "$hypr_overrides_source" &&
       ! "$hypr_overrides_target" -ef "$hypr_private_source" ]]; then
    echo "Hyprland overrides already point somewhere else: $hypr_overrides_target" >&2
    exit 1
  fi
elif [[ -e "$hypr_overrides_target" ]]; then
  echo "Existing Hyprland overrides are not repo-managed: $hypr_overrides_target" >&2
  exit 1
fi

if [[ -L "$hypr_bindings_target" ]]; then
  if [[ "$(readlink -f "$hypr_bindings_target")" != "$(readlink -f "$hypr_bindings_source")" ]]; then
    echo "Hyprland bindings already point somewhere else: $hypr_bindings_target" >&2
    exit 1
  fi
elif [[ -e "$hypr_bindings_target" ]]; then
  if [[ ! -f "$hypr_bindings_target" ]] || {
    ! cmp -s "$hypr_bindings_target" "$hypr_bindings_source" &&
      ! cmp -s "$hypr_bindings_target" "$hypr_stock_bindings"
  }; then
    echo "Existing Hyprland bindings differ from both the stock and repo copies: $hypr_bindings_target" >&2
    exit 1
  fi
fi

hypr_overrides_import_count="$(grep -Fxc "$hypr_overrides_import" "$hyprland_config" || true)"
if ((hypr_overrides_import_count > 1)); then
  echo "Hyprland overrides import appears more than once: $hyprland_config" >&2
  exit 1
fi

if [[ ! -L "$hypr_overrides_target" ]]; then
  if [[ -f "$hypr_private_source" ]]; then
    ln -s "$hypr_private_source" "$hypr_overrides_target"
  else
    ln -s "$hypr_overrides_source" "$hypr_overrides_target"
  fi
fi
if [[ ! -L "$hypr_bindings_target" ]]; then
  ln -sfnT "$hypr_bindings_source" "$hypr_bindings_target"
fi
if ((hypr_overrides_import_count == 0)); then
  printf '\n-- Load the personal overrides module after the other user modules.\n%s\n' \
    "$hypr_overrides_import" >>"$hyprland_config"
fi

echo "Hyprland setup complete"
