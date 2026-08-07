Config = Config or {}

Config.Deathscreen = {
    testCommand = 'dead',

    bleedoutTime = 300,
    reviveHealth = 200,

    respawn = {
        control = 38,
        label = 'E',
        holdTime = 3000
    },

    distress = {
        control = 47,
        label = 'G',
        cooldown = 60
    },

    fadeTime = 800,
    timecycle = 'Dead_02',
    postfx = 'DeathFailMPIn',

    emsGroups = { 'ems' },
    adminGroups = { 'staff', 'admin', 'owner' },

    respawnLocations = {
        ['Los Santos'] = {
            x = 298.2,
            y = -584.17,
            z = 43.26,
            h = 0.0
        },
        ['Sandy Shores'] = {
            x = 1841.0413,
            y = 3670.0869,
            z = 33.6801,
            h = 0.0
        },
        ['Paleto Bay'] = {
            x = -248.1,
            y = 6332.6,
            z = 32.43,
            h = 0.0
        }
    }
}
