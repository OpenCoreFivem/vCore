AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if Config.Storage.provider == 'database' then
        vCore.db.ensureSchema()
    end
    vCore.startModules()
    vCore.utils.log('info', ('vCore %s started'):format(vCore.version))
end)

lib.callback.register('vcore:getGroups', function(source)
    return vCore.permissions.getGroups(source)
end)

lib.addCommand('vcore', {
    help = 'vCore framework info',
    restricted = 'group.admin'
}, function(source)
    vCore.utils.log('info', ('version %s, modules loaded: %d'):format(
        vCore.version,
        (function()
            local count = 0
            for _ in pairs(vCore.modules) do count = count + 1 end
            return count
        end)()
    ))
end)
