#!/usr/bin/env bash
# Install nvcheck-gui into the user's home (no root required).
set -euo pipefail

BINDIR="${BINDIR:-$HOME/.local/bin}"
APPDIR="${APPDIR:-$HOME/.local/share/applications}"
ICONDIR="${ICONDIR:-$HOME/.local/share/icons/hicolor/scalable/apps}"
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

mkdir -p "$BINDIR" "$APPDIR" "$ICONDIR"

install -m 755 "$SRC/nvcheck-gui" "$BINDIR/nvcheck-gui"
install -m 644 "$SRC/dev.marc.NvCheck.svg" "$ICONDIR/dev.marc.NvCheck.svg"

# The .desktop file needs an absolute Exec path: GNOME does not necessarily
# have ~/.local/bin on PATH when it launches an application.
sed "s|@BINDIR@|$BINDIR|g" "$SRC/dev.marc.NvCheck.desktop.in" \
    > "$APPDIR/dev.marc.NvCheck.desktop"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPDIR" 2>/dev/null || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -qtf "$(dirname "$(dirname "$ICONDIR")")" 2>/dev/null || true
fi

echo "Installed:"
echo "  $BINDIR/nvcheck-gui"
echo "  $APPDIR/dev.marc.NvCheck.desktop"
echo "  $ICONDIR/dev.marc.NvCheck.svg"
echo
echo "Launch it from your applications list, or run: $BINDIR/nvcheck-gui"
echo "To pin it to a GNOME dock, right-click the running icon and choose 'Pin to Dash'."
