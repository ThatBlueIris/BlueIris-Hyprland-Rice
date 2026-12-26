import QtQuick

Text {
    color: Theme.text
    font { family: Theme.font; pixelSize: Theme.size; letterSpacing: Theme.track }
    lineHeightMode: Text.FixedHeight
    lineHeight: Theme.ch
    textFormat: Text.PlainText
    renderType: Text.NativeRendering
}
