#!/usr/bin/env bash
# Power menu for the waybar power button; Esc cancels
pkill -x rofi && exit 0

choice=$(printf '%s\n' 'Lock' 'Sleep' 'Log out' 'Restart' 'Shut down' |
    rofi -dmenu -i -no-custom -p 'Power' \
        -hover-select -me-select-entry '' -me-accept-entry MousePrimary \
        -theme-str 'window { width: 210px; location: northeast; anchor: northeast; border: 0 0 1px 1px; border-radius: 0 0 0 12px; }
                    mainbox { padding: 8px; children: [ listview ]; } listview { lines: 5; }
                    element { children: [ element-text ]; } element selected { background-image: none; } element-text { padding: 10px 14px; }')

case $choice in
    'Lock')      pidof hyprlock || hyprlock ;;
    'Sleep')     pidof hyprlock || { hyprlock & sleep 1; }
                 pidof hyprlock && systemctl suspend ;;
    'Log out')   hyprshutdown ;;
    'Restart')   systemctl reboot ;;
    'Shut down') systemctl poweroff ;;
esac
