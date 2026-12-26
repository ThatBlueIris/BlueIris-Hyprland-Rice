import QtQuick

// Left edge, where Sol is. It lights up while something plays, and the music flares off its rim.
Panel {
    id: root
    title: "SOL"
    edge: "left"
    readonly property var p: Sys.media
    readonly property bool playing: p?.isPlaying ?? false
    readonly property real k: Math.max(width / Theme.wallpaperSize.width, height / Theme.wallpaperSize.height)
    readonly property real length: p?.lengthSupported ? p.length : 0
    // exactly over the wallpaper's Sol
    sheetY: Math.round((height - Theme.wallpaperSize.height * k) / 2 + 225 * k) - Theme.ch
    function clock(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0"); }

    Item {
        id: body
        width: sol.width + 100 * root.k + column.width + 2 * Theme.cw; height: Math.ceil(870 * root.k / Theme.ch) * Theme.ch
        focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Space || e.key === Qt.Key_Return) root.p?.togglePlaying();
            else if (e.key === Qt.Key_Right && root.p?.canGoNext) root.p.next();
            else if (e.key === Qt.Key_Left && root.p?.canGoPrevious) root.p.previous();
            else if (e.key === Qt.Key_Up) Sys.nudgeVolume(0.05);
            else if (e.key === Qt.Key_Down) Sys.nudgeVolume(-0.05);
            else if (e.key === Qt.Key_Tab) Sys.nextMedia();
            else return;
            e.accepted = true;
        }

        Image {
            id: sol
            width: 215 * root.k; height: 870 * root.k
            source: Theme.wallpaper; sourceClipRect: Qt.rect(0, 225, 215, 870); mipmap: true
            Image {
                anchors.fill: parent; source: Theme.rice + "/assets/lit/sol.png"; mipmap: true
                opacity: root.playing ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.slow } }
            }
        }
        Corona { k: root.k; y: (skyTop - 225) * k }

        Column {
            id: column
            x: Math.ceil((sol.width + 100 * root.k) / Theme.cw) * Theme.cw
            y: Math.round((parent.height - height) / 2 / Theme.ch) * Theme.ch
            width: 36 * Theme.cw

            Column {
                visible: !root.p
                Label { text: "Nothing is playing"; font.bold: true }
                Label { width: column.width; wrapMode: Text.Wrap; color: Theme.muted; text: "Start music or a video in any app and it shows up here." }
            }
            Column {
                visible: !!root.p
                width: parent.width
                AsciiImage {
                    id: cover
                    cols: 48; rows: 24; cellW: 5; cellH: 10; detail: 192; lift: 0.05
                    visible: ready
                    source: root.p?.trackArtUrl ?? ""
                }
                Item { width: 1; height: Theme.ch; visible: cover.visible }
                Label { width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; font.bold: true; text: Theme.plain(root.p?.trackTitle || "untitled") }
                Label { width: parent.width; elide: Text.ElideRight; visible: text; text: Theme.plain(root.p?.trackArtist ?? "") }
                Label { width: parent.width; elide: Text.ElideRight; visible: text; color: Theme.muted; text: Theme.plain(root.p?.trackAlbum ?? "") }
                Item { width: 1; height: Theme.ch }
                Gauge {
                    visible: root.length > 0
                    cells: 34; amount: root.length ? (root.p?.position ?? 0) / root.length : 0
                    settable: root.p?.canSeek ?? false
                    onPicked: a => root.p.position = a * root.length
                }
                Item {
                    visible: root.length > 0
                    width: parent.width; height: Theme.ch
                    Label { x: Theme.cw; text: root.clock(root.p?.position ?? 0); color: Theme.muted }
                    Label { anchors { right: parent.right; rightMargin: Theme.cw } text: root.clock(root.length); color: Theme.muted }
                }
                Item { width: 1; height: Theme.ch }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 2 * Theme.cw
                    Reading { value: "|<<"; enabled: root.p?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.p.previous() }
                    Reading { value: root.playing ? "pause" : "play"; lit: true; onClicked: root.p?.togglePlaying() }
                    Reading { value: ">>|"; enabled: root.p?.canGoNext ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.p.next() }
                }
                Item { width: 1; height: Theme.ch }
            }
            Item { width: 1; height: Theme.ch; visible: !root.p }
            Gauge {
                label: "VOL"; cells: 24; value: Sys.volumeText; amount: Sys.muted ? 0 : Sys.volume
                onPicked: a => Sys.setVolume(a); onScrolled: up => Sys.nudgeVolume(up ? 0.05 : -0.05); onRightClicked: Sys.toggleMute()
            }
            Reading {
                x: -Theme.cw
                visible: !!root.p; most: 26
                label: "FROM"; value: Theme.plain(root.p?.identity ?? "").toLowerCase() + (Sys.medias.length > 1 ? " +" + (Sys.medias.length - 1) : "")
                onClicked: Sys.nextMedia()
            }
            Label { visible: Cava.missing && root.playing; width: parent.width; wrapMode: Text.Wrap; color: Theme.muted; text: "Install cava to see the flares." }
        }
        // the position does not announce itself
        Timer { running: root.playing; repeat: true; interval: 1000; onTriggered: root.p?.positionChanged() }
    }
}
