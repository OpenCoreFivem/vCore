local settings = Config.Restraints
local stateKey = settings.stateKey
local active = false
local currentDef = nil

local function loadAnim(dict)
    if HasAnimDictLoaded(dict) then return end
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
end

local function enforceLoop()
    while active do
        local ped = PlayerPedId()
        local def = currentDef
        if def then
            if not IsEntityPlayingAnim(ped, def.anim.dict, def.anim.clip, 3) then
                loadAnim(def.anim.dict)
                TaskPlayAnim(ped, def.anim.dict, def.anim.clip, 8.0, -8.0, -1, 49, 0, false, false, false)
            end
            SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true)
            for i = 1, #settings.disabledControls do
                DisableControlAction(0, settings.disabledControls[i], true)
            end
        end
        Wait(0)
    end
end

local function applyRestraint(restraintType)
    local def = settings.types[restraintType]
    if not def then return end
    currentDef = def
    if not active then
        active = true
        SetEnableHandcuffs(PlayerPedId(), true)
        CreateThread(enforceLoop)
    end
end

local function clearRestraint()
    active = false
    currentDef = nil
    local ped = PlayerPedId()
    SetEnableHandcuffs(ped, false)
    ClearPedTasks(ped)
end

AddStateBagChangeHandler(stateKey, nil, function(bagName, _, value)
    local entity = GetEntityFromStateBagName(bagName)
    if entity == 0 or entity ~= PlayerPedId() then return end
    if value then
        applyRestraint(value.type)
    else
        clearRestraint()
    end
end)

AddEventHandler('playerSpawned', function()
    TriggerServerEvent('vcore:restraints:ready')
end)

vCore.registerModule('restraints', {})

exports('isRestrained', function()
    return active
end)
