-- Equivalente a rules.conf (todo estaba comentado)
-- hl.window_rule({
--     name  = "float-utils",
--     match = { class = "^(pavucontrol|nm-connection-editor|nwg-look|org.gnome.Calculator)$" },
--     float = true,
-- })
-- hl.window_rule({
--     name   = "center-utils",
--     match  = { class = "^(pavucontrol|org.gnome.Calculator)$" },
--     center = true,
-- })

-- vibebar's panels animate themselves; Hyprland's own fade on top shows the window behind
hl.layer_rule({ match = { namespace = "vibebar-panel" }, no_anim = true })
