#!/usr/bin/env bash
# Cuts the amber planets out of the wallpaper: lit/<name>.png for the shell and lit/day-<0-6>.png for
# the lock screen. Run it again only if the wallpaper changes. Coordinates are wallpaper pixels (2560x1440).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
wall=${1:-$HOME/Pictures/Wallpapers/ascii.png}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export MAGICK_THREAD_LIMIT=2

# Same drawing, but light goes to amber instead of white
magick "$wall" -colorspace Gray -level 9.4%,80% +level-colors '#181818,#f2b04b' "$work/amber.png"

# name | shape around the body | label centre x (empty: no label) | crop
bodies='sol|rectangle 0,235 205,1085|60|215x870+0+225
moon|circle 738,566 738,540||60x60+708+536
mercury|circle 290,658 290,606|290|160x370+210+598
venus|circle 455,658 455,586|455|160x390+375+578
terra|circle 650,658 650,580|650|170x400+565+572
mars|circle 845,658 845,596|845|150x380+770+588
jupiter|circle 1226,658 1226,476|1226|380x500+1036+470
saturn|rectangle 1446,514 1990,800|1715|560x460+1435+512
ouranos|ellipse 2134,658 100,140 0,360|2134|210x450+2029+512
neptune|circle 2385,658 2385,562|2385|210x410+2280+554'

while IFS='|' read -r name shape label crop; do
    IFS='x+' read -r w h x y <<< "$crop"
    draw=(-draw "translate -$x,-$y $shape")
    [[ -n $label ]] && draw+=(-draw "translate -$x,-$y rectangle $((label-60)),888 $((label+60)),954")
    magick "$work/amber.png" -crop "$crop" +repage \
        \( -size "${w}x$h" xc:black -fill white "${draw[@]}" \) \
        -alpha off -compose CopyOpacity -composite -strip "lit/$name.png"
done <<< "$bodies"

# Weekdays are named after these bodies, Sunday first
i=0
for name in sol moon mars mercury jupiter venus saturn; do
    crop=$(sed -n "s/^$name|.*|//p" <<< "$bodies")
    magick "$wall" "lit/$name.png" -geometry "+${crop#*+}" -compose over -composite -strip -define png:compression-level=6 "lit/day-$i.png"
    i=$((i+1))
done
