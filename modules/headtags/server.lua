local stateKey = Config.HeadTags.stateBagKey

local function primaryGroup(source)
    local groups = vCore.permissions.getGroups(source)
    local priority = Config.Permissions.groups
    local best, bestIndex = Config.Permissions.defaultGroup, 0
    for i = 1, #priority do
        if i > bestIndex and vCore.utils.tableContains(groups, priority[i]) then
            best, bestIndex = priority[i], i
        end
    end
    return best
end

local function buildTag(source)
    return {
        name = GetPlayerName(source),
        group = primaryGroup(source)
    }
end

local function apply(source)
    Player(source).state:set(stateKey, buildTag(source), true)
end

local function applyAll()
    for _, playerId in ipairs(GetPlayers()) do
        apply(tonumber(playerId))
    end
end

vCore.registerModule('headtags', {
    onStart = applyAll,
    exports = {
        apply = apply
    }
})

AddEventHandler('playerJoining', function()
    apply(source)
end)

exports('setHeadTag', function(source, tag)
    Player(source).state:set(stateKey, tag, true)
end)

exports('refreshHeadTag', function(source)
    apply(source)
end)
