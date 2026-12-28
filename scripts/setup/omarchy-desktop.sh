#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source_dir="$repo_root/dotfiles/omarchy/.config/omarchy"
target_dir="$HOME/.config/omarchy"
stock_dir="${OMARCHY_PATH:-/usr/share/omarchy}/config/omarchy"
theme=vantablack

[[ -d "$target_dir" ]] || { echo "Expected an initialized Omarchy config: $target_dir" >&2; exit 1; }
jq -e 'type == "object" and .version == 1' "$source_dir/shell.json" >/dev/null
pending=()
for name in shell.json shell.toml; do
  source="$source_dir/$name"
  target="$target_dir/$name"
  [[ -f "$source" ]] || { echo "Missing desktop preferences: $source" >&2; exit 1; }
  if [[ -L "$target" || ( -e "$target" && ! -f "$target" ) ]]; then
    echo "Expected a regular config file at $target" >&2
    exit 1
  fi
  if cmp -s "$source" "$target"; then
    continue
  fi
  if [[ -e "$target" ]] && ! cmp -s "$stock_dir/$name" "$target"; then
    echo "Existing $name differs from the saved and stock copies: $target" >&2
    exit 1
  fi
  pending+=("$name")
done

omarchy theme dir "$theme" >/dev/null
current_theme="$(omarchy theme current)"

# Omarchy edits these files through its settings UI, so deploy regular copies.
staged=""
trap 'if [[ -n "$staged" ]]; then rm -f -- "$staged"; fi' EXIT
for name in "${pending[@]}"; do
  staged="$(mktemp "$target_dir/.$name.XXXXXXXX")"
  cat "$source_dir/$name" >"$staged"
  mv -T -- "$staged" "$target_dir/$name"
  staged=""
done

if [[ "${current_theme,,}" != "$theme" ]]; then
  omarchy theme set "$theme"
fi

echo "Omarchy desktop preferences restored"
