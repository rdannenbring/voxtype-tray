# voxtype-hyprland-overlay-tray

The companion system-tray controller for [voxtype-hyprland-overlay](https://github.com/rdannenbring/voxtype-hyprland-overlay) — control the [VoxType](https://github.com/peteonrails/voxtype) daemon and see when it's listening, and toggle the overlay's features, right from your bar. (It also works fine on its own, without the overlay.)

It's a native **StatusNotifierItem** (D-Bus, not libayatana), so it works in any SNI-capable bar — **Waybar** (`tray` module), **Quickshell/DMS**, KDE, nwg-panel, etc. — on any compositor. The tray itself isn't Hyprland-specific; the name reflects its companion overlay.

- **Daemon control** — status, start / stop / restart, settings, logs
- **Recording indicator** — the icon pulses/lights up while you're recording or transcribing (a subtle alternative to an on-screen overlay)
- **UI/Audio toggles** — if the optional [voxtype-hyprland-overlay](https://github.com/rdannenbring/voxtype-hyprland-overlay) addon is installed, the menu gains live toggles for its overlay / beeps / ducking / border / OSD; otherwise that section is hidden
- **Engine switch** — shown only if you have personal `~/.config/voxtype/use-whisper.sh` / `use-parakeet.sh` scripts

## Dependencies

- `voxtype` running as the `voxtype.service` systemd **user** unit
- `python-gobject` (GTK/GLib bindings) — `gi`
- An SNI-capable bar to host the icon
- Optional: `libnotify` (`notify-send`) for action notifications; a terminal for Settings/Logs

```bash
# Arch
sudo pacman -S python-gobject
```

## Install

```bash
git clone https://github.com/rdannenbring/voxtype-hyprland-overlay-tray
cd voxtype-hyprland-overlay-tray
bash install.sh
```

Then autostart it (Hyprland example):

```
exec-once = ~/.local/bin/voxtype-tray
```

…or launch **"VoxType Tray"** from your app menu. Only run one tray *watcher* at a time; the tray re-registers automatically if the host restarts.

## Interactions

- **Left-click** → nothing (kept clear so a stray click does nothing)
- **Middle-click** → View Logs
- **Right-click** → menu, in three labeled sections:
  - **VoxType** — status + engine, Start / Stop / Restart, Settings…, View Logs, and (if present) Use Whisper / Use Parakeet
  - **Tray** — **Recording indicator** toggle, **Edit tray settings…**
  - **Overlay** *(only if the overlay addon is installed)* — master + per-feature UI/Audio toggles, **Edit overlay settings…**
  - **Quit Tray** (removes the icon only; the daemon keeps running)

## Configuration

The tray's own settings live in `~/.config/voxtype-tray/config.sh` (seeded from `config-tray.sh`):

```bash
TRAY_RECORDING_INDICATOR=true   # pulse the icon while recording/transcribing
TRAY_ACTIVE_COLOR="#ff4d4d"     # color the mic glows while active (hex)
```

The indicator reads VoxType's state file at `$XDG_RUNTIME_DIR/voxtype/state`. Toggling it from the menu is live; changing the color takes effect on the next tray launch.

> **Minimal, overlay-free setup:** keep `TRAY_RECORDING_INDICATOR=true` and don't install the overlay — you get a quietly pulsing tray icon as your only recording cue, no screen dimming.

## Why native SNI

Left-click activation and middle-click both require the host to forward `Activate` / `SecondaryActivate`. `AyatanaAppIndicator3` is menu-only and never forwards them, so this is implemented directly as a `StatusNotifierItem` (`ItemIsMenu=false`) plus a `com.canonical.dbusmenu` for the right-click menu.

## Troubleshooting

**Icon doesn't appear** — confirm an SNI host is running: `busctl --user list | grep StatusNotifierWatcher`. In Waybar, ensure the `tray` module is in your `modules-*`. Don't run two tray hosts at once. Restart: `pkill -f bin/voxtype-tray; ~/.local/bin/voxtype-tray &`.

**"Settings" opens a blank terminal** — some `ghostty` builds ignore `--command=`; this tray uses the `-e` form.

## Companion

[voxtype-hyprland-overlay](https://github.com/rdannenbring/voxtype-hyprland-overlay) — an on-screen recording overlay for Hyprland (dim + mic + border). Install it too and this tray will surface its UI/Audio toggles automatically.
