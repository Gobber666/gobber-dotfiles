#!/usr/bin/env bash
# Freeze the focused monitor, then open the drawing overlay on it.
dir="$(dirname "$(readlink -f "$0")")"
pgrep -f "qs -p $dir" >/dev/null && exit 0
export SNAP_MON="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
export SNAP_IMG="${XDG_RUNTIME_DIR:-/tmp}/snap-raw.png"
export SNAP_DIR="$HOME/Pictures/Screenshots"
mkdir -p "$SNAP_DIR"
grim -o "$SNAP_MON" "$SNAP_IMG" && exec qs -p "$dir"
