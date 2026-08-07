Config = Config or {}

Config.Scoreboard = {
    command = 'scoreboard',
    key = 'F2',
    updateInterval = 2500,

    staffGroups = { 'staff', 'admin', 'owner' },

    departments = {
        police = { 'police' },
        ems = { 'ems' }
    },

    statuses = {
        { label = 'PACIFIC', value = 'Available', color = 'green', icon = 'bag' },
        { label = 'JEWELRY', value = 'Cooldown', color = 'red', icon = 'alert' },
        { label = 'FLEECA', value = 'Progress', color = 'amber', icon = 'badge' }
    }
}
