---@meta
-- For lua-language-server: completes and checks config.lua, see README.md. Not read by newm itself.
-- Explained in doc/config.md and doc/actions.md of newm-next-core

---@alias newm.color string|number[] `"#RRGGBB"`, `"#RRGGBBAA"` or `{ r, g, b, a }` from 0 to 1
---@alias newm.idle "active"|"idle"|"idle-lock"|"idle-presuspend"|"idle-suspend"|"lock"|"sleep"|"wakeup"
---@alias newm.event "window_open"|"window_close"|"window_focus"|"window_title"|"window_urgent"|"fullscreen"|"outputs"|"lid"|"lock"|"unlock"|"idle"
---@alias newm.display newm.wob_object|fun(value: number)

---@class newm.binding
---@field [1] string Keys: `"L-S-Return"`, L is Super, A is Alt, C is Ctrl, S is Shift. `"L-w h"` one after the other
---@field [2] function
---@field [3]? any Arguments of the function, any number of them

---@class newm.window
---@field id integer
---@field title string
---@field app_id string
---@field pid integer
---@field focused boolean
---@field tiled boolean
---@field workspace integer
---@field block? integer
---@field block_name? string
---@field i number Column, or position in tiles if floating
---@field j number Row, or position in tiles if floating
---@field w number In tiles, or in pixels if floating
---@field h number In tiles, or in pixels if floating
---@field marks string[]
---@field scratchpad boolean Belongs to the scratchpad
---@field hidden boolean In there right now
---@field pinned? "left"|"right"

---@class newm.place What `newm.arrange` changes, a window as given by `newm.views` is one as well
---@field id integer
---@field tiled? boolean
---@field workspace? integer
---@field i? number
---@field j? number
---@field w? number
---@field h? number

---@class newm.workspace
---@field id integer
---@field name string
---@field active boolean
---@field outputs string[]
---@field windows integer[]
---@field i number What is visible: The first column
---@field j number .. the first row
---@field size number .. and how many of them
---@field overview boolean
---@field fullscreen boolean

---@class newm.screen
---@field name string
---@field description string `"<make> <model> <serial>"`
---@field x integer
---@field y integer
---@field width integer
---@field height integer
---@field scale number
---@field workspace integer

---@class newm.candidate What `view.rules` is given
---@field id integer
---@field app_id string
---@field title string
---@field role? string
---@field pid integer
---@field is_xwayland boolean
---@field is_floating boolean
---@field panel? string
---@field parent? integer

---@class newm.rules
---@field float? boolean
---@field float_size? number[]|false Pixels, or up to 1 a part of the output
---@field float_pos? number[] Center, from 0 to 1
---@field opacity? number
---@field shadow? boolean
---@field blur? { radius: integer, passes: integer }

---@class newm.output.background
---@field path? string|false
---@field anim? boolean

---@class newm.output
---@field name? string Connector, `"<make> <model> <serial>"` or `"*"`, see `newm.outputs()`. The last one which matches counts
---@field mode? string `"2560x1440@165Hz"`, instead of `width`, `height` and `mHz`
---@field adaptive_sync? boolean Variable refresh rate, if the output is able to. Default `false`
---@field icc? string Path of a color profile of this output
---@field supersample? number Clients draw larger by this factor (up to 4) and are scaled down. Default `1`
---@field low_latency? boolean Wait before drawing until shortly before the next refresh. Default `false`
---@field enabled? boolean
---@field scale? number HiDPI scale of output, by default according to the size of its pixels
---@field width? integer Output width (or zero to use preferred). Default `0`
---@field height? integer Output height (or zero to use preferred). Default `0`
---@field mHz? integer Output refresh rate in milli Hertz (or zero to use preferred). Default `0`
---@field pos_x? integer Output position x in layout (or None to be placed automatically)
---@field pos_y? integer Output position y in layout (or None to be placed automatically)
---@field transform? integer Rotation of the screen (see Config: Transform below this section). Default `0`
---@field anim? boolean Enable or disable most animations on this output (useful for virtual outputs). Default `true`
---@field background? newm.output.background

---@class newm.pointer
---@field accel_profile? "flat"|"adaptive"
---@field accel_speed? number From -1 to 1
---@field natural_scroll? boolean
---@field tap_to_click? boolean
---@field middle_emulation? boolean Both buttons are the middle one
---@field disable_while_typing? boolean

