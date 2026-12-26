//@ pragma UseQApplication
//@ pragma IconTheme breeze-dark
//@ pragma Env QS_NO_RELOAD_POPUP=1
import QtQuick
import Quickshell

// Sol: bar, launcher, notifications, volume line and menus for the "sol" rice.
// Three layouts share the same parts; Super+O goes to the next one.
ShellRoot {
    Variants { model: Quickshell.screens; Sky {} }
    Variants { model: Ui.layout === "orbit" ? Quickshell.screens : []; Orbit {} }
    Variants { model: Ui.layout === "chart" ? Quickshell.screens : []; Chart {} }
    Variants { model: Ui.layout === "hidden" ? Quickshell.screens : []; HotEdges {} }
    Variants { model: Quickshell.screens; Flares {} }

    LazyLoader { active: Ui.panel === "launcher"; Launcher {} }
    LazyLoader { active: Ui.panel === "power"; PowerMenu {} }
    LazyLoader { active: Ui.panel === "media"; Media {} }
    LazyLoader { active: Ui.panel === "links"; Links {} }
    LazyLoader { active: Ui.panel === "calendar"; Calendar {} }
    LazyLoader { active: Ui.overview; Overview {} }

    Notices {}
    Osd {}
}
