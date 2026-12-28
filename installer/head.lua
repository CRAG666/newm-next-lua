-- newm configuration, written by the installer (@DATE@) - it is yours now, updates do not touch it.
-- All options are explained in doc/config.md of newm-next-core, all actions in doc/actions.md.
-- Super+Shift+C applies changes.
local terminal = "@TERMINAL@"

wm = {
    enable_xwayland = true,
    xkb_layout = "@XKB_LAYOUT@",
    xkb_variant = "@XKB_VARIANT@",
    -- xkb_options = "caps:escape",
}

-- Outputs are placed automatically unless configured, e.g.
-- outputs = { { name = "eDP-1", scale = 1.5, pos_x = 0, pos_y = 0 } }

background = { depth = 1 } -- path = .. for a wallpaper of your own
anim_time = .4
anim_curve = "snappy" -- or "jelly", "spring", "ease-out", "ease-in-out", "linear"

view = {
    corner_radius = 12,
    shadow = { enabled = true, size = 14, offset = { 0, 4 }, color = "#00000090" },
}

-- Around the window in use
focus = {
    color = "#5cc8c0cc",
    -- gradient = { primary = "#5cc8c0ff", secondary = "#a070ffff", angle = 45, loop = false }, -- loop = true turns it all the time
    -- reactive = false, -- true to have the border light up where the cursor gets close
}
blend_time = .5

-- Only a password unlocks the screen, not "newmctl unlock"
enable_unlock_command = false

local backlight = newm.backlight { anim_time = .3 }
energy = {
    idle_times = { 300, 600, 1800 }, -- seconds until dim, lock, suspend
    idle_callback = backlight.callback,
}

key_bindings = {
    { "L-Return", function() newm.spawn(terminal) end },
    { "L-q", newm.close_focused_view },
    { "L-f", newm.toggle_fullscreen },
    { "L-v", newm.toggle_focused_view_floating },
    { "L-", newm.toggle_overview }, -- Super on its own

    { "L-Tab", function() newm.move_next_view(1) end },
    { "L-g", newm.group_focused_view }, -- A block of its own
    { "L-G", newm.dissolve_focused_block },
    { "L-z", newm.go_to_next_block },

    { "L-u", function() newm.basic_scale(1) end },
    { "L-n", function() newm.basic_scale(-1) end },

    { "L-p", newm.ensure_locked },
    { "L-C", newm.update_config },
    { "L-P", newm.terminate },
}

local function bind(keys, action)
    table.insert(key_bindings, { keys, action })
end

local directions = {
    { keys = { "h", "Left" }, di = -1, dj = 0 },
    { keys = { "j", "Down" }, di = 0, dj = 1 },
    { keys = { "k", "Up" }, di = 0, dj = -1 },
    { keys = { "l", "Right" }, di = 1, dj = 0 },
}
for _, direction in ipairs(directions) do
    local di, dj = direction.di, direction.dj
    for _, key in ipairs(direction.keys) do
        bind("L-" .. key, function() newm.move(di, dj) end)
        bind("L-S-" .. key, function() newm.move_focused_view(di, dj) end)
        bind("L-C-" .. key, function() newm.resize_focused_view(di, dj) end)
    end
end

