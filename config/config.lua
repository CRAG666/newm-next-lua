-- Used as long as there is no ~/.config/newm/config.lua. Every key is explained in
-- newm-next-core/doc/config.md, everything newm.<action> can do in newm-next-core/doc/actions.md

outputs = {
    { name = "eDP-1" },
    { name = "virt-1", pos_x = -1280, pos_y = 0, width = 1280, height = 720 },
}

local wob = newm.wob("wob -a bottom -M 100")
local backlight = newm.backlight { anim_time = 1, display = wob }
local keyboard_light = newm.backlight { args = "--device='*::kbd_backlight'", anim_time = 1, display = wob }

key_bindings = {
    { "L-h", function() newm.move(-1, 0) end },
    { "L-j", function() newm.move(0, 1) end },
    { "L-k", function() newm.move(0, -1) end },
    { "L-l", function() newm.move(1, 0) end },
    { "L-u", function() newm.basic_scale(1) end },
    { "L-n", function() newm.basic_scale(-1) end },
    { "L-t", function() newm.move_in_stack(1) end },

    { "L-H", function() newm.move_focused_view(-1, 0) end },
    { "L-J", function() newm.move_focused_view(0, 1) end },
    { "L-K", function() newm.move_focused_view(0, -1) end },
    { "L-L", function() newm.move_focused_view(1, 0) end },

    { "L-C-h", function() newm.resize_focused_view(-1, 0) end },
    { "L-C-j", function() newm.resize_focused_view(0, 1) end },
    { "L-C-k", function() newm.resize_focused_view(0, -1) end },
    { "L-C-l", function() newm.resize_focused_view(1, 0) end },

    { "L-Return", function() newm.spawn("alacritty") end },
    { "L-q", function() newm.close_focused_view() end },

    { "L-p", function() newm.ensure_locked(true, true) end },
    { "L-P", function() newm.terminate() end },
    { "L-C", function() newm.update_config() end },

    { "L-f", function() newm.toggle_fullscreen() end },
    { "L-", function() newm.toggle_overview() end },

    { "XF86MonBrightnessUp", function() backlight.set(backlight.get() + .1) end },
    { "XF86MonBrightnessDown", function() backlight.set(backlight.get() - .1) end },
    { "XF86KbdBrightnessUp", function() keyboard_light.set(keyboard_light.get() + .1) end },
    { "XF86KbdBrightnessDown", function() keyboard_light.set(keyboard_light.get() - .1) end },
    { "XF86AudioRaiseVolume", function() newm.pactl_volume(0, 5, wob) end },
    { "XF86AudioLowerVolume", function() newm.pactl_volume(0, -5, wob) end },
    { "XF86AudioMute", function() newm.pactl_mute(0, wob) end },
}

panels = {
    top_bar = {
        native = {
            enabled = true,
            texts = function() return { os.getenv("USER") or "", os.date("%c") } end,
        },
    },
    bottom_bar = {
        native = {
            enabled = true,
            texts = function() return { "newm", _VERSION } end,
        },
    },
}

-- What newm-panel offers
launcher = {
    entries = {
        Terminal = "alacritty",
        Firefox = "firefox",
    },
    shortcuts = {
        { "Terminal", "alacritty" },
        { "Firefox", "firefox" },
    },
}

energy = {
    idle_callback = backlight.callback,
}