---@class newm.wm
---@field enable_xwayland? boolean X11 programs, `Xwayland` is started with the first and ends after the last one. Default `true`
---@field xkb_model? string Keyboard model (`xkb`)
---@field xkb_layout? string Keyboard layout (`xkb`)
---@field xkb_variant? string Keyboard variant (`xkb`)
---@field xkb_options? string Keyboard options (`xkb`)
---@field repeat_rate? number Repetitions per second of a key held down, `0` for none. Default `25`
---@field repeat_delay? number Milliseconds until they start. Default `600`
---@field xcursor_theme? string `XCursor` theme (if not set, read from; if set, exported to `XCURSOR_THEME`)
---@field xcursor_size? number `XCursor` size (if not set, read from; if set, exported to `XCURSOR_SIZE`). Default `24`
---@field tap_to_click? boolean On touchpads use tap for click enter. Default `true`
---@field natural_scroll? boolean On touchpads and mice use natural scrolling. Default `true`
---@field touchpad? newm.pointer Settings just for touchpads
---@field mouse? newm.pointer The same for everything else moving the pointer
---@field hide_cursor_while_typing? boolean Hide the cursor when a key is pressed until it is moved. Default `false`
---@field focus_follows_mouse? boolean `Focus` window upon mouse enter. Default `true`
---@field focus_on_enter_only? boolean
---@field constrain_popups_to_toplevel? boolean Try to keep popups contrained within their window. Default `false`
---@field encourage_csd? boolean Encourage clients to show client-side-decorations (see `wlr_server_decoration_manager`). Default `true`
---@field resize_blend_time? number Seconds to blend from the old into the new contents of a window when its size is adjusted during an animation (`0` to switch at once). Default `0.15`
---@field texture_shaders? string Shaders to use for texture rendering (see `src/wm/shaders/texture`). Default `basic`
---@field renderer_mode? "newm"|"wlr" Renderer mode, `newm` (the one of newm, needed for blur), `wlr` (the one of wlroots). Default `newm`
---@field debug? boolean Loglevel debug plus output debug information to stdout on every F1 press. Default `false`

---@class newm.interpolation
---@field size_adjustment? number When window size adjustments of windows (slow) happen during gestures and animations, let them take place at the middle (`.5`) or closer to start / end (`.1` / `.9` e.g.). Default `.5`

---@class newm.camera
---@field enabled? boolean Pull back the camera when moving further than one screen. Default `true`
---@field strength? number How far to pull back, for each additional screen on the way. Default `.35`
---@field min_scale? number Windows do not get any smaller than this meanwhile. Default `.45`
---@field slowdown? number How much more time to take for longer ways. Default `.25`

---@class newm.energy
---@field idle_times? number[] Times to dim, lock and suspend, empty list disables energy management. Default `[120, 300, 600]`
---@field idle_callback? fun(event: newm.idle) Callback called with events `"lock", "idle", "idle-lock", "idle-presuspend", "idle-suspend", "active", "sleep", "wakeup"` to e.g. adjust backlight. Called once for each change
---@field suspend_command? string|false Command called to suspend after `idle_times[2]` has passed, `false` for none. Default `systemctl suspend`

---@class newm.background
---@field path? string|false Path to background image, `false` for none. By default the one coming with newm
---@field anim? boolean Prevent (`false`) background movement. Default `true`
---@field time_scale? number Time scale of background movement. Default `0.15`
---@field depth? number About `1` to have the wallpaper far away behind the wall, moving along just a little (`0` to disable). `background.anim` does not matter then. Default `0`

---@class newm.view.shadow
---@field enabled? boolean Shadows below windows (for a single window see `view.rules`). Default `true`
---@field size? number Extent of the shadow (pixels). Default `14`
---@field offset? number[] Position of the shadow relative to the window (pixels). Default `(0, 4)`
---@field color? newm.color Color of the shadow, `#RRGGBBAA`. Default `#00000090`

---@class newm.view.ssd
---@field enabled? boolean Enable SSD drawing. Default `true`
---@field width? number Width in pixels. Default `2`
---@field color? newm.color Color of the border. Default `#BEBEBEFF`

