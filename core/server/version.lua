local function parseVersion(value)
    local parts = {}
    for n in tostring(value):gmatch('%d+') do
        parts[#parts + 1] = tonumber(n)
    end
    return parts
end

local function isBehind(localVersion, remoteVersion)
    local a = parseVersion(localVersion)
    local b = parseVersion(remoteVersion)
    for i = 1, math.max(#a, #b) do
        local x = a[i] or 0
        local y = b[i] or 0
        if x < y then return true end
        if x > y then return false end
    end
    return false
end

function vCore.checkVersion()
    if not Config.Version.check or Config.Version.repo == '' then return end

    local current = GetResourceMetadata(GetCurrentResourceName(), 'version', 0)
    local endpoint = ('https://raw.githubusercontent.com/%s/main/fxmanifest.lua'):format(Config.Version.repo)

    PerformHttpRequest(endpoint, function(status, body)
        if status ~= 200 or not body then return end

        local remote = body:match("version%s+'([^']+)'") or body:match('version%s+"([^"]+)"')
        if not remote then return end

        if isBehind(current, remote) then
            print(('^3[%s]^0 You are running ^3v%s^0 but ^2v%s^0 is available. Update at https://github.com/%s^0')
                :format(Config.Framework.name, current, remote, Config.Version.repo))
        else
            vCore.utils.log('info', ('version %s is up to date'):format(current))
        end
    end, 'GET')
end
