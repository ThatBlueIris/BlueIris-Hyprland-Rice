pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

Singleton {
    id: root

    // time
    readonly property date now: clock.date
    readonly property string time: Qt.formatDateTime(now, "HH:mm")
    readonly property string date: Qt.formatDateTime(now, "ddd d MMM")
    readonly property real dayHours: now.getHours() + now.getMinutes() / 60
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // The lock screen lights the body today is named after. hyprlock reads this link when it starts.
    readonly property int weekday: now.getDay()
    function linkDay() {
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$HOME/.cache/rice" && ln -sfn "$1" "$HOME/.cache/rice/sol-day.png"', "sh",
            Theme.rice + "/assets/lit/day-" + weekday + ".png"]);
    }
    onWeekdayChanged: linkDay()
    Component.onCompleted: linkDay()

    // sound
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool hasSink: !!sink?.audio
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? true
    readonly property string volumeText: !hasSink ? "none" : muted ? "off" : Math.round(volume * 100).toString()
    function nudgeVolume(d) { if (hasSink) sink.audio.volume = Math.max(0, Math.min(1, volume + d)); }
    function setVolume(v) { if (hasSink) sink.audio.volume = Math.max(0, Math.min(1, v)); }
    function toggleMute() { if (hasSink) sink.audio.muted = !muted; }
    function toggleMic() { if (source?.audio) source.audio.muted = !micMuted; }
    PwObjectTracker { objects: [root.sink, root.source].filter(n => n) }
    onVolumeChanged: if (Ui.ready) Ui.message("VOL", volumeText)
    onMutedChanged: if (Ui.ready) Ui.message("VOL", volumeText)
    onMicMutedChanged: if (Ui.ready) Ui.message("MIC", micMuted ? "off" : "on")

    // brightness, on the same curve as the brightness keys
    property string backlight: ""
    property real brightness: -1
    function nudgeBrightness(up) { Quickshell.execDetached(["brightnessctl", "-q", "-e4", "-n2", "set", up ? "5%+" : "5%-"]); }
    function setBrightness(v) { Quickshell.execDetached(["brightnessctl", "-q", "-e4", "-n2", "set", Math.max(1, Math.round(v * 100)) + "%"]); }
    Process {
        id: readBrightness
        running: true
        command: ["brightnessctl", "-c", "backlight", "-e4", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",");
                if (f.length < 5) return;
                const before = root.brightness;
                root.backlight = f[0];
                root.brightness = parseInt(f[3]) / 100;
                if (Ui.ready && before >= 0 && before !== root.brightness) Ui.message("BRI", Math.round(root.brightness * 100).toString());
            }
        }
    }
    FileView {
        path: root.backlight ? "/sys/class/backlight/" + root.backlight + "/brightness" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: readBrightness.running = true
    }

    // battery
    readonly property UPowerDevice battery: UPower.displayDevice
    readonly property bool hasBattery: battery?.isLaptopBattery ?? false
    readonly property real charge: battery?.percentage ?? 0
    readonly property bool charging: !UPower.onBattery
    readonly property bool batteryLow: hasBattery && !charging && charge <= 0.15
    onBatteryLowChanged: if (batteryLow) Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "Battery",
        "Battery at " + Math.round(charge * 100) + "%", "Plug in the charger."])

    // links
    readonly property var link: Networking.devices.values.find(d => d.connected) ?? null
    readonly property var network: link?.networks?.values.find(n => n.connected) ?? null
    readonly property bool wired: link?.type === DeviceType.Wired
    readonly property string netText: !link ? "off" : wired ? "wired" : network ? Math.round(network.signalStrength * 100).toString() : "on"
    readonly property string netName: !link ? "Not connected" : wired ? "Wired" : network?.name ?? "Wi-Fi"
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int btCount: Bluetooth.devices.values.filter(d => d.connected).length
    readonly property string btText: !adapter?.enabled ? "off" : btCount ? btCount.toString() : "on"

    // music: browsers are left out, as in the other rices
    readonly property MprisPlayer player: Mpris.players.values.filter(p => !/firefox|chromium|brave/i.test(p.dbusName)
        && p.playbackState !== MprisPlaybackState.Stopped).sort((a, b) => b.isPlaying - a.isPlaying)[0] ?? null
    // The media sheet and the flares take any player, browsers last
    readonly property var medias: Mpris.players.values.filter(p => !/playerctld/.test(p.dbusName) && p.playbackState !== MprisPlaybackState.Stopped)
        .sort((a, b) => (b.isPlaying - a.isPlaying) || (/firefox|chromium|brave/i.test(a.dbusName) - /firefox|chromium|brave/i.test(b.dbusName)))
    property var chosen: null
    readonly property MprisPlayer media: medias.includes(chosen) ? chosen : medias[0] ?? null
    function nextMedia() { if (medias.length > 1) chosen = medias[(medias.indexOf(media) + 1) % medias.length]; }
    readonly property string track: player ? [player.trackArtist, player.trackTitle].filter(s => s).join(" - ") : ""

    // processor and memory
    property real cpu: 0
    property real mem: 0
    property var lastCpu: null
    Timer {
        running: true; repeat: true; interval: 5000; triggeredOnStart: true
        onTriggered: { stat.reload(); meminfo.reload(); }
    }
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const idle = v[3] + v[4], total = v.reduce((a, b) => a + b, 0), last = root.lastCpu;
            if (last && total > last.total) root.cpu = 1 - (idle - last.idle) / (total - last.total);
            root.lastCpu = { idle, total };
        }
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const kb = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0), total = kb("MemTotal");
            if (total) root.mem = 1 - kb("MemAvailable") / total;
        }
    }
}
