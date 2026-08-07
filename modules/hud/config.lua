Config = Config or {}

Config.Hud = {
    command = 'hudsettings',
    settingsKey = 'F7',
    updateInterval = 200,

    defaults = {
        elements = {
            player = true,
            location = true,
            greenzone = true,
            peacetime = true,
            voice = false,
            speedo = true
        },
        accent = '#5946fc',
        unit = 'MPH',
        positions = {}
    },

    seatbelt = {
        enabled = true,
        key = 'B',
        minEjectSpeed = 90.0,
        harshDelta = 55.0,
        sound = true
    },

    speedo = {
        max = 180
    }
}
