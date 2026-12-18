#!/bin/bash
# Gives the browsers their translation and notification prompts back. The
# list of sites in ~/.config/quiet-browsers stays.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
cmd=("$here/root-install" remove)
if [[ -t 0 ]]; then
  sudo "${cmd[@]}"
else
  omarchy-shell -q omarchy.polkit expect "${cmd[*]}" "Give browsers their translation and notification prompts back" 2>/dev/null || true
  pkexec "${cmd[@]}"
fi
rm -f "${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/post-update.d/quiet-browsers"