---@class newm.view
---@field corner_radius? number Corner radius of views (0 to disable). Default `12`
---@field padding? number Padding around windows in normal mode (pixels). Default `6`
---@field fullscreen_padding? number Padding around windows when they are in fullscreen (pixels). Default `0`
---@field border_ws_switch? number Amount of pixels a view, which is currently being moved, has to reach into a new output to be switched over to this new output. Default `10.`
---@field rules? fun(window: newm.candidate): newm.rules? Set rules based on a view (e.g. based on `view.app_id`): Return a dict with all rules set (see below for possible rules).
---@field floating_min_size? boolean Try to open floating views in their minimal size instead of their preferred one. This doesn't always work as not all view report minimal size. Default `true`
---@field accept_fullscreen? boolean Set a view to fullscreen, if it requests so, setting this to `false` will leave a view in its tile while the view thinks it is in fullscreen mode, which might be desirable. Default `true`
---@field send_fullscreen? boolean Let clients know when they are set to fullscreen (which leads to them adjusting, e.g. YouTube fullscreen). Default `true`
---@field sticky_fullscreen? boolean
---@field shadow? newm.view.shadow
---@field ssd? newm.view.ssd

---@class newm.focus.gradient
---@field primary? newm.color Primary color of the gradient for the focus highlight
---@field secondary? newm.color Secondary color of the gradient for the focus hightlight
---@field angle? number Angle (in deg) that will be applied to the gradient. Default `0`
---@field turn? number The gradient turns by this angle (in deg) when the focus changes, `0` to disable. Default `180`
---@field turn_time? number Seconds it takes to do so. Default `0.8`
---@field loop? boolean The gradient turns all the time (it pauses after two minutes without any input). Default `false`
---@field loop_time? number Seconds for a whole turn, below 0 the other way round. Default `6`

---@class newm.focus
---@field enabled? boolean Enable the fous highlight. Default `true`
---@field distance? number Distance to the window. Default `4`
---@field width? number Width of the border. Default `2`
---@field anim_time? number Timescale of this animation. Default `0.3`
---@field animate_on_change? boolean Show an animation when focus changes. Default `false`
---@field color? newm.color Color of the focus highlight. Default `#19CEEB55`
---@field gradient? newm.focus.gradient
---@field reactive? boolean The border lights up where the cursor gets close to it, with or without a gradient. Default `false`
---@field reactive_distance? number Pixels from which on it does. Default `200`
---@field reactive_strength? number `0.5` is subtle, `2` a lot. Default `1`

---@class newm.blocks
---@field far? number Showing at least this many tiles per row, blocks are focused and moved instead of windows, see Blocks. Default `3`
---@field colors? newm.color[] Colors of new blocks, one after the other. `newmctl color-block '#ff8800'` changes a single one. Default `6 colors`
---@field window_scale? number Size of the windows within a block seen from afar, leaves some space around them. Default `.82`
---@field gap? number Space between blocks (pixels). Default `8`
---@field width? number Width of the frame (pixels), `0` for none. Default `3`
---@field radius? number Radius of its corners. Default `16`
---@field fill? number Opacity of the area behind the windows in the overview, `0` for none. Default `.75`
---@field tint? number How colorful this area is, `0` is black, `1` the color of the frame. Default `.45`
---@field inactive? number Opacity of blocks other than the focused one. Default `.7`
---@field nearby? number Opacity of the frames from nearby, by default they are only visible from afar. Default `0`
---@field label? "left"|"center"|"right" Position of the name, `'left'`, `'center'` or `'right'`. Default `center`
---@field font? string Font of the name. Default `Inter'`, `17`
---@field font_size? number Font of the name. Default `Inter'`, `17`

---@class newm.scratchpad
---@field w? number Size of windows moved there, as part of the screen. Floating ones keep theirs. Default `.6`
---@field h? number Default `.7`
---@field minimize? boolean Windows minimizing themselves go there. Default `false`

---@class newm.jump
---@field keys? string Keys for the labels, at least two. Default `asdfghjkl`
---@field color? newm.color `#00000000` for nothing but the text. Default `#19CEEBF0`
---@field text_color? newm.color By default dark or white, whichever is readable on `color`
---@field font? string Default `Inter`
---@field font_size? number Default `28`
---@field radius? number Radius of the corners (pixels), `0` for none. By default as round as possible

