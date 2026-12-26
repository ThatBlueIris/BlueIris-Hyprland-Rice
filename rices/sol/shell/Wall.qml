import QtQuick

// A typed vertical line as tall as its parent
Label {
    height: parent.height; clip: true
    text: Array(Math.ceil(parent.height / Theme.ch)).fill("|").join("\n")
    color: Theme.line
}
