-- Equivalente a plugins.conf
-- El "if" evita un error si el plugin todavia no esta cargado.
if hl.plugin.dynamic_cursors ~= nil then
    hl.config({
        plugin = {
            dynamic_cursors = {
                enabled = false,
                mode    = "stretch",
            },
        },
    })
end

-- hyprsplit (estaba comentado):
-- if hl.plugin.hyprsplit ~= nil then
--     hl.config({ plugin = { hyprsplit = { num_workspaces = 5, persistent_workspaces = true } } })
-- end
