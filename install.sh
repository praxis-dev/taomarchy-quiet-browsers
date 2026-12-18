#!/bin/bash
# Turns off the translation and notification prompts of every installed
# browser. Run again after changing the list of sites that may notify, or
# after installing another browser. Asks for the password: in the terminal
# when there is one, in a dialog when there is not.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
mapfile -t sites < <("$here/sites" --seed)
cmd=("$here/root-install" install "${sites[@]}")
if [[ -t 0 ]]; then
  sudo "${cmd[@]}"
else
  omarchy-shell -q omarchy.polkit expect "${cmd[*]}" "Turn off translation and notification prompts in browsers" 2>/dev/null || true
  pkexec "${cmd[@]}"
fi

# An update or a browser reinstall can take the settings out: say so then.
hooks=${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/hooks/post-update.d
if [[ -d ${hooks%/post-update.d} ]]; then
  mkdir -p "$hooks"
  printf '#!/bin/bash\nexec %q --notify\n' "$here/check" >"$hooks/quiet-browsers"
  chmod +x "$hooks/quiet-browsers"
fi
