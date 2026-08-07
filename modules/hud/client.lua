local settings = Config.Hud
local hudState = vCore.utils.deepCopy(settings.defaults)
local seatbeltOn = false
local lastSpeed = 0.0

local external = { peacetime = false, greenzone = false, aop = false, prios = false }

local function nui(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function applySettings()
    nui('hud:settings', {
        elements = hudState.elements,
        accent = hudState.accent,
        unit = hudState.unit,
        positions = hudState.positions
    })
end

local function speedValue(vehicle)
    local mps = GetEntitySpeed(vehicle)
    if hudState.unit == 'MPH' then
        return mps * 2.236936
    end
    return mps * 3.6
end

local function activeTags()
    if vCore.tags and vCore.tags.getActive then
        return vCore.tags.getActive()
    end
    return nil
end

local function hudLoop()
    while true do
        local wait = settings.updateInterval
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local vehicle = GetVehiclePedIsIn(ped, false)
        local inVehicle = vehicle ~= 0

        local data = {
            id = GetPlayerServerId(PlayerId()),
            name = GetPlayerName(PlayerId()),
            street = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z)),
            voice = NetworkIsPlayerTalking(PlayerId()),
            health = math.max(0, GetEntityHealth(ped) - 100),
            armor = GetPedArmour(ped),
            alert = external.peacetime or false,
            zoneLabel = external.greenzone or false,
            aop = external.aop or false,
            prios = external.prios or false
        }

        local tags = activeTags()
        if tags then
            data.headtag = (tags.head and tags.head.label) or 'N/A'
            data.gangtag = (tags.gang and tags.gang.label) or 'N/A'
        end

        if inVehicle and hudState.elements.speedo then
            wait = 0
            data.inVehicle = true
            data.speed = math.floor(speedValue(vehicle))
            data.unit = hudState.unit
            data.engine = GetIsVehicleEngineRunning(vehicle)
            data.fuel = math.floor(GetVehicleFuelLevel(vehicle))
            data.belt = seatbeltOn
        else
            data.inVehicle = false
        end

        nui('hud:data', data)
        Wait(wait)
    end
end

local function seatbeltLoop()
    if not settings.seatbelt.enabled then return end
    while true do
        local wait = 500
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)

        if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
            wait = 0
            local speed = GetEntitySpeed(vehicle) * 3.6
            SetPedConfigFlag(ped, 32, not seatbeltOn)

            if not seatbeltOn and lastSpeed > settings.seatbelt.minEjectSpeed and (lastSpeed - speed) > settings.seatbelt.harshDelta then
                local ejectCoords = GetOffsetFromEntityInWorldCoords(vehicle, 0.0, 0.9, 0.9)
                local velocity = GetEntityVelocity(vehicle)
                SetEntityCoords(ped, ejectCoords.x, ejectCoords.y, ejectCoords.z, true, false, false, false)
                SetEntityVelocity(ped, velocity.x * 1.2, velocity.y * 1.2, velocity.z + 0.2)
                SetPedToRagdoll(ped, 6000, 6000, 0, false, false, false)
            end

            lastSpeed = speed
        else
            seatbeltOn = false
            lastSpeed = 0.0
        end

        Wait(wait)
    end
end

local function toggleSeatbelt()
    local ped = PlayerPedId()
    if GetVehiclePedIsIn(ped, false) == 0 or GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) ~= ped then
        return
    end
    seatbeltOn = not seatbeltOn
    if settings.seatbelt.sound then
        PlaySoundFrontend(-1, seatbeltOn and 'SELECT' or 'BACK', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
    end
    nui('hud:data', { belt = seatbeltOn })
end

vCore.registerModule('hud', {
    onStart = function()
        CreateThread(function()
            local saved = lib.callback.await('vcore:hud:load', false)
            if saved then
                hudState = saved
            end
            applySettings()
            CreateThread(hudLoop)
            CreateThread(seatbeltLoop)
        end)
    end
})

RegisterCommand('vcore_seatbelt', toggleSeatbelt, false)
RegisterKeyMapping('vcore_seatbelt', 'Toggle Seatbelt', 'keyboard', settings.seatbelt.key)

RegisterCommand(settings.command, function()
    SetNuiFocus(true, true)
    nui('hud:openSettings', { settings = hudState })
end, false)
RegisterKeyMapping(settings.command, 'Open HUD Settings', 'keyboard', settings.settingsKey)

RegisterNUICallback('hud:close', function(_, cb)
    SetNuiFocus(false, false)
    cb('ok')
end)

RegisterNUICallback('hud:save', function(data, cb)
    SetNuiFocus(false, false)
    hudState = data
    applySettings()
    TriggerServerEvent('vcore:hud:save', data)
    cb('ok')
end)

exports('getHudSettings', function()
    return hudState
end)

exports('toggleSeatbelt', function()
    toggleSeatbelt()
    return seatbeltOn
end)

exports('setPeacetime', function(value)
    external.peacetime = value or false
end)

exports('setGreenzone', function(value)
    external.greenzone = value or false
end)

exports('setAOP', function(value)
    external.aop = value or false
end)

exports('setPriorities', function(value)
    external.prios = value or false
end)
