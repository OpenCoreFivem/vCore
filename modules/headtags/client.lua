local settings = Config.HeadTags
local stateKey = settings.stateBagKey
local visible = true

local function colorFor(group)
    return settings.groupColors[group] or settings.groupColors.user
end

local function drawTag(coords, text, group)
    local color = colorFor(group)
    SetDrawOrigin(coords.x, coords.y, coords.z + settings.height, 0)
    SetTextScale(0.0, settings.scale)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(color[1], color[2], color[3], 215)
    SetTextCentre(true)
    SetTextEntry('STRING')
    AddTextComponentString(text)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

local function format(tag, serverId)
    if settings.showGroup then
        return ('%s [%d]'):format(tag.name, serverId)
    end
    return tag.name
end

local function render()
    local playerPed = PlayerPedId()
    local myCoords = GetEntityCoords(playerPed)
    local drewAny = false

    for _, playerIndex in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerIndex)
        if targetPed ~= playerPed and DoesEntityExist(targetPed) then
            local serverId = GetPlayerServerId(playerIndex)
            local tag = Player(serverId).state[stateKey]
            if tag then
                local targetCoords = GetEntityCoords(targetPed)
                local distance = #(myCoords - targetCoords)
                if distance <= settings.drawDistance and HasEntityClearLosToEntity(playerPed, targetPed, 17) then
                    drawTag(targetCoords, format(tag, serverId), tag.group)
                    drewAny = true
                end
            end
        end
    end

    return drewAny
end

local function loop()
    while true do
        local wait = 500
        if visible then
            if render() then
                wait = 0
            end
        end
        Wait(wait)
    end
end

vCore.registerModule('headtags', {
    onStart = function()
        CreateThread(loop)
    end
})

function vCore.headtags_toggle(state)
    if state == nil then
        visible = not visible
    else
        visible = state
    end
    return visible
end

exports('toggleHeadTags', function(state)
    return vCore.headtags_toggle(state)
end)

RegisterCommand('headtags', function()
    local state = vCore.headtags_toggle()
    lib.notify({
        title = 'Head Tags',
        description = state and 'Tags enabled' or 'Tags hidden',
        type = 'inform'
    })
end, false)
