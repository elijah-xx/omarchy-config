#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
bashrc="$HOME/.bashrc"
bash_include="[[ -r \"\$HOME/.config/bash/nix.sh\" ]] && source \"\$HOME/.config/bash/nix.sh\""
tools_pin="$repo_root/nix/nixpkgs-tools.ref"

for command in nix jq python code; do
  command -v "$command" >/dev/null || { echo "Required command missing: $command" >&2; exit 1; }
done
[[ -f "$bashrc" ]] || { echo "Expected Bash config not found: $bashrc" >&2; exit 1; }
if [[ ! -r "$tools_pin" ]] || ! read -r nixpkgs_ref <"$tools_pin" || [[ "$nixpkgs_ref" != https://*\?narHash=sha256-* ]]; then
  echo "Expected a hash-locked Nixpkgs archive in $tools_pin" >&2
  exit 1
fi

# Reject unrelated configuration before installing or deploying anything.
for relative in bash/nix.sh direnv/direnvrc; do
  source_path="$repo_root/dotfiles/${relative%%/*}/.config/$relative"
  target_path="$HOME/.config/$relative"
  [[ -f "$source_path" ]] || { echo "Missing source: $source_path" >&2; exit 1; }
  if [[ -L "$target_path" ]]; then
    [[ "$(readlink -f "$target_path")" == "$(readlink -f "$source_path")" ]] || {
      echo "Existing config points elsewhere: $target_path" >&2; exit 1;
    }
  elif [[ -e "$target_path" ]]; then
    echo "Existing config is not repo-managed: $target_path" >&2
    exit 1
  fi
done

profile="$(nix profile list --json)"
missing_tools=()
for package in nix-direnv nixfmt nixd nix-output-monitor; do
  state="$(jq -r --arg package "$package" --arg url "$nixpkgs_ref" '
    [.elements[] | select((.attrPath // "") | endswith("." + $package))] |
    if length == 0 then "missing"
    elif length == 1 and .[0].active and .[0].url == $url then "pinned"
    else "conflict"
    end' <<<"$profile")"
  case "$state" in
    missing) missing_tools+=("$nixpkgs_ref#$package") ;;
    pinned) ;;
    conflict)
      echo "Profile entry for $package differs from the repository pin. See docs/maintenance.md before replacing it." >&2
      exit 1
      ;;
  esac
done
omarchy pkg add direnv
if (( ${#missing_tools[@]} )); then
  nix profile add "${missing_tools[@]}"
fi
export PATH="$HOME/.nix-profile/bin:$PATH"

for relative in bash/nix.sh direnv/direnvrc; do
  source_path="$repo_root/dotfiles/${relative%%/*}/.config/$relative"
  target_path="$HOME/.config/$relative"
  mkdir -p "$(dirname "$target_path")"
  if [[ ! -L "$target_path" ]]; then
    ln -s "$source_path" "$target_path"
  fi
done
if ! grep -Fqx "$bash_include" "$bashrc"; then
  printf '\n%s\n' "$bash_include" >>"$bashrc"
fi

if ! grep -Fxiq 'jnoortheen.nix-ide' < <(code --list-extensions); then
  code --install-extension jnoortheen.nix-ide
fi

# Add only the managed keys; preserve the rest of the editor file byte-for-byte.
python - <<'PY'
import json
from pathlib import Path

path = Path.home() / '.config/Code/User/settings.json'
text = path.read_text() if path.exists() else '{}\n'
settings = json.loads(text)
profile = Path.home() / '.nix-profile'
desired = {
    'nix.enableLanguageServer': True,
    'nix.serverPath': str(profile / 'bin/nixd'),
    'nix.serverSettings': {'nixd': {
        'formatting': {'command': [str(profile / 'bin/nixfmt')]},
        'nixpkgs': {'expr': 'import (builtins.getFlake "nixpkgs").outPath { }'},
    }},
    '[nix]': {'editor.defaultFormatter': 'jnoortheen.nix-ide'},
}
for key, value in desired.items():
    if key in settings and settings[key] != value:
        raise SystemExit(f'Existing VS Code setting differs; review before replacing: {key}')
missing = {key: value for key, value in desired.items() if key not in settings}
if missing:
    block = json.dumps(missing, indent=2)[2:-2]
    start = text.index('{') + 1
    updated = text[:start] + '\n' + block + (',' if settings else '') + text[start:]
    json.loads(updated)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(updated)
PY

for command in direnv nixfmt nixd nom; do
  command -v "$command" >/dev/null
done
[[ -r "$HOME/.nix-profile/share/nix-direnv/direnvrc" ]]
echo "Nix tools configured. Open a new terminal and reload VS Code to activate them."
