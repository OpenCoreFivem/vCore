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
        { group = 'owner',   label = 'Owner',   color = { 255, 84, 84 } },
        { group = 'admin',   label = 'Admin',   color = { 255, 140, 66 } },
        { group = 'staff',   label = 'Staff',   color = { 88, 166, 255 } },
        { group = 'donator', label = 'Donator', color = { 255, 215, 0 } }
    },

    gangtags = {
        { group = 'gang', label = 'Grove Street', color = { 34, 197, 94 } },
        { group = 'gang', label = 'Ballas',       color = { 168, 85, 247 } },
        { group = 'gang', label = 'Vagos',        color = { 250, 204, 21 } }
    },

    chattags = {
        { group = 'owner',   label = 'OWNER',   color = '^1' },
        { group = 'admin',   label = 'ADMIN',   color = '^1' },
        { group = 'staff',   label = 'STAFF',   color = '^5' },
        { group = 'donator', label = 'DONATOR', color = '^3' }
    }
}
