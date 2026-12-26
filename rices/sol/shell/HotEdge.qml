import QtQuick
import Quickshell
import Quickshell.Wayland

// One screen edge. Resting the pointer on it opens a sheet; passing over it does not.
PanelWindow {
    id: win
    property string side: "bottom"
    signal rested()
    readonly property bool lying: side === "top" || side === "bottom"
    anchors { bottom: win.side === "bottom"; top: win.side === "top"; left: win.side !== "right" && win.side !== "top"; right: win.side === "right" || win.side === "bottom" }
    // Only the middle of the other three, so window corners and scrollbars stay easy to hit
    implicitWidth: lying ? (screen?.width ?? 0) * 0.5 : 2
    implicitHeight: lying ? 2 : (screen?.height ?? 0) * 0.6
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "sol-edge"
    color: "transparent"
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        // After closing a sheet the pointer may still lie here. Wait until it leaves and comes back.
        onContainsMouseChanged: containsMouse && Date.now() - Ui.closedAt > 200 ? rest.restart() : rest.stop()
    }
    Timer { id: rest; interval: win.side === "bottom" ? 180 : 240; onTriggered: win.rested() }
}
