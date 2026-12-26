import QtQuick

Panel {
    id: root
    title: "POWER"
    origin: "end"
    edge: "right"
    readonly property var choices: [
        { name: "Lock", cmd: "pidof hyprlock || hyprlock" },
        { name: "Sleep", cmd: "pidof hyprlock || { hyprlock & sleep 1; }; pidof hyprlock && systemctl suspend" },
        { name: "Log out", cmd: "hyprshutdown", sure: true },
        { name: "Restart", cmd: "systemctl reboot", sure: true },
        { name: "Shut down", cmd: "systemctl poweroff", sure: true }
    ]
    property int at: 0
    property int asked: -1             // the sheet can open under the pointer, so ending the session takes a second press
    onAtChanged: asked = -1
    function choose(i) {
        if (choices[i].sure && asked !== i) { at = i; asked = i; return; }
        Ui.close(); 
        Ui.run(["sh", "-c", choices[i].cmd]);
    }

    Column {
        width: 32 * Theme.cw
        focus: true
        Keys.onDownPressed: root.at = (root.at + 1) % root.choices.length
        Keys.onUpPressed: root.at = (root.at + root.choices.length - 1) % root.choices.length
        Keys.onTabPressed: root.at = (root.at + 1) % root.choices.length
        Keys.onBacktabPressed: root.at = (root.at + root.choices.length - 1) % root.choices.length
        Keys.onReturnPressed: root.choose(root.at)
        Keys.onEnterPressed: root.choose(root.at)
        Gauge {
            label: "VOL"; value: Sys.volumeText; amount: Sys.muted ? 0 : Sys.volume
            onPicked: a => Sys.setVolume(a); onScrolled: up => Sys.nudgeVolume(up ? 0.05 : -0.05); onRightClicked: Sys.toggleMute()
        }
        Gauge {
            label: "BRI"; visible: Sys.brightness >= 0; value: Math.round(Sys.brightness * 100); amount: Sys.brightness
            onPicked: a => Sys.setBrightness(a); onScrolled: up => Sys.nudgeBrightness(up)
        }
        Gauge { label: Sys.charging ? "CHG" : "BAT"; visible: Sys.hasBattery; value: Math.round(Sys.charge * 100); amount: Sys.charge; warn: Sys.batteryLow; settable: false }
        Label { text: "-".repeat(32); color: Theme.faint }
        Repeater {
            model: root.choices
            Item {
                id: row
                required property var modelData
                required property int index
                readonly property bool current: root.at === index
                width: 32 * Theme.cw; height: 2 * Theme.ch
                Label { y: 8; text: (row.current ? "> " : "  ") + row.modelData.name + (root.asked === row.index ? "?  again to confirm" : ""); color: row.current ? Theme.amber : Theme.text }
                MouseArea {
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.at = row.index
                    onClicked: root.choose(row.index)
                }
            }
        }
    }
}
