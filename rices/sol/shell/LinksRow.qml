import QtQuick

// "> name                     ####.  saved"
Item {
    id: root
    property string name
    property string strength
    property string status
    property bool current: false
    property bool on: false
    readonly property color ink: on ? Theme.amber : current ? Theme.text : "#c4c4c4"
    signal pointed()
    signal used()
    width: 46 * Theme.cw; height: 20
    Label { y: 2; text: ">"; color: Theme.amber; visible: root.current }
    Label { x: 2 * Theme.cw; y: 2; text: Theme.cut(Theme.plain(root.name), 28); color: root.ink }
    Label { x: 32 * Theme.cw; y: 2; text: root.strength; color: root.on ? Theme.amber : Theme.muted }
    Label { x: 39 * Theme.cw; y: 2; text: root.status; color: root.on ? Theme.amber : Theme.muted }
    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: root.pointed(); onClicked: root.used() }
}
