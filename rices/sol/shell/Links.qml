import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking

// Top edge: Wi-Fi and Bluetooth
Panel {
    id: root
    title: "LINKS"
    edge: "top"
    origin: "end"
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var nets: !Networking.wifiEnabled ? [] : (wifi?.networks.values ?? []).filter(n => n.name)
        .sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)).slice(0, 9)
    readonly property var pals: !Sys.adapter?.enabled ? [] : Bluetooth.devices.values.filter(d => d.paired)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name)).slice(0, 6)
    readonly property var all: nets.concat(pals)
    property var at: null
    readonly property var current: all.includes(at) ? at : all[0] ?? null
    property var asking: null          // the network that needs a password
    property string note: ""
    busy: asking !== null
    function step(d) { if (all.length) at = all[(all.indexOf(current) + d + all.length) % all.length]; }

    function use(item) {
        note = "";
        if (!item) return;
        if (pals.includes(item)) { item.connected ? item.disconnect() : item.connect(); return; }
        if (item.connected) { item.disconnect(); return; }
        const s = item.security;
        if (item.known || s === WifiSecurityType.Open || s === WifiSecurityType.Owe) item.connect();
        else if (s === WifiSecurityType.Wpa2Psk || s === WifiSecurityType.WpaPsk || s === WifiSecurityType.Sae) { asking = item; key.text = ""; key.forceActiveFocus(); }
        else { Ui.close(); Ui.terminal(["nmtui"]); }   // company and school logins need more than a password
    }
    function stopAsking() { asking = null; list.forceActiveFocus(); }

    Binding { target: root.wifi; when: root.wifi !== null; property: "scannerEnabled"; value: true }
    Component.onDestruction: if (wifi) wifi.scannerEnabled = false

    Column {
        id: list
        width: 46 * Theme.cw
        focus: true
        Keys.onDownPressed: root.step(1)
        Keys.onUpPressed: root.step(-1)
        Keys.onTabPressed: root.step(1)
        Keys.onBacktabPressed: root.step(-1)
        Keys.onReturnPressed: root.use(root.current)
        Keys.onEnterPressed: root.use(root.current)

        LinksHead { label: "WI-FI"; on: Networking.wifiEnabled; onSwitched: Networking.wifiEnabled = !Networking.wifiEnabled }
        Item {
            // fixed, so the sheet stays still while networks come and go
            width: parent.width; height: 9 * 20
            Column {
                Repeater {
                    model: ScriptModel { values: root.nets }
                    LinksRow {
                        required property var modelData
                        name: modelData.name; current: root.current === modelData; on: modelData.connected
                        strength: Theme.gauge(Math.max(0.2, modelData.signalStrength), 5)
                        status: modelData.stateChanging ? "wait" : modelData.connected ? "on" : modelData.known ? "saved" : modelData.security === WifiSecurityType.Open ? "open" : "locked"
                        onPointed: root.at = modelData
                        onUsed: { root.at = modelData; root.use(modelData); }
                        Connections { target: modelData; function onConnectionFailed(reason) { root.note = "Could not join " + Theme.cut(Theme.plain(modelData.name), 24) + "."; } }
                    }
                }
            }
            Label {
                visible: root.nets.length === 0; x: 2 * Theme.cw; y: 2; color: Theme.muted
                text: !root.wifi ? "No Wi-Fi adapter found." : !Networking.wifiEnabled ? "Wi-Fi is off." : "Looking for networks..."
            }
        }
        Item {
            width: parent.width; height: 2 * Theme.ch
            Label { visible: !root.asking; x: 2 * Theme.cw; text: root.note; color: Theme.alert }
            Label { id: ask; visible: !!root.asking; x: 2 * Theme.cw; text: "password for " + Theme.cut(Theme.plain(root.asking?.name ?? ""), 14) + ":"; color: Theme.amber }
            TextInput {
                id: key
                visible: !!root.asking
                x: ask.x + ask.width + Theme.cw; width: parent.width - x; clip: true
                echoMode: TextInput.Password; passwordCharacter: "*"; passwordMaskDelay: 0
                color: Theme.text; font { family: Theme.font; pixelSize: Theme.size; letterSpacing: Theme.track }
                renderType: Text.NativeRendering
                cursorDelegate: Label { text: "_"; color: Theme.amber }
                // handled here, or the same key press would reach the list and ask again
                Keys.onReturnPressed: send()
                Keys.onEnterPressed: send()
                function send() {
                    if (text.length < 8) return;   // Wi-Fi passwords have at least 8 characters
                    const n = root.asking;
                    root.stopAsking();
                    n.connectWithPsk(text);
                    text = "";
                }
                Keys.onEscapePressed: root.stopAsking()
            }
        }

        LinksHead { label: "BLUETOOTH"; on: Sys.adapter?.enabled ?? false; onSwitched: if (Sys.adapter) Sys.adapter.enabled = !Sys.adapter.enabled }
        Repeater {
            model: ScriptModel { values: root.pals }
            LinksRow {
                required property var modelData
                name: modelData.name; current: root.current === modelData; on: modelData.connected
                strength: modelData.batteryAvailable ? Theme.gauge(modelData.battery, 5) : ""
                status: modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting ? "wait" : modelData.connected ? "on" : "saved"
                onPointed: root.at = modelData
                onUsed: { root.at = modelData; root.use(modelData); }
            }
        }
        Label {
            visible: root.pals.length === 0; x: 2 * Theme.cw; color: Theme.muted
            text: !Sys.adapter ? "No Bluetooth adapter found." : Sys.adapter.enabled ? "Nothing paired yet." : "Bluetooth is off."
        }
        Item { width: 1; height: Theme.ch }
        Row {
            x: Theme.cw
            Reading { value: "pair a device"; onClicked: { Ui.close(); Ui.terminal(["bluetui"]); } }
            Reading { value: "network settings"; onClicked: { Ui.close(); Ui.terminal(["nmtui"]); } }
        }
    }
}