---@class newm.gestures.c
---@field enabled? boolean Enable c gestures. Default `true`
---@field scale_px? number Scaling of c gestures (just experiment with it). Default `800.`

---@class newm.gestures.dbus
---@field enabled? boolean Allow DBus gestures. Default `true`

---@class newm.gestures.pyevdev
---@field enabled? boolean Read the touchpad directly (very much encouraged!). Default `false`
---@field two_finger_min_dist? number Experiment with this. Default `.1`
---@field validate_threshold? number Experiment with this. Default `.02`

---@class newm.gestures
---@field lp_freq? number
---@field lp_inertia? number
---@field c? newm.gestures.c
---@field dbus? newm.gestures.dbus
---@field pyevdev? newm.gestures.pyevdev

---@class newm.gesture_bindings
---@field move_resize? string[] Bindings for moving (second in tuple) and resizing (third in tuple) a view. Default `("L", "move-1", "swipe-2")`
---@field swipe? string[] Binding to swipe between tiles. Default `(None, "swipe-3")`
---@field swipe_to_zoom? string[] Binding to zoom in and out. Default `(None, "swipe-4")`
---@field launcher? string[] Binding which slides in the launcher panel. Default `(None, "swipe-5")`

---@class newm.grid
---@field time_scale? number
---@field throw_ps? number[]
---@field min_dist? number

---@class newm.move
---@field grid_ovr? number
---@field grid_m? number

---@class newm.resize
---@field grid_ovr? number
---@field grid_m? number
---@field hyst? number

---@class newm.move_resize
---@field gesture_factor? number

---@class newm.swipe
---@field lock_dist? number
---@field gesture_factor? number
---@field grid_ovr? number
---@field grid_m? number

---@class newm.swipe_zoom
---@field grid_ovr? number
---@field grid_m? number
---@field hyst? number
---@field gesture_factor? number

---@class newm.panels.lock
---@field cmd? string|false Command to start lock panel, `false` for none. Default `alacritty -e newm-panel lock`
---@field action? string|fun() Command or function (getting the layout) which locks instead, e.g. `"swaylock"`. See components
---@field cwd? string Working directory for corresponding command
---@field w? number Lock panel: width (`1.0` is full width). Default `0.7`
---@field h? number Lock panel: height (`1.0` is full height). Default `0.6`
---@field corner_radius? number Lock panel: corner radius (pixel). Default `50`

---@class newm.panels.launcher
---@field cmd? string|false Command to start launcher panel, `false` for none. See components. Default `alacritty -e newm-panel launcher`
---@field cwd? string Working directory for corresponding command
---@field w? number Launcher panel: width (`1.0` is full width). Default `0.8`
---@field h? number Launcher panel: height (`1.0` is full height). Default `0.8`
---@field corner_radius? number Launcher panel: corner radius (pixel). Default `0`
---@field gesture_factor? number Higher number means less movement with 5 fingers is necessary to open launcher panel. Default `200`
---@field action? string|fun() Command or function (getting the layout) used instead of the launcher panel

---@class newm.panels.bar
---@field cmd? string|false Command to start top and bottom bars (e.g. `waybar`)
---@field cwd? string Working directory for corresponding command
---@field namespace? string If set, only layer surfaces with this namespace are the bar, others of the same process are not
---@field visible_normal? boolean Should the bars be visible in normal mode (or only if the overview is shown)?. Default `true`
---@field visible_fullscreen? boolean Should the bars be visible in fullscreen mode?. Default `false`

---@class newm.panels.top_bar.native
---@field enabled? boolean Enable native top bar. Default `false`
---@field height? number Height of native top bar. Default `20`
---@field font? string Font for native top bar. Default `Source Code Pro for Powerline`
---@field font_size? number Font size for native top bar. Default `12`
---@field texts? string[]|fun(): string[] Function called each time top bar is rendered producing the text to render

---@class newm.panels.top_bar
---@field cmd? string|false Command to start top bar (if not started by `bar` command or native bar in use)
---@field cwd? string Working directory for corresponding command
---@field visible_normal? boolean Analogous to `panels.bar.visible_normal`. Default `true`
---@field visible_fullscreen? boolean Analogous to `panels.bar.visible_fullscreen`. Default `false`
---@field native? newm.panels.top_bar.native

