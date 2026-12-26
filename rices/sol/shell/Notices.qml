import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import Quickshell.Wayland

Scope {
    id: root
    // Bodies are shown as plain text, so a web page cannot load anything through one
    function plain(s) {
        return s.replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">")
            .replace(/&quot;/g, '"').replace(/&apos;|&#39;/g, "'").replace(/&amp;/g, "&").trim();
    }

    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        keepOnReload: true
        onNotification: n => n.tracked = true
    }
    GlobalShortcut { name: "dismiss"; description: "Dismiss notifications"; onPressed: [...server.trackedNotifications.values].forEach(n => n.dismiss()) }

    PanelWindow {
        screen: Ui.focusedScreen
        visible: server.trackedNotifications.values.length > 0
        anchors { top: true; right: true }
        margins { top: 4; right: 4 }
        exclusiveZone: 0
        implicitWidth: 46 * Theme.cw
        implicitHeight: Math.max(1, stack.implicitHeight)
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "sol-notices"
        color: "transparent"

        Column {
            id: stack
            width: parent.width
            Repeater {
                // newest first, and no more than fit on the screen
                model: ScriptModel { values: [...server.trackedNotifications.values].reverse().slice(0, 5) }
                Item {
                    id: card
                    required property Notification modelData
                    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                    width: stack.width; height: (Math.ceil((Math.max(body.implicitHeight, picture.visible ? picture.height : 0) - 4) / Theme.ch) + 2) * Theme.ch
                    Frame {
                        anchors.fill: parent; title: Theme.plain(card.modelData.appName || "notice")
                        color: card.critical ? Theme.alert : hover.hovered ? Theme.text : Theme.muted; titleColor: card.critical ? Theme.alert : Theme.text
                    }

                    HoverHandler { id: hover }
                    Timer {
                        interval: card.modelData.urgency === NotificationUrgency.Low ? 4000 : 6000
                        running: !card.critical && !hover.hovered
                        onTriggered: card.modelData.expire()
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: e => {
                            const open = card.modelData.actions.find(a => a.identifier === "default");
                            if (e.button === Qt.LeftButton && open) open.invoke(); else card.modelData.dismiss();
                        }
                    }
                    AsciiImage {
                        id: picture
                        x: 2 * Theme.cw; y: Theme.ch
                        cols: 16; rows: 8; cellW: 5; cellH: 10
                        visible: ready
                        source: card.modelData.image || (card.modelData.appIcon ? Quickshell.iconPath(card.modelData.appIcon, true) : "")
                    }
                    Column {
                        id: body
                        x: picture.visible ? 14 * Theme.cw : 2 * Theme.cw; y: Theme.ch; width: parent.width - x - 2 * Theme.cw
                        Label { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; text: Theme.plain(root.plain(card.modelData.summary)); font.bold: true }
                        Label { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 6; elide: Text.ElideRight; text: Theme.plain(root.plain(card.modelData.body)); visible: text }
                        Row {
                            visible: actions.count > 0
                            topPadding: 8
                            Repeater {
                                id: actions
                                model: card.modelData.actions.filter(a => a.identifier !== "default")
                                Reading { required property NotificationAction modelData; value: "[" + Theme.plain(modelData.text) + "]"; lit: true; onClicked: modelData.invoke() }
                            }
                        }
                    }
                }
            }
        }
    }
}
