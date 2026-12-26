import QtQuick

// "VOL  [########........]  62": click or drag to set, scroll to nudge
Item {
    id: root
    property string label
    property string value
    property real amount: 0
    property int cells: 20
    property bool warn: false
    property bool settable: true
    readonly property int start: label ? 5 : 0
    signal picked(real amount)
    signal scrolled(bool up)
    signal rightClicked()
    implicitWidth: (start + cells + 2 + (value ? 5 : 0)) * Theme.cw; implicitHeight: Theme.ch

    Label { text: root.label; color: root.warn ? Theme.alert : Theme.muted }
    Label { x: root.start * Theme.cw; text: "[" + Theme.gauge(root.amount, root.cells) + "]"; color: root.warn ? Theme.alert : area.containsMouse && root.settable ? Theme.amber : Theme.text }
    Label { anchors.right: parent.right; text: root.value; color: root.warn ? Theme.alert : Theme.text }
    MouseArea {
        id: area
        property real turned: 0
        function pick(x) { if (root.settable) root.picked(Math.max(0, Math.min(1, (x / Theme.cw - root.start - 1) / root.cells))); }
        anchors { fill: parent; topMargin: -4; bottomMargin: -4 }
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onPressed: e => e.button === Qt.RightButton ? root.rightClicked() : pick(e.x)
        onPositionChanged: e => { if (pressedButtons & Qt.LeftButton) pick(e.x); }
        onWheel: e => { turned += e.angleDelta.y; if (Math.abs(turned) >= 120) { root.scrolled(turned > 0); turned = 0; } }
    }
}
