local settings = Config.Restraints
local stateKey = settings.stateKey
local active = false
local currentDef = nil
local props = {}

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

local function applyClipset(clipset)
    RequestAnimSet(clipset)
    CreateThread(function()
        while active and not HasAnimSetLoaded(clipset) do
            Wait(10)
        end
        if active then
            SetPedMovementClipset(PlayerPedId(), clipset, 1.0)
        end
    end)
end

local function applyRestraint(restraintType)
    local def = settings.types[restraintType]
    if not def then return end
    currentDef = def
    if not active then
        active = true
        SetEnableHandcuffs(PlayerPedId(), true)
        if def.clipset then
            applyClipset(def.clipset)
        end
        CreateThread(enforceLoop)
    end
end

local function clearRestraint()
    active = false
    currentDef = nil
    local ped = PlayerPedId()
    SetEnableHandcuffs(ped, false)
    ResetPedMovementClipset(ped, 0.0)
    ClearPedTasks(ped)
end

local function attachProp(ped, model)
    if props[ped] then return end
    local hash = GetHashKey(model)
    RequestModel(hash)
    local timeout = 0
    while not HasModelLoaded(hash) and timeout < 100 do
        timeout = timeout + 1
        Wait(10)
    end
    if not HasModelLoaded(hash) then return end

    local object = CreateObject(hash, 0.0, 0.0, 0.0, false, false, false)
    local bone = GetPedBoneIndex(ped, settings.attach.bone)
    local offset = settings.attach.offset
    local rotation = settings.attach.rotation
    AttachEntityToEntity(object, ped, bone, offset[1], offset[2], offset[3], rotation[1], rotation[2], rotation[3], true, false, false, false, 0, true)
    SetModelAsNoLongerNeeded(hash)
    props[ped] = object
end

local function removeProp(ped)
    local object = props[ped]
    if object then
        DeleteEntity(object)
        props[ped] = nil
    end
end

local function propScan()
    while true do
        for _, playerIndex in ipairs(GetActivePlayers()) do
            local ped = GetPlayerPed(playerIndex)
            if ped ~= 0 then
                local state = Entity(ped).state[stateKey]
                local def = state and settings.types[state.type]
                if def and def.prop then
                    attachProp(ped, def.prop)
                else
                    removeProp(ped)
                end
            end
        end
        for ped in pairs(props) do
            if not DoesEntityExist(ped) then
                props[ped] = nil
            end
        end
        Wait(settings.propScanInterval)
    end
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

vCore.registerModule('restraints', {
    onStart = function()
        CreateThread(propScan)
    end
})

exports('isRestrained', function()
    return active
end)
