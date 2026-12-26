import QtQuick
import Quickshell
import Quickshell.Wayland

// A line that says what just changed: "VOL  [############........]  62"
PanelWindow {
    id: win
    property string label
    property string value
    readonly property bool measured: /^\d+$/.test(value)
    screen: Ui.focusedScreen
    visible: false
    anchors.bottom: true
    margins.bottom: 40
    exclusiveZone: 0
    implicitWidth: 40 * Theme.cw; implicitHeight: 3 * Theme.ch   // fixed, so it never resizes while showing
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "sol-osd"
    color: "transparent"
    mask: Region {}

    Connections {
        target: Ui
        function onMessage(label, value) { win.label = label; win.value = value; win.visible = true; away.restart(); }
    }
    Timer { id: away; interval: 1400; onTriggered: win.visible = false }

    Frame { anchors.fill: parent; color: Theme.muted }
    Label { x: 2 * Theme.cw; y: Theme.ch; text: win.label; color: Theme.muted }
    Label { x: 8 * Theme.cw; y: Theme.ch; visible: win.measured; text: "[" + Theme.gauge(Number(win.value) / 100, 24) + "]" }
    Label { anchors.right: parent.right; anchors.rightMargin: 2 * Theme.cw; y: Theme.ch; text: win.value; color: Theme.amber }
}
