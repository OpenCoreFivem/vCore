local settings = Config.Announcements

local function show(message, title)
    SendNUIMessage({
        action = 'announce',
        message = message,
        title = title,
        duration = settings.duration
    })
end

vCore.registerModule('announcements', {})

RegisterNetEvent('vcore:announce', function(data)
    show(data.message, data.title)
end)

exports('announce', function(message, title)
    show(message, title)
end)
