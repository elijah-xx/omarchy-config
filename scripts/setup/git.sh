#!/usr/bin/env bash

set -euo pipefail

git_config="$HOME/.config/git/config"

if [[ ! -f "$git_config" ]]; then
  echo "Expected Omarchy Git config not found: $git_config" >&2
  exit 1
fi

git config --file "$git_config" init.defaultBranch main
git config --file "$git_config" fetch.prune true

git config --file "$git_config" pull.rebase false
git config --file "$git_config" pull.ff only

echo "Git preferences applied to $git_config"
