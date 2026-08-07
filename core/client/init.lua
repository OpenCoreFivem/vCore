vCore.groups = { Config.Permissions.defaultGroup }

local function loadGroups()
    local groups = lib.callback.await('vcore:getGroups', false)
    if groups then
        vCore.groups = groups
    end
    return groups
end


local function loadGroupsWhenReady()
    for _ = 1, 10 do
        local groups = loadGroups()
        if groups and #groups > 1 then return end
        Wait(1000)
    end
end

function vCore.hasGroup(group)
    return vCore.utils.tableContains(vCore.groups, group)
end

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    loadGroups()
    vCore.startModules()
    vCore.utils.log('info', ('vCore %s ready'):format(vCore.version))

    CreateThread(loadGroupsWhenReady)
end)

RegisterNetEvent('vcore:setGroups', function(groups)
    if type(groups) == 'table' then
        vCore.groups = groups
    end
end)

exports('hasGroup', function(group)
    return vCore.hasGroup(group)
end)

exports('getGroups', function()
    return vCore.groups
end)
