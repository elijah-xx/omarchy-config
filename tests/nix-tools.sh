#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
export HOME="$fixture/home"
export PATH="$fixture/bin:$PATH"
mkdir -p "$HOME/.config/Code/User" "$HOME/.nix-profile/share/nix-direnv" "$fixture/bin"
printf '# Existing Bash settings\n' >"$HOME/.bashrc"
printf '{\n  "editor.fontSize": 17\n}\n' >"$HOME/.config/Code/User/settings.json"
touch "$HOME/.nix-profile/share/nix-direnv/direnvrc"

# Isolate package installation and editor operations from the real machine.
cat >"$fixture/bin/nix" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
[[ "$*" == 'profile list --json' ]] || exit 99
printf '{"elements":{'
separator=''
for package in nix-direnv nixfmt nixd nix-output-monitor; do
  printf '%s"%s":{"active":true,"attrPath":"legacyPackages.x86_64-linux.%s"}' "$separator" "$package" "$package"
  separator=','
done
printf '}}\n'
SH
cat >"$fixture/bin/code" <<'SH'
#!/usr/bin/env bash
[[ "$*" == '--list-extensions' ]] || exit 99
echo jnoortheen.nix-ide
SH
for command in omarchy direnv nixd nixfmt nom; do
  ln -s /usr/bin/true "$fixture/bin/$command"
done
chmod +x "$fixture/bin/nix" "$fixture/bin/code"

"$repo_root/scripts/setup/nix-tools.sh"
cp "$HOME/.bashrc" "$fixture/bashrc-first"
cp "$HOME/.config/Code/User/settings.json" "$fixture/settings-first"
"$repo_root/scripts/setup/nix-tools.sh"
cmp "$HOME/.bashrc" "$fixture/bashrc-first"
cmp "$HOME/.config/Code/User/settings.json" "$fixture/settings-first"
[[ "$(readlink -f "$HOME/.config/bash/nix.sh")" == "$repo_root/dotfiles/bash/.config/bash/nix.sh" ]]
[[ "$(readlink -f "$HOME/.config/direnv/direnvrc")" == "$repo_root/dotfiles/direnv/.config/direnv/direnvrc" ]]
python - <<'PY'
import json
from pathlib import Path
text = (Path.home()/'.config/Code/User/settings.json').read_text()
settings = json.loads(text)
assert settings['editor.fontSize'] == 17
assert '  "editor.fontSize": 17\n}' in text
assert settings['nix.enableLanguageServer'] is True
assert settings['nix.serverSettings']['nixd']['formatting']['command'] == [str(Path.home()/'.nix-profile/bin/nixfmt')]
PY

rm "$HOME/.config/direnv/direnvrc"
printf 'unrelated config\n' >"$HOME/.config/direnv/direnvrc"
if "$repo_root/scripts/setup/nix-tools.sh" >"$fixture/conflict.log" 2>&1; then
  echo 'Unrelated config was incorrectly accepted' >&2
  exit 1
fi
grep -qx 'unrelated config' "$HOME/.config/direnv/direnvrc"
cmp "$HOME/.config/Code/User/settings.json" "$fixture/settings-first"
echo 'PASS: repeat runs, config links, editor preservation, and conflicting-file rejection'
