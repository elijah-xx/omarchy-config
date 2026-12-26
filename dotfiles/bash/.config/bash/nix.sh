# shellcheck shell=bash
# Load after Omarchy's shell initialization so both hooks remain active.
if command -v direnv >/dev/null 2>&1; then
  eval "$(direnv hook bash)"
fi
