import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// Tray apps by name: icons this small cannot be drawn in characters
Row {
    id: root
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items
        Label {
            id: item
            required property SystemTrayItem modelData
            text: "<" + Theme.cut(Theme.plain(modelData.id || modelData.title).toLowerCase().replace(/[-_ .]*(applet|client|indicator|tray|status|icon).*$/, ""), 8) + ">"
            color: modelData.status === Status.NeedsAttention ? Theme.amber : area.containsMouse ? Theme.text : Theme.muted
            MouseArea {
                id: area
                anchors { fill: parent; topMargin: -8; bottomMargin: -8 }
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: e => {
                    const t = item.modelData, win = QsWindow.window;
                    if (e.button === Qt.MiddleButton) t.secondaryActivate();
                    else if (t.hasMenu && (e.button === Qt.RightButton || t.onlyMenu)) {
                        const p = item.mapToItem(null, 0, 0);
                        t.display(win, p.x, p.y);
                    } else t.activate();
                }
            }
        }
    }
}
