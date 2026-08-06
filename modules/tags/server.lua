local settings = Config.Tags
local stateKey = settings.stateKey

local categories = {
    head = settings.headtags,
    gang = settings.gangtags,
    chat = settings.chattags
}

local function allowed(source, entry)
    return vCore.permissions.hasGroup(source, entry.group)
end

local function highestAllowed(source, list)
    for i = 1, #list do
        if allowed(source, list[i]) then
            return { label = list[i].label, color = list[i].color }
        end
    end
    return false
end

local function buildState(source)
    return {
        head = settings.autoSelectHead and highestAllowed(source, settings.headtags) or false,
        gang = false,
        chat = settings.autoSelectChat and highestAllowed(source, settings.chattags) or false,
        hidden = false
    }
end

local function getState(source)
    return Player(source).state[stateKey] or buildState(source)
end

local function apply(source)
    Player(source).state:set(stateKey, buildState(source), true)
end

vCore.tags = {
    getTags = function(source)
        return Player(source).state[stateKey]
    end
}

vCore.registerModule('tags', {
    onStart = function()
        for _, playerId in ipairs(GetPlayers()) do
            apply(tonumber(playerId))
        end
    end
})

AddEventHandler('playerJoining', function()
    apply(source)
end)

RegisterNetEvent('vcore:tags:set', function(category, index)
    local list = categories[category]
    if not list then return end

    local state = getState(source)
    if index == 0 then
        state[category] = false
    else
        local entry = list[index]
        if not entry or not allowed(source, entry) then return end
        state[category] = { label = entry.label, color = entry.color }
    end

    Player(source).state:set(stateKey, state, true)
end)

RegisterNetEvent('vcore:tags:toggleOwn', function()
    local state = getState(source)
    state.hidden = not state.hidden
    Player(source).state:set(stateKey, state, true)
end)

exports('getPlayerTags', function(source)
    return Player(source).state[stateKey]
end)

exports('refreshTags', function(source)
    apply(source)
end)
