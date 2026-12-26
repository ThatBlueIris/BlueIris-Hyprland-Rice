import QtQuick
import Quickshell

// Layout "hidden": nothing on screen until the pointer rests on an edge.
// Left is Sol and the music, top is the links, right is power, bottom is the map.
Scope {
    id: root
    required property var modelData
    HotEdge { screen: root.modelData; side: "bottom"; onRested: { Ui.close(); Ui.overview = true; } }
    HotEdge { screen: root.modelData; side: "left"; onRested: Ui.fromEdge("media") }
    HotEdge { screen: root.modelData; side: "top"; onRested: Ui.fromEdge("links") }
    HotEdge { screen: root.modelData; side: "right"; onRested: Ui.fromEdge("power") }
}
