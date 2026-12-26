-- Kronii: overrides the look set in hyprland.lua. Gold is metal, blue is light: only the active window is lit.
hl.config({
    general = {
        gaps_in = 6, gaps_out = { top = 16, right = 12, bottom = 12, left = 12 }, border_size = 2,
        col = { inactive_border = "rgba(6f5a38ff)" },
    },
    decoration = {
        rounding = 10,
        shadow = { enabled = true, range = 12, render_power = 3, color_inactive = "rgba(03030588)" },
        blur = { enabled = true, size = 6, passes = 3, vibrancy = 0.2 },
    },
})

-- The active window has a blue light and a gold one across from it, with dim metal between them.
-- They go round once a minute: the blue one is where the second hand of a clock would be.
-- Hyprland's own "loop" is not used: it redraws 60 times a second and skips windows opened before it was on.
local STEP = 100   -- milliseconds between moves
local function light(angle)
    hl.config({
        general = { col = { active_border = { colors = { "rgba(33ccffff)", "rgba(33ccffff)", "rgba(4a4a5cff)", "rgba(d8ab62ff)", "rgba(f0c983ff)" }, angle = angle } } },
        decoration = { shadow = { color = { colors = { "rgba(33ccff26)", "rgba(33ccff1e)", "rgba(03030510)", "rgba(d8ab621e)", "rgba(f0c98326)" }, angle = angle } } },
    })
end
-- Moving them costs power, so on battery they stay put
local function plugged()
    local file = io.open("/sys/class/power_supply/ACAD/online")
    if not file then return true end
    local online = file:read(1)
    file:close()
    return online ~= "0"
end
local second, steps, moving = 0, 0, true
local function tick()
    local now = os.time()
    if now ~= second then second, steps, moving = now, 0, plugged() else steps = steps + 1 end
    if moving then light((90 + (now % 60 + math.min(steps * STEP / 1000, 0.95)) * 6) % 360) end
end
light(90)
hl.timer(tick, { timeout = STEP, type = "repeat" })
-- the colours change all the time now, so fading between them would only smear the movement
hl.animation({ leaf = "border", enabled = false })
hl.animation({ leaf = "fadeShadow", enabled = false })

-- numerals sit side by side, so workspaces move sideways
hl.animation({ leaf = "workspaces",    enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide" })
hl.layer_rule({ name = "kronii-drawer", match = { namespace = "rofi" }, animation = "slide top" })
-- window opacity also fades the border
hl.window_rule({ name = "kronii-dolphin", match = { class = "org.kde.dolphin" }, opacity = "1.0 1.0" })
