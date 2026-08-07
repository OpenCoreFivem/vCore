vCore.discord = {}

local discord = Config.Server.discord
local cdn = 'https://cdn.discordapp.com'
local defaultSize = 128

local profiles = {}

local function defaultAvatar(userId)
    local id = math.tointeger(tonumber(userId) or 0)
    local index = id and ((id >> 22) % 6) or 0
    return ('%s/embed/avatars/%d.png'):format(cdn, index)
end

function vCore.discord.avatarUrl(userId, guildAvatar, userAvatar, size)
    size = size or defaultSize
    if guildAvatar then
        return ('%s/guilds/%s/users/%s/avatars/%s.png?size=%d'):format(cdn, discord.guildId, userId, guildAvatar, size)
    end
    if userAvatar then
        return ('%s/avatars/%s/%s.png?size=%d'):format(cdn, userId, userAvatar, size)
    end
    return defaultAvatar(userId)
end

function vCore.discord.setProfile(source, userId, member)
    local user = member and member.user or {}
    profiles[source] = {
        id = userId,
        name = member and member.nick or user.global_name or user.username or 'Unknown',
        username = user.username,
        avatar = vCore.discord.avatarUrl(userId, member and member.avatar, user.avatar)
    }
    return profiles[source]
end

function vCore.discord.getProfile(source)
    return profiles[source]
end

function vCore.discord.clear(source)
    profiles[source] = nil
end

exports('getDiscordProfile', function(source)
    return vCore.discord.getProfile(source)
end)
