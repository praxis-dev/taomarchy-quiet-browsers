#!/usr/bin/env bash
# Runs root-install and sites against a made-up system in a temp folder.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }
is() { if [[ "$2" == "$3" ]]; then ok "$1"; else bad "$1: got '$2', want '$3'"; fi; }
ri() { "$here/root-install" --root "$tmp/sys" "$@"; }
name=taomarchy-quiet-browsers.json

sys=$tmp/sys
mkdir -p "$sys/usr/bin" "$sys/etc/chromium/policies/managed" "$sys/usr/lib/firefox/distribution"
touch "$sys/usr/bin/chromium" "$sys/usr/bin/brave-origin"
echo '{"DefaultBrowserSettingEnabled": false}' >"$sys/etc/chromium/policies/managed/other.json"
echo '{"policies": {"DontCheckDefaultBrowser": true, "Preferences": {"a.b": {"Value": true, "Status": "default"}}}}' \
  >"$sys/usr/lib/firefox/distribution/policies.json"
before=$(jq -S . "$sys/usr/lib/firefox/distribution/policies.json")

if ri check >/dev/null; then bad "check before install passes"; else ok "check before install fails"; fi

ri install https://one.example '[*.]two.example' >/dev/null
is "chromium translation" "$(jq -c . "$sys/etc/chromium/policies/recommended/$name")" '{"TranslateEnabled":false}'
is "chromium notifications" "$(jq -c . "$sys/etc/chromium/policies/managed/$name")" \
  '{"DefaultNotificationsSetting":2,"NotificationsAllowedForUrls":["https://one.example","[*.]two.example"]}'
is "brave folder made" "$(jq -c .DefaultNotificationsSetting "$sys/etc/brave/policies/managed/$name")" 2
is "browser not installed is skipped" "$(ls "$sys/etc/opt" 2>/dev/null)" ""
is "other policy file kept" "$(jq -c . "$sys/etc/chromium/policies/managed/other.json")" '{"DefaultBrowserSettingEnabled":false}'
ff=$sys/usr/lib/firefox/distribution/policies.json
is "firefox notifications" "$(jq -c .policies.Permissions "$ff")" '{"Notifications":{"BlockNewRequests":true}}'
is "firefox translation" "$(jq -c '.policies.Preferences["browser.translations.automaticallyPopup"]' "$ff")" '{"Value":false,"Status":"default"}'
is "firefox other entries kept" "$(jq -c '[.policies.DontCheckDefaultBrowser, .policies.Preferences["a.b"].Value]' "$ff")" '[true,true]'
is "file mode" "$(stat -c %a "$sys/etc/chromium/policies/managed/$name")" 644

if ri check https://one.example '[*.]two.example' >/dev/null; then ok "check after install passes"; else bad "check after install fails"; fi
if ri check https://one.example >/dev/null; then bad "check misses a changed site list"; else ok "check sees a changed site list"; fi

ri install >/dev/null
is "no sites, no list" "$(jq -c . "$sys/etc/chromium/policies/managed/$name")" '{"DefaultNotificationsSetting":2}'

if ri install 'x"; rm' >/dev/null 2>&1; then bad "bad site accepted"; else ok "bad site refused"; fi
if ri install '*' >/dev/null 2>&1; then bad "every site accepted"; else ok "every site refused"; fi

ri remove >/dev/null
is "remove clears chromium" "$(ls "$sys/etc/chromium/policies/managed")" "other.json"
is "remove restores firefox" "$(jq -S . "$ff")" "$before"

# A system policies.json in /etc is the one Firefox reads.
mkdir -p "$sys/etc/firefox/policies"
echo '{"policies": {}}' >"$sys/etc/firefox/policies/policies.json"
ri install >/dev/null
is "firefox file in /etc is used" "$(jq -c .policies.Permissions.Notifications.BlockNewRequests "$sys/etc/firefox/policies/policies.json")" true
is "the other firefox file is left" "$(jq -S . "$ff")" "$before"

# A policies.json that is not JSON is left as it is.
echo 'not json' >"$sys/etc/firefox/policies/policies.json"
if ri install >/dev/null 2>&1; then bad "broken firefox file: no error"; else ok "broken firefox file: error"; fi
is "broken firefox file untouched" "$(cat "$sys/etc/firefox/policies/policies.json")" "not json"

# The list of sites: seeded once from the browser profiles, then read as is.
cfg=$tmp/config
mkdir -p "$cfg/chromium/Default" "$cfg/BraveSoftware/Brave-Origin/Default"
cat >"$cfg/chromium/Default/Preferences" <<'P'
{"profile": {"content_settings": {"exceptions": {"notifications": {
  "https://chat.example:443,*": {"setting": 1},
  "https://ads.example:443,*": {"setting": 2},
  "https://dev.example:8443,*": {"setting": 1}}}}}}
P
echo '{"profile": {"content_settings": {"exceptions": {"notifications": {"https://chat.example:443,*": {"setting": 1}}}}}}' \
  >"$cfg/BraveSoftware/Brave-Origin/Default/Preferences"
is "no list, nothing printed" "$(XDG_CONFIG_HOME=$cfg "$here/sites")" ""
is "seed takes allowed sites only" "$(XDG_CONFIG_HOME=$cfg "$here/sites" --seed | tr '\n' ' ')" "https://chat.example https://dev.example:8443 "
echo '  [*.]mail.example  # mine' >>"$cfg/quiet-browsers/notification-sites"
echo '{}' >"$cfg/chromium/Default/Preferences"
is "list is not seeded twice" "$(XDG_CONFIG_HOME=$cfg "$here/sites" --seed | tr '\n' ' ')" "[*.]mail.example https://chat.example https://dev.example:8443 "

exit $fail
