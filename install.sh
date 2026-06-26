#!/bin/bash
# install.sh — install the voxtype-tray controller
#
# Symlinks the tray into ~/.local/bin, writes a desktop entry, seeds the
# config, and prints the autostart line.

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
CONFIG_DIR="$HOME/.config/voxtype-tray"

echo "==> Checking dependencies..."
missing=()
command -v voxtype >/dev/null 2>&1 || missing+=("voxtype")
python3 -c "import gi" 2>/dev/null || missing+=("python-gobject")
if [ ${#missing[@]} -gt 0 ]; then
    echo "Missing: ${missing[*]}"
    echo "Arch:    sudo pacman -S python-gobject"
    echo "Debian:  sudo apt install python3-gi"
    echo "Fedora:  sudo dnf install python3-gobject"
    echo "Plus voxtype itself: https://github.com/peteonrails/voxtype"
    exit 1
fi
echo "    OK."

mkdir -p "$BIN_DIR" "$APP_DIR" "$CONFIG_DIR"
chmod +x "$SCRIPT_DIR/voxtype-tray"
ln -sf "$SCRIPT_DIR/voxtype-tray" "$BIN_DIR/voxtype-tray"

if [ ! -f "$CONFIG_DIR/config.sh" ]; then
    cp "$SCRIPT_DIR/config-tray.sh" "$CONFIG_DIR/config.sh"
    echo "==> Config written to $CONFIG_DIR/config.sh"
fi

cat > "$APP_DIR/voxtype-tray.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=VoxType Tray
GenericName=Voice Dictation Control
Comment=Tray controller for the VoxType dictation daemon
Exec=$BIN_DIR/voxtype-tray
Icon=$SCRIPT_DIR/voxtype-tray.png
Terminal=false
Categories=Utility;AudioVideo;
Keywords=voxtype;voice;dictation;tray;
StartupNotify=false
StartupWMClass=voxtype-tray
EOF

echo ""
echo "==> Done. Installed: $BIN_DIR/voxtype-tray"
echo ""
echo "    Needs an SNI-capable bar: Waybar 'tray' module, Quickshell/DMS,"
echo "    KDE, nwg-panel, etc."
echo ""
echo "    Autostart (Hyprland example):"
echo "    exec-once = $BIN_DIR/voxtype-tray"
echo ""
echo "    Or just launch \"VoxType Tray\" from your app launcher."
