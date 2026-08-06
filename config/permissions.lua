Config = Config or {}

Config.Permissions = {
    guildId = GetConvar('vcore:guildId', ''),

    refreshInterval = 15,

    groups = {
        'user',
        'donator',
        'police',
        'gang',
        'staff',
        'admin',
        'owner'
    },

    defaultGroup = 'user',

    roles = {
        ['DISCORD_ROLE_ID_OWNER']   = { 'owner', 'admin', 'staff' },
        ['DISCORD_ROLE_ID_ADMIN']   = { 'admin', 'staff' },
        ['DISCORD_ROLE_ID_STAFF']   = { 'staff' },
        ['DISCORD_ROLE_ID_DONATOR'] = { 'donator' }
    },

    aceMap = {
        owner   = 'group.owner',
        admin   = 'group.admin',
        staff   = 'group.staff',
        donator = 'group.donator',
        police  = 'group.police',
        gang    = 'group.gang',
        user    = 'group.user'
    }
}
