local settings = Config.Duty
local stateKey = settings.stateKey

local departments = {}
for i = 1, #settings.departments do
    local department = settings.departments[i]
    departments[department.id] = department
end

local onDuty = {}

local function allowed(source, department)
    return IsPlayerAceAllowed(source, department.ace)
end

local function getIdentity(source)
    local license = GetPlayerIdentifierByType(source, 'license')
    if not license then return nil end
    return vCore.storage.get(settings.identityNamespace, license)
end

local function saveIdentity(source, name, callsign)
    local license = GetPlayerIdentifierByType(source, 'license')
    if not license then return end
    vCore.storage.set(settings.identityNamespace, license, { name = name, callsign = callsign })
end

local function forgetIdentity(source)
    local license = GetPlayerIdentifierByType(source, 'license')
    if not license then return end
    vCore.storage.delete(settings.identityNamespace, license)
end

local function availableFor(source)
    local list = {}
    for i = 1, #settings.departments do
        local department = settings.departments[i]
        if allowed(source, department) then
            list[#list + 1] = {
                id = department.id,
                label = department.label,
                color = department.color
            }
        end
    end
    return list
end

local function formatDuration(seconds)
    if seconds < 60 then
        return ('%ds'):format(seconds)
    end

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)

    if hours > 0 then
        return ('%dh %dm'):format(hours, minutes)
    end

    return ('%dm'):format(minutes)
end

local function discordMention(source)
    local discordId = GetPlayerIdentifierByType(source, 'discord')
    if not discordId then return 'unknown' end
    return ('<@%s>'):format(discordId:gsub('^discord:', ''))
end

