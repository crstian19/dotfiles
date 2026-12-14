-- Equivalente a startup.conf
hl.on("hyprland.start", function()
    -- Session environment setup
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Core components
    hl.exec_cmd("hyprpm reload -n")
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")
    hl.exec_cmd([[sh -c '[ -x "$HOME/.local/bin/vibebar" ] && exec "$HOME/.local/bin/vibebar"; exec waybar']]) -- vibebar when built, else waybar
    hl.exec_cmd("swaync")
    hl.exec_cmd("swayosd-server")
    hl.exec_cmd("nwg-drawer -r -nofs")
    hl.exec_cmd("swayidle -w")
    hl.exec_cmd("foot --server")
    hl.exec_cmd("crush server")

    -- Background and effects
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("$HOME/.config/swww/swww-randomize.sh")

    -- Misc utilities
    hl.exec_cmd([[sh -c 'command -v streamcontroller >/dev/null && exec streamcontroller -b']]) -- desktop only
end)
