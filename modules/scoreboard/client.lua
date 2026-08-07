local settings = Config.Scoreboard
local open = false

local colorMap = {
    green = 'var(--vc-green)',
    red = 'var(--vc-red)',
    amber = '#f5a742',
    blue = 'var(--vc-blue)',
    accent = 'var(--vc-accent)'
}

local function buildStatuses()
    local statuses = {}
    for i = 1, #settings.statuses do
        local status = settings.statuses[i]
        statuses[i] = {
            icon = status.icon,
            label = status.label,
            value = status.value,
            color = colorMap[status.color] or status.color
        }
    end
    return statuses
end

local function buildPayload(data)
    return {
        serverName = Config.Framework.name,
        tagline = Config.Framework.tagline,
        players = data.players,
        statuses = buildStatuses(),
        stats = {
            { icon = 'user', label = 'Players', value = data.stats.players .. ' Online', color = 'var(--vc-accent)' },
            { icon = 'duty', label = 'Staff', value = data.stats.staff .. ' Online', color = 'var(--vc-accent)' },
            { icon = 'badge', label = 'Police', value = data.stats.police .. ' Online', color = 'var(--vc-accent)' },
            { icon = 'heart', label = 'EMS', value = data.stats.ems .. ' Online', color = 'var(--vc-accent)' }
        }
    }
end

local function refresh()
    local data = lib.callback.await('vcore:scoreboard:data', false)
    if data then
        SendNUIMessage({ action = 'scoreboard:data', data = buildPayload(data) })
    end
end

local function show()
    if open then return end
    open = true
    SetNuiFocus(true, true)
    refresh()
    SendNUIMessage({ action = 'scoreboard:open' })

    CreateThread(function()
        while open do
            Wait(settings.updateInterval)
            if open then refresh() end
        end
    end)
end

local function hide()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'scoreboard:close' })
end

vCore.registerModule('scoreboard', {})

RegisterCommand(settings.command, function()
    if open then hide() else show() end
end, false)
RegisterKeyMapping(settings.command, 'Toggle Scoreboard', 'keyboard', settings.key)

RegisterNUICallback('scoreboard:close', function(_, cb)
    hide()
    cb('ok')
end)

exports('openScoreboard', show)
exports('closeScoreboard', hide)
