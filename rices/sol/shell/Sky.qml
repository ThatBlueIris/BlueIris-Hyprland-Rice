import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Lights the current workspace's planet in the wallpaper, and Sol while something plays
PanelWindow {
    id: win
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(screen)
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "sol-sky"
    color: "transparent"
    mask: Region {}

    // This window rarely repaints, so after a resolution change it would keep a picture of the old size. Reopen it.
    readonly property string size: screen ? screen.width + "x" + screen.height : ""
    property bool settled: true
    visible: settled
    onSizeChanged: { settled = false; reopen.restart(); }
    Timer { id: reopen; interval: 300; onTriggered: win.settled = true }

    WindowFrames { anchors.fill: parent; monitor: win.monitor }
    Bodies { z: -1; anchors.fill: parent; active: win.monitor?.activeWorkspace?.id ?? 0; sol: Ui.solLit || (Sys.media?.isPlaying ?? false) }
}
