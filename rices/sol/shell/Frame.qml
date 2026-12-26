import QtQuick

// A box typed out of + - and |. Give it a size in whole characters.
Item {
    id: root
    property string title: ""
    property color color: Theme.line
    property color titleColor: color
    property bool filled: true
    readonly property int cols: Math.floor(width / Theme.cw)
    readonly property int rows: Math.floor(height / Theme.ch)

    Rectangle { visible: root.filled; anchors { fill: parent; leftMargin: 4; rightMargin: 4; topMargin: 8; bottomMargin: 8 } color: Theme.ground }
    // the title and the corners stick out past the lines, so they need ground of their own
    Rectangle { visible: root.filled && root.title !== ""; x: 24; width: Math.min(root.title.length + 4, root.cols - 5) * Theme.cw; height: Theme.ch; color: Theme.ground }
    Label { text: Theme.edge(root.cols, ""); color: root.color }
    Label {
        visible: root.title !== ""
        text: Theme.edge(root.cols, root.title).replace(/^\+--/, "").replace(/-*\+$/, ""); x: 3 * Theme.cw; color: root.titleColor
        Rectangle { z: -1; anchors.fill: parent; color: Theme.ground }
    }
    Label { y: (root.rows - 1) * Theme.ch; text: Theme.edge(root.cols, ""); color: root.color }
    Repeater {
        model: [0, (root.cols - 1) * Theme.cw]
        Label { required property int modelData; x: modelData; y: Theme.ch; text: Array(Math.max(0, root.rows - 2)).fill("|").join("\n"); color: root.color }
    }
}
