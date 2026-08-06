local settings = Config.Restraints
local stateKey = settings.stateKey

local function getLicense(source)
    return GetPlayerIdentifierByType(source, 'license')
end

local function setState(target, value)
    local ped = GetPlayerPed(target)
    if not ped or ped == 0 then return end
    Entity(ped).state:set(stateKey, value, true)
end

local function persist(target, value)
    if not settings.persist then return end
    local license = getLicense(target)
    if not license then return end
    if value then
        vCore.storage.set('restraints', license, value)
    else
        vCore.storage.delete('restraints', license)
    end
end

local function restrain(target, restraintType, by)
    if not settings.types[restraintType] then return false end
    local value = { type = restraintType, by = by }
    setState(target, value)
    persist(target, value)
    return true
end

local function release(target)
    setState(target, nil)
    persist(target, nil)
    return true
end

local function getRestraint(target)
    local ped = GetPlayerPed(target)
    if not ped or ped == 0 then return nil end
    return Entity(ped).state[stateKey]
end

local function isRestrained(target)
    return getRestraint(target) ~= nil
end

local function isEscapable(target)
    local restraint = getRestraint(target)
    if not restraint then return false end
    local def = settings.types[restraint.type]
    return def ~= nil and def.escapable == true
end

vCore.restraints = {
    restrain = restrain,
    release = release,
    getRestraint = getRestraint,
    isRestrained = isRestrained,
    isEscapable = isEscapable
}

vCore.registerModule('restraints', {})

RegisterNetEvent('vcore:restraints:ready', function()
    if not settings.persist then return end
    local license = getLicense(source)
    if not license then return end
    local stored = vCore.storage.get('restraints', license)
    if stored then
        setState(source, stored)
    end
end)

exports('restrain', function(target, restraintType, by)
    return restrain(target, restraintType, by)
end)

exports('release', function(target)
    return release(target)
end)

exports('isRestrained', function(target)
    return isRestrained(target)
end)

exports('getRestraint', function(target)
    return getRestraint(target)
end)
