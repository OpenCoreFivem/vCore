Config = Config or {}

Config.Restraints = {
    stateKey = 'restraint',
    persist = true,

    attach = {
        bone = 60309,
        offset = { -0.055, 0.06, 0.04 },
        rotation = { 265.0, 155.0, 80.0 }
    },

    propScanInterval = 750,

    types = {
        hard = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            clipset = 'move_m@prisoner_cuffed',
            prop = 'p_cs_cuffs_02_s',
            escapable = false
        },
        soft = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            clipset = 'move_m@prisoner_cuffed',
            prop = 'p_cs_cuffs_02_s',
            escapable = true
        },
        ziptie = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            clipset = 'move_m@prisoner_cuffed',
            prop = false,
            escapable = true
        },
        hostage = {
            anim = { dict = 'random@arrests', clip = 'idle_2_hands_up' },
            clipset = false,
            prop = false,
            escapable = false
        }
    },

    disabledControls = { 21, 22, 24, 25, 37, 44, 45, 47, 140, 141, 142, 143, 257, 263, 264 }
}
