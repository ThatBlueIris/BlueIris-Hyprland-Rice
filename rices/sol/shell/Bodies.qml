import QtQuick

// The amber cut-outs, laid exactly over the wallpaper (which is scaled to cover the screen)
Item {
    id: root
    property int active: 0
    property bool sol: false
    readonly property real k: Math.max(width / Theme.wallpaperSize.width, height / Theme.wallpaperSize.height)
    readonly property real dx: (width - Theme.wallpaperSize.width * k) / 2
    readonly property real dy: (height - Theme.wallpaperSize.height * k) / 2
    function px(x) { return dx + x * k; }
    function py(y) { return dy + y * k; }

    component Body: Image {
        required property var body
        property bool lit: false
        x: root.px(body.crop[0]); y: root.py(body.crop[1])
        width: body.crop[2] * root.k; height: body.crop[3] * root.k
        source: Theme.rice + "/assets/lit/" + body.key + ".png"
        mipmap: true
        opacity: lit ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Theme.slow; easing.type: Easing.InOutQuad } }
    }
    Repeater {
        model: Theme.planets
        Body { required property var modelData; required property int index; body: modelData; lit: root.active === index + 1 }
    }
    Body { body: Theme.sol; lit: root.sol }
}