---@class newm.panels.bottom_bar.native
---@field enabled? boolean Enable native bottom bar. Default `false`
---@field height? number Height of native bottom bar. Default `20`
---@field font? string Font for native bottom bar. Default `Source Code Pro for Powerline`
---@field font_size? number Font size for native bottom bar. Default `12`
---@field texts? string[]|fun(): string[] Function called each time bottom bar is rendered producing the text to render

---@class newm.panels.bottom_bar
---@field cmd? string|false Command to start bottom bar (if not started by `bar` command or native bar in use)
---@field cwd? string Working directory for corresponding command
---@field visible_normal? boolean Analogous to `panels.bar.visible_normal`. Default `true`
---@field visible_fullscreen? boolean Analogous to `panels.bar.visible_fullscreen`. Default `false`
---@field native? newm.panels.bottom_bar.native

---@class newm.panels
---@field lock? newm.panels.lock
---@field launcher? newm.panels.launcher
---@field bar? newm.panels.bar
---@field top_bar? newm.panels.top_bar
---@field bottom_bar? newm.panels.bottom_bar

---@class newm.launcher
---@field entries? table<string, string> Name to command, found by typing a part of the name
---@field shortcuts? string[][] List of `(name, command)`, started by the keys 1, 2, ..

---@class newm.options What `newm.set` accepts
---@field outputs? newm.output[]
---@field wm? newm.wm
---@field key_bindings? newm.binding[]|table<string, function>|fun(): newm.binding[]
---@field on_startup? fun()
---@field on_reconfigure? fun()
---@field synchronous_update? fun()
---@field greeter_user? string
---@field lock_on_wakeup? boolean
---@field enable_unlock_command? boolean
---@field anim_time? number
---@field blend_time? number
---@field anim_curve? "snappy"|"jelly"|"ease-out"|"ease-in-out"|"linear"|"spring"|number[]|fun(progress: number): number
---@field anim_squash? number
---@field corner_radius? number
---@field interpolation? newm.interpolation
---@field camera? newm.camera
---@field energy? newm.energy
---@field background? newm.background
---@field view? newm.view
---@field focus? newm.focus
---@field blocks? newm.blocks
---@field scratchpad? newm.scratchpad
---@field jump? newm.jump
---@field gestures? newm.gestures
---@field gesture_bindings? newm.gesture_bindings
---@field grid? newm.grid
---@field move? newm.move
---@field resize? newm.resize
---@field move_resize? newm.move_resize
---@field swipe? newm.swipe
---@field swipe_zoom? newm.swipe_zoom
---@field panels? newm.panels
---@field launcher? newm.launcher

---@class newm
newm = {}

---Calls the function whenever this happens. For windows it is given the window, for idle what `energy.idle_callback` gets
---@param event newm.event
---@param callback fun(argument: any)
---@return integer id For `newm.cancel`
---@overload fun(event: "window_open"|"window_close"|"window_focus"|"window_title"|"window_urgent", callback: fun(window: newm.window)): integer
---@overload fun(event: "fullscreen"|"lid", callback: fun(on: boolean)): integer
---@overload fun(event: "outputs"|"lock"|"unlock", callback: fun()): integer
---@overload fun(event: "idle", callback: fun(event: newm.idle)): integer
function newm.on(event, callback) end

---Calls the function once
---@param seconds number
---@param callback fun()
---@return integer id For `newm.cancel`
function newm.after(seconds, callback) end

---Calls the function again and again
---@param seconds number
---@param callback fun()
---@return integer id For `newm.cancel`
function newm.every(seconds, callback) end

---Ends what `newm.on`, `newm.after` or `newm.every` has started
---@param id integer
---@return boolean found
function newm.cancel(id) end

---Continues later on, everything else goes on meanwhile. Possible in every function newm calls
---@async
---@param seconds number
function newm.sleep(seconds) end

---Runs it in a shell and waits for its end, everything else goes on meanwhile. With a function that one gets the output instead
---@async
---@param command string
---@param callback? fun(output: string, status: integer)
---@return string output
---@return integer status
function newm.exec(command, callback) end

---Neither dim, lock nor suspend, also for swayidle and the like
---@param on? boolean Default `true`
function newm.inhibit_idle(on) end

