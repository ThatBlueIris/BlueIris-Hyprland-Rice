import QtQuick

// One value with its name: " VOL 62 ", and "[VOL 62]" under the pointer
Item {
    id: root
    property string label
    property string value
    property bool warn: false
    property bool lit: false
    property int most: 0        // longest value in characters, 0 for no limit
    readonly property string shown: most > 0 ? Theme.cut(value, most) : value
    readonly property color ink: warn ? Theme.alert : lit ? Theme.amber : Theme.text
    signal clicked()
    signal rightClicked()
    signal scrolled(bool up)

    implicitWidth: ((label ? label.length + 1 : 0) + shown.length + 2) * Theme.cw
    implicitHeight: Theme.ch

    Label { text: "["; visible: area.containsMouse; color: Theme.amber }
    Label { x: Theme.cw; text: root.label; color: root.warn ? Theme.alert : Theme.muted }
    Label { x: (root.label ? root.label.length + 2 : 1) * Theme.cw; text: root.shown; color: root.ink }
    Label { x: root.width - Theme.cw; text: "]"; visible: area.containsMouse; color: Theme.amber }
    MouseArea {
        id: area
        property real turned: 0
        anchors { fill: parent; topMargin: -8; bottomMargin: -8 }
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => e.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: e => {
            // touchpads send many small steps
            turned += e.angleDelta.y;
            if (Math.abs(turned) >= 120) { root.scrolled(turned > 0); turned = 0; }
        }
    }
}
