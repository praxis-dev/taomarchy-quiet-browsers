# Quiet browsers

No browser on the system asks to translate a page or to show notifications.

- **Translation.** The "Translate this page?" popup is off in Chromium,
  Chrome, Brave, Edge, Vivaldi, Firefox and Zen. It is a default: the
  browser's own settings turn it back on, and in Firefox translating from the
  menu still works.
- **Notifications.** Sites no longer ask "wants to show notifications"; the
  request is refused without a question.
  - Firefox and Zen: a default. Sites allowed before keep their permission,
    and the browser's settings can allow more.
  - Chromium, Chrome, Brave, Edge, Vivaldi: these browsers have no such
    default, only a fixed rule, so the browser's settings cannot allow a
    site. The sites that may notify are listed in
    `~/.config/quiet-browsers/notification-sites`. The first install fills
    the list with the sites already allowed in your browser profiles, so
    they keep working. To allow another one, add a line and run
    `./install.sh` again.

Only browsers that are installed are touched. After installing another
browser, run `./install.sh` again.

## Install

Needs `jq` (part of Omarchy).

```
git clone https://github.com/praxis-dev/taomarchy-quiet-browsers ~/.local/share/taomarchy-quiet-browsers
cd ~/.local/share/taomarchy-quiet-browsers
./install.sh
```

Asks for the password. Running browsers pick the change up by themselves
within a few seconds (Firefox at its next start).

`./check` says whether everything is still in place; it needs no password.
After every Omarchy update it runs by itself and shows a notification if
something was taken out.

## The list of sites

`~/.config/quiet-browsers/notification-sites`, one site per line:

```
https://chat.example.com
[*.]example.org
```

The second form covers the site and all its subdomains. `#` starts a comment.

## Remove

```
./remove.sh
```

## How it works

Browsers read settings an administrator placed under `/etc` (policies).

- Chromium family: `taomarchy-quiet-browsers.json` in the `recommended`
  folder sets `TranslateEnabled` to false; the one in the `managed` folder
  sets `DefaultNotificationsSetting` to 2 (block) and
  `NotificationsAllowedForUrls` to the list. Chromium accepts the
  notification setting only as managed, which is why it cannot be a default.
  Other files in those folders, Omarchy's among them, are left alone.
- Firefox family: two entries are merged into the browser's `policies.json`,
  next to what is already there: `Permissions.Notifications.BlockNewRequests`
  and the preference `browser.translations.automaticallyPopup` as a default.

`chrome://policy` and `about:policies` show them.

## Files outside this folder

- `/etc/chromium/policies/{recommended,managed}/taomarchy-quiet-browsers.json`
  (Chromium, Vivaldi), and the same two under `/etc/opt/chrome/policies`
  (Chrome), `/etc/brave/policies` (Brave), `/etc/opt/edge/policies` (Edge)
- two entries in `/usr/lib/firefox/distribution/policies.json`, or in
  `/etc/firefox/policies/policies.json` when that file exists, and in
  `/opt/zen-browser/distribution/policies.json`
- `~/.config/quiet-browsers/notification-sites`
- `~/.config/omarchy/hooks/post-update.d/quiet-browsers`
