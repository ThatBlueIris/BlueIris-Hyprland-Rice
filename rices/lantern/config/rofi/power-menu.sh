#!/usr/bin/env bash
# Power menu for the waybar power button; Esc cancels
pkill -x rofi && exit 0

choice=$(printf '%s\n' 'Lock' 'Sleep' 'Log out' 'Restart' 'Shut down' |
    rofi -dmenu -i -no-custom -p 'Power' \
        -hover-select -me-select-entry '' -me-accept-entry MousePrimary \
        -theme-str 'window { height: 0px; width: 200px; location: southwest; anchor: southwest; border: 2px 2px 2px 0; }
                    mainbox { children: [ listview ]; } listview { lines: 5; } element { children: [ element-text ]; } element-text { padding: 9px 16px; }')

case $choice in
    'Lock')      pidof hyprlock || hyprlock ;;
    'Sleep')     pidof hyprlock || { hyprlock & sleep 1; }
                 pidof hyprlock && systemctl suspend ;;
    'Log out')   hyprshutdown ;;
    'Restart')   systemctl reboot ;;
    'Shut down') systemctl poweroff ;;
esac
