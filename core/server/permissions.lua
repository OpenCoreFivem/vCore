vCore.permissions = {}

local perms = Config.Permissions
local discord = Config.Server.discord
local apiBase = 'https://discord.com/api/v10'

local playerGroups = {}
local playerRoles = {}
local assignedAces = {}
local roleCache = {}

local function getDiscordId(source)
    local count = GetNumPlayerIdentifiers(source)
    for i = 0, count - 1 do
        local identifier = GetPlayerIdentifier(source, i)
        if identifier and identifier:sub(1, 8) == 'discord:' then
            return identifier:sub(9)
        end
    end
    return nil
end

local function fetchGuildRoles(discordId)
    local cached = roleCache[discordId]
    if cached and (os.time() - cached.time) < (discord.refreshInterval * 60) then
        return cached.roles
    end

    if discord.token == '' or discord.guildId == '' then
        return {}
    end

    local promise = promise.new()
    local endpoint = ('%s/guilds/%s/members/%s'):format(apiBase, discord.guildId, discordId)

    PerformHttpRequest(endpoint, function(status, body)
        if status ~= 200 or not body then
            promise:resolve({})
            return
        end
        local data = json.decode(body)
        promise:resolve(data and data.roles or {})
    end, 'GET', '', {
        ['Authorization'] = 'Bot ' .. discord.token,
        ['Content-Type'] = 'application/json'
    })

    local roles = Citizen.Await(promise)
    roleCache[discordId] = { roles = roles, time = os.time() }
    return roles
end

local function resolveGroups(source)
    local groups = { perms.defaultGroup }
    local discordId = getDiscordId(source)
    local roles = {}

    if discordId then
        roles = fetchGuildRoles(discordId)
        for i = 1, #roles do
            local mapped = discord.roles[roles[i]]
            if mapped then
                vCore.utils.mergeGroups(groups, mapped)
            end
        end
    end

    playerRoles[source] = roles
    return groups
end

local function grantAces(source, groups)
    local granted = {}
    for i = 1, #groups do
        local ace = perms.aceMap[groups[i]]
        if ace then
            ExecuteCommand(('add_principal player.%d %s'):format(source, ace))
            granted[#granted + 1] = ace
        end
    end
    assignedAces[source] = granted
end

local function revokeAces(source)
    local granted = assignedAces[source]
    if not granted then return end
    for i = 1, #granted do
        ExecuteCommand(('remove_principal player.%d %s'):format(source, granted[i]))
    end
    assignedAces[source] = nil
end

function vCore.permissions.refresh(source)
    local groups = resolveGroups(source)
    revokeAces(source)
    grantAces(source, groups)
    playerGroups[source] = groups

    -- Push rather than make the client poll. Guarded because this also runs
    -- during playerConnecting, when there is no client to receive it yet.
    if GetPlayerName(source) then
        TriggerClientEvent('vcore:setGroups', source, groups)
    end

    vCore.utils.log('debug', ('resolved groups for %s: %s'):format(
        GetPlayerName(source) or source,
        table.concat(groups, ', ')
    ))

    return groups
end

function vCore.permissions.getGroups(source)
    return playerGroups[source] or { perms.defaultGroup }
end

function vCore.permissions.hasGroup(source, group)
    return vCore.utils.tableContains(vCore.permissions.getGroups(source), group)
end

function vCore.permissions.getDiscordRoles(source)
    return playerRoles[source] or {}
end

function vCore.permissions.hasDiscordRole(source, roleId)
    return vCore.utils.tableContains(vCore.permissions.getDiscordRoles(source), roleId)
end

-- Resolved during connection so groups and aces exist before any script can
-- ask for them. playerJoining alone races the client's own group fetch.
AddEventHandler('playerConnecting', function(_, _, deferrals)
    local player = source

    deferrals.defer()
    Wait(0)
    deferrals.update('Checking permissions...')

    local ok, err = pcall(function()
        vCore.permissions.refresh(player)
    end)

    if not ok then
        vCore.utils.log('error', ('permission resolve failed for %s: %s'):format(player, err))
    end

    deferrals.done()
end)

-- Aces are bound to the session's server id, which changes between connecting
-- and joining, so they must be granted again here.
AddEventHandler('playerJoining', function()
    vCore.permissions.refresh(source)
end)

AddEventHandler('playerDropped', function()
    revokeAces(source)
    playerGroups[source] = nil
    playerRoles[source] = nil
end)

lib.addCommand('permsrefresh', {
    help = 'Re-resolve your discord roles and groups'
}, function(source)
    -- Bust the cache, otherwise this returns the same stale roles for 15
    -- minutes and cannot be used to test a role change.
    local discordId = getDiscordId(source)
    if discordId then
        roleCache[discordId] = nil
    end

    local groups = vCore.permissions.refresh(source)
    print(('[vCore] refreshed %s -> %s'):format(GetPlayerName(source), table.concat(groups, ', ')))
end)

exports('refreshPermissions', function(source)
    return vCore.permissions.refresh(source)
end)

exports('getPlayerGroups', function(source)
    return vCore.permissions.getGroups(source)
end)

exports('hasGroup', function(source, group)
    return vCore.permissions.hasGroup(source, group)
end)

exports('hasDiscordRole', function(source, roleId)
    return vCore.permissions.hasDiscordRole(source, roleId)
end)
