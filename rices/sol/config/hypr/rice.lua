-- Sol: overrides the look set in hyprland.lua
hl.config({
    general = {
        -- The shell types the borders of tiled windows into these gaps (shell/WindowFrames.qml)
        gaps_in = 8, gaps_out = 16, border_size = 0,
        col = { active_border = "rgba(f2b04bff)", inactive_border = "rgba(3a3a3aff)" },
    },
    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
})
-- the planets stand in a row, so workspaces move sideways
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "slide" })
hl.layer_rule({ name = "sol-sky", match = { namespace = "sol-sky" }, no_anim = true })
hl.window_rule({ name = "sol-dolphin", match = { class = "org.kde.dolphin" }, opacity = "1.0 1.0" })

-- floating windows can lie on top of others, where typed frames would be hidden
hl.window_rule({ name = "sol-floating", match = { float = true }, border_size = 1 })

-- The shell in rices/sol/shell takes over the menu key and adds a few of its own
hl.unbind("SUPER + R")
hl.bind("SUPER + R",      hl.dsp.global("quickshell:launcher"))
hl.bind("SUPER + TAB",    hl.dsp.global("quickshell:overview"))
hl.bind("SUPER + O",      hl.dsp.global("quickshell:layout"))
hl.bind("SUPER + N",      hl.dsp.global("quickshell:dismiss"))
hl.bind("SUPER + C",      hl.dsp.global("quickshell:calendar"))
hl.bind("SUPER + U",      hl.dsp.global("quickshell:media"))
hl.bind("SUPER + W",      hl.dsp.global("quickshell:links"))
hl.bind("SUPER + ESCAPE", hl.dsp.global("quickshell:power"))

-- Super+A: the whole screen in characters, whatever is on it. Screenshots do not include it.
local whole = false
hl.bind("SUPER + A", function()
    whole = not whole
    hl.config({ decoration = { screen_shader = whole and os.getenv("HOME") .. "/.config/rices/sol/assets/ascii-screen.glsl" or "" } })
end)
