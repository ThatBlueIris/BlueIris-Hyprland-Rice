import QtQuick

// "WI-FI ------------- [on]"
Item {
    id: root
    property string label
    property bool on: false
    signal switched()
    width: parent.width; height: 24
    Label { text: root.label; color: Theme.muted }
    Label { x: (root.label.length + 1) * Theme.cw; text: "-".repeat(Math.max(0, 46 - root.label.length - 7)); color: Theme.faint }
    Reading { anchors.right: parent.right; value: root.on ? "on" : "off"; lit: root.on; onClicked: root.switched() }
}
