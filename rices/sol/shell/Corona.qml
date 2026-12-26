import QtQuick

// Sol's flares, driven by the music. Lay it over the wallpaper's Sol: x 0, y at `top`, scaled by k like the wallpaper.
// corona.frag.qsb is built with: qsb --glsl "300 es,330" -o corona.frag.qsb corona.frag
Item {
    id: root
    property real k: 1
    property color tint: Theme.amber
    readonly property int skyTop: 150          // in wallpaper pixels
    readonly property size cell: Qt.size(6, 10)
    width: Math.ceil(400 * k / 6) * 6; height: Math.ceil(1010 * k / 10) * 10

    // counts itself in and out, so cava stops when nobody looks
    readonly property bool watching: visible
    property bool counted: false
    function count(on) { if (on !== counted) { counted = on; Cava.watchers += on ? 1 : -1; } }
    onWatchingChanged: count(watching)
    Component.onCompleted: count(watching)
    Component.onDestruction: count(false)

    Text {
        id: letters
        visible: false
        text: Theme.ramp; color: "white"
        font { family: Theme.font; pixelSize: 10; letterSpacing: root.cell.width - metrics.advanceWidth("0") }
        lineHeight: root.cell.height; lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        FontMetrics { id: metrics; font.family: Theme.font; font.pixelSize: 10 }
    }
    ShaderEffectSource { id: atlas; sourceItem: letters; sourceRect: Qt.rect(0, 0, Theme.ramp.length * root.cell.width, root.cell.height); visible: false }
    ShaderEffect {
        anchors.fill: parent
        property var glyphs: atlas
        property matrix4x4 low: Qt.matrix4x4(...Cava.bars.slice(0, 16))
        property matrix4x4 high: Qt.matrix4x4(...Cava.bars.slice(16))
        // Sol's circle in the wallpaper: middle 307 left of the screen, radius 502. Flares start inside its dim fringe.
        property point centre: Qt.point(-307 * root.k, (660 - root.skyTop) * root.k)
        property real radius: 465 * root.k
        property real span: 0.9
        property real reach: 215 * root.k
        property color tint: root.tint
        property size area: Qt.size(width, height)
        property size cell: root.cell
        property real steps: Theme.ramp.length
        fragmentShader: Qt.resolvedUrl("corona.frag.qsb")
    }
}
