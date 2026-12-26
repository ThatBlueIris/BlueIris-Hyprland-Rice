#!/usr/bin/env bash
set -euo pipefail

MON="HDMI-A-1"
LAPTOP="eDP-1"

field() {
  # $1 = monitor name, $2 = field name with colon, e.g. "mirrorOf:"
  hyprctl monitors all | awk -v m="$1" -v f="$2" '
    $1=="Monitor" && $2==m {ins=1}
    ins && $1==f {print $2; exit}'
}

send() {
  if command -v notify-send >/dev/null 2>&1; then
    notify-send "Display" "$1"
  else
    hyprctl notify 6 3000 "rgb(33ccff)" "$1" 2>/dev/null || true
  fi
}

# hyprctl's monitor rules MERGE fields, so a monitor that was disabled or
# mirrored keeps that state unless the field is set explicitly. Always pass
# disabled=false when turning a screen on, and mirror="" when it must not clone.

# No external display: make sure the laptop screen is on, then stop here.
if ! hyprctl monitors all | grep -q "^Monitor $MON"; then
  if [ "$(field "$LAPTOP" 'disabled:')" = "true" ]; then
    hyprctl eval 'hl.monitor({output="eDP-1", disabled=false, mode="highres", position="0x0", scale=1});'
  fi
  send "No external display detected on $MON"
  exit 0
fi

hdmi_disabled="$(field "$MON" 'disabled:')"
laptop_disabled="$(field "$LAPTOP" 'disabled:')"
# NB: hyprctl reports mirrorOf as the monitor ID (or "none"), never the name.
hdmi_mirror="$(field "$MON" 'mirrorOf:')"

# Cycle order: Laptop only -> Extend -> Mirror -> External only -> ...
if [ "$hdmi_disabled" = "true" ]; then
  # Laptop only -> Extend: bring the external screen back as a second display.
  hyprctl eval 'hl.monitor({output="eDP-1",  disabled=false, mode="highres",   position="0x0",  scale=1}); hl.monitor({output="HDMI-A-1", disabled=false, mode="preferred", position="auto", scale=1, mirror=""});'
  send "Extend desktop"
elif [ "$laptop_disabled" = "true" ]; then
  # External only -> Laptop only: turn the external screen off.
  hyprctl eval 'hl.monitor({output="HDMI-A-1", disabled=true}); hl.monitor({output="eDP-1", disabled=false, mode="highres", position="0x0", scale=1});'
  send "Laptop screen only"
elif [ "$hdmi_mirror" != "none" ]; then
  # Mirror -> External only: stop cloning, make the projector the only screen.
  hyprctl eval 'hl.monitor({output="HDMI-A-1", disabled=false, mode="preferred", position="auto", scale=1, mirror=""}); hl.monitor({output="eDP-1", disabled=true});'
  send "External display only"
else
  # Extend -> Mirror: clone the laptop screen onto the projector.
  hyprctl eval 'hl.monitor({output="HDMI-A-1", disabled=false, mode="preferred", position="auto", scale=1, mirror="eDP-1"});'
  send "Mirroring laptop screen"
fi

exit 0
