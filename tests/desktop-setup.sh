#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
setup="$repo_root/scripts/setup"
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
export HOME="$fixture/home"
export OMARCHY_PATH="$fixture/omarchy"
export PATH="$fixture/bin:$PATH"
export TEST_CALLS="$fixture/calls"
mkdir -p "$HOME/.config/hypr" "$fixture/bin" "$OMARCHY_PATH/config/hypr"

printf '%s\n' '-- Stock bindings' >"$OMARCHY_PATH/config/hypr/bindings.lua"
printf '%s\n' 'require("hypr.bindings")' >"$HOME/.config/hypr/hyprland.lua"
printf '%s\n' '-- Custom bindings' >"$HOME/.config/hypr/bindings.lua"
if bash "$setup/hyprland.sh" >"$fixture/hypr-error" 2>&1; then
  exit 1
fi
grep -q 'Existing Hyprland bindings differ' "$fixture/hypr-error"
grep -qxF -- '-- Custom bindings' "$HOME/.config/hypr/bindings.lua"
[[ ! -L "$HOME/.config/hypr/personal.lua" ]]
cp "$OMARCHY_PATH/config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
bash "$setup/hyprland.sh"
bash "$setup/hyprland.sh"
[[ "$HOME/.config/hypr/bindings.lua" -ef "$repo_root/dotfiles/hypr/.config/hypr/bindings.lua" ]]
[[ "$HOME/.config/hypr/personal.lua" -ef "$repo_root/dotfiles/hypr/.config/hypr/personal.lua" ]]
[[ "$(grep -Fxc 'require("hypr.personal")' "$HOME/.config/hypr/hyprland.lua")" == 1 ]]

cat >"$fixture/bin/omarchy" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >>"$TEST_CALLS"
case "$*" in
  'install ai cli --check codex') [[ -f "$TEST_CALLS.codex" ]] ;;
  'install ai cli codex') touch "$TEST_CALLS.codex" ;;
  'install terminal ghostty')
    mkdir -p "$HOME/.config/ghostty"
    printf 'font-size = 12\n' >"$HOME/.config/ghostty/config"
    ;;
  'default terminal') printf 'ghostty\n' ;;
  *) exit 99 ;;
esac
SH
ln -s /usr/bin/true "$fixture/bin/pacman"
chmod +x "$fixture/bin/omarchy"

mkdir -p "$HOME/.config/nano" "$HOME/.config/distrobox"
printf '%s\n' 'Existing Nano settings' >"$HOME/.config/nano/nanorc"
printf '%s\n' 'Existing Distrobox config' >"$HOME/.config/distrobox/distrobox.conf"
if bash "$setup/apps.sh" >"$fixture/apps-error" 2>&1; then
  exit 1
fi
if bash "$setup/containers.sh" >"$fixture/containers-error" 2>&1; then
  exit 1
fi
grep -q 'Existing Nano config is not repo-managed' "$fixture/apps-error"
grep -q 'Existing Distrobox config is not repo-managed' "$fixture/containers-error"
[[ ! -e "$TEST_CALLS" && ! -e "$HOME/.config/ghostty" ]]
mv "$HOME/.config/nano/nanorc" "$fixture/user-nanorc"
printf 'add_newline = true\n' >"$OMARCHY_PATH/config/starship.toml"
cp "$OMARCHY_PATH/config/starship.toml" "$HOME/.config/starship.toml"
bash "$setup/apps.sh"
bash "$setup/apps.sh"
[[ "$HOME/.config/ghostty/overrides.conf" -ef "$repo_root/dotfiles/ghostty/.config/ghostty/overrides.conf" ]]
[[ "$HOME/.config/nano/nanorc" -ef "$repo_root/dotfiles/nano/.config/nano/nanorc" ]]
[[ "$HOME/.config/starship.toml" -ef "$repo_root/dotfiles/starship/.config/starship.toml" ]]
[[ "$(grep -Fxc 'config-file = ?"overrides.conf"' "$HOME/.config/ghostty/config")" == 1 ]]
[[ "$(grep -Fxc 'install terminal ghostty' "$TEST_CALLS")" == 1 ]]
[[ "$(grep -Fxc 'install ai cli codex' "$TEST_CALLS")" == 1 ]]

mkdir -p "$HOME/.config/git"
git_config="$HOME/.config/git/config"
git config --file "$git_config" user.name 'Fixture User'
git config --file "$git_config" user.email fixture@example.com
bash "$setup/git.sh"
bash "$setup/git.sh"
[[ "$(git config --file "$git_config" user.name)" == 'Fixture User' ]]
[[ "$(git config --file "$git_config" user.email)" == fixture@example.com ]]
[[ "$(git config --file "$git_config" init.defaultBranch)" == main ]]
[[ "$(git config --file "$git_config" fetch.prune)" == true ]]
[[ "$(git config --file "$git_config" pull.rebase)" == false ]]
[[ "$(git config --file "$git_config" pull.ff)" == only ]]

echo 'PASS: stock desktop restore, repeat runs, Git identity preservation, and conflicts before writes'
