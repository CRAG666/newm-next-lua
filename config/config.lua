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
    { "L-h", newm.move, -1, 0 },
    { "L-j", newm.move, 0, 1 },
    { "L-k", newm.move, 0, -1 },
    { "L-l", newm.move, 1, 0 },
    { "L-u", newm.basic_scale, 1 },
    { "L-n", newm.basic_scale, -1 },
    { "L-t", newm.move_in_stack, 1 },

    { "L-H", newm.move_focused_view, -1, 0 },
    { "L-J", newm.move_focused_view, 0, 1 },
    { "L-K", newm.move_focused_view, 0, -1 },
    { "L-L", newm.move_focused_view, 1, 0 },

    { "L-C-h", newm.resize_focused_view, -1, 0 },
    { "L-C-j", newm.resize_focused_view, 0, 1 },
    { "L-C-k", newm.resize_focused_view, 0, -1 },
    { "L-C-l", newm.resize_focused_view, 1, 0 },

    { "L-Return", newm.spawn, "alacritty" },
    { "L-q", newm.close_focused_view },

    { "L-p", newm.ensure_locked, true, true },
    { "L-P", newm.terminate },
    { "L-C", newm.update_config },

    { "L-f", newm.toggle_fullscreen },
    { "L-", newm.toggle_overview },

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
