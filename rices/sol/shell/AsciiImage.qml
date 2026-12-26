import QtQuick

// A picture made of characters. ascii.frag.qsb is built with: qsb --glsl "300 es,330" -o ascii.frag.qsb ascii.frag
Item {
    id: root
    property alias source: img.source
    property int cols: 20
    property int rows: 10
    property int cellW: Theme.cw
    property int cellH: Theme.ch
    property int detail: 128     // pixels read from the picture
    property real lift: 0.28     // lightest dark: logos need some to show on the dark ground, photos do not
    readonly property bool ready: img.status === Image.Ready
    implicitWidth: cols * cellW; implicitHeight: rows * cellH

    Image { id: img; visible: false; width: root.detail; height: root.detail; sourceSize: Qt.size(root.detail, root.detail); fillMode: Image.PreserveAspectFit; mipmap: true }
    Label { id: letters; text: Theme.ramp; font.bold: true; color: "white"; visible: false }
    ShaderEffectSource { id: atlas; sourceItem: letters; sourceRect: Qt.rect(0, 0, Theme.ramp.length * Theme.cw, Theme.ch); visible: false }
    ShaderEffect {
        anchors.fill: parent
        visible: root.ready
        property var picture: img
        property var glyphs: atlas
        property size cells: Qt.size(root.cols, root.rows)
        property real steps: Theme.ramp.length
        property real lift: root.lift
        fragmentShader: Qt.resolvedUrl("ascii.frag.qsb")
    }
}
