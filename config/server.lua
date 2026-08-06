Config = Config or {}

Config.Server = {
    discord = {
        token = GetConvar('vcore:discordToken', ''),
        guildId = GetConvar('vcore:guildId', ''),
        refreshInterval = 15,
        roles = {
            ['DISCORD_ROLE_ID_OWNER']   = { 'owner', 'admin', 'staff' },
            ['DISCORD_ROLE_ID_ADMIN']   = { 'admin', 'staff' },
            ['DISCORD_ROLE_ID_STAFF']   = { 'staff' },
            ['DISCORD_ROLE_ID_DONATOR'] = { 'donator' }
        }
    },

    webhooks = {
        default    = '',
        duty       = '',
        staff      = '',
        restraints = '',
        jail       = '',
        robbery    = '',
        vehicles   = ''
    }
}
