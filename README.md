<div align="center">

<img src="screenshots/picker.webp" width="100%" alt="The rice picker, showing Kronii, Lantern and Sol as three slanted panels">

# BlueIris Hyprland Rice

Three full desktops for Hyprland, each one designed around a single wallpaper.<br>
Press <kbd>Super</kbd> + <kbd>T</kbd> and the whole desktop changes: bar, launcher, terminal, lock screen, everything.

[Sol](#sol) &nbsp;·&nbsp; [Kronii](#kronii) &nbsp;·&nbsp; [Lantern](#lantern) &nbsp;·&nbsp; [Keys](#keys) &nbsp;·&nbsp; [Install](#install) &nbsp;·&nbsp; [Credits](#credits)

</div>

<br>

## Sol

<img src="screenshots/palette-sol.svg" alt="Sol palette: near-black, greys and amber">

The solar system, typed out in characters. The planets **are** the workspaces: 1 to 8 run from Mercury to Neptune, and the one you are on lights up in the wallpaper.

<div align="center">
<img src="screenshots/sol-flares.gif" width="62%" alt="The sun throwing ASCII flares in time with the music, next to the media sheet">
<br>
<sub>Play something and the sun turns amber and flares to the sound. Bass at the equator, treble at the poles, measured by CAVA.</sub>
</div>

<br>

Nothing sits on the screen until you want it. Rest the pointer on the middle of an edge and a sheet slides out:

| Edge | What opens | Key |
|:--|:--|:--|
| Left | Music, with the album art drawn in characters | <kbd>Super</kbd> + <kbd>U</kbd> |
| Top | Wi-Fi and Bluetooth | <kbd>Super</kbd> + <kbd>W</kbd> |
| Right | Power, volume, brightness, battery | <kbd>Super</kbd> + <kbd>Esc</kbd> |
| Bottom | The map: every workspace and its windows | <kbd>Super</kbd> + <kbd>Tab</kbd> |

<table>
<tr>
<td width="50%"><img src="screenshots/sol-map.webp" alt="Workspace map with a large ASCII clock"><br><sub><b>Map</b></sub></td>
<td width="50%"><img src="screenshots/sol-tiled.webp" alt="Three terminals with typed window frames"><br><sub><b>Windows</b>, framed in typed characters</sub></td>
</tr>
<tr>
<td><img src="screenshots/sol-launcher.webp" alt="Launcher with the Firefox logo drawn in characters"><br><sub><b>Launcher</b>, logos drawn in characters</sub></td>
<td><img src="screenshots/sol-lock.webp" alt="Lock screen with Saturn lit"><br><sub><b>Lock screen</b>, lit by weekday (this was a Saturday)</sub></td>
</tr>
</table>

<details>
<summary>More of Sol: power sheet and the two layouts with a bar</summary>
<br>

<kbd>Super</kbd> + <kbd>O</kbd> cycles through the layouts.

<img src="screenshots/sol-orbit.webp" alt="Orbit layout with a bar along the bottom">
<sub><b>Orbit</b>: each workspace sits right below its planet.</sub>

<img src="screenshots/sol-chart.webp" alt="Chart layout with readings on all four edges">
<sub><b>Chart</b>: the top edge is the day from 0h to 24h.</sub>

<img src="screenshots/sol-power.webp" alt="Power sheet on the right edge">
<sub><b>Power</b>: logging out, restarting and shutting down ask for a second press.</sub>

</details>

<sub>Built with Quickshell. Design notes: <a href="rices/sol/DESIGN.md">rices/sol/DESIGN.md</a></sub>

<br>

## Kronii

<img src="screenshots/palette-kronii.svg" alt="Kronii palette: midnight, blue, cyan, gold and ivory">

The warden of time. Gold is metal and stays still, blue is light and marks what is active.

<img src="screenshots/kronii-lock.webp" alt="Kronii lock screen with a working analogue clock">

<sub>The clock on the lock screen is real. The painted hands were removed from the wallpaper and replaced with a small custom font that tells the time.</sub>

<table>
<tr>
<td width="50%"><img src="screenshots/kronii-tiled.webp" alt="Three terminals under a bar with Roman numerals"><br><sub><b>Windows</b>, workspaces in Roman numerals</sub></td>
<td width="50%"><img src="screenshots/kronii-launcher.webp" alt="Launcher hanging from the clock"><br><sub><b>Launcher</b>, dropping out of the clock</sub></td>
</tr>
</table>

The 60 marks around the time are the minutes: gold has passed, blue is now, grey is still to come.

<sub>Built with Waybar, Rofi and Dunst. Design notes: <a href="rices/kronii/DESIGN.md">rices/kronii/DESIGN.md</a></sub>

<br>

## Lantern

<img src="screenshots/palette-lantern.svg" alt="Lantern palette: charcoal, dusk blue, orange, gold and cream">

A pixel-art shop alley at night. Everything hangs off the left edge like a vertical shop sign, and the current workspace glows like a paper lantern.

<img src="screenshots/lantern-launcher.webp" alt="Lantern desktop with the launcher open at the top left">

<table>
<tr>
<td width="50%"><img src="screenshots/lantern-tiled.webp" alt="Three terminals beside a vertical bar with kanji numerals"><br><sub><b>Windows</b>, square corners and hard shadows</sub></td>
<td width="50%"><img src="screenshots/lantern-lock.webp" alt="Lock screen with a pixel clock"><br><sub><b>Lock screen</b></sub></td>
</tr>
</table>

<sub>Built with Waybar, Rofi and Dunst. Design notes: <a href="rices/lantern/DESIGN.md">rices/lantern/DESIGN.md</a></sub>

<br>

## Keys

<table>
<tr><th align="left">Everywhere</th><th align="left">Only in Sol</th></tr>
<tr><td valign="top">

| Keys | |
|:--|:--|
| <kbd>Super</kbd> <kbd>T</kbd> | Pick a rice |
| <kbd>Super</kbd> <kbd>R</kbd> | Launcher |
| <kbd>Super</kbd> <kbd>Enter</kbd> | Terminal |
| <kbd>Super</kbd> <kbd>E</kbd> | Files |
| <kbd>Super</kbd> <kbd>Q</kbd> | Close window |
| <kbd>Super</kbd> <kbd>F</kbd> | Fullscreen |
| <kbd>Super</kbd> <kbd>V</kbd> | Float or tile |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>arrows</kbd> | Resize |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>S</kbd> | Screenshot an area |
| <kbd>Super</kbd> <kbd>L</kbd> | Lock |

</td><td valign="top">

| Keys | |
|:--|:--|
| <kbd>Super</kbd> <kbd>Tab</kbd> | Map |
| <kbd>Super</kbd> <kbd>U</kbd> | Music |
| <kbd>Super</kbd> <kbd>W</kbd> | Wi-Fi and Bluetooth |
| <kbd>Super</kbd> <kbd>Esc</kbd> | Power |
| <kbd>Super</kbd> <kbd>C</kbd> | Calendar |
| <kbd>Super</kbd> <kbd>N</kbd> | Dismiss notifications |
| <kbd>Super</kbd> <kbd>O</kbd> | Next layout |
| <kbd>Super</kbd> <kbd>A</kbd> | Redraw the **whole screen** in ASCII |

</td></tr>
</table>

In the picker, left and right choose the rice, up and down choose its transition.

<br>

## Install

Made on Arch with Hyprland 0.57, which uses the Lua config. Older versions that read `hyprland.conf` will not work.

> [!WARNING]
> Step 2 replaces your `hyprland.lua`, `hypridle.conf` and `config.fish`. Back up `~/.config` first.
> Other configs, such as kitty or Waybar, are moved to `~/.config/rices/.backup` the first time you switch.

**1. Packages**

```sh
sudo pacman -S --needed base-devel hyprland hyprpaper hyprlock hypridle hyprshot \
  quickshell cava waybar rofi dunst swayosd kitty fish starship fastfetch eza bat fzf zoxide \
  btop yazi dolphin qt6ct kconfig jq imagemagick grim brightnessctl playerctl wireplumber \
  network-manager-applet wayland-protocols pango \
  adwaita-fonts noto-fonts noto-fonts-cjk ttf-jetbrains-mono-nerd
```

**2. Files**

```sh
git clone https://github.com/ThatBlueIris/BlueIris-Hyprland-Rice.git
cd BlueIris-Hyprland-Rice

mkdir -p ~/.config/{hypr,fish,qt6ct/colors} ~/.local/bin ~/.local/share/{fonts,color-schemes} ~/Pictures/{Wallpapers,Screenshots}
cp -r rices ~/.config/
cp hypr/* ~/.config/hypr/
cp fish/config.fish ~/.config/fish/
cp wallpapers/* ~/Pictures/Wallpapers/
cp fonts/* ~/.local/share/fonts/ && fc-cache
cp colors/kde/* ~/.local/share/color-schemes/
cp colors/qt6ct/* ~/.config/qt6ct/colors/
sed -i "s#__HOME__#$HOME#" ~/.config/rices/*/config/qt6ct/qt6ct.conf
install -m755 bin/rice ~/.local/bin/
make -C ~/.config/rices/switcher install
```

**3. Pick one**, from inside Hyprland

```sh
~/.local/bin/rice sol      # or kronii, or lantern
```

<details>
<summary>Good to know</summary>
<br>

- **Screens:** `hyprland.lua` and `cycle-display.sh` expect a laptop screen called `eDP-1` and an external one called `HDMI-A-1`. `hyprctl monitors` shows yours.
- **zsh:** add `[[ -r ~/.config/rice.zsh ]] && source ~/.config/rice.zsh` to `~/.zshrc` to get each rice's colours there too.
- **Login screen (optional):** needs SDDM set up with an `/etc/sddm.conf.d/theme.conf` that has a `Current=` line. Then run `sudo ~/.config/rices/sddm/install.sh`. The scene follows the rice.
- **Your own rice:** copy a folder in `~/.config/rices`, change its files, and it shows up in the picker. `rice check` lists anything you forgot, `rice shot` saves its preview.

</details>

<details>
<summary>What is in this repo</summary>
<br>

| Folder | |
|:--|:--|
| `rices/sol`, `kronii`, `lantern` | The three rices. `config/` is linked into `~/.config`, `DESIGN.md` explains the choices |
| `rices/switcher` | The <kbd>Super</kbd> + <kbd>T</kbd> picker, written in C with GLSL transitions |
| `rices/sddm` | Login screen |
| `bin/rice` | The script that switches everything |
| `hypr`, `fish` | Main Hyprland and fish configs |
| `wallpapers`, `fonts`, `colors` | What the rices need outside their folders |
| `BlueIris-Aesthetic.rasi` | An older Rofi theme |

</details>

<br>

## Credits

- **Wallpapers:** none of them are mine, and I do not know who made them. Kronii is fan art of Ouro Kronii from hololive English. If one is yours, open an issue and I will credit you or take it down.
- **Login screen:** scenes from [Qylock](https://github.com/Darkkal44/qylock) by Darkkal44, combined into one theme. GPL-3.0, [licence included](rices/sddm/pixel-city/LICENSE).
- **Fonts:** [Departure Mono](https://departuremono.com) by Helena Zhang (Nerd Fonts build), [DotGothic16](https://fonts.google.com/specimen/DotGothic16) by Fontworks and [Pixelify Sans](https://fonts.google.com/specimen/Pixelify+Sans) by Stefie Justprince, all under the SIL Open Font License.
- **Built on** [Hyprland](https://hypr.land), [Quickshell](https://quickshell.org), [CAVA](https://github.com/karlstav/cava), [Waybar](https://github.com/Alexays/Waybar) and [Rofi](https://github.com/davatorium/rofi).
