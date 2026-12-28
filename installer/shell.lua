-- Desktop shell - its settings are in shell.json, next to this file
local shell = "@SHELL@"

panels = {
    bar = { cmd = "quickshell -p " .. shell .. "/shell.qml", namespace = "newm-shell-bar" },
    lock = { cmd = "quickshell -p " .. shell .. "/lock.qml", w = 1, h = 1, corner_radius = 0 },
    -- Five finger swipe
    launcher = { action = function() newm.emit("launcher") end },
}

bind("L-space", function() newm.emit("launcher") end)
bind("L-a", function() newm.emit("panel") end)
bind("XF86AudioRaiseVolume", function() newm.emit("volume", .05) end)
bind("XF86AudioLowerVolume", function() newm.emit("volume", -.05) end)
bind("XF86AudioMute", function() newm.emit("volume", "mute") end)
bind("XF86MonBrightnessUp", function() newm.emit("brightness", .05) end)
bind("XF86MonBrightnessDown", function() newm.emit("brightness", -.05) end)
