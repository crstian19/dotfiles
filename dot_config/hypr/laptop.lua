-- Laptop only (hosttype = laptop): touchpad, backlight keys and the polkit agent.
-- Required from hyprland.lua on laptops; chezmoi does not install it on the desktop.

-- Touchpad: the global input section is tuned for a gaming mouse (flat, no acceleration).
-- The device name comes from `hyprctl devices`.
hl.device({
    name           = "pixa3854:00-093a:1343-touchpad",
    accel_profile  = "adaptive",
    sensitivity    = 0.5,
    natural_scroll = true,
})
hl.config({
    input = {
        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- Backlight keys, with the swayosd OSD like the volume keys
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("swayosd-client --brightness raise"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower"), { locked = true, repeating = true })

-- Polkit agent: password dialogs for GUI apps, and fingerprint enrolment (fprintd-enroll) without sudo
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    -- The panel runs at scale 1.6: slightly larger text in GTK apps
    hl.exec_cmd("gsettings set org.gnome.desktop.interface text-scaling-factor 1.1")
    -- "Open terminal here" in Nautilus
    hl.exec_cmd("gsettings set com.github.stunkymonkey.nautilus-open-any-terminal terminal ghostty")
end)
