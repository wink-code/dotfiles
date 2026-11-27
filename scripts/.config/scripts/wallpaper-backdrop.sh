#!/bin/bash
# Niri overview backdrop: a blurred copy of the hyprpaper wallpaper.
#
# hyprpaper keeps drawing the normal desktop wallpaper. This starts a second
# background layer (swaybg, namespace "wallpaper") which niri's layer rule
# places inside the Overview backdrop.
#
# The backdrop is generated once at niri startup. Re-run this script after
# changing the wallpaper in hyprpaper.conf.

set -euo pipefail

HYPRPAPER_CONFIG=${HYPRPAPER_CONFIG:-$HOME/.config/hypr/hyprpaper.conf}
STATE_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/niri
BACKDROP=$STATE_DIR/backdrop.png

wallpaper=$(awk -F= '
    /^[[:space:]]*path[[:space:]]*=/ {
        sub(/^[[:space:]]+/, "", $2)
        sub(/[[:space:]]+$/, "", $2)
        print $2
        exit
    }
' "$HYPRPAPER_CONFIG")

[ -n "$wallpaper" ] && [ -f "$wallpaper" ] || exit 1

# ImageMagick blur: radius x sigma. Bigger sigma = stronger blur.
BLUR=${BACKDROP_BLUR:-0x1}

mkdir -p -- "$STATE_DIR"
magick "$wallpaper" -blur "$BLUR" "$BACKDROP"

# A stale instance from a previous niri session would sit on top.
pkill -x swaybg 2>/dev/null || true
exec swaybg -i "$BACKDROP" -m fill
