# voxtype-hyprland-overlay-tray

The companion system-tray controller for [voxtype-hyprland-overlay](https://github.com/rdannenbring/voxtype-hyprland-overlay) — control the [VoxType](https://github.com/peteonrails/voxtype) daemon and see when it's listening, and toggle the overlay's features, right from your bar. (It also works fine on its own, without the overlay.)

It's a native **StatusNotifierItem** (D-Bus, not libayatana), so it works in any SNI-capable bar — **Waybar** (`tray` module), **Quickshell/DMS**, KDE, nwg-panel, etc. — on any compositor. The tray itself isn't Hyprland-specific; the name reflects its companion overlay.

- **Daemon control** — status, start / stop / restart, settings, logs
- **Recording indicator** — the icon pulses/lights up while you're recording or transcribing (a subtle alternative to an on-screen overlay)
- **Meeting mode** — full control of VoxType's continuous [meeting transcription](https://github.com/peteonrails/voxtype): start / pause / resume / stop, plus a **Recent meetings** submenu to show, copy, save, AI-summarize, or delete past transcripts — all without leaving your bar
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

- **Left-click** → toggles dictation by default — `voxtype record toggle`, *overlay-free* so the tray stays clickable to stop (configurable — see [Click bindings](#click-bindings))
- **Middle-click** → unassigned by default (configurable)
- **Right-click** → menu, in labeled sections:
  - **VoxType** — status + engine, Start / Stop / Restart, Settings…, View Logs, **Output ▸** (where text lands), **Microphone ▸** (input device), and (if present) Use Whisper / Use Parakeet
  - **Meeting** — live meeting controls (see below)
  - **Tray** — **Recording indicator** toggle, **Edit tray settings…**
  - **Overlay** *(only if the overlay addon is installed)* — master + per-feature UI/Audio toggles, **Beep/duck output ▸** (sink), **Edit overlay settings…**
  - **Quit Tray** (removes the icon only; the daemon keeps running)

## Output destination

The **Output ▸** submenu switches where transcribed text goes — VoxType's
`[output] mode`:

- **Active window (type)** — types at your cursor (default)
- **Clipboard** — copies the text instead of typing
- **Paste (auto Ctrl+V)** — copies then pastes (can restore your prior clipboard)

Selecting one rewrites `[output] mode` in `config.toml` and restarts the daemon
to apply it. Handy with the left-click dictation: e.g. switch to **Clipboard**
when you want to capture a thought without typing into whatever's focused.

## Audio devices

Two device pickers, populated live from `pactl` each time you open the menu (so
plugging in a headset just shows up):

- **VoxType → Microphone ▸** — the **input** device VoxType captures from. Writes `[audio] device` in `config.toml` and restarts the daemon. `Default (system)` uses the PipeWire/Pulse default source.
- **Overlay → Beep/duck output ▸** — the **output** sink for the overlay's start/stop beeps and volume ducking. Writes `SPEAKER` in the overlay config; takes effect on the next recording (no restart). `Auto (follow default)` follows your current default sink.

The split is deliberate: the mic is a VoxType daemon setting (affects all
dictation), while the beep/duck sink belongs to the overlay addon — so the
output picker only appears when the overlay is installed. Pinning the output to
a specific sink (e.g. your headset) is the fix for "I can't hear the beep"
when your default sink isn't where you're actually listening.

## Meeting mode

VoxType can record a whole meeting continuously — chunked transcription, optional
speaker diarization, and export/summary — via its `voxtype meeting …` commands.
The tray surfaces the full workflow in a **Meeting** section that tracks the live
meeting state (it polls `voxtype meeting status`):

- **Status row** — `● Recording`, `⏸ Paused`, or `○ Idle`.
- **Start meeting** / **Start meeting (ML diarization)** / **Start meeting (titled…)** — when idle. ML diarization uses ONNX speaker embeddings (needs VoxType's `ml-diarization` feature + model); the plain start uses your configured default. "titled…" pops a terminal to type a title first.
- **Pause** / **Resume** / **Stop meeting** — contextual to the current state.
- **Recent meetings ▸** — a submenu of your last few meetings; each opens its own actions:
  - **Show details** — `voxtype meeting show` in a terminal
  - **Copy transcript** — markdown (with speakers + timestamps) to the clipboard (`wl-copy`/`xclip`)
  - **Save transcript…** — writes markdown to `TRAY_MEETING_EXPORT_DIR` (default `~/Documents`)
  - **Summarize (AI)** — `voxtype meeting summarize` (uses your configured Ollama / remote backend)
  - **Delete**
- **Open meetings folder** — `xdg-open` on the storage path.
- **Meeting settings…** — opens VoxType's `config.toml` (the `[meeting]` section: chunking, diarization, summary backend, retention…).

While a meeting is recording, the tray icon takes on a **steady glow** in
`TRAY_ACTIVE_COLOR` (no pulse — meetings run long), so you have a quiet
always-on reminder you're being recorded.

If meeting mode is **disabled** in `config.toml`, the section shows a single
**Enable meeting mode** item that flips `[meeting] enabled = true` and restarts
the daemon for you.

## Click bindings

By default **left-click toggles dictation** (overlay-free) and the **menu is on right-click**. You can remap clicks in `~/.config/voxtype-tray/config.sh`:

```bash
TRAY_LEFT_CLICK="record"   # toggle dictation (overlay-free); menu → right-click
TRAY_MIDDLE_CLICK="none"   # unassigned — set to anything below
```

Each value is a keyword — `menu` · `none` · `logs` · `settings` · `start` · `stop` · `restart` · `toggle` (start/stop the daemon) · `record` (toggle dictation) · `meeting` (start/stop a meeting) — or **any shell command** (e.g. `"voxtype record toggle"`).

The default `record` is deliberately the *overlay-free* toggle: because the full-screen overlay would cover the bar, you couldn't click the icon a second time to stop. With `record` the tray icon's own pulse is your recording cue, and a second left-click stops it. (To get the overlay instead, point `TRAY_LEFT_CLICK` at your `voxtype-toggle.sh`.)

> **About right-click:** in the StatusNotifierItem model the *bar* owns the right-click → menu gesture, so the tray can't put a custom action there — it can only bind **left** and **middle** click. That's why the two layouts are:
> - `TRAY_LEFT_CLICK="menu"` → left **and** right open the menu; your custom action goes on **middle-click**.
> - `TRAY_LEFT_CLICK="<action>"` → left runs your action, and the menu stays on **right-click** only.
>
> Setting `TRAY_LEFT_CLICK="menu"` flips the item's `ItemIsMenu` property so the host pops the menu on primary click.

## Configuration

The tray's own settings live in `~/.config/voxtype-tray/config.sh` (seeded from `config-tray.sh`):

```bash
TRAY_RECORDING_INDICATOR=true   # pulse the icon while recording/transcribing
TRAY_ACTIVE_COLOR="#ff4d4d"     # color the mic glows while active (hex)

TRAY_MEETING_CONTROLS=true                 # show the Meeting section
TRAY_MEETING_INDICATOR=true                # steady glow while a meeting records
TRAY_MEETING_EXPORT_DIR="$HOME/Documents"  # where "Save transcript…" writes
```

The indicator reads VoxType's state file at `$XDG_RUNTIME_DIR/voxtype/state`. Toggling it from the menu is live; changing the color takes effect on the next tray launch. With `TRAY_MEETING_CONTROLS=true` the tray additionally polls `voxtype meeting status` every few seconds to keep the Meeting controls and the meeting glow in sync; set it `false` if you don't use meeting mode and want to skip that polling entirely.

> **Minimal, overlay-free setup:** keep `TRAY_RECORDING_INDICATOR=true` and don't install the overlay — you get a quietly pulsing tray icon as your only recording cue, no screen dimming.

## Why native SNI

Custom left-click and middle-click actions require the host to forward `Activate` / `SecondaryActivate`. `AyatanaAppIndicator3` is menu-only and never forwards them, so this is implemented directly as a `StatusNotifierItem` plus a `com.canonical.dbusmenu` for the menu. That's also what makes the `TRAY_LEFT_CLICK` binding possible: the tray sets `ItemIsMenu=true` when left-click should open the menu, or `false` when it should run an action (so the host sends `Activate` instead).

## Troubleshooting

**Icon doesn't appear** — confirm an SNI host is running: `busctl --user list | grep StatusNotifierWatcher`. In Waybar, ensure the `tray` module is in your `modules-*`. Don't run two tray hosts at once. Restart: `pkill -f bin/voxtype-tray; ~/.local/bin/voxtype-tray &`.

**"Settings" opens a blank terminal** — some `ghostty` builds ignore `--command=`; this tray uses the `-e` form.

## Companion

[voxtype-hyprland-overlay](https://github.com/rdannenbring/voxtype-hyprland-overlay) — an on-screen recording overlay for Hyprland (dim + mic + border). Install it too and this tray will surface its UI/Audio toggles automatically.
