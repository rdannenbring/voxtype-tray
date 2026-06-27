#!/bin/bash
# voxtype-tray configuration
# Copy to ~/.config/voxtype-tray/config.sh and customize.
#
# These settings belong to the tray itself and are independent of the overlay
# addon — the tray works on its own (daemon control + recording indicator); the
# overlay is just an optional thing it can also toggle, when installed.

# ── Click bindings ──────────────────────────────────────────────────────────────
# The SNI *bar* always owns right-click → menu; the tray can only bind left and
# middle click. So pick ONE of these layouts:
#   • TRAY_LEFT_CLICK="menu"   → left-click opens the menu (right-click does too).
#                                Put your custom action on TRAY_MIDDLE_CLICK.
#   • TRAY_LEFT_CLICK="<action>"→ left-click runs an action; the menu stays on
#                                right-click only.
# Each value is a keyword or any shell command:
#   menu · none · logs · settings · start · stop · restart ·
#   toggle (start/stop the daemon) · record (toggle dictation) ·
#   meeting (start/stop a meeting) · or e.g.  "voxtype record toggle"
#
# Default: left-click toggles dictation *without the overlay* (`record`), so the
# tray icon stays clickable to toggle off again — the icon pulse is your cue.
# The menu stays on right-click. Middle is left free for you to assign.
TRAY_LEFT_CLICK="record"   # toggle transcription (overlay-off); menu → right-click
TRAY_MIDDLE_CLICK="none"   # unassigned — set to meeting / toggle / a command / …

# ── Recording indicator ─────────────────────────────────────────────────────────
# Pulse / light up the tray icon while recording or transcribing — a subtle,
# always-visible alternative to the full-screen overlay.
TRAY_RECORDING_INDICATOR=true
TRAY_ACTIVE_COLOR="#ff4d4d"   # color the mic glows while active (hex)

# ── Meeting mode ────────────────────────────────────────────────────────────────
# Controls for VoxType's continuous meeting transcription (`voxtype meeting …`):
# start/pause/resume/stop, recent meetings with per-meeting actions (show, copy,
# save, AI summary, delete), open folder, and settings — all from the tray menu.

# Show the Meeting section in the right-click menu. When true, the tray polls
# `voxtype meeting status` (every few seconds) to keep the controls live.
TRAY_MEETING_CONTROLS=true

# While a meeting is recording, tint the tray icon (a steady glow — no pulse,
# since meetings run long) using TRAY_ACTIVE_COLOR above. Set false to leave the
# icon unchanged during meetings.
TRAY_MEETING_INDICATOR=true

# Where "Save transcript…" writes exported meeting transcripts (markdown).
TRAY_MEETING_EXPORT_DIR="$HOME/Documents"
