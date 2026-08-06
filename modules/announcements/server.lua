local settings = Config.Announcements

local function broadcast(message, title, target)
    TriggerClientEvent('vcore:announce', target or -1, {
        message = message,
        title = title
    })
end

vCore.announcements = {
    broadcast = broadcast
}

vCore.registerModule('announcements', {})

RegisterCommand(settings.command, function(source, args)
    if source > 0 and not vCore.permissions.hasGroup(source, settings.permission) then
        return
    end

    local message = table.concat(args, ' ')
    if #message == 0 then return end

    broadcast(message)

    if vCore.logs then
        vCore.logs.send('staff', {
            title = 'Announcement',
            description = message,
            type = 'info'
        })
    end
end, false)

exports('announce', function(message, title, target)
    broadcast(message, title, target)
end)
