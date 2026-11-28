# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Keep this file up to date.** Whenever you make a significant change in this repo (new config section, new script, renamed/removed keybindings, changed workflow), update the relevant part of this file in the same session.

## What this is

A personal dotfiles backup for a Lenovo ThinkPad X240 running Sway (Wayland). It is a pure backup/sync repo, not a build project — there is no build, lint, or test tooling. Files here are copies of the live configs under `~/.config/`.

## Workflow

- `./sync.sh` — pulls the live configs from `~/.config/` into this repo.
- `./install.sh` — pushes the repo's configs out to `~/.config/`. This is how repo changes get applied to the live machine; don't hand-copy or reload configs instead of it.
- `sync-lib.sh` — sourced by both of the above; holds the tracked-directory list (`DIRS`), the repo-only exclude patterns (`EXCLUDES`) and the `copy_configs <src root> <dst root> <label>` function they both call, so the two directions can't drift. **Add a new config directory here, in `DIRS`, and nowhere else.**

`EXCLUDES` is what keeps documentation out of `~/.config`: `*.md`, `sway-config` (the alternate draft), `notes.txt`, `*.bak` and `.claude` live in the repo only — nothing reads them at runtime. The patterns match basenames and apply to both the diff and the copy in both directions, so `install.sh` won't push a `.md` out and `sync.sh` won't pull a stray one back in. The copy uses `tar` piped into `tar` rather than `cp -r` precisely so it can honour the same excludes the diff used; like `cp -r` it overwrites and merges but never deletes. Adding a doc or scratch file to a config dir means adding its pattern here too.

Both directions behave the same way: diff destination → source (so `+` lines are what would land in the destination), print the diff colored git-style, then ask `Apply? [y/N]` — answering anything but `y`/`yes` aborts with exit 1 and copies nothing. Only the directories that actually differ get copied. If nothing differs, they print `nothing to do`. Files that exist only in the destination (e.g. `sway/sway-config` and the `.md` docs, which live in the repo but not in `~/.config/sway`) are filtered out of the diff, since `cp` never deletes them.
- `./push.sh` — `git add . && git commit -m "update configs" && git push` (note: always uses the same generic commit message).

Typical loop: edit configs live under `~/.config/...` → test them on the actual machine → run `sync.sh` to pull the changes into the repo → commit/push (manually, or via `push.sh`).

Because `push.sh` always commits with the literal message "update configs", check `git log`/`git diff` for real context on what changed in a given commit rather than trusting the message.

## Layout

