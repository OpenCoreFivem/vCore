vCore.groups = { Config.Permissions.defaultGroup }

local function loadGroups()
    local groups = lib.callback.await('vcore:getGroups', false)
    if groups then
        vCore.groups = groups
    end
end

function vCore.hasGroup(group)
    return vCore.utils.tableContains(vCore.groups, group)
end

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    loadGroups()
    SendNUIMessage({ action = 'config', logo = Config.Framework.logo, name = Config.Framework.name })
    vCore.startModules()
    vCore.utils.log('info', ('vCore %s ready'):format(vCore.version))
end)

exports('hasGroup', function(group)
    return vCore.hasGroup(group)
end)

exports('getGroups', function()
    return vCore.groups
end)
