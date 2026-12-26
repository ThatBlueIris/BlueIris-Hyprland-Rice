pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string home: Quickshell.env("HOME")
    readonly property string rice: home + "/.config/rices/sol"
    readonly property string wallpaper: home + "/Pictures/Wallpapers/ascii.png"
    readonly property size wallpaperSize: Qt.size(2560, 1440)

    // Greys sampled from the wallpaper. Amber is the light of Sol: only what is active right now.
    readonly property color ground: "#181818"
    readonly property color raise: "#222222"
    readonly property color faint: "#3a3a3a"
    readonly property color line: "#5a5a5a"
    readonly property color muted: "#939393"
    readonly property color text: "#d6d6d6"
    readonly property color amber: "#f2b04b"
    readonly property color alert: "#f0705c"

    readonly property string font: "Adwaita Mono"
    // Everything sits on one character grid, 8 by 16 pixels, as in a terminal
    readonly property int cw: 8
    readonly property int ch: 16
    readonly property int size: 13
    readonly property real track: cw - metrics.advanceWidth("0")
    FontMetrics { id: metrics; font.family: "Adwaita Mono"; font.pixelSize: 13 }
    readonly property int quick: 160
    readonly property int slow: 380
    // Light to dense. The wallpaper shades its planets the same way.
    readonly property string ramp: " .:-=+*#%@"

    readonly property var numerals: ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
    // x: where the wallpaper prints the planet's label. disc: size on the orbit line. crop: lit/<key>.png
    readonly property var planets: [
        { key: "mercury", name: "MERCURY", x: 290,  empty: "o", full: "@",  crop: [210, 598, 160, 370] },
        { key: "venus",   name: "VENUS",   x: 455,  empty: "O", full: "@", crop: [375, 578, 160, 390] },
        { key: "terra",   name: "TERRA",   x: 650,  empty: "O", full: "@", crop: [565, 572, 170, 400] },
        { key: "mars",    name: "MARS",    x: 845,  empty: "o", full: "@",  crop: [770, 588, 150, 380] },
        { key: "jupiter", name: "JUPITER", x: 1226, empty: "(   )", full: "(@@@)", crop: [1036, 470, 380, 500] },
        { key: "saturn",  name: "SATURN",  x: 1715, empty: "=( )=", full: "=(@)=", crop: [1435, 512, 560, 460] },
        { key: "ouranos", name: "OURANOS", x: 2134, empty: "( )", full: "(@)", crop: [2029, 512, 210, 450] },
        { key: "neptune", name: "NEPTUNE", x: 2385, empty: "( )", full: "(@)", crop: [2280, 554, 210, 410] }
    ]
    readonly property var sol: ({ key: "sol", name: "SOL", x: 60, crop: [0, 225, 215, 870] })
    // Workspaces 9 and 10 are past Neptune, so they get dwarf planets
    readonly property var dwarfs: ["PLUTO", "ERIS"]

    function planetName(id) { return id >= 1 && id <= 8 ? planets[id - 1].name : id === 9 || id === 10 ? dwarfs[id - 9] : "SOL " + id; }

    function gauge(value, cells) {
        const n = Math.max(0, Math.min(cells, Math.round(value * cells)));
        return "#".repeat(n) + ".".repeat(cells - n);
    }
    // Titles come with curly quotes, long dashes and emoji. Letters of any language stay.
    function plain(s) {
        return s.replace(/[\u2010-\u2015\u2212]/g, "-").replace(/[\u2018\u2019\u201a]/g, "'").replace(/[\u201c\u201d\u201e]/g, '"').replace(/\u2026/g, "...")
            .replace(/[\u2022\u00b7\u25cf]/g, "*").replace(/[\u2190-\u2bff\ue000-\uf8ff\ufe00-\ufe0f\u200b-\u200f]|[\ud83c-\ud83e\udb80-\udbff][\udc00-\udfff]/g, "").replace(/ {2,}/g, " ").trim();
    }
    function cut(s, n) { return s.length > n ? s.slice(0, Math.max(0, n - 2)) + ".." : s; }

    // "+--[ TITLE ]------+"
    function edge(cols, title) {
        const inner = Math.max(0, cols - 2);
        const t = title && inner > 9 ? "--[ " + cut(title, inner - 8) + " ]" : "";
        return "+" + t + "-".repeat(Math.max(0, inner - t.length)) + "+";
    }

    // Big digits, 7 rows high. Each dot is two characters wide, and the light falls from the left, where Sol is.
    readonly property var digits: ({
        "0": ["01110","10001","10011","10101","11001","10001","01110"], "1": ["00100","01100","00100","00100","00100","00100","01110"],
        "2": ["01110","10001","00001","00110","01000","10000","11111"], "3": ["11110","00001","00001","01110","00001","00001","11110"],
        "4": ["00010","00110","01010","10010","11111","00010","00010"], "5": ["11111","10000","11110","00001","00001","10001","01110"],
        "6": ["00110","01000","10000","11110","10001","10001","01110"], "7": ["11111","00001","00010","00100","01000","01000","01000"],
        "8": ["01110","10001","10001","01110","10001","10001","01110"], "9": ["01110","10001","10001","01111","00001","00010","01100"],
        ":": ["0","1","0","0","0","1","0"]
    })
    function big(text) {
        const rows = [];
        for (let r = 0; r < 7; r++) {
            const bits = [...text].map(c => digits[c][r]).join("0");
            let line = "";
            for (let i = 0; i < bits.length * 2; i++)
                line += bits[i >> 1] === "1" ? "@@%%%###**++"[Math.min(11, Math.floor(i / (bits.length * 2) * 12))] : " ";
            rows.push(line);
        }
        return rows.join("\n");
    }
}
