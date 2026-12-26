import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// The wallpaper's own Sol flares while music plays and no window covers it. A small window, so only that corner repaints.
PanelWindow {
    id: win
    required property var modelData
    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property real k: Math.max((screen?.width ?? 0) / Theme.wallpaperSize.width, (screen?.height ?? 0) / Theme.wallpaperSize.height)
    screen: modelData
    visible: (Sys.media?.isPlaying ?? false) && (monitor?.activeWorkspace?.toplevels.values.length ?? 0) === 0 && !Ui.overview && Ui.panel !== "media"
    anchors { left: true; top: true }
    margins {
        top: ((screen?.height ?? 0) - Theme.wallpaperSize.height * k) / 2 + corona.skyTop * k
        left: ((screen?.width ?? 0) - Theme.wallpaperSize.width * k) / 2
    }
    implicitWidth: corona.width; implicitHeight: corona.height
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "sol-sky"
    color: "transparent"
    mask: Region {}
    Corona { id: corona; k: win.k; visible: win.visible }
}
