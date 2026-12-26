import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// The wallpaper comes to the front as a map: each planet is a workspace, with its windows listed under it.
PanelWindow {
    id: win
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int active: monitor?.activeWorkspace?.id ?? 1
    property int at: active
    // Where the pointer was when this opened. It only selects once it moves, so the map starts on your workspace.
    property point rest: Qt.point(-1, -1)
    function pointAt(id, p) {
        if (rest.x < 0) rest = p;
        else if (Math.abs(p.x - rest.x) + Math.abs(p.y - rest.y) > 4) { rest = Qt.point(1e6, 1e6); at = id; }
    }
    function windowsOf(id) { return Ui.workspace(id)?.toplevels.values ?? []; }
    function go(id) { Ui.closeAndGoTo(id); }

    screen: Ui.focusedScreen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "sol-overview"
    color: Theme.ground

    Image { anchors.fill: parent; source: Theme.wallpaper; fillMode: Image.PreserveAspectCrop; mipmap: true; asynchronous: false }
    Bodies { id: sky; anchors.fill: parent; active: win.at; sol: Sys.media?.isPlaying ?? false }
    Corona { k: sky.k; x: sky.px(0); y: sky.py(skyTop); visible: Sys.media?.isPlaying ?? false }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: e => {
            const step = d => win.at = (win.at - 1 + d + 10) % 10 + 1;
            if (e.key === Qt.Key_Escape) Ui.close();
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) step(-1);
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) step(1);
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.go(win.at);
            else if (e.key >= Qt.Key_0 && e.key <= Qt.Key_9) win.go(e.key === Qt.Key_0 ? 10 : e.key - Qt.Key_0);
            else return;
            e.accepted = true;
        }
        MouseArea { anchors.fill: parent; onClicked: Ui.close() }

        MouseArea { x: sky.px(0); y: sky.py(265); width: 190 * sky.k; height: 795 * sky.k; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggle("media") }

        component Windows: Column {
            id: names
            required property int ws
            property int most: 5
            readonly property var all: win.windowsOf(ws)
            spacing: 2
            Repeater {
                model: names.all.slice(0, names.most)
                Label {
                    required property var modelData
                    width: names.width; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter
                    text: Theme.plain(modelData.title || modelData.wayland?.appId || "untitled")
                    color: win.at === names.ws ? Theme.text : Theme.muted
                }
            }
            Label { width: names.width; horizontalAlignment: Text.AlignHCenter; visible: names.all.length > names.most; text: "+" + (names.all.length - names.most) + " more"; color: Theme.muted }
        }

        Repeater {
            model: Theme.planets
            Item {
                id: stop
                required property var modelData
                required property int index
                // up to halfway to the neighbours, so names never run into each other
                readonly property real reach: Math.min(
                    index > 0 ? modelData.x - Theme.planets[index - 1].x : 999,
                    index < 7 ? Theme.planets[index + 1].x - modelData.x : (2560 - modelData.x) * 2, 330) * sky.k - 10
                x: sky.px(modelData.x) - width / 2; width: reach
                y: sky.py(480); height: sky.py(1130) - y
                Label {
                    visible: win.at === stop.index + 1; color: Theme.amber
                    x: (parent.width - width) / 2; y: sky.py(922) - stop.y - Theme.ch / 2
                    text: "[" + " ".repeat(stop.modelData.name.length + 1) + "]"
                }
                Windows { y: sky.py(972) - stop.y; width: parent.width; ws: stop.index + 1 }
                MouseArea {
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onPositionChanged: e => win.pointAt(stop.index + 1, mapToItem(null, e.x, e.y))
                    onClicked: win.go(stop.index + 1)
                }
            }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: sky.py(70)
            spacing: 8
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Theme.big(Sys.time) }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(Sys.now, "dddd d MMMM yyyy"); color: Theme.muted }
            Item { width: 1; height: 14 }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.cw
                Readings { show: ["cpu", "mem", "net", "bt", "vol", "bri", "bat"] }
                Tray {}
                Readings { show: ["power"] }
            }
            Reading {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: Sys.track !== ""; most: 80
                value: Theme.plain(Sys.track); lit: Sys.player?.isPlaying ?? false
                onClicked: Sys.player?.togglePlaying(); onRightClicked: Sys.player?.next()
            }
        }

        // Workspaces 9 and 10 have no planet in the wallpaper
        Row {
            anchors { right: parent.right; rightMargin: 40 }
            y: sky.py(1140); spacing: 30
            Repeater {
                model: [9, 10]
                Column {
                    id: dwarf
                    required property int modelData
                    visible: win.windowsOf(modelData).length > 0 || win.at === modelData
                    width: 170; spacing: 3
                    Label {
                        width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Theme.planetName(dwarf.modelData); color: win.at === dwarf.modelData ? Theme.amber : Theme.text
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: win.go(dwarf.modelData) }
                    }
                    Windows { width: parent.width; ws: dwarf.modelData; most: 3 }
                }
            }
        }
    }
}
