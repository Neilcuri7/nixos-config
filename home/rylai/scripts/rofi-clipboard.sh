#!/usr/bin/env bash
set -euo pipefail

export CLIPHIST_DB_PATH="${CLIPHIST_DB_PATH:-${XDG_RUNTIME_DIR:-/run/user/$UID}/cliphist.db}"
ROFI_CONFIG="$HOME/.config/rofi/config.rasi"
CLEAR_OPTION="[Eliminar Todo el Historial]"

SELECTED=$( (printf '%s\n' "$CLEAR_OPTION"; cliphist list) | rofi -dmenu -p "󰅍 Portapapeles" -theme "$ROFI_CONFIG" || true )

if [ -z "$SELECTED" ]; then
    exit 0
fi

if [ "$SELECTED" = "$CLEAR_OPTION" ]; then
    cliphist wipe
    notify-send "Portapapeles" "Se ha borrado todo el historial del portapapeles"
else
    printf '%s\n' "$SELECTED" | cliphist decode | wl-copy
fi
