import QtQuick

// One typed line that ends exactly at `width`, whatever that is: the leftover pixels are spread between the characters
Label {
    property string head: "+"
    property string tail: "+"
    property string fill: "-"
    property string line: ""     // use this instead of repeating `fill`
    readonly property int count: Math.max(2, Math.floor(width / Theme.cw))
    text: line || head + fill.repeat(count - 2) + tail
    font.letterSpacing: Theme.track + (width - text.length * Theme.cw) / Math.max(1, text.length - 1)
}