local function log(source, department, going, name, callsign, durationSeconds)
    if not vCore.logs then return end

    local timestamp = ('<t:%d:R>'):format(os.time())
    local officer = name or 'Unknown'
    local identifier = callsign and ('%s | %s'):format(callsign, officer) or 'unknown'

    local fields = {
        going
            and { name = 'Clocked In', value = timestamp, inline = true }
            or { name = 'Clocked Out', value = timestamp, inline = true },
        { name = 'Officer', value = officer, inline = true },
        { name = 'Identifier', value = identifier, inline = true },
        { name = 'Department', value = department.label, inline = true }
    }

    if not going and durationSeconds then
        fields[#fields + 1] = { name = 'Duration', value = formatDuration(durationSeconds), inline = true }
    end

    vCore.logs.send('duty', {
        title = going and 'Clock-In' or 'Clock-Out',
        description = ('%s'):format(discordMention(source)),
        type = 'info',
        color = department.discordColor,
        webhook = Config.DutyWebhooks and Config.DutyWebhooks[department.id],
        fields = fields
    })
end

local function broadcastRoster()
    local roster = {}

    for playerId, entry in pairs(onDuty) do
        roster[#roster + 1] = {
            source = playerId,
            name = entry.name,
            callsign = entry.callsign,
            department = entry.department,
            coords = entry.coords,
            heading = entry.heading,
            vehicle = entry.vehicle
        }
    end

    for playerId in pairs(onDuty) do
        TriggerClientEvent('vcore:duty:roster', playerId, roster)
    end
end

local function sanitise(value, limit, fallback)
    if type(value) ~= 'string' then return fallback end

    local clean = value:gsub('%s+', ' '):gsub('^%s*(.-)%s*$', '%1')
    if clean == '' then return fallback end

    return clean:sub(1, limit)
end

local function setDuty(source, departmentId, name, callsign, remember)
    local department = departments[departmentId]
    if not department then return false, 'That department does not exist.' end
    if not allowed(source, department) then return false, 'You are not authorised for that department.' end

    name = sanitise(name, 32, GetPlayerName(source) or 'Unknown')
    callsign = sanitise(callsign, 12, department.callsignPrefix)

    if not callsign then return false, 'A callsign is required.' end

    onDuty[source] = {
        department = department.id,
        name = name,
        callsign = callsign,
        since = os.time(),
        coords = GetEntityCoords(GetPlayerPed(source)),
        heading = GetEntityHeading(GetPlayerPed(source)),
        vehicle = 'foot',
        updated = GetGameTimer()
    }

    Player(source).state:set(stateKey, {
        department = department.id,
        name = name,
        callsign = callsign,
        since = onDuty[source].since
    }, true)

    if remember == false then
        forgetIdentity(source)
    else
        saveIdentity(source, name, callsign)
    end

    log(source, department, true, name, callsign)
    broadcastRoster()

    return true
end

local function clearDuty(source, silent)
    local entry = onDuty[source]
    if not entry then return false end

    onDuty[source] = nil
    Player(source).state:set(stateKey, false, true)

    if not silent then
        local department = departments[entry.department]
        if department then
            log(source, department, false, entry.name, entry.callsign, os.time() - entry.since)
        end
    end

    TriggerClientEvent('vcore:duty:roster', source, {})
    broadcastRoster()

    return true
end

vCore.duty = {
    isOnDuty = function(source)
        return onDuty[source] ~= nil
    end,

    getDepartment = function(source)
        local entry = onDuty[source]
        return entry and entry.department or nil
    end,

    getOnDuty = function(departmentId)
        local list = {}
        for playerId, entry in pairs(onDuty) do
            if not departmentId or entry.department == departmentId then
                list[#list + 1] = {
                    source = playerId,
                    name = entry.name,
                    callsign = entry.callsign,
                    department = entry.department,
                    since = entry.since
                }
            end
        end
        return list
    end,

    setDuty = setDuty,
    clearDuty = clearDuty
}

vCore.registerModule('duty', {
    onStart = function()
        CreateThread(function()
            while true do
                Wait(settings.staleAfter)

                local now = GetGameTimer()
                local dropped = false

                for playerId, entry in pairs(onDuty) do
                    if GetPlayerName(playerId) == nil or (now - entry.updated) > settings.staleAfter * 2 then
                        onDuty[playerId] = nil
                        dropped = true
                    end
                end

                if dropped then
                    broadcastRoster()
                end
            end
        end)
    end
})

lib.callback.register('vcore:duty:getDepartments', function(source)
    local entry = onDuty[source]
    local identity = getIdentity(source)
    return {
        current = entry and entry.department or nil,
        since = entry and entry.since or nil,
        departments = availableFor(source),
        identity = identity
    }
end)

lib.callback.register('vcore:duty:toggle', function(source, departmentId, name, callsign, remember)
    if departmentId == nil then
        return clearDuty(source)
    end
    return setDuty(source, departmentId, name, callsign, remember)
end)

lib.callback.register('vcore:duty:getRoster', function(source)
    if not onDuty[source] then return {} end
    return vCore.duty.getOnDuty()
end)

RegisterNetEvent('vcore:duty:updatePosition', function(coords, heading, vehicle)
    local entry = onDuty[source]
    if not entry then return end
    if type(coords) ~= 'table' and type(coords) ~= 'vector3' then return end

    entry.coords = vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0)
    entry.heading = tonumber(heading) or 0.0
    entry.vehicle = settings.vehicleSprites[vehicle] and vehicle or 'foot'
    entry.updated = GetGameTimer()

    broadcastRoster()
end)

AddEventHandler('playerDropped', function()
    clearDuty(source, true)
end)

exports('isOnDuty', function(source)
    return vCore.duty.isOnDuty(source)
end)

exports('getDutyDepartment', function(source)
    return vCore.duty.getDepartment(source)
end)

exports('getOnDutyPlayers', function(departmentId)
    return vCore.duty.getOnDuty(departmentId)
end)

exports('setPlayerDuty', function(source, departmentId, name, callsign, remember)
    return setDuty(source, departmentId, name, callsign, remember)
end)

exports('clearPlayerDuty', function(source)
    return clearDuty(source)
end)
