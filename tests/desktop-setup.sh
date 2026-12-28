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

private_hypr="$HOME/.local/share/omarchy-config-private/live/dotfiles/hypr/.config/hypr/personal.lua"
mkdir -p "$(dirname "$private_hypr")"
printf '%s\n' '-- Private monitor and input settings' >"$private_hypr"
ln -sfn "$private_hypr" "$HOME/.config/hypr/personal.lua"
rm "$HOME/.config/hypr/bindings.lua"
cp "$OMARCHY_PATH/config/hypr/bindings.lua" "$HOME/.config/hypr/bindings.lua"
bash "$setup/hyprland.sh"
bash "$setup/hyprland.sh"
[[ "$(readlink "$HOME/.config/hypr/personal.lua")" == "$private_hypr" ]]
grep -qxF -- '-- Private monitor and input settings' "$private_hypr"
[[ "$HOME/.config/hypr/bindings.lua" -ef "$repo_root/dotfiles/hypr/.config/hypr/bindings.lua" ]]
[[ "$(grep -Fxc 'require("hypr.personal")' "$HOME/.config/hypr/hyprland.lua")" == 1 ]]
rm "$HOME/.config/hypr/personal.lua"
bash "$setup/hyprland.sh"
[[ "$(readlink "$HOME/.config/hypr/personal.lua")" == "$private_hypr" ]]
ln -sfn "$fixture/missing.lua" "$HOME/.config/hypr/personal.lua"
if bash "$setup/hyprland.sh" >"$fixture/hypr-error" 2>&1; then
  exit 1
fi
grep -q 'Hyprland overrides already point somewhere else' "$fixture/hypr-error"

cat >"$fixture/bin/omarchy" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >>"$TEST_CALLS"
case "$*" in
  'theme current') if [[ -f "$TEST_CALLS.theme" ]]; then cat "$TEST_CALLS.theme"; else echo 'Tokyo Night'; fi ;;
  'theme dir vantablack') echo "$OMARCHY_PATH/themes/vantablack" ;;
  'theme set vantablack') echo 'Vantablack' >"$TEST_CALLS.theme" ;;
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

omarchy_source="$repo_root/dotfiles/omarchy/.config/omarchy"
omarchy_target="$HOME/.config/omarchy"
mkdir -p "$omarchy_target" "$OMARCHY_PATH/config/omarchy" "$OMARCHY_PATH/themes/vantablack"
printf '{"version": 1, "plugins": []}\n' >"$OMARCHY_PATH/config/omarchy/shell.json"
cp "$OMARCHY_PATH/config/omarchy/shell.json" "$omarchy_target/shell.json"
printf '[font]\nbase-size = 20\n' >"$omarchy_target/shell.toml"
if bash "$setup/omarchy-desktop.sh" >"$fixture/shell-error" 2>&1; then
  exit 1
fi
grep -q 'Existing shell.toml differs' "$fixture/shell-error"
cmp "$OMARCHY_PATH/config/omarchy/shell.json" "$omarchy_target/shell.json"
grep -qx 'base-size = 20' "$omarchy_target/shell.toml"
[[ ! -e "$TEST_CALLS.theme" ]]
mv "$omarchy_target/shell.toml" "$fixture/custom-shell.toml"
bash "$setup/omarchy-desktop.sh"
bash "$setup/omarchy-desktop.sh"
for name in shell.json shell.toml; do
  cmp "$omarchy_source/$name" "$omarchy_target/$name"
  [[ ! -L "$omarchy_target/$name" ]]
done
[[ "$(grep -Fxc 'theme set vantablack' "$TEST_CALLS")" == 1 ]]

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
