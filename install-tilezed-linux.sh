#!/usr/bin/env bash
set -euo pipefail

# Simple per-user installer for TileZed on Linux.
# Installs desktop entry and MIME type to open .tbx with TileZed.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Allow passing an explicit TileZed directory as first arg
USER_APP_DIR="${1:-}"

if [[ -n "$USER_APP_DIR" && -x "$USER_APP_DIR/TileZed.sh" ]]; then
  APP_DIR="$USER_APP_DIR"
elif [[ -x "$SCRIPT_DIR/TileZed.sh" ]]; then
  # Running from inside the packaged TileZed directory
  APP_DIR="$SCRIPT_DIR"
else
  # Running from repo root; use build/package
  APP_DIR="$SCRIPT_DIR/build/package/TileZed"
fi

LAUNCHER="$APP_DIR/TileZed.sh"
DESKTOP_NAME="tilezed.desktop"
DESKTOP_DIR="$HOME/.local/share/applications"
MIME_PACKAGES_DIR="$HOME/.local/share/mime/packages"
MIME_DB_DIR="$HOME/.local/share/mime"
MIME_TYPE="application/x-tilezed-tbx"
ICON_PATH="$APP_DIR/icons/tilezed.png"

echo "Installing TileZed desktop + MIME integration (user-level)"

# Validate launcher
if [[ ! -x "$LAUNCHER" ]]; then
  echo "ERROR: Launcher not found or not executable: $LAUNCHER"
  echo "Hint: Run packaging first or pass the TileZed folder as an argument:"
  echo "       ./install-tilezed-linux.sh /path/to/TileZed"
  exit 1
fi

mkdir -p "$DESKTOP_DIR" "$MIME_PACKAGES_DIR"

# Write desktop entry with absolute Exec and TryExec
DESKTOP_TARGET="$DESKTOP_DIR/$DESKTOP_NAME"
cat > "$DESKTOP_TARGET" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=TileZed
Comment=Tile map editor for Project Zomboid
Exec=$LAUNCHER %F
TryExec=$LAUNCHER
Icon=$ICON_PATH
MimeType=$MIME_TYPE;
Categories=Development;Utility;
Terminal=false
StartupNotify=true
EOF

echo "Installed desktop entry: $DESKTOP_TARGET"

# Install MIME package (prefer bundled file if present)
MIME_SRC_XML="$APP_DIR/mime/packages/tilezed-tbx.xml"
MIME_TARGET_XML="$MIME_PACKAGES_DIR/tilezed-tbx.xml"

if [[ -f "$MIME_SRC_XML" ]]; then
  cp "$MIME_SRC_XML" "$MIME_TARGET_XML"
else
  cat > "$MIME_TARGET_XML" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="$MIME_TYPE">
    <comment>TileZed building file</comment>
    <glob pattern="*.tbx"/>
  </mime-type>
  </mime-info>
EOF
fi

echo "Installed MIME definition: $MIME_TARGET_XML"

# Update databases (best effort)
if command -v update-mime-database >/dev/null 2>&1; then
  update-mime-database "$MIME_DB_DIR" || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$DESKTOP_DIR" || true
fi

# Set default handler for TBX
if command -v xdg-mime >/dev/null 2>&1; then
  xdg-mime default "$DESKTOP_NAME" "$MIME_TYPE" || true
fi

echo "Done. .tbx files should now open in TileZed."
echo "Test: xdg-open /path/to/file.tbx"
echo "You can also launch with: $LAUNCHER"
