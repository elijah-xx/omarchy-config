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
export FIXTURE_NIX_SOURCE
read -r FIXTURE_NIX_SOURCE <"$repo_root/nix/nixpkgs-tools.ref"

# Isolate package installation and editor operations from the real machine.
cat >"$fixture/bin/nix" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
manifest="$HOME/profile.json"
case "$*" in
  'profile list --json')
    if [[ -f "$manifest" ]]; then cat "$manifest"; else echo '{"elements":{}}'; fi
    ;;
  "profile add $FIXTURE_NIX_SOURCE#nix-direnv $FIXTURE_NIX_SOURCE#nixfmt $FIXTURE_NIX_SOURCE#nixd $FIXTURE_NIX_SOURCE#nix-output-monitor")
    [[ ! -e "$manifest" ]] || exit 99
    jq -n --arg url "$FIXTURE_NIX_SOURCE" '
      {elements: (["nix-direnv", "nixfmt", "nixd", "nix-output-monitor"] | map(
        {key: ., value: {active: true, attrPath: ("legacyPackages.x86_64-linux." + .), url: $url}}
      ) | from_entries)}' >"$manifest"
    ;;
  *) exit 99 ;;
esac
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
[[ "$(jq '.elements | length' "$HOME/profile.json")" == 4 ]]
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

# A different revision must not silently count as the pinned tool.
rm "$HOME/.config/direnv/direnvrc"
jq '.elements.nixfmt.url = "github:NixOS/nixpkgs/other-revision"' "$HOME/profile.json" >"$fixture/conflicting-profile.json"
cp "$fixture/conflicting-profile.json" "$HOME/profile.json"
if "$repo_root/scripts/setup/nix-tools.sh" >"$fixture/conflict.log" 2>&1; then
  echo 'A mismatched Nix tool pin was incorrectly accepted' >&2
  exit 1
fi
grep -q 'Profile entry for nixfmt differs from the repository pin' "$fixture/conflict.log"
cmp "$HOME/profile.json" "$fixture/conflicting-profile.json"
[[ ! -L "$HOME/.config/direnv/direnvrc" ]]
echo 'PASS: pinned tools, repeat runs, config links, editor preservation, and conflict rejection'
