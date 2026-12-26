# Sol

Source: `ascii.png`, the solar system drawn in characters and labelled like a chart. Energy 2, rhythm 2, motion 2.

- Color: greys sampled from the wallpaper. Amber is the light of Sol, so it only marks what is active now. Red means a problem. The terminal's other colors are muted planet tints, because an all-grey `ls` or diff is hard to read.
- Workspaces: 1 to 8 are Mercury to Neptune. The one you are on lights up in the wallpaper itself. The scratchpad (Super+S) lights Sol. 9 and 10 are past Neptune, so they are the dwarf planets Pluto and Eris.
- Layout orbit: the bar repeats the wallpaper. Each workspace sits exactly below its planet, the time is where Sol is, tray and music are in the asteroid belt, readings fill the gaps between the outer planets. An amber `*` runs along the line to show how far you went.
- Layout chart: star charts measure across in hours, 0h to 24h, so the top edge is the day and its amber mark is now. Workspaces are read off the left edge, levels off the right.
- Layout hidden (the favourite): nothing on screen but the wallpaper. Resting the pointer on an edge opens what belongs there: left is Sol and the music (Super+U), top is Wi-Fi and Bluetooth (Super+W), right is power and levels (Super+Esc), bottom is the map (Super+Tab). Only the middle of an edge reacts, and the sheet closes when the pointer leaves.
- Music: Sol is the only body that makes its own light, so it is the one that plays. `cava` measures the sound, and `shell/corona.frag` types it as flares off Sol's rim: bass at the equator, treble at the poles. Sol itself turns amber while something plays, so the flares and the disc are one light. On the wallpaper, in the media sheet and on the map. cava only runs while something plays and Sol is visible, and it listens to the speakers, never the microphone.
- Log out, Restart and Shut down need a second press, because the sheet can open under the pointer.
- Map (Super+Tab): the wallpaper comes to the front with each workspace's windows listed under its planet.
- Lock screen: weekdays are named after these bodies, so today's is lit. Sunday Sol, Monday the Moon, Tuesday Mars, Wednesday Mercury, Thursday Jupiter, Friday Venus, Saturday Saturn.
- Type: Adwaita Mono, narrow and plain like the lettering in the wallpaper. Capitals only for short labels, because the wallpaper labels its planets that way.
- Words instead of icons in the bar (VOL 62), as on the chart. The launcher draws the selected app's logo in characters, in its own colors. Tray apps are names, because icons that small cannot be drawn in characters.
- `>` marks the selected row and the prompt. `[ ]` marks what the pointer is on, and today in the calendar.
- Volume and brightness fill with `#` and `.`, the way the wallpaper shades a planet.
- Everything is typed: the desktop sits on a grid of 8 by 16 pixel characters, and frames are `+--[ title ]--+`. Window borders are typed into the gaps by `shell/WindowFrames.qml`, so neighbours share a line. Floating windows keep a 1px line, because typed frames lie below windows.
- Big clocks are lit from the left, `@` to `+`, like the planets.
- Super+A redraws the whole screen in characters (`assets/ascii-screen.glsl`). Screenshots do not include it.
- No rounding, shadow, blur or glow. The ground is the wallpaper's own grey, so the bar has no visible box.
- Motion: workspaces slide sideways because the planets stand in a row. Planets fade between grey and amber.
- System font: stays Adwaita Sans in every rice.

The shell is Quickshell, in `shell/`. It reloads when a file there is saved. New components need their own file: one added inside an existing file fails until the shell restarts. `assets/make-lit.sh` cuts the amber planets out of the wallpaper.
From a script: `quickshell ipc -p ~/.config/rices/sol/shell call sol layout chart`
