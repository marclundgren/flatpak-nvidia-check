#!/usr/bin/env bash
# Remove everything install.sh put in place.
set -euo pipefail

BINDIR="${BINDIR:-$HOME/.local/bin}"
APPDIR="${APPDIR:-$HOME/.local/share/applications}"
ICONDIR="${ICONDIR:-$HOME/.local/share/icons/hicolor/scalable/apps}"

rm -fv "$BINDIR/nvcheck-gui" \
       "$APPDIR/dev.marc.NvCheck.desktop" \
       "$ICONDIR/dev.marc.NvCheck.svg"

if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPDIR" 2>/dev/null || true
fi

echo "Removed. If it was pinned to your dock, unpin it there as well."
