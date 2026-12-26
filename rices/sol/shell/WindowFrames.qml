import QtQuick
import Quickshell
import Quickshell.Hyprland

// Window borders, typed into the gaps like tmux panes. Hyprland's own border is off for tiled windows (rice.lua).
Item {
    id: root
    required property var monitor
    readonly property var workspace: monitor?.activeWorkspace ?? null

    Repeater {
        model: ScriptModel {
            values: Hyprland.toplevels.values.filter(t => t.workspace && t.workspace === root.workspace
                && t.lastIpcObject?.at && !t.lastIpcObject.floating && !t.lastIpcObject.fullscreen && !t.lastIpcObject.hidden)
        }
        Item {
            id: win
            required property var modelData
            readonly property var ipc: modelData.lastIpcObject
            readonly property bool active: Hyprland.activeToplevel === modelData
            readonly property color ink: modelData.urgent ? Theme.alert : active ? Theme.amber : Theme.line
            // the line runs 8px outside the window, so neighbours share it
            x: (ipc.at?.[0] ?? 0) - (root.monitor?.x ?? 0) - 12
            y: (ipc.at?.[1] ?? 0) - (root.monitor?.y ?? 0) - Theme.ch
            width: (ipc.size?.[0] ?? 0) + 24; height: (ipc.size?.[1] ?? 0) + 2 * Theme.ch
            z: active ? 1 : 0

            Rule { width: win.width; color: win.ink; Rectangle { z: -1; anchors.fill: parent; color: Theme.ground } }
            Label {
                readonly property string name: Theme.plain(win.modelData.title || win.ipc.class || "")
                visible: name !== "" && win.width > 160
                x: 3 * Theme.cw; color: win.active ? Theme.amber : Theme.muted
                text: "[ " + Theme.cut(name, Math.min(60, Math.floor(win.width / Theme.cw) - 12)) + " ]"
                Rectangle { z: -1; anchors.fill: parent; color: Theme.ground }
            }
            Rule { y: win.height - Theme.ch; width: win.width; color: win.ink; Rectangle { z: -1; anchors.fill: parent; color: Theme.ground } }
            Repeater {
                model: [0, win.width - Theme.cw]
                Item {
                    required property int modelData
                    x: modelData; y: Theme.ch; width: Theme.cw; height: win.height - 2 * Theme.ch; clip: true
                    Rectangle { anchors.fill: parent; color: Theme.ground }
                    Label { text: Array(Math.ceil(parent.height / Theme.ch)).fill("|").join("\n"); color: win.ink }
                }
            }
        }
    }
}
