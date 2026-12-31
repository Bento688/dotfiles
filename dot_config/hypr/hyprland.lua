-- Hyprland config, modelled on ~/.config/aerospace/aerospace.toml from the Mac.
-- keyd changes the keys first: Win = ALT (Option), Alt = Cmd, Caps = Ctrl/Esc.

-- Intel draws the desktop. The NVIDIA card is second because the HDMI port uses it.
hl.env("AQ_DRM_DEVICES", "/dev/dri/intel-igpu:/dev/dri/nvidia-dgpu")
hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "32")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1.25 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local mod = "ALT"
local terminal = "ghostty"
local noctalia = "noctalia msg "

------------------------------------------------------------------ look and feel
hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = { active_border = "rgba(a7c080ff)", inactive_border = "rgba(374145ff)" },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 12,
        rounding_power = 2.4,
        shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(00000055)" },
        blur = { enabled = true, size = 6, passes = 2, vibrancy = 0.17 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    group = {
        col = { border_active = "rgba(a7c080ff)", border_inactive = "rgba(374145ff)" },
        groupbar = {
            font_size = 11,
            height = 20,
            text_color = "rgba(d3c6aaff)",
            col = { active = "rgba(a7c080ff)", inactive = "rgba(374145ff)" },
        },
    },
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        background_color = "rgba(1e2326ff)",
        focus_on_activate = true,
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
    binds = { movefocus_cycles_groupfirst = true },
    xwayland = { force_zero_scaling = true },
    cursor = { warp_on_change_workspace = 1 },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        repeat_delay = 250,
        repeat_rate = 40,
        touchpad = { natural_scroll = true, clickfinger_behavior = true, tap_to_click = true },
    },
})

hl.curve("smooth", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "smooth", style = "slidefade 15%" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local surfaces = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$"
hl.layer_rule({ name = "noctalia-no-anim", match = { namespace = surfaces }, no_anim = true })
hl.layer_rule({ name = "noctalia-blur", match = { namespace = surfaces }, ignore_alpha = 0.5, blur = true, blur_popups = true })

------------------------------------------------------------------ start
hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
end)

-- Ghostty needs Super for Cmd, other apps need Ctrl. See /usr/local/bin/cmd-mode.
local cmd_mode = nil
local function update_cmd_mode()
    local w = hl.get_active_window()
    local mode = (w and w.class == "com.mitchellh.ghostty") and "terminal" or "normal"
    if mode ~= cmd_mode then
        cmd_mode = mode
        hl.exec_cmd("sudo -n /usr/local/bin/cmd-mode " .. mode)
    end
end
hl.on("window.active", update_cmd_mode)
update_cmd_mode()

------------------------------------------------------------------ AeroSpace keys
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + slash", hl.dsp.layout("togglesplit"))
hl.bind(mod .. " + comma", hl.dsp.group.toggle())

for key, dir in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir, group_aware = true }))
end

hl.bind(mod .. " + SHIFT + minus", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + SHIFT + equal", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

for i = 1, 9 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end
for key in ("BCMNSTUIO"):gmatch(".") do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = "name:" .. key }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = "name:" .. key, follow = false }))
end

-- Keep every workspace in the bar, also when it is empty. The bar shows letters in reverse order of creation.
for i = 1, 9 do hl.workspace_rule({ workspace = tostring(i), persistent = true }) end
for key in ("OIUTSNMCB"):gmatch(".") do hl.workspace_rule({ workspace = "name:" .. key, persistent = true }) end

hl.bind(mod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.workspace.move({ monitor = "+1" }))
hl.bind(mod .. " + A", hl.dsp.focus({ monitor = "+1" }))

-- Service mode: Option+Shift+;  then f = float, r = reset split, Backspace = close others
hl.bind(mod .. " + SHIFT + semicolon", hl.dsp.submap("service"))
hl.define_submap("service", "reset", function()
    hl.bind("Escape", hl.dsp.reload_config())
    hl.bind("F", hl.dsp.window.float({ action = "toggle" }))
    hl.bind("R", hl.dsp.layout("togglesplit"))
    hl.bind("BackSpace", function()
        local active = hl.get_active_window()
        if not active then return end
        for _, w in ipairs(hl.get_windows()) do
            if w.address ~= active.address and w.workspace and active.workspace and w.workspace.name == active.workspace.name then
                hl.dispatch(hl.dsp.window.close({ window = w }))
            end
        end
    end)
end)

------------------------------------------------------------------ macOS keys
hl.bind("SUPER + Space", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
-- Search the open windows by name, like AltTab
hl.bind(mod .. " + Space", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher '/win '"))
-- The same list, but Enter closes the window
hl.bind(mod .. " + SHIFT + Space", hl.dsp.exec_cmd("~/.config/hypr/close-window.sh"))
hl.bind(mod .. " + P", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center"))
hl.bind("SUPER + Q", hl.dsp.window.close())
hl.bind("SUPER + Tab", hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.exec_cmd(noctalia .. "window-switcher hold reverse"))
hl.bind("SUPER + SHIFT + 3", hl.dsp.exec_cmd(noctalia .. "screenshot-fullscreen"))
hl.bind("SUPER + SHIFT + 4", hl.dsp.exec_cmd(noctalia .. "screenshot-region"))
hl.bind("SUPER + CTRL + Q", hl.dsp.exec_cmd(noctalia .. "session lock"))
hl.bind("SUPER + CTRL + ALT + SHIFT + T", hl.dsp.exec_cmd(terminal))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctalia .. "volume-up"), held)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctalia .. "volume-down"), held)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(noctalia .. "brightness-up"), held)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(noctalia .. "brightness-down"), held)
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

------------------------------------------------------------------ app rules
local apps = {
    C = "^(com.mitchellh.ghostty|code|Code|jetbrains-.*)$",
    S = "^([Ss]potify)$",
    M = "^(discord|Slack|slack|teams-for-linux|ClickUp|clickup)$",
}
for ws, class in pairs(apps) do
    hl.window_rule({ name = "to-" .. ws, match = { class = class }, workspace = "name:" .. ws })
end
hl.window_rule({ name = "no-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "noctalia-settings", match = { class = "dev.noctalia.Noctalia" }, float = true, size = "monitor_w*0.5625 monitor_h*0.85" })
hl.window_rule({ name = "float-tools", match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol|blueman-manager|nm-connection-editor|nwg-look)$" }, float = true, center = true })
