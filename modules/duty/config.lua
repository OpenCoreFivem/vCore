Config = Config or {}

Config.Duty = {
    command = 'duty',
    stateKey = 'vcore:duty',

    updateInterval = 2000,
    staleAfter = 15000,
    visibleRadius = 350.0,

    blip = {
        sprite = 1,
        scale = 0.9,
        shortRange = false,
        showHeading = true,
        category = 7
    },

    vehicleSprites = {
        foot = 1,
        car  = 225,
        boat = 427,
        heli = 43,
        plane = 90,
        bike = 226
    },

    notify = {
        position = 'top-right',
        duration = 5000
    },

    identityNamespace = 'vcore_duty_identity',

    departments = {
        {
            id = 'police',
            label = 'San Andreas State Police',
            ace = 'duty.police',
            color = 38,
            discordColor = 0x2F6FED,
            sprite = 1,
            callsignPrefix = 'PD'
        },
        {
            id = 'sheriff',
            label = "Sheriff's Office",
            ace = 'duty.sheriff',
            color = 5,
            discordColor = 0xC9A227,
            sprite = 1,
            callsignPrefix = 'SO'
        },
        {
            id = 'ems',
            label = 'Emergency Medical Services',
            ace = 'duty.ems',
            color = 1,
            discordColor = 0xE0392B,
            sprite = 61,
            callsignPrefix = 'EMS'
        },
        {
            id = 'fire',
            label = 'Fire Department',
            ace = 'duty.fire',
            color = 17,
            discordColor = 0xE07C1F,
            sprite = 436,
            callsignPrefix = 'FD'
        },
        {
            id = 'doj',
            label = 'Department of Justice',
            ace = 'duty.doj',
            color = 27,
            discordColor = 0x5A5FBF,
            sprite = 419,
            callsignPrefix = 'DOJ'
        }
    }
}
