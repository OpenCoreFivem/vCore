local settings = Config.Scoreboard

local function isInGroups(groups, list)
    for i = 1, #list do
        if vCore.utils.tableContains(groups, list[i]) then
            return true
        end
    end
    return false
end

local function playerDuty(source)
    if vCore.duty and vCore.duty.get then
        local duty = vCore.duty.get(source)
        if duty and duty.dept then
            return duty.callsign and ('%s | %s'):format(duty.dept, duty.callsign) or duty.dept
        end
    end
    return 'Off Duty'
end

vCore.registerModule('scoreboard', {})

lib.callback.register('vcore:scoreboard:data', function(source)
    local players = {}
    local staff, police, ems = 0, 0, 0

    for _, id in ipairs(GetPlayers()) do
        local target = tonumber(id)
        local groups = vCore.permissions.getGroups(target)

        if isInGroups(groups, settings.staffGroups) then staff = staff + 1 end
        if isInGroups(groups, settings.departments.police) then police = police + 1 end
        if isInGroups(groups, settings.departments.ems) then ems = ems + 1 end

        local profile = vCore.discord.getProfile(target)

        players[#players + 1] = {
            id = target,
            name = GetPlayerName(target),
            discord = profile and profile.name or GetPlayerName(target),
            avatar = profile and profile.avatar or nil,
            duty = playerDuty(target),
            ping = GetPlayerPing(target)
        }
    end

    return {
        players = players,
        stats = {
            players = #players,
            staff = staff,
            police = police,
            ems = ems
        }
    }
end)
