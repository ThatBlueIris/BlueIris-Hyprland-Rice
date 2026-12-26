import QtQuick

Panel {
    id: root
    origin: "now"
    property int shift: 0
    readonly property date month: new Date(Sys.now.getFullYear(), Sys.now.getMonth() + shift, 1)
    readonly property int lead: (month.getDay() + 6) % 7   // weeks start on Monday
    readonly property int days: new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate()

    title: Qt.formatDate(month, "MMMM yyyy")
    Column {
        focus: true
        Keys.onLeftPressed: root.shift--
        Keys.onRightPressed: root.shift++
        Keys.onReturnPressed: root.shift = 0
        Label { height: 24; text: " Mo  Tu  We  Th  Fr  Sa  Su "; color: Theme.muted }
        Grid {
            columns: 7
            Repeater {
                model: Math.ceil((root.lead + root.days) / 7) * 7
                Label {
                    required property int index
                    readonly property int day: index - root.lead + 1
                    readonly property bool real: day >= 1 && day <= root.days
                    readonly property bool today: real && root.shift === 0 && day === Sys.now.getDate()
                    width: 4 * Theme.cw; height: 24
                    text: !real ? "" : today ? "[" + String(day).padStart(2) + "]" : " " + String(day).padStart(2)
                    color: today ? Theme.amber : Theme.text
                }
            }
        }
        Item {
            width: 28 * Theme.cw; height: Theme.ch
            Reading { value: "<"; onClicked: root.shift-- }
            Reading { anchors.horizontalCenter: parent.horizontalCenter; visible: root.shift !== 0; value: "today"; onClicked: root.shift = 0 }
            Reading { anchors.right: parent.right; value: ">"; onClicked: root.shift++ }
        }
    }
}
