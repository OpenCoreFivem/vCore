Config = Config or {}

Config.Permissions = {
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
