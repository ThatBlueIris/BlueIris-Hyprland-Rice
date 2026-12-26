import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Layout "orbit": the bar repeats the wallpaper, typed. Each workspace sits below its planet, Sol shines in from the
// left with the time under it, and the readings fill the wide gaps between the outer planets.
//   @@%%##**++==--..------o-----------O----------(@)---
PanelWindow {
    id: win
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int active: monitor?.activeWorkspace?.id ?? 0
    readonly property real k: Math.max(width / 2560, (screen?.height ?? 0) / 1440)
    readonly property int row1: 3
    readonly property int row2: 21
    function at(x) { return Math.round(((width - 2560 * k) / 2 + x * k) / Theme.cw) * Theme.cw; }
    // the free space between two planets' labels
    function gapStart(i) { return at(Theme.planets[i].x) + 36; }
    function gapEnd(i) { return at(Theme.planets[i].x) - 36; }

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 40
    color: Theme.ground
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "sol-bar"

    Label {
        y: win.row1; color: Theme.line
        text: " ".repeat(16) + "-".repeat(Math.max(0, Math.ceil(win.width / Theme.cw) - 16))
    }
    Label { y: win.row1; text: "@@%%##**++==--.."; color: Theme.text }
    Reading {
        x: Theme.cw; y: win.row2
        value: Sys.time; lit: Ui.panel === "calendar"
        onClicked: Ui.toggle("calendar")
    }

    Repeater {
        model: Theme.planets
        Item {
            id: stop
            required property var modelData
            required property int index
            readonly property var ws: Ui.workspace(index + 1)
            readonly property bool current: win.active === index + 1
            readonly property bool used: (ws?.toplevels.values.length ?? 0) > 0
            readonly property string body: used || current ? modelData.full : modelData.empty
            readonly property string name: current || area.containsMouse ? modelData.name : Theme.numerals[index]
            readonly property color ink: ws?.urgent ? Theme.alert : current ? Theme.amber : used || area.containsMouse ? Theme.text : Theme.muted
            // centred on a character, so everything stays on the grid
            function centre(s) { return width / 2 - Math.floor(s.length / 2) * Theme.cw; }
            x: win.at(modelData.x) - width / 2; width: 72; height: parent.height
            Label {
                x: stop.centre(text); y: win.row1; text: stop.body; color: stop.ink
                Rectangle { z: -1; anchors.fill: parent; color: Theme.ground }
            }
            Label { x: stop.centre(text); y: win.row2; text: stop.name; color: stop.ink }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Ui.goTo(stop.index + 1) }
        }
    }

    // A spark runs along the line to the planet you go to, one character at a time
    Label {
        property real pos: win.active >= 1 && win.active <= 8 ? win.at(Theme.planets[win.active - 1].x) : pos
        x: Math.round(pos / Theme.cw) * Theme.cw; y: win.row1
        text: "*"; color: Theme.amber
        visible: run.running
        Rectangle { z: -1; anchors.fill: parent; color: Theme.ground }
        Behavior on pos { NumberAnimation { id: run; duration: Theme.slow; easing.type: Easing.InOutCubic } }
    }

    // Asteroid belt: tray and music
    Row {
        id: belt
        x: win.gapStart(3); y: win.row2
        spacing: Theme.cw
        Tray { id: tray }
        Reading {
            readonly property int room: Math.floor((win.gapEnd(4) - belt.x - (tray.visible ? tray.width + belt.spacing : 0)) / Theme.cw) - 2
            visible: Sys.track !== "" && room > 6
            most: room; value: Theme.plain(Sys.track); lit: Sys.player?.isPlaying ?? false
            onClicked: Sys.player?.togglePlaying()
            onRightClicked: Sys.player?.next()
        }
    }
    Readings {
        x: Math.round((win.gapStart(4) + win.gapEnd(5) - width) / 2 / Theme.cw) * Theme.cw; y: win.row2
        visible: width <= win.gapEnd(5) - win.gapStart(4)
        show: ["cpu", "mem", "net", "bt"]
    }
    Readings {
        x: Math.round((win.gapStart(5) + win.gapEnd(6) - width) / 2 / Theme.cw) * Theme.cw; y: win.row2
        visible: width <= win.gapEnd(6) - win.gapStart(5)
        show: ["vol", "bri", "bat"]
    }

    // Past Neptune: the two extra workspaces while they are in use, and the power menu
    Row {
        anchors { right: parent.right; rightMargin: Theme.cw }
        y: win.row2
        Repeater {
            model: [9, 10]
            Reading {
                required property int modelData
                visible: win.active === modelData || (Ui.workspace(modelData)?.toplevels.values.length ?? 0) > 0
                value: Theme.numerals[modelData - 1]; lit: win.active === modelData
                onClicked: Ui.goTo(modelData)
            }
        }
        Reading { value: "POWER"; lit: Ui.panel === "power"; onClicked: Ui.toggle("power") }
    }
}