---Changes options, until the configuration is loaded again
---@param options newm.options
function newm.set(options) end

---Moves and resizes any number of windows at once
---@param windows newm.place[]
function newm.arrange(windows) end

---@return newm.workspace[]
function newm.workspaces() end

---@return newm.screen[]
function newm.outputs() end

---Move around without changing the focus
---@param di number
---@param dj number
function newm.basic_move(di, dj) end

---Zoom out (1) or in (-1)
---@param delta number
function newm.basic_scale(delta) end

---To the next output
---@param delta? integer
function newm.change_focused_view_workspace(delta) end

function newm.close_focused_view() end

---@param window newm.window|integer
function newm.close_view(window) end

---@param name string
function newm.close_virtual_output(name) end

---@param color string
function newm.color_block(color) end

function newm.dissolve_focused_block() end

---What this key binding does
---@param keys string As in key_bindings
function newm.press_binding(keys) end

---Tell the desktop shell, returns whether there is one
---@param name string
---@param argument? any
---@return boolean
function newm.emit(name, argument) end

---Lock the screen, by default with an animation and without dimming
---@param anim? boolean
---@param dim? boolean
function newm.ensure_locked(anim, dim) end

---Launcher
function newm.enter_launcher_overlay() end

---@return newm.window?
function newm.find_focused_view() end

---@param workspace? integer
---@return newm.window[]
function newm.floats(workspace) end

---The window with this mark
---@param name string
function newm.focus_mark(name) end

---@param window newm.window|integer
function newm.focus_view(window) end

---Number of the one with the cursor
---@return integer
function newm.get_active_workspace() end

---Next block
---@param delta? integer
function newm.go_to_next_block(delta) end

---Into a block of its own
function newm.group_focused_view() end

---@return boolean
function newm.is_locked() end

---Type the label of a window to focus it, by default those on the screens
---@param which? "all"|"tiled"|"floating"|"scratchpad"|(newm.window|integer)[]
---@param everywhere? boolean `false`: Only this workspace
function newm.jump(which, everywhere) end

---The same, closing the launcher
---@param command string
function newm.launch_app(command) end

---Give it a name, by default the focused one. Another window loses it
---@param name string
---@param window? newm.window|integer
function newm.mark(name, window) end

---With the next one in this direction
---@param di integer
---@param dj integer
function newm.merge_focused_block(di, dj) end

---Next window in this direction, or next block from afar
---@param di integer
---@param dj integer
function newm.move(di, dj) end

---Move it, or its block from afar
---@param di integer
---@param dj integer
function newm.move_focused_view(di, dj) end

---Next of the windows on top of each other
---@param delta? integer
function newm.move_in_stack(delta) end

---Hide it, by default the focused one
---@param window? newm.window|integer
function newm.move_to_scratchpad(window) end

---Next window, by default of this workspace only
---@param delta? integer
---@param only_workspace? boolean
function newm.move_next_view(delta, only_workspace) end

---Next workspace, i.e. output
---@param delta? integer
function newm.move_workspace(delta) end

---@param name? string
function newm.name_block(name) end

---@param name string
function newm.open_virtual_output(name) end

---@param sink integer
---@param display? newm.display
function newm.pactl_mute(sink, display) end

---@param sink integer
---@param change integer
---@param display? newm.display
function newm.pactl_volume(sink, change, display) end

---@param workspace? integer
---@return newm.window[]
function newm.panels(workspace) end

---Keep it at this edge of the screen, the same once more puts it back onto the wall
---@param side "left"|"right"
function newm.pin_focused_view(side) end

---Resize it, or merge its block with the next one from afar
---@param di integer
---@param dj integer
function newm.resize_focused_view(di, dj) end

---Run it in a shell, without waiting
---@param command string
function newm.spawn(command) end

---Start `"lock"`, `"launcher"`, `"bar"`, `"top_bar"` or `"bottom_bar"` whatever is configured, by default that of newm. See components
---@param name "lock"|"launcher"|"bar"|"top_bar"|"bottom_bar"
---@param command? string
function newm.start_panel(name, command) end

---Replace it by the terminal it has been started from
function newm.swallow_focused_view() end

function newm.terminate() end

