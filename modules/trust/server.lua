local settings = Config.Trust

local function isTrusted(source)
    for i = 1, #settings.groups do
        if vCore.permissions.hasGroup(source, settings.groups[i]) then
            return true
        end
    end

    local license = GetPlayerIdentifierByType(source, 'license')
    if license and vCore.utils.tableContains(settings.identifiers, license) then
        return true
    end

    return false
end

vCore.trust = {
    isTrusted = isTrusted
}

vCore.registerModule('trust', {})

exports('isTrusted', function(source)
    return isTrusted(source)
end)
