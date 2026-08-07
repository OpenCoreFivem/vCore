local settings = Config.Deathscreen

local function isInGroups(source, list)
    for i = 1, #list do
        if vCore.permissions.hasGroup(source, list[i]) then
            return true
        end
    end
    return false
end

local function isEms(source)
    return isInGroups(source, settings.emsGroups)
end

local function log(category, data)
    if vCore.logs then
        vCore.logs.send(category, data)
    end
end

vCore.registerModule('deathscreen', {})

RegisterNetEvent('vcore:death:report', function(cause)
    local src = source
    log('default', {
        type = 'warn',
        title = 'Player Down',
        description = ('%s (%d) is down.'):format(GetPlayerName(src), src),
        fields = { { name = 'Cause', value = tostring(cause or 'Unknown'), inline = true } }
    })
end)

RegisterNetEvent('vcore:death:respawn', function()
    local src = source
    log('default', {
        type = 'info',
        title = 'Player Respawn',
        description = ('%s (%d) respawned at a hospital.'):format(GetPlayerName(src), src)
    })
end)

RegisterNetEvent('vcore:death:distress', function(coords)
    local src = source
    if type(coords) ~= 'table' then return end

    local name = GetPlayerName(src)
    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        if target ~= src and isEms(target) then
            TriggerClientEvent('vcore:death:distressAlert', target, { name = name, id = src, coords = coords })
        end
    end

    log('default', {
        type = 'error',
        title = 'Medical Distress',
        description = ('%s (%d) requested medical assistance.'):format(name, src)
    })
end)

local function resolveTarget(src, arg)
    local target = tonumber(arg)
    if target and GetPlayerName(target) then
        return target
    end
    return src
end

local function adminAction(src, arg, event, verb)
    if src ~= 0 and not isInGroups(src, settings.adminGroups) then
        if vCore.lib then
            TriggerClientEvent('vcore:death:adminDenied', src)
        end
        return
    end

    local target = resolveTarget(src, arg)
    TriggerClientEvent(event, target)

    local actor = src == 0 and 'Console' or GetPlayerName(src)
    log('staff', {
        type = 'info',
        title = 'Admin ' .. verb,
        description = ('%s %s %s (%d).'):format(actor, verb:lower(), GetPlayerName(target) or 'player', target)
    })
end

RegisterCommand('adrev', function(src, args)
    adminAction(src, args[1], 'vcore:death:adminRevive', 'Revive')
end, false)

RegisterCommand('adres', function(src, args)
    adminAction(src, args[1], 'vcore:death:adminRespawn', 'Respawn')
end, false)
