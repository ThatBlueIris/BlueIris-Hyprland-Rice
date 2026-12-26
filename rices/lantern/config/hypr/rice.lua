-- Lantern: overrides the look set in hyprland.lua
hl.config({
    general = {
        gaps_in = 6, gaps_out = 12, border_size = 2,
        col = { active_border = "rgba(f07a3cff)", inactive_border = "rgba(4b494bff)" },
    },
    decoration = {
        rounding = 0,
        -- hard offset shadow, like the black outlines in the wallpaper
        shadow = { enabled = true, range = 1, render_power = 1, sharp = true, offset = {6, 6}, color = "rgba(0c1611ff)" },
        blur = { enabled = false },
    },
})
-- workspaces are stacked in the bar, so they move vertically
hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slidevert" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slidevert" })
hl.layer_rule({ name = "lantern-drawer", match = { namespace = "rofi" }, animation = "slide left" })
-- window opacity also fades the border, which made Dolphin's a duller orange than the rest
hl.window_rule({ name = "lantern-dolphin", match = { class = "org.kde.dolphin" }, opacity = "1.0 1.0" })
