import QtQuick
import Quickshell
import Quickshell.Wayland

// A sheet that opens next to whatever called it. Escape or a click outside closes it.
PanelWindow {
    id: win
    property string title: ""
    property string edge: ""           // left, top or right: in the hidden layout it slides in from there
    property real sheetY: -1
    property bool busy: false          // typing: do not close when the pointer leaves
    readonly property bool slides: edge === "left" || (edge !== "" && hidden)
    property string origin: "start"   // start, end, now: where the layouts keep the thing that opens it
    default property alias content: inner.data
    readonly property bool chart: Ui.layout === "chart"
    readonly property bool hidden: Ui.layout === "hidden"

    screen: Ui.focusedScreen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "sol-panel"
    color: "transparent"

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    // Opened by an edge, so it closes when the pointer goes away again
    HoverHandler {
        id: pointer
        target: null
        property bool been: false
        onPointChanged: {
            if (!Ui.byEdge) return;
            const p = point.position, dx = Math.max(sheet.x - p.x, p.x - sheet.x - sheet.width), dy = Math.max(sheet.y - p.y, p.y - sheet.y - sheet.height);
            if (Math.max(dx, dy) < 0) been = true;
            // on the way from the edge to the sheet, only the distance from the edge counts
            const away = been ? Math.max(dx, dy) : win.edge === "top" ? dy : dx;
            if (away > 48 && !win.busy) { if (!leave.running) leave.start(); } else leave.stop();
        }
    }
    Timer { id: leave; interval: 350; onTriggered: if (!win.busy) Ui.close() }

    Item {
        id: sheet
        property real slide: win.slides ? 1 : 0
        NumberAnimation on slide { running: win.slides; to: 0; duration: 240; easing.type: Easing.OutCubic }
        // two characters of air at the sides, and the frame itself
        width: Math.ceil(inner.implicitWidth / Theme.cw) * Theme.cw + 4 * Theme.cw
        height: Math.ceil(inner.implicitHeight / Theme.ch) * Theme.ch + 2 * Theme.ch
        x: {
            const off = Math.round(width * slide / Theme.cw) * Theme.cw;
            if (win.slides && win.edge === "left") return -2 * Theme.cw - off;   // open towards the edge
            if (win.slides && win.edge === "right") return win.width - width + off;
            if (win.hidden) return Math.round((win.width - width) / 2);
            const m = win.chart ? 60 : 8, right = win.width - width - m;
            if (win.origin === "end") return right;
            if (win.origin === "now" && win.chart) return Math.max(m, Math.min(right, 40 + Sys.dayHours / 24 * (win.width - 80) - width / 2));
            return m;
        }
        y: {
            if (win.sheetY >= 0) return win.sheetY;
            if (win.slides && win.edge === "top") return -Math.round(height * slide / Theme.ch) * Theme.ch;
            if (win.slides) return Math.round((win.height - height) / 2);
            if (win.hidden) return Math.round(win.height * 0.24);
            const low = win.height - height - 44;
            return win.chart && win.origin !== "end" ? 44 : low;
        }
        MouseArea { anchors.fill: parent }
        Frame { anchors.fill: parent; title: win.title; color: Theme.muted; titleColor: Theme.text }
        FocusScope {
            id: inner
            x: 2 * Theme.cw; y: Theme.ch
            implicitWidth: childrenRect.width; implicitHeight: childrenRect.height
            focus: true
            Keys.onEscapePressed: Ui.close()
        }
    }
}
