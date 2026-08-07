local settings = Config.Tags
local stateKey = settings.stateKey
local showAll = true

vCore.tags = vCore.tags or {}

function vCore.tags.getActive()
    local serverId = GetPlayerServerId(PlayerId())
    return Player(serverId).state[stateKey]
end

local function drawLine(coords, offset, colorCode, label)
    SetDrawOrigin(coords.x, coords.y, coords.z + settings.height + offset, 0)
    SetTextScale(0.0, settings.scale)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextCentre(true)
    SetTextEntry('STRING')
    AddTextComponentString(colorCode .. label)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

local function render()
    local playerPed = PlayerPedId()
    local origin = GetEntityCoords(playerPed)
    local drew = false

    for _, playerIndex in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerIndex)
        if targetPed ~= playerPed and DoesEntityExist(targetPed) then
            local serverId = GetPlayerServerId(playerIndex)
            local tags = Player(serverId).state[stateKey]
            if tags and not tags.hidden and (tags.head or tags.gang) then
                local coords = GetEntityCoords(targetPed)
                if #(origin - coords) <= settings.drawDistance and HasEntityClearLosToEntity(playerPed, targetPed, 17) then
                    if tags.head then
                        drawLine(coords, tags.gang and settings.lineGap or 0.0, tags.head.color, tags.head.label)
                    end
                    if tags.gang then
                        drawLine(coords, 0.0, tags.gang.color, tags.gang.label)
                    end
                    drew = true
                end
            end
        end
    end

    return drew
end

local function categoryOptions(entries, category)
    local options = {
        {
            title = 'None',
            onSelect = function()
                TriggerServerEvent('vcore:tags:set', category, 0)
            end
        }
    }

    for i = 1, #entries do
        local entry = entries[i]
        options[#options + 1] = {
            title = entry.label,
            onSelect = function()
                TriggerServerEvent('vcore:tags:set', category, entry.index)
            end
        }
    end

    return options
end

local function buildMenus(options)
    lib.registerContext({
        id = 'vcore_tags_main',
        title = 'Tag System',
        options = {
            { title = 'Headtags', description = 'Select your headtag', arrow = true, menu = 'vcore_tags_head' },
            { title = 'Gangtags', description = 'Select your gang tag', arrow = true, menu = 'vcore_tags_gang' },
            { title = 'Chattags', description = 'Select your chat tag', arrow = true, menu = 'vcore_tags_chat' },
            { title = 'Toggle Tags', description = 'Show or hide tags', arrow = true, menu = 'vcore_tags_toggle' }
        }
    })

    lib.registerContext({ id = 'vcore_tags_head', title = 'Headtags', menu = 'vcore_tags_main', options = categoryOptions(options.head, 'head') })
    lib.registerContext({ id = 'vcore_tags_gang', title = 'Gangtags', menu = 'vcore_tags_main', options = categoryOptions(options.gang, 'gang') })
    lib.registerContext({ id = 'vcore_tags_chat', title = 'Chattags', menu = 'vcore_tags_main', options = categoryOptions(options.chat, 'chat') })

    lib.registerContext({
        id = 'vcore_tags_toggle',
        title = 'Toggle Tags',
        menu = 'vcore_tags_main',
        options = {
            {
                title = 'Hide My Tag',
                description = 'Toggle your own tag visibility',
                onSelect = function()
                    TriggerServerEvent('vcore:tags:toggleOwn')
                end
            },
            {
                title = 'Hide All Tags',
                description = 'Toggle every tag on your screen',
                onSelect = function()
                    showAll = not showAll
                end
            }
        }
    })
end

vCore.registerModule('tags', {
    onStart = function()
        CreateThread(function()
            while true do
                local wait = 500
                if showAll and render() then
                    wait = 0
                end
                Wait(wait)
            end
        end)
    end
})

RegisterCommand(settings.command, function()
    local options = lib.callback.await('vcore:tags:getOptions', false)
    if not options then return end
    buildMenus(options)
    lib.showContext('vcore_tags_main')
end, false)

exports('toggleTags', function(state)
    if state == nil then
        showAll = not showAll
    else
        showAll = state
    end
    return showAll
end)
