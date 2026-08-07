Config = Config or {}

Config.Hud = {
    command = 'hudsettings',
    settingsKey = 'F7',
    updateInterval = 200,

    defaults = {
        elements = {
            peacetime = true,
            greenzone = true,
            location = true,
            postal = true,
            vitals = true,
            player = true,
            voice = false,
            speedo = true,
            watermark = true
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
