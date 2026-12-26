import QtQuick
import QtMultimedia

Item {
    id: root
    property string file

    MediaPlayer {
        id: player
        source: Qt.resolvedUrl(root.file)
        loops: MediaPlayer.Infinite
        videoOutput: output
        Component.onCompleted: play()
    }

    // Fades up from the dark background instead of popping in
    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        opacity: player.position > 0 || shown ? 1 : 0
        property bool shown: false
        Behavior on opacity { enabled: !output.shown; NumberAnimation { duration: 1200; easing.type: Easing.InOutSine; onRunningChanged: if (!running) output.shown = true } }
    }
}
