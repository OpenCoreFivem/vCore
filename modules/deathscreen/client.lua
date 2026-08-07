local settings = Config.Deathscreen
local active = false
local respawning = false
local canRespawn = false
local distressReadyAt = 0

local function nui(action, data)
    SendNUIMessage({ action = action, data = data or {} })
end

local function locationNames()
    local names = {}
    for name in pairs(settings.respawnLocations) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end

local function nearestLocation(coords)
    local best, bestDist
    for _, loc in pairs(settings.respawnLocations) do
        local dist = #(coords - vector3(loc.x, loc.y, loc.z))
        if not bestDist or dist < bestDist then
            best, bestDist = loc, dist
        end
    end
    return best
end

local function applyDeathFx()
    if settings.timecycle then SetTimecycleModifier(settings.timecycle) end
    if settings.postfx then AnimpostfxPlay(settings.postfx, 0, true) end
end

local function clearDeathFx()
    ClearTimecycleModifier()
    if settings.postfx then AnimpostfxStop(settings.postfx) end
end

local function finishDeath()
    active = false
    respawning = false
    canRespawn = false
    SetNuiFocus(false, false)
    clearDeathFx()
    nui('death:close')
end

local function doRespawn(location)
    if respawning then return end
    respawning = true
    SetNuiFocus(false, false)
    nui('death:state', { respawning = true })

    local ped = PlayerPedId()
    location = location or nearestLocation(GetEntityCoords(ped))

    DoScreenFadeOut(settings.fadeTime)
    while not IsScreenFadedOut() do Wait(0) end

    NetworkResurrectLocalPlayer(location.x, location.y, location.z, location.h or 0.0, true, false)
    SetEntityHealth(ped, settings.reviveHealth)
    ClearPedBloodDamage(ped)
    ClearPedTasksImmediately(ped)
    SetEntityCoordsNoOffset(ped, location.x, location.y, location.z, false, false, false)
    SetEntityHeading(ped, location.h or 0.0)
    SetPlayerControl(PlayerId(), true, 0)

    finishDeath()
    TriggerServerEvent('vcore:death:respawn')

    Wait(300)
    DoScreenFadeIn(settings.fadeTime)
end

local function reviveInPlace()
    local ped = PlayerPedId()
    if IsEntityDead(ped) then
        local c = GetEntityCoords(ped)
        NetworkResurrectLocalPlayer(c.x, c.y, c.z, GetEntityHeading(ped), true, false)
        ClearPedTasksImmediately(ped)
    end
    SetEntityHealth(ped, settings.reviveHealth)
    ClearPedBloodDamage(ped)
    finishDeath()
end

local function triggerDistress(coords)
    local now = GetGameTimer()
    if now < distressReadyAt then return end
    distressReadyAt = now + settings.distress.cooldown * 1000
    TriggerServerEvent('vcore:death:distress', { x = coords.x, y = coords.y, z = coords.z })
    if vCore.lib then
        vCore.lib.notify({ type = 'info', title = 'Distress Sent', description = 'Nearby medical units have been alerted.' })
    end
end

local function deathLoop()
    local respawnAt = GetGameTimer() + settings.bleedoutTime * 1000
    local lastRemaining = -1

    while active do
        Wait(0)
        local ped = PlayerPedId()

        if not respawning and not IsEntityDead(ped) then
            finishDeath()
            return
        end

        IgnoreNextRestart(true)
        SetFadeOutAfterDeath(false)

        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        DisableControlAction(0, 47, true)
        DisableControlAction(0, 58, true)
        DisableControlAction(0, 140, true)
        DisableControlAction(0, 141, true)
        DisableControlAction(0, 142, true)

        local now = GetGameTimer()
        local remaining = math.max(0, math.ceil((respawnAt - now) / 1000))

        if not canRespawn and now >= respawnAt then
            canRespawn = true
            SetNuiFocus(true, true)
            nui('death:state', { canRespawn = true, locations = locationNames(), status = 'You can now be transported to a hospital' })
        end

        if not canRespawn and remaining ~= lastRemaining then
            lastRemaining = remaining
            local cooldownLeft = math.max(0, math.ceil((distressReadyAt - now) / 1000))
            nui('death:state', { remaining = remaining, distressCooldown = cooldownLeft })
        end

        if not canRespawn and IsDisabledControlJustPressed(0, settings.distress.control) then
            triggerDistress(GetEntityCoords(ped))
        end
    end
end

local function startDeath()
    if active then return end
    active = true
    respawning = false
    canRespawn = false

    applyDeathFx()
    nui('death:open', {
        distressKey = settings.distress.label,
        status = 'You have been critically wounded'
    })

    TriggerServerEvent('vcore:death:report', GetPedCauseOfDeath(PlayerPedId()))
    CreateThread(deathLoop)
end

local function watchLoop()
    while true do
        Wait(500)
        if not active and not respawning then
            local ped = PlayerPedId()
            if IsEntityDead(ped) and NetworkIsPlayerActive(PlayerId()) then
                startDeath()
            end
        end
    end
end

vCore.registerModule('deathscreen', {
    onStart = function()
        CreateThread(watchLoop)
    end
})

RegisterNUICallback('death:respawn', function(data, cb)
    local location = data and data.location and settings.respawnLocations[data.location]
    CreateThread(function() doRespawn(location) end)
    cb('ok')
end)

RegisterNetEvent('vcore:death:adminRevive', function()
    reviveInPlace()
end)

RegisterNetEvent('vcore:death:adminRespawn', function()
    CreateThread(function() doRespawn() end)
end)

RegisterNetEvent('vcore:death:adminDenied', function()
    if vCore.lib then
        vCore.lib.notify({ type = 'error', title = 'Denied', description = 'You do not have permission for that command.' })
    end
end)

RegisterNetEvent('vcore:death:distressAlert', function(info)
    if not vCore.lib then return end
    local blip = AddBlipForCoord(info.coords.x, info.coords.y, info.coords.z)
    SetBlipSprite(blip, 153)
    SetBlipColour(blip, 1)
    SetBlipScale(blip, 1.1)
    SetBlipFlashes(blip, true)
    vCore.lib.notify({ type = 'error', title = 'Medical Distress', description = ('%s [%d] needs medical assistance.'):format(info.name, info.id) })
    SetTimeout(45000, function() RemoveBlip(blip) end)
end)

if settings.testCommand and settings.testCommand ~= '' then
    RegisterCommand(settings.testCommand, function()
        SetEntityHealth(PlayerPedId(), 0)
    end, false)
end

exports('isDead', function()
    return active
end)

exports('forceRespawn', function()
    if active and not respawning then
        CreateThread(function() doRespawn() end)
    end
end)

exports('revive', function()
    reviveInPlace()
end)
