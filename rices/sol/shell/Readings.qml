import QtQuick
import Quickshell.Services.UPower

// The readings every layout uses, picked by name
Row {
    id: root
    property var show: []
    spacing: Theme.cw

    component Entry: Reading { required property string key; visible: root.show.includes(key) }

    Entry { key: "cpu"; label: "CPU"; value: Math.round(Sys.cpu * 100); warn: Sys.cpu > 0.9; onClicked: Ui.terminal(["btop"]) }
    Entry { key: "mem"; label: "MEM"; value: Math.round(Sys.mem * 100); warn: Sys.mem > 0.9; onClicked: Ui.terminal(["btop"]) }
    Entry {
        key: "vol"; label: "VOL"; value: Sys.volumeText
        onClicked: Ui.terminal(["wiremix"])
        onRightClicked: Sys.toggleMute()
        onScrolled: up => Sys.nudgeVolume(up ? 0.05 : -0.05)
    }
    Entry {
        key: "mic"; label: "MIC"; value: Sys.micMuted ? "off" : "on"
        onClicked: Ui.terminal(["wiremix"])
        onRightClicked: Sys.toggleMic()
    }
    Entry {
        key: "bri"; label: "BRI"; value: Math.round(Sys.brightness * 100); visible: root.show.includes(key) && Sys.brightness >= 0
        onScrolled: up => Sys.nudgeBrightness(up)
    }
    Entry { key: "net"; label: "NET"; value: Sys.netText; onClicked: Ui.toggle("links") }
    Entry { key: "bt"; label: "BT"; value: Sys.btText; onClicked: Ui.toggle("links") }
    Entry {
        key: "bat"; label: Sys.charging ? "CHG" : "BAT"; value: Math.round(Sys.charge * 100)
        warn: Sys.batteryLow; visible: root.show.includes(key) && Sys.hasBattery
    }
    Entry { key: "power"; label: ""; value: "POWER"; onClicked: Ui.toggle("power") }
}
