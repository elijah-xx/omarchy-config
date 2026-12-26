#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

ghostty_overrides_source="$repo_root/dotfiles/ghostty/.config/ghostty/overrides.conf"
ghostty_config_dir="$HOME/.config/ghostty"
ghostty_config="$ghostty_config_dir/config"
ghostty_overrides_target="$HOME/.config/ghostty/overrides.conf"
ghostty_include='config-file = ?"overrides.conf"'
nano_config_source="$repo_root/dotfiles/nano/.config/nano/nanorc"
nano_config_target="$HOME/.config/nano/nanorc"
starship_config_source="$repo_root/dotfiles/starship/.config/starship.toml"
starship_config_target="$HOME/.config/starship.toml"
starship_stock_config="${OMARCHY_PATH:-/usr/share/omarchy}/config/starship.toml"

installed() {
  pacman -Q "$1" &>/dev/null
}

# Check all config targets before installing packages or creating links.
if [[ ! -f "$ghostty_overrides_source" ]]; then
  echo "Expected repo-owned Ghostty overrides not found: $ghostty_overrides_source" >&2
  exit 1
fi

if [[ ( -e "$ghostty_config_dir" || -L "$ghostty_config_dir" ) && ! -f "$ghostty_config" ]]; then
  echo "Expected Omarchy Ghostty config not found: $ghostty_config" >&2
  exit 1
fi

if [[ -L "$ghostty_overrides_target" ]]; then
  if [[ "$(readlink -f "$ghostty_overrides_target")" != "$(readlink -f "$ghostty_overrides_source")" ]]; then
    echo "Ghostty overrides already point somewhere else: $ghostty_overrides_target" >&2
    exit 1
  fi
elif [[ -e "$ghostty_overrides_target" ]]; then
  echo "Existing Ghostty overrides are not repo-managed: $ghostty_overrides_target" >&2
  exit 1
fi

if [[ ! -f "$nano_config_source" ]]; then
  echo "Expected repo-owned Nano config not found: $nano_config_source" >&2
  exit 1
fi

if [[ -L "$nano_config_target" ]]; then
  if [[ "$(readlink -f "$nano_config_target")" != "$(readlink -f "$nano_config_source")" ]]; then
    echo "Nano config already points somewhere else: $nano_config_target" >&2
    exit 1
  fi
elif [[ -e "$nano_config_target" ]]; then
  echo "Existing Nano config is not repo-managed: $nano_config_target" >&2
  exit 1
fi

if [[ ! -f "$starship_config_source" ]]; then
  echo "Expected repo-owned Starship config not found: $starship_config_source" >&2
  exit 1
fi

if [[ -L "$starship_config_target" ]]; then
  if [[ "$(readlink -f "$starship_config_target")" != "$(readlink -f "$starship_config_source")" ]]; then
    echo "Starship config already points somewhere else: $starship_config_target" >&2
    exit 1
  fi
elif [[ -e "$starship_config_target" ]]; then
  if [[ ! -f "$starship_config_target" || ! -f "$starship_stock_config" ]] || ! cmp -s "$starship_config_target" "$starship_stock_config"; then
    echo "Existing Starship config is not the Omarchy stock config: $starship_config_target" >&2
    exit 1
  fi
fi

nano_config_dir="$(dirname "$nano_config_target")"
if [[ ! -d "$nano_config_dir" && ( -e "$nano_config_dir" || -L "$nano_config_dir" ) ]]; then
  echo "Nano config parent is not a directory: $nano_config_dir" >&2
  exit 1
fi

# AUR applications.
if ! installed vesktop-bin; then
  omarchy pkg aur add vesktop-bin
fi

if ! installed stably-orca-bin; then
  omarchy pkg aur add stably-orca-bin
fi

# Packaged applications from the Omarchy and Arch repositories.
for package in spotify kdenlive moonlight-qt flatpak flatseal flea; do
  if ! installed "$package"; then
    omarchy pkg add "$package"
  fi
done

# Applications with Omarchy-specific installation or integration.
# The AI and Steam installers open the app when done.
if ! installed claude-desktop; then
  omarchy install ai claude
fi

if ! installed openai-codex-desktop; then
  omarchy install ai chatgpt
fi

if ! omarchy install ai cli --check codex; then
  omarchy install ai cli codex
fi

if ! installed steam; then
  omarchy install gaming steam
fi

if ! installed brave-bin; then
  omarchy install browser brave
fi

if ! installed visual-studio-code-bin; then
  omarchy install editor vscode
fi

if ! installed firefox; then
  omarchy install browser firefox
fi

if ! installed ghostty || [[ ! -f "$ghostty_config" ]]; then
  omarchy install terminal ghostty
fi

# Additional lightweight terminal editor. Omarchy's default editor is unchanged.
if ! installed nano; then
  omarchy pkg add nano
fi

# Static checks for repository shell scripts.
if ! installed shellcheck; then
  omarchy pkg add shellcheck
fi

# Verify the intended applications are installed.
for package in \
  spotify \
  visual-studio-code-bin \
  firefox \
  brave-bin \
  ghostty \
  flea \
  nano \
  shellcheck \
  vesktop-bin \
  stably-orca-bin \
  claude-desktop \
  openai-codex-desktop \
  steam \
  moonlight-qt \
  kdenlive \
  flatpak \
  flatseal
do
  if ! installed "$package"; then
    echo "Expected package is missing: $package" >&2
    exit 1
  fi
done

if ! omarchy install ai cli --check codex; then
  echo "Expected Codex CLI is unavailable" >&2
  exit 1
fi
if [[ ! -f "$ghostty_config" ]]; then
  echo "Omarchy did not create the expected Ghostty config: $ghostty_config" >&2
  exit 1
fi

# Deploy only after package installation and config checks succeed.
if [[ ! -L "$ghostty_overrides_target" ]]; then
  ln -s "$ghostty_overrides_source" "$ghostty_overrides_target"
fi
if [[ ! -L "$nano_config_target" ]]; then
  mkdir -p "$nano_config_dir"
  ln -s "$nano_config_source" "$nano_config_target"
fi
if [[ ! -L "$starship_config_target" ]]; then
  if [[ -f "$starship_config_target" ]] && cmp -s "$starship_config_target" "$starship_stock_config"; then
    ln -sfnT "$starship_config_source" "$starship_config_target"
  else
    ln -sT "$starship_config_source" "$starship_config_target"
  fi
fi

ghostty_include_count="$(grep -Fxc "$ghostty_include" "$ghostty_config" || true)"

if ((ghostty_include_count == 0)); then
  printf '\n%s\n' "$ghostty_include" >>"$ghostty_config"
elif ((ghostty_include_count > 1)); then
  ghostty_config_tmp="$(mktemp)"
  trap 'rm -f "$ghostty_config_tmp"' EXIT

  awk -v include="$ghostty_include" '
    $0 == include {
      if (seen) {
        next
      }
      seen = 1
    }
    { print }
  ' "$ghostty_config" >"$ghostty_config_tmp"

  cat "$ghostty_config_tmp" >"$ghostty_config"
  rm -f "$ghostty_config_tmp"
  trap - EXIT
fi

# Ghostty is the preferred terminal, while Foot remains installed.
if [[ "$(omarchy default terminal 2>/dev/null)" != "ghostty" ]]; then
  omarchy default terminal ghostty
fi

echo "Application setup complete"
