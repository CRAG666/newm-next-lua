local module = require("module")

anim_time = .1
panels = { lock = { cmd = "true" }, launcher = { cmd = "true" } }
launcher = { shortcuts = { { "One", "one" }, { "Two", "two" } } }

key_bindings = function(layout)
    assert(layout == newm and require("newm") == newm)
    return { { "L-x", function() end }, { "L-y", function() error("not to be called") end } }
end

on_startup = function()
    assert(module.answer == 42)
    assert(newm.is_locked() == false)
    assert(math.type(newm.get_active_workspace()) == "integer")
    assert(#newm.views() == 0 and newm.find_focused_view() == nil)

    local ok, message = pcall(function() return newm.nonsense end)
    assert(not ok and message:find("there is no newm.nonsense", 1, true))
    ok, message = pcall(newm.focus_view, 77)
    assert(not ok and message:find("Unknown view", 1, true))

    local wob = newm.wob("cat > /dev/null")
    wob.display(.5)
    wob:display(.5)
    local shown
    newm.pactl_mute(99, function(value) shown = value end)
    assert(shown == 0)

    -- SIGINT, SIGPIPE and SIGTERM have to work in whatever is started from here
    for line in io.popen("grep -E 'Sig(Blk|Ign)' /proc/self/status"):lines() do
        assert(tonumber(line:match("%x+$"), 16) & 0x5002 == 0, line)
    end

    print("STARTED")
    newm.update_config()
end

on_reconfigure = function()
    collectgarbage()
    print("RECONFIGURED")
    newm.terminate()
end
