local settings = Config.Lib
vCore.lib = vCore.lib or {}

local inputResolver = nil
local alertResolver = nil

local function nui(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

function vCore.lib.notify(data)
    nui('lib:notify', {
        type = data.type or 'info',
        title = data.title,
        message = data.description or data.message,
        duration = data.duration or settings.notifyDuration
    })
end

function vCore.lib.inputDialog(heading, rows, options)
    if inputResolver then return nil end
    inputResolver = promise.new()
    SetNuiFocus(true, true)
    nui('lib:input', { heading = heading, rows = rows, options = options })
    return Citizen.Await(inputResolver)
end

function vCore.lib.alertDialog(data)
    if alertResolver then return 'cancel' end
    alertResolver = promise.new()
    SetNuiFocus(true, true)
    nui('lib:alert', data)
    return Citizen.Await(alertResolver)
end

RegisterNUICallback('lib:input:submit', function(data, cb)
    SetNuiFocus(false, false)
    if inputResolver then
        inputResolver:resolve(data and data.values or nil)
        inputResolver = nil
    end
    cb('ok')
end)

RegisterNUICallback('lib:input:cancel', function(_, cb)
    SetNuiFocus(false, false)
    if inputResolver then
        inputResolver:resolve(nil)
        inputResolver = nil
    end
    cb('ok')
end)

RegisterNUICallback('lib:alert:response', function(data, cb)
    SetNuiFocus(false, false)
    if alertResolver then
        alertResolver:resolve(data and data.result or 'cancel')
        alertResolver = nil
    end
    cb('ok')
end)

vCore.registerModule('lib', {})

exports('notify', function(data)
    vCore.lib.notify(data)
end)

exports('inputDialog', function(heading, rows, options)
    return vCore.lib.inputDialog(heading, rows, options)
end)

exports('alertDialog', function(data)
    return vCore.lib.alertDialog(data)
end)
