pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// What is open, and which layout is in use
Singleton {
    id: root
    readonly property var layouts: ["orbit", "chart", "hidden"]
    readonly property string layout: layouts.includes(saved.layout) ? saved.layout : "orbit"
    property string panel: ""          // "", launcher, power, calendar, media, links
    property bool byEdge: false        // the pointer opened it, so it closes when the pointer leaves
    property bool overview: false
    readonly property bool open: panel !== "" || overview
    property real closedAt: 0
    onOpenChanged: if (!open) closedAt = Date.now()
    property bool ready: false
    property bool solLit: false        // the scratchpad (Super+S) is open
    property alias launches: saved.launches

    signal message(string label, string value)

    function fromEdge(name) { if (panel === "" && !overview) { byEdge = true; panel = name; } }
    function toggle(name) { overview = false; byEdge = false; panel = panel === name ? "" : name; }
    function close() { panel = ""; overview = false; }
    function toggleOverview() { panel = ""; overview = !overview; }
    function setLayout(name) {
        if (!layouts.includes(name)) return;
        close();
        saved.layout = name;
        message("LAYOUT", name);
    }
    function nextLayout() { setLayout(layouts[(layouts.indexOf(layout) + 1) % layouts.length]); }
    function countLaunch(id) {
        const l = Object.assign({}, saved.launches);
        l[id] = (l[id] || 0) + 1;
        saved.launches = l;
    }

    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    function goTo(id) { Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })"); }
    // From the map: when a sheet with the keyboard closes, Hyprland focuses the last window again and goes back
    // to its workspace, so the switch has to come after that
    function closeAndGoTo(id) { close(); leave.to = id; leave.restart(); }
    Timer { id: leave; property int to: 1; interval: 80; onTriggered: root.goTo(to) }
    function workspace(id) { return Hyprland.workspaces.values.find(w => w.id === id) ?? null; }
    function run(cmd) { Quickshell.execDetached(cmd); }
    function terminal(cmd) { run(["kitty", "-e"].concat(cmd)); }

    FileView {
        path: Quickshell.statePath("sol.json")
        blockLoading: true
        printErrors: false
        onAdapterUpdated: writeAdapter()
        JsonAdapter {
            id: saved
            property string layout: "orbit"
            property var launches: ({})
        }
    }

    Timer { running: true; interval: 1500; onTriggered: root.ready = true }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activespecial") root.solLit = event.data.split(",")[0] !== "";
            if (/^(openwindow|closewindow|movewindow|changefloatingmode|fullscreen|workspace|configreloaded|togglegroup|moveintogroup|moveoutofgroup)/.test(event.name)) soon.restart();
        }
    }

    // Window positions for the typed frames. Resizing and splitting send no event, so look now and then as well.
    Timer { id: soon; interval: 30; onTriggered: Hyprland.refreshToplevels() }
    Timer { running: true; repeat: true; interval: 600; triggeredOnStart: true; onTriggered: Hyprland.refreshToplevels() }

    GlobalShortcut { name: "launcher"; description: "Find an app"; onPressed: root.toggle("launcher") }
    GlobalShortcut { name: "power"; description: "Power menu"; onPressed: root.toggle("power") }
    GlobalShortcut { name: "calendar"; description: "Calendar"; onPressed: root.toggle("calendar") }
    GlobalShortcut { name: "media"; description: "Music"; onPressed: root.toggle("media") }
    GlobalShortcut { name: "links"; description: "Wi-Fi and Bluetooth"; onPressed: root.toggle("links") }
    GlobalShortcut { name: "layout"; description: "Next layout"; onPressed: root.nextLayout() }
    GlobalShortcut { name: "overview"; description: "All workspaces"; onPressed: root.toggleOverview() }

    IpcHandler {
        target: "sol"
        function layout(name: string): void { root.setLayout(name); }
        function open(name: string): void { root.toggle(name); }
        function overview(): void { root.toggleOverview(); }
        function close(): void { root.close(); }
        function say(label: string, value: string): void { root.message(label, value); }
        function current(): string { return root.layout; }
        function shown(): string { return root.overview ? "map" : root.panel; }
    }
}
