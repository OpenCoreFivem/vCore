vCore.permissions = {}

local perms = Config.Permissions
local discord = Config.Server.discord
local apiBase = 'https://discord.com/api/v10'

local playerGroups = {}
local playerRoles = {}
local assignedAces = {}
local memberCache = {}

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

local function fetchGuildMember(discordId)
    local cached = memberCache[discordId]
    if cached and (os.time() - cached.time) < (discord.refreshInterval * 60) then
        return cached.member
    end

    if discord.token == '' or discord.guildId == '' then
        return nil
    end

    local promise = promise.new()
    local endpoint = ('%s/guilds/%s/members/%s'):format(apiBase, discord.guildId, discordId)

    PerformHttpRequest(endpoint, function(status, body)
        if status ~= 200 or not body then
            promise:resolve(nil)
            return
        end
        promise:resolve(json.decode(body))
    end, 'GET', '', {
        ['Authorization'] = 'Bot ' .. discord.token,
        ['Content-Type'] = 'application/json'
    })

    local member = Citizen.Await(promise)
    memberCache[discordId] = { member = member, time = os.time() }
    return member
end

local function resolveGroups(source)
    local groups = { perms.defaultGroup }
    local discordId = getDiscordId(source)
    local roles = {}

    if discordId then
        local member = fetchGuildMember(discordId)
        if member then
            roles = member.roles or {}
            for i = 1, #roles do
                local mapped = discord.roles[roles[i]]
                if mapped then
                    vCore.utils.mergeGroups(groups, mapped)
                end
            end
            vCore.discord.setProfile(source, discordId, member)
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

AddEventHandler('playerJoining', function()
    vCore.permissions.refresh(source)
end)

AddEventHandler('playerDropped', function()
    revokeAces(source)
    playerGroups[source] = nil
    playerRoles[source] = nil
    vCore.discord.clear(source)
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
