local settings = Config.DiscordLogs
local webhooks = Config.Server.webhooks

local function resolveWebhook(category)
    local hook = webhooks[category]
    if hook and hook ~= '' then
        return hook
    end
    return webhooks.default
end

local function send(category, data)
    local webhook = (data.webhook and data.webhook ~= '') and data.webhook or resolveWebhook(category)
    if not webhook or webhook == '' then return end

    local payload = {
        username = settings.username,
        avatar_url = settings.avatar ~= '' and settings.avatar or nil,
        embeds = {
            {
                title = data.title,
                description = (data.description and data.description ~= '') and data.description or nil,
                color = data.color or settings.colors[data.type or 'info'],
                fields = data.fields,
                footer = { text = Config.Framework.name }
            }
        }
    }

    PerformHttpRequest(webhook, function(statusCode, responseText)
        if statusCode ~= 200 and statusCode ~= 204 then
            print(('[vcore:discordlogs] webhook post failed (%s): %s'):format(tostring(statusCode), tostring(responseText)))
        end
    end, 'POST', json.encode(payload), {
        ['Content-Type'] = 'application/json'
    })
end

vCore.logs = {
    send = send
}

vCore.registerModule('discordlogs', {})

exports('discordLog', function(category, data)
    send(category, data)
end)
