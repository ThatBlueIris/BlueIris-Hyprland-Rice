import QtQuick
import QtQuick.Window

// `rice` writes the scene to theme.conf.user when it switches, so the login screen matches the desktop
Rectangle {
    width: Screen.width; height: Screen.height
    color: "#060810"
    Loader { anchors.fill: parent; focus: true; source: config.scene === "skyscrapers" ? "Skyscrapers.qml" : "NightCity.qml" }
    Component.onCompleted: keyboard.numLock = true
}
