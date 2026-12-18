# Quiet browsers

Public, open source, part of taomarchy (interface tweaks for Omarchy). Keep
every detail of a real setup out of code, tests, commits and the README: no
user or host names, no paths of a real home folder, no device or monitor
models, no accounts, no lists of what one person has installed. The sites a
person lets notify live in `~/.config/quiet-browsers`, never here.

- Never edit `/usr/share/omarchy`; an Omarchy update must not undo or break
  the tweak without saying so.
- The README is the user's page: what changes for them, install, uninstall.
- `root-install` runs as root: it takes sites as arguments only, checks each
  against a pattern and writes fixed keys. Do not make it read a file a user
  can change, and do not let a user-writable file become a browser policy.
- `tests/run.sh` runs everything against a made-up system (`--root`).