---@param workspace? integer
---@return newm.window[]
function newm.tiles(workspace) end

function newm.toggle_focused_view_floating() end

---Without argument the opposite of what it is
---@param on? boolean
function newm.toggle_fullscreen(on) end

---@param name string
---@param window? newm.window|integer
function newm.toggle_mark(name, window) end

---Show this one or hide it, by default the one which is focused or the next one
---@param window? newm.window|integer
function newm.toggle_scratchpad(window) end

---Remove a mark, or without a name all those of a window
---@param name? string
---@param window? newm.window|integer
function newm.unmark(name, window) end

---All windows
---@param only_workspace? boolean
function newm.toggle_overview(only_workspace) end

---Load the configuration again
function newm.update_config() end

---Windows, each with `id`, `title`, `app_id`, `pid`, `focused`, `tiled`, `workspace`, `block` (its number, the oldest one is 1)
---@param workspace? integer
---@return newm.window[]
function newm.views(workspace) end

---@class newm.backlight_object
---@field get fun(): number
---@field set fun(value: number)
---@field callback fun(event: newm.idle)

---@param options? { args?: string, dim_factors?: number[], anim_time?: number, display?: newm.display }
---@return newm.backlight_object
function newm.backlight(options) end

---@class newm.wob_object
---@field display fun(value: number)

---@param command? string
---@return newm.wob_object
function newm.wob(command) end

-- The options

---Output configuration (see next lines)
---@type newm.output[]
outputs = nil
---see possible keys below
---@type newm.wm
wm = nil
---List of `(keys, function)`, possibly followed by the arguments, or a function getting the layout and returning it. See the actions and the default configuration
---@type newm.binding[]|table<string, function>|fun(): newm.binding[]
key_bindings = nil
---Function called when the compositor has started, to run something use `spawn`, see actions
---@type fun()
on_startup = nil
---Function called when the compositor has reloaded the config
---@type fun()
on_reconfigure = nil
---Function called about 30 times per second. Costs battery, nothing coming with newm needs it
---@type fun()
synchronous_update = nil
---Relevant if newm is run as login display manager, username used for `greetd`. Default `greeter`
---@type string
greeter_user = nil
---Lock screen after wake up is detected and before going to sleep. Default `true`
---@type boolean
lock_on_wakeup = nil
---Enable `newmctl unlock` to unlock the compositor from second tty if lock screen breaks. Default `true`
---@type boolean
enable_unlock_command = nil
---Timescale of all animations in seconds. Default `.3`
---@type number
anim_time = nil
---Time in seconds to blend in and out (at startup and shutdown). Default `1.0`
---@type number
blend_time = nil
---Progress of animations: `'snappy'` (picks up speed, then settles after going a tiny bit too far), `'jelly'` (softer, use it with an `anim_time` of about `.5` and `anim_squash`), `'ease-out'`, `'ease-in-out'`, `'linear'`, `'spring'` (goes further and comes back), four numbers as in the `cubic-bezier` of CSS (e.g. `(.2, .9, .3, 1.)`), or a function from 0..1 to 0..1. Default `snappy`
---@type "snappy"|"jelly"|"ease-out"|"ease-in-out"|"linear"|"spring"|number[]|fun(progress: number): number
anim_curve = nil
---Squash moving windows by at most this part of their size, e.g. `.06`. Default `0`
---@type number
anim_squash = nil
---Radius of blacked out corners of display (0 to disable). Default `18`
---@type number
corner_radius = nil
---@type newm.interpolation
interpolation = {}
---@type newm.camera
camera = {}
---@type newm.energy
energy = {}
---@type newm.background
background = {}
---@type newm.view
view = {}
---@type newm.focus
focus = {}
---@type newm.blocks
blocks = {}
---@type newm.scratchpad
scratchpad = {}
---@type newm.jump
jump = {}
---@type newm.gestures
gestures = {}
---@type newm.gesture_bindings
gesture_bindings = {}
---@type newm.grid
grid = {}
---@type newm.move
move = {}
---@type newm.resize
resize = {}
---@type newm.move_resize
move_resize = {}
---@type newm.swipe
swipe = {}
---@type newm.swipe_zoom
swipe_zoom = {}
---@type newm.panels
panels = {}
---@type newm.launcher
launcher = {}
