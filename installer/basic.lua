-- These have to be started in a terminal which stays in the process started and gets the keyboard while locked
panels = {
    lock = { cmd = "@PANEL_RUN@ @BIN@/newm-panel lock" },
    launcher = { cmd = "@PANEL_RUN@ @BIN@/newm-panel launcher" },
    top_bar = { native = {
        enabled = true, font = "monospace",
        texts = function() return { os.getenv("USER") or "", os.date("%c") } end,
    } },
    bottom_bar = { native = { enabled = true, font = "monospace", texts = function() return { "newm" } end } },
}

bind("L-space", newm.enter_launcher_overlay)
bind("XF86AudioRaiseVolume", function() newm.spawn("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+") end)
bind("XF86AudioLowerVolume", function() newm.spawn("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") end)
bind("XF86AudioMute", function() newm.spawn("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") end)
bind("XF86MonBrightnessUp", function() backlight.set(backlight.get() + .05) end)
bind("XF86MonBrightnessDown", function() backlight.set(backlight.get() - .05) end)
