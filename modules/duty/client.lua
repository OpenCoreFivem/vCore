local settings = Config.Duty

local departments = {}
for i = 1, #settings.departments do
    local department = settings.departments[i]
    departments[department.id] = department
end

local current = nil
local blips = {}
local reporting = false

local identity = { name = '', callsign = '' }

local function notify(title, description, notifyType)
    lib.notify({
        title = title,
        description = description,
        type = notifyType or 'inform',
        position = settings.notify.position,
        duration = settings.notify.duration
    })
end

local function currentVehicleKind()
    local ped = PlayerPedId()
    if not IsPedInAnyVehicle(ped, false) then return 'foot' end

    local vehicle = GetVehiclePedIsIn(ped, false)
    local class = GetVehicleClass(vehicle)

    if class == 14 then return 'boat' end
    if class == 15 then return 'heli' end
    if class == 16 then return 'plane' end
    if class == 8 then return 'bike' end
    return 'car'
end

local function clearBlips()
    for playerId, blip in pairs(blips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
        blips[playerId] = nil
    end
end

local function syncBlips(roster)
    local seen = {}
    local selfId = GetPlayerServerId(PlayerId())
    local origin = GetEntityCoords(PlayerPedId())

    for i = 1, #roster do
        local entry = roster[i]
        local department = departments[entry.department]
        local inRange = entry.coords and #(origin - entry.coords) <= settings.visibleRadius

        if department and entry.source ~= selfId and entry.coords and inRange then
            seen[entry.source] = true

            local sprite = (entry.vehicle and settings.vehicleSprites[entry.vehicle])
                or department.sprite
                or settings.blip.sprite

            local blip = blips[entry.source]
            if not blip or not DoesBlipExist(blip) then
                blip = AddBlipForCoord(entry.coords.x, entry.coords.y, entry.coords.z)
                SetBlipScale(blip, settings.blip.scale)
                SetBlipAsShortRange(blip, settings.blip.shortRange)
                SetBlipCategory(blip, settings.blip.category)
                blips[entry.source] = blip
            else
                SetBlipCoords(blip, entry.coords.x, entry.coords.y, entry.coords.z)
            end

            SetBlipSprite(blip, sprite)
            SetBlipColour(blip, department.color)

            if settings.blip.showHeading then
                ShowHeadingIndicatorOnBlip(blip, true)
                SetBlipRotation(blip, math.ceil(entry.heading or 0.0))
            end

            local tag = entry.callsign or department.callsignPrefix
            local name = tag
                and ('[%s] %s (%s)'):format(tag, entry.name, department.label)
                or ('%s (%s)'):format(entry.name, department.label)

            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(name)
            EndTextCommandSetBlipName(blip)
        end
    end

    for playerId, blip in pairs(blips) do
        if not seen[playerId] then
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
            blips[playerId] = nil
        end
    end
end

local function startReporting()
    if reporting then return end
    reporting = true

    CreateThread(function()
        while reporting and current do
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)

            TriggerServerEvent('vcore:duty:updatePosition', {
                x = coords.x,
                y = coords.y,
                z = coords.z
            }, GetEntityHeading(ped), currentVehicleKind())

            Wait(settings.updateInterval)
        end

        reporting = false
    end)
end

local function goOffDuty()
    local success = lib.callback.await('vcore:duty:toggle', false, nil)
    if not success then return end

    current = nil
    reporting = false
    clearBlips()
    notify('Duty', 'You are now **off duty**.', 'inform')
end

local function goOnDuty(department, name, callsign, remember)
    local success, reason = lib.callback.await('vcore:duty:toggle', false, department.id, name, callsign, remember)
    if not success then
        notify('Duty', reason or 'You cannot go on duty for that department.', 'error')
        return
    end

    current = department.id
    startReporting()
    notify('Duty', ('You are now **on duty** for %s.'):format(department.label), 'success')
end

local function openMenu()
    local data = lib.callback.await('vcore:duty:getDepartments', false)
    if not data then return end

    current = data.current
    if current and not reporting then
        startReporting()
    end

    if current then
        goOffDuty()
        return
    end

    if data.identity and identity.name == '' and identity.callsign == '' then
        identity.name = data.identity.name or ''
        identity.callsign = data.identity.callsign or ''
    end

    if #data.departments == 0 then
        notify('Duty', 'You do not have permission for any department.', 'error')
        return
    end

    local values = {}
    for i = 1, #data.departments do
        local entry = data.departments[i]
        local department = departments[entry.id]

        if department then
            values[#values + 1] = { value = entry.id, label = department.label }
        end
    end

    local input = lib.inputDialog('Duty', {
        {
            type = 'input',
            label = 'Name',
            default = identity.name,
            required = true,
            max = 32,
            icon = 'user'
        },
        {
            type = 'input',
            label = 'Callsign',
            default = identity.callsign,
            required = true,
            max = 12,
            icon = 'hashtag'
        },
        {
            type = 'select',
            label = 'Department',
            options = values,
            default = values[1] and values[1].value or nil,
            required = true,
            icon = 'shield-halved',
            clearable = false
        },
        {
            type = 'checkbox',
            label = 'Remember my name and callsign',
            checked = true,
            icon = 'floppy-disk'
        }
    }, {
        allowCancel = true
    })

    if not input then return end

    local name = input[1] and input[1]:gsub('^%s*(.-)%s*$', '%1') or ''
    local callsign = input[2] and input[2]:gsub('^%s*(.-)%s*$', '%1') or ''
    local selected = input[3]
    local remember = input[4]

    if not selected then return end

    if name == '' or callsign == '' then
        notify('Duty', 'Name and callsign are required.', 'error')
        return
    end

    identity.name = name
    identity.callsign = callsign

    local department = departments[selected]
    if not department then return end

    goOnDuty(department, name, callsign, remember)
end

vCore.registerModule('duty', {})

RegisterNetEvent('vcore:duty:roster', function(roster)
    if not current then
        clearBlips()
        return
    end
    syncBlips(roster)
end)

RegisterCommand(settings.command, function()
    openMenu()
end, false)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    clearBlips()
end)

exports('isOnDuty', function()
    return current ~= nil
end)

exports('getDutyDepartment', function()
    return current
end)

exports('openDutyMenu', function()
    openMenu()
end)
