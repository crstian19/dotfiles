-- Equivalente a binds.conf
local mainMod = "SUPER"

-- === APP LAUNCHERS ===
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("foot"))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd("nautilus -w"))
hl.bind(mainMod .. " + space",  hl.dsp.exec_cmd("wofi -i"))
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("swaylock --screenshots --clock --indicator --effect-blur 7x5"))
hl.bind(mainMod .. " + N",      hl.dsp.exec_cmd("networkmanager_dmenu"))
hl.bind("Print",                hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))
hl.bind("XF86Tools",            hl.dsp.exec_cmd("wlogout"))

-- === WINDOW MANAGEMENT ===
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + S", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

-- === WINDOW / FOCUS MOVEMENT ===
local dirs = { left = "left", right = "right", up = "up", down = "down" }
for key, dir in pairs(dirs) do
    hl.bind(mainMod .. " + " .. key,           hl.dsp.focus({ direction = dir }))
    hl.bind(mainMod .. " + SHIFT + " .. key,   hl.dsp.window.move({ direction = dir }))
end

-- === WORKSPACES ===
for i = 1, 10 do
    local key = i % 10 -- 10 -> tecla 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    -- movetoworkspacesilent == move con follow = false
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- === MOUSE BINDINGS ===
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- === MEDIA KEYS ===
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),{ locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"),                      { locked = true })
hl.bind("XF86Mail",             hl.dsp.exec_cmd("playerctl next"),                            { locked = true })
hl.bind("XF86HomePage",         hl.dsp.exec_cmd("playerctl previous"),                        { locked = true })

-- === SYSTEM ===
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exit())
