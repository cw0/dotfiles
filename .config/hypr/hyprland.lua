-- Hyprland config (Lua port of the former hyprland.conf)
-- Reference: https://wiki.hypr.land/configuring/

local home = os.getenv("HOME")

---------------
---- MONITORS ----
---------------

hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "0x0",
    scale    = 1,
})

-- Fallback for any other display (e.g. when docking)
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

hl.workspace_rule({ workspace = "1", monitor = "eDP-1", default = true })


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "dolphin --platformtheme qtct"
local menu        = "wofi --show drun"


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -i " .. home .. "/wallpaper/abstract-cubes.jpg")
    hl.exec_cmd("eww daemon")
    hl.exec_cmd("eww -c " .. home .. "/.config/eww/bar open-many bar")
    hl.exec_cmd("mpd")
    hl.exec_cmd("dunst")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("hypridle")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 6,
        border_size = 2,

        col = {
            active_border   = "rgb(fab387)",
            inactive_border = "rgb(89b4fa)",
        },

        layout = "master",
    },

    decoration = {
        rounding = 2,

        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },

        shadow = {
            enabled = true,
            range   = 8,
            render_power = 3,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("myBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })

hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "default" })


----------------------
---- LAYOUTS ----
----------------------

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master", -- new_on_top = true
    },
})


----------------
---- MISC  ----
----------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "caps:swapescape",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.window_rule({
    match  = { class = "^(pavucontrol|org.gnome.Calculator)$" },
    float  = true,
    center = true,
})

hl.window_rule({
    match  = { title = "^(Open File|Save File|Choose Files|Save As)$" },
    float  = true,
    center = true,
})

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Media keys
-- Volume/brightness go through swayosd so the change shows an on-screen indicator
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume raise --max-volume 100"))
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("swayosd-client --output-volume lower"))
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"))
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"))
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("swayosd-client --brightness raise"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"))
hl.bind("XF86AudioMedia",        hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioStop",         hl.dsp.exec_cmd("playerctl stop"))
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"))
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"))

-- Screenshots are saved to ~/Pictures/Screenshots and copied to the clipboard
local shotDir = "~/Pictures/Screenshots"
local function screenshot(region)
    local grab = region and "grim -g \"$(slurp)\" \"$f\"" or "grim \"$f\""
    return hl.dsp.exec_cmd("sh -c 'mkdir -p " .. shotDir .. " && f=" .. shotDir .. "/$(date +%F_%H-%M-%S).png && " .. grab .. " && wl-copy < \"$f\"'")
end

-- Print: full screen. Shift+Print: select a region (needs slurp).
hl.bind("Print",               screenshot(false))
hl.bind("SHIFT + Print",       screenshot(true))

-- Confirm before destructive session actions (wofi dmenu: pick Yes to proceed)
local function confirm(prompt, cmd)
    return hl.dsp.exec_cmd("sh -c 'printf \"No\\nYes\\n\" | wofi --dmenu -p \"" .. prompt .. "\" | grep -qx Yes && " .. cmd .. "'")
end

-- Apps and session
hl.bind(mainMod .. " + T",           hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B",           hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + D",           hl.dsp.exec_cmd("discord"))
hl.bind(mainMod .. " + SHIFT + S",   hl.dsp.exec_cmd("steam"))
hl.bind(mainMod .. " + S",           hl.dsp.exec_cmd("spotify"))
hl.bind(mainMod .. " + SHIFT + Q",   hl.dsp.window.close())
hl.bind(mainMod .. " + M",           confirm("Exit Hyprland?", "hyprctl dispatch exit"))
hl.bind(mainMod .. " + E",           hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + F",           hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F",   hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SPACE",       hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P",           hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + R",   confirm("Reboot?", "reboot"))
hl.bind(mainMod .. " + L",           hl.dsp.exec_cmd("hyprlock"))

-- Notifications (dunst)
hl.bind(mainMod .. " + X",           hl.dsp.exec_cmd("dunstctl close"))
hl.bind(mainMod .. " + SHIFT + X",   hl.dsp.exec_cmd("dunstctl history-pop"))

-- Move focus with mainMod + arrow keys and hjkl
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + h",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k",     hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j",     hl.dsp.focus({ direction = "down" }))

-- Switch workspaces with mainMod + [0-9]; move window with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move windows with mainMod + ALT + arrow keys and hjkl
hl.bind(mainMod .. " + ALT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + ALT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + ALT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + ALT + down",  hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + ALT + h",     hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + ALT + l",     hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + ALT + k",     hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + ALT + j",     hl.dsp.window.move({ direction = "down" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
