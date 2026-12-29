local module = require("module")

anim_time = .1
panels = { lock = { cmd = "true" }, launcher = { cmd = "true" } }
launcher = { shortcuts = { { "One", "one" }, { "Two", "two" } } }

local pressed
local function keep(sum) pressed = sum end
local events = {}
newm.on("idle", function(event) table.insert(events, event) end)
newm.on("outputs", function() table.insert(events, newm.outputs()[1].name) end)
newm.cancel(newm.after(0, function() error("not to be called") end))
assert(not pcall(newm.on, "nonsense", print))
assert(#newm.outputs() <= 1)
assert(select(2, pcall(newm.sleep, 1)):find("only possible in functions", 1, true))

key_bindings = function(layout)
    assert(layout == newm and require("newm") == newm)
    return { { "L-x", function() end }, { "L-y", function() error("not to be called") end },
        { "L-z", function(callback, x, y) callback(x + y) end, keep, 40, 2 }, { "L-w", keep, { a = 1 } }, { "L-h", newm.move, -1, 0 }, { "L-v",
        function() end, "alone" } }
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

    local before = os.clock()
    newm.sleep(.1)
    local output, status = newm.exec("echo hello; exit 3")
    assert(output == "hello\n" and status == 3)
    local given
    newm.exec("echo callback", function(text) given = text end)
    while not given do newm.sleep(.01) end
    assert(given == "callback\n" and os.clock() - before < .1)
    assert(select(2, pcall(function() newm.sleep(.01) error("after waiting") end)):find("after waiting", 1, true))

    newm.set { focus = { width = 5 } }
    output, status = newm.exec("newmctl -p eval 'anim_time * 10'; newmctl -p eval 'answer = module == nil and 7' && newmctl -p eval 'answer'; newmctl -p eval 'nonsense('")
    assert(output:gsub("%s", "") == "17" and status == 1, output)
    assert(newm.exec("newmctl config | grep focus.width"):find("5"))

    print("STARTED")
    newm.press_binding("L-z")
    assert(pressed == 42)
    local binds = newm.exec("newmctl -p binds")
    assert(binds:find("move -1 0", 1, true) and binds:find("config.lua:%d+ keep 40 2") and binds:find("config.lua:%d+ alone") and binds:find('keep {"a":1}', 1, true), binds)
    newm.update_config()
end

on_reconfigure = function()
    collectgarbage()
    print("RECONFIGURED")
    newm.terminate()
end
