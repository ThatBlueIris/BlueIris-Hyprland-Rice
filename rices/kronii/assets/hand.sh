#!/usr/bin/env bash
# hand.sh h|m|s: the glyph of the Kronii Hands font for that hand right now
printf -v now '%(%-H %-M %-S)T'
read -r h m s <<< "$now"
case $1 in
    h) n=$((0x100100 + h % 12 * 5 + m / 12)) ;;
    m) n=$((0x100000 + m)) ;;
    s) n=$((0x100200 + s)) ;;
esac
printf -v n '%x' "$n"
printf "\\U$n\n"