- `packages.txt` — flat list of dnf package names, one per line, no comments (`sudo dnf install $(< packages.txt)`). Contains **only packages verified installed on this machine** with `rpm -q`; anything the config references but that isn't installed belongs in `sway/DEPENDENCIES.md` section 3, not here. `sway/DEPENDENCIES.md` is the annotated companion — which line of which config execs each binary, plus the cliphist COPR dance.
- `sway/config` — the **active** Sway config (this is what `sync.sh` copies to/from `~/.config/sway/config`). Uses `alacritty` + `rofi`, Catppuccin-orange accent border, natural scroll enabled, `xkb_layout us,it` (`us` first, so it is the default; `$mod+space` runs `input type:keyboard xkb_switch_layout next` to cycle, which pushed `focus mode_toggle` onto `$mod+ctrl+space`).
- `sway/sway-config` — an **alternate/draft** Sway config, not the live one, not touched by `sync.sh`. Uses `foot` + `wofi`, Catppuccin-blue accent, `it` keyboard layout with `caps:escape`, natural scroll disabled. Diverges from `sway/config` in keybindings too (e.g. `$mod+h/v` for split vs `$mod+Mod1+Right/Down` (with `$mod+Mod1+Up` = `split none` to undo a split before a second window lands in it, e.g. to open a new tab in tabbed mode), focus bound directly to `$mod+$left/$right` vs `$mod+ctrl+$left/$right`). When editing keybindings or input settings, check which of the two files is actually intended — they are easy to confuse and can drift.
- `sway/sway-keybindings.md` — human-readable keybinding cheatsheet. Reflects `sway/config` (the active one); update it when active keybindings change.
- `sway/scripts/` — helper scripts invoked from the Sway config (`workspace_compact.py` renumbers workspaces via i3ipc on window/workspace events, `toggle-theme.sh` flips GNOME/GTK light-dark via `gsettings`, `brightness-down.sh` wraps `brightnessctl` with a floor, `screenshot.sh` is the single-instance `slurp`→`grim` region screenshot (saved to `~/Pictures/Screenshots/Screenshot From <date> <time>.png`, GNOME naming, and copied to the clipboard) behind `Print`/`$mod+Shift+s` — it holds an `flock` while slurp is up so held or repeated presses are ignored, and the bindings also use `--no-repeat`, `battery-notify.sh` is the low-battery notifier started by `exec` from the config — it waits on UPower's D-Bus signals (no polling) and sends a `notify-send` when the combined BAT0+BAT1 warning level worsens to low/critical/action, i.e. the `PercentageLow`/`PercentageCritical`/`PercentageAction` thresholds in `/etc/UPower/UPower.conf` (20/5/2 %); it holds an `flock` so a re-login can't stack a second copy).
- `sway/wallpaper.jpg` — background image, also referenced by `swaylock/config`.
- `waybar/config.jsonc`, `waybar/style.css` — Waybar bar config/styling. The `sway/language` module (first in `modules-right`) is the layout indicator; it uses `{short}` (the layout code, `us`/`it`) rather than `{shortDescription}`, which would render `us` as `en`. Its styling comes from the standalone `#language` rule near the bottom of `style.css`, not from the shared padding groups higher up — that later rule wins. `waybar/power_menu.sh` (+ `power_menu.xml`) implements the custom power-menu module. The `pulseaudio` module's `on-click` opens `pavucontrol` directly. `waybar/scripts/idle_inhibitor.sh` backs the `custom/idle_inhibitor` module and `$mod+c`: it runs `systemd-inhibit` (blocking `idle:sleep` only — `handle-lid-switch` is deliberately left out so closing the lid always suspends, inhibitor on or not; logind's default `LidSwitchIgnoreInhibited=yes` means the `idle`/`sleep` locks don't stop the lid either) as the transient user unit `waybar-idle-inhibitor.service`, so state is `systemctl --user is-active` and there can only ever be one inhibitor; toggles are serialized with `flock` and debounced (400 ms). Don't go back to a backgrounded process + pidfile — overlapping waybar clicks orphaned extra inhibitors that silently blocked lid-close suspend. `waybar/scripts/audio_menu.sh` is an unused rofi-menu alternative (mute/mic-mute toggle, output-sink switching, "Open mixer") kept around in case a lighter menu is wanted later instead of full `pavucontrol`. `waybar/notes.txt` is a scratch/snippet file, not authoritative config.
- `alacritty/alacritty.toml` — Alacritty terminal config.
- `bash/prompt.sh` — installed to `~/.config/bash/prompt.sh`; recolours the shell prompt (`user@host:path`) to the sway orange `#da7333` by setting `PROMPT_COLOR` for Fedora's `bash-color-prompt` package. The prompt colour is the shell's, not Alacritty's: it was ANSI green, and remapping green in an Alacritty theme would turn all green output orange, so the palette is deliberately left alone. `~/.bashrc` isn't tracked; it needs this one-time hook: `[ -f ~/.config/bash/prompt.sh ] && . ~/.config/bash/prompt.sh`.
- `swaylock/config` — swaylock (lock screen) config; Catppuccin Mocha color scheme, shares the Sway wallpaper.
- `swaync/config.json`, `swaync/style.css` — SwayNotificationCenter (notification daemon + notification center) config/styling. Started from `sway/config` (`exec swaync`) and toggled with `$mod+shift+n` (`swaync-client -t -sw`).
- `drafts/` — shelved config work, not part of the active setup and not touched by `sync.sh`/`install.sh` (it sits outside `DIRS` in `sync-lib.sh` entirely, not just excluded by pattern). Each subfolder has its own `README.md` explaining what it is and how to reapply it.

## Conventions

- Color scheme across configs is Catppuccin (Mocha base, `#1e1e2e` background); keep new UI-facing config consistent with this palette unless intentionally deviating (as `sway-config` does).
- Target hardware is specifically the X240: 1366x768 internal display (`eDP-1`), Synaptics touchpad + TrackPoint, battery/thermal considerations in Waybar config. Don't assume settings need to generalize to other machines.
