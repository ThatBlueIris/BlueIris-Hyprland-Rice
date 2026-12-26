import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Layout "chart": the screen is framed like a star chart. Those measure across in hours, 0h to 24h,
// so the top edge is the day: = has passed, - is to come, V is now. Workspaces and levels are read off the sides.
Scope {
    id: root
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(modelData)
    readonly property int active: monitor?.activeWorkspace?.id ?? 0
    // windows bring their own frame, so the inner lines are only for an empty workspace
    readonly property bool bare: (monitor?.activeWorkspace?.toplevels.values.length ?? 0) === 0
    readonly property int side: 6 * Theme.cw
    readonly property int edge: 2 * Theme.ch + 4

    component Edge: PanelWindow {
        screen: root.modelData
        color: Theme.ground
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "sol-bar"
    }

    Edge {
        id: ruler
        anchors { top: true; left: true; right: true }
        implicitHeight: root.edge
        readonly property int from: root.side - Theme.cw
        readonly property int cols: Math.floor((width - 2 * from) / Theme.cw)
        readonly property int now: Math.round(Sys.dayHours / 24 * (cols - 1))
        function px(col) { return from + col * (width - 2 * from - Theme.cw) / (cols - 1); }

        Repeater {
            model: 23
            Label {
                required property int index
                readonly property int col: Math.round((index + 1) / 24 * (ruler.cols - 1))
                x: Math.round(ruler.px(col)) - (index > 8 ? 8 : 0); y: 2
                text: (index + 1) + "h"; color: Theme.muted
                visible: Math.abs(col - ruler.now) > 5
            }
        }
        Rule {
            x: ruler.from; y: Theme.ch + 4; width: ruler.width - 2 * ruler.from; color: Theme.line
            line: {
                const hours = new Set(Array.from({ length: 25 }, (_, h) => Math.round(h / 24 * (ruler.cols - 1))));
                let s = "";
                for (let c = 0; c < ruler.cols; c++) s += hours.has(c) ? "+" : c < ruler.now ? "=" : "-";
                return s;
            }
        }
        Label {
            x: Math.round(ruler.px(ruler.now)); y: Theme.ch + 4; text: "V"; color: Theme.amber
            Rectangle { z: -1; anchors.fill: parent; color: Theme.ground }
        }
        Label {
            x: Math.max(4, Math.min(ruler.width - width - 4, Math.round(ruler.px(ruler.now)) - 3 * Theme.cw)); y: 2
            text: "[" + Sys.time + "]"; color: Theme.amber
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggle("calendar") }
    }

    Edge {
        id: foot
        anchors { bottom: true; left: true; right: true }
        implicitHeight: root.edge
        Rule { visible: root.bare; x: root.side - Theme.cw; width: foot.width - 2 * x; color: Theme.line }
        Row {
            x: root.side - Theme.cw; y: Theme.ch + 2
            spacing: Theme.cw
            Reading { value: Sys.date; onClicked: Ui.toggle("calendar") }
            Reading {
                visible: Sys.track !== ""; most: 48
                value: Theme.plain(Sys.track); lit: Sys.player?.isPlaying ?? false
                onClicked: Sys.player?.togglePlaying()
                onRightClicked: Sys.player?.next()
            }
        }
        Row {
            anchors { right: parent.right; rightMargin: root.side - Theme.cw }
            y: Theme.ch + 2
            spacing: Theme.cw
            Tray {}
            Readings { show: ["cpu", "mem", "net", "bt", "mic", "power"] }
        }
    }

    Edge {
        id: stops
        anchors { left: true; top: true; bottom: true }
        implicitWidth: root.side
        Wall { visible: root.bare; x: root.side - Theme.cw }
        Repeater {
            model: 10
            Item {
                id: stop
                required property int index
                readonly property var ws: Ui.workspace(index + 1)
                readonly property bool current: root.active === index + 1
                readonly property bool used: (ws?.toplevels.values.length ?? 0) > 0
                readonly property int shown: 8 + (Ui.workspace(9) ? 1 : 0) + (Ui.workspace(10) ? 1 : 0)
                visible: index < 8 || ws !== null
                width: stops.width; height: stops.height / shown
                y: Math.min(index, shown - 1) * height
                Label {
                    y: Math.round((parent.height - Theme.ch) / 2)
                    text: (stop.current ? ">" : area.containsMouse ? "[" : " ") + Theme.numerals[stop.index].padStart(4) + (stop.current || stop.used ? "+" : " ")
                    color: stop.ws?.urgent ? Theme.alert : stop.current ? Theme.amber : stop.used || area.containsMouse ? Theme.text : Theme.muted
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.goTo(stop.index + 1) }
            }
        }
    }

    Edge {
        id: levels
        anchors { right: true; top: true; bottom: true }
        implicitWidth: root.side
        Wall { visible: root.bare }

        component Level: Item {
            id: level
            property string label
            property string value
            property real amount: 0
            property bool warn: false
            readonly property int rows: Math.max(3, Math.floor(height / Theme.ch) - 4)
            readonly property int full: Math.round(rows * Math.max(0, Math.min(1, amount)))
            signal clicked()
            signal rightClicked()
            signal scrolled(bool up)
            width: levels.width; height: levels.height / 3
            Label { x: 2 * Theme.cw; y: Theme.ch; text: Array(level.rows - level.full).fill("..").join("\n"); color: Theme.line }
            Label { x: 2 * Theme.cw; y: Theme.ch * (1 + level.rows - level.full); visible: level.full > 0; text: Array(level.full).fill("##").join("\n"); color: level.warn ? Theme.alert : Theme.text }
            Label { x: 2 * Theme.cw; y: Theme.ch * (1 + level.rows); text: level.value; color: level.warn ? Theme.alert : Theme.text }
            Label { x: 2 * Theme.cw; y: Theme.ch * (2 + level.rows); text: level.label; color: Theme.muted }
            MouseArea {
                property real turned: 0
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => e.button === Qt.RightButton ? level.rightClicked() : level.clicked()
                onWheel: e => { turned += e.angleDelta.y; if (Math.abs(turned) >= 120) { level.scrolled(turned > 0); turned = 0; } }
            }
        }
        Column {
            Level {
                label: "VOL"; value: Sys.volumeText; amount: Sys.muted ? 0 : Sys.volume
                onClicked: Ui.terminal(["wiremix"]); onRightClicked: Sys.toggleMute(); onScrolled: up => Sys.nudgeVolume(up ? 0.05 : -0.05)
            }
            Level {
                label: "BRI"; value: Math.round(Sys.brightness * 100); amount: Sys.brightness; visible: Sys.brightness >= 0
                onScrolled: up => Sys.nudgeBrightness(up)
            }
            Level {
                label: Sys.charging ? "CHG" : "BAT"; value: Math.round(Sys.charge * 100); amount: Sys.charge; warn: Sys.batteryLow; visible: Sys.hasBattery
            }
        }
    }
}
