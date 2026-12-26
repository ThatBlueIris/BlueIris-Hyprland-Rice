import QtQuick
import Quickshell

Panel {
    id: root
    readonly property int rows: 12
    readonly property var found: {
        const q = field.text.trim().toLowerCase(), used = Ui.launches;
        const score = a => {
            const n = a.name.toLowerCase();
            if (!q) return 1;
            if (n.startsWith(q)) return 4;
            if (n.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 3;
            if (n.includes(q)) return 2;
            if ([a.genericName, a.comment, ...(a.keywords ?? [])].some(t => t?.toLowerCase().includes(q))) return 1;
            return 0;
        };
        return DesktopEntries.applications.values.filter(a => !a.noDisplay)
            .map(a => ({ app: a, s: score(a), n: used[a.id] ?? 0 })).filter(r => r.s > 0)
            .sort((a, b) => b.s - a.s || b.n - a.n || a.app.name.localeCompare(b.app.name)).map(r => r.app);
    }
    function open(app) {
        if (!app) return;
        Ui.countLaunch(app.id);
        Ui.close();
        const c = app.runInTerminal ? ["kitty", "-e", ...app.command] : app.command;
        Quickshell.execDetached({ command: c, workingDirectory: app.workingDirectory || Theme.home });
    }

    title: "APPS"
    Row {
        spacing: 2 * Theme.cw
        Column {
            width: 38 * Theme.cw
            Item {
                width: parent.width; height: 24
                Label { y: 4; text: ">"; color: Theme.amber }
                TextInput {
                    id: field
                    x: 2 * Theme.cw; y: 4; width: parent.width - x
                    focus: true
                    color: Theme.text; selectionColor: Theme.amber; selectedTextColor: Theme.ground
                    font { family: Theme.font; pixelSize: Theme.size; letterSpacing: Theme.track }
                    renderType: Text.NativeRendering
                    clip: true
                    cursorDelegate: Label { text: "_"; color: Theme.amber }
                    onTextChanged: list.currentIndex = 0
                    onAccepted: root.open(root.found[list.currentIndex])
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onTabPressed: list.incrementCurrentIndex()
                    Keys.onBacktabPressed: list.decrementCurrentIndex()
                    Label { visible: !field.text; x: Theme.cw; text: "type to find an app"; color: Theme.muted }
                }
            }
            Label { text: "-".repeat(38); color: Theme.faint }
            ListView {
                id: list
                width: parent.width; height: root.rows * 24
                clip: true
                model: root.found
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool current: ListView.isCurrentItem
                    width: list.width; height: 24
                    Label { y: 4; text: ">"; color: Theme.amber; visible: row.current }
                    Label { x: 2 * Theme.cw; y: 4; text: Theme.cut(Theme.plain(row.modelData.name), 36); color: row.current ? Theme.amber : Theme.text }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onPositionChanged: list.currentIndex = row.index
                        onClicked: root.open(row.modelData)
                    }
                }
                Label {
                    visible: list.count === 0; x: 2 * Theme.cw; y: 4
                    text: "no app matches \"" + Theme.cut(field.text, 16) + "\""; color: Theme.muted
                }
            }
        }
        // The selected app's logo, typed in its own colors
        Column {
            readonly property var app: root.found[list.currentIndex] ?? null
            width: 28 * Theme.cw
            spacing: Theme.ch
            topPadding: 8
            AsciiImage {
                cols: 32; rows: 16; cellW: 7; cellH: 14
                source: parent.app ? Quickshell.iconPath(parent.app.icon, "application-x-executable") : ""
            }
            Label {
                width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; color: Theme.muted
                text: parent.app ? Theme.plain(parent.app.comment || parent.app.genericName || parent.app.name) : ""
            }
        }
    }
}
