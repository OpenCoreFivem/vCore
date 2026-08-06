Config = Config or {}

Config.Tags = {
    command = 'tags',
    stateKey = 'vcore:tags',
    drawDistance = 20.0,
    height = 1.0,
    lineGap = 0.13,
    scale = 0.35,

    autoSelectHead = true,
    autoSelectChat = true,

    headtags = {
        { group = 'owner',   label = 'Owner',   color = '~r~' },
        { group = 'admin',   label = 'Admin',   color = '~o~' },
        { group = 'staff',   label = 'Staff',   color = '~b~' },
        { group = 'donator', label = 'Donator', color = '~y~' },
        { roles = { 'DISCORD_ROLE_ID_EXAMPLE' }, label = 'Partner', color = '~p~' }
    },

    gangtags = {
        { group = 'gang', label = 'Grove Street', color = '~g~' },
        { group = 'gang', label = 'Ballas',       color = '~p~' },
        { group = 'gang', label = 'Vagos',        color = '~y~' },
        { roles = { 'DISCORD_ROLE_ID_EXAMPLE' }, label = 'Cartel', color = '~r~' }
    },

    chattags = {
        { group = 'owner',   label = 'OWNER',   color = '^1' },
        { group = 'admin',   label = 'ADMIN',   color = '^1' },
        { group = 'staff',   label = 'STAFF',   color = '^5' },
        { group = 'donator', label = 'DONATOR', color = '^3' }
    }
}
