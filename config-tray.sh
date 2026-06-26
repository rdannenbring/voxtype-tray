#!/bin/bash
# voxtype-tray configuration
# Copy to ~/.config/voxtype-tray/config.sh and customize.
#
# These settings belong to the tray itself and are independent of the overlay
# addon — the tray works on its own (daemon control + recording indicator); the
# overlay is just an optional thing it can also toggle, when installed.

# ── Recording indicator ─────────────────────────────────────────────────────────
# Pulse / light up the tray icon while recording or transcribing — a subtle,
# always-visible alternative to the full-screen overlay.
TRAY_RECORDING_INDICATOR=true
TRAY_ACTIVE_COLOR="#ff4d4d"   # color the mic glows while active (hex)
