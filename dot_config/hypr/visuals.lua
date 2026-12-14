-- Equivalente a visuals.conf
hl.config({
    misc = {
        disable_splash_rendering = true,
        disable_hyprland_logo    = true,
        force_default_wallpaper  = 0,
    },

    decoration = {
        rounding = 0,

        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },

        dim_inactive = true,
        dim_strength = 0.3,
    },

    animations = {
        enabled = true,
    },

    general = {
        gaps_in     = 0,
        gaps_out    = 0,
        border_size = 0,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        layout = "dwindle",
    },
})

-- bezier = myBezier, 0.05, 0.8, 0.1, 1.05
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.8 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 2, bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7, bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, bezier = "default" })
