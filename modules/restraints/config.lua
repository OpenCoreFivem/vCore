Config = Config or {}

Config.Restraints = {
    stateKey = 'restraint',
    persist = true,

    types = {
        hard = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            escapable = false
        },
        soft = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            escapable = true
        },
        ziptie = {
            anim = { dict = 'mp_arresting', clip = 'idle' },
            escapable = true
        },
        hostage = {
            anim = { dict = 'random@arrests', clip = 'idle_2_hands_up' },
            escapable = false
        }
    },

    disabledControls = { 21, 22, 24, 25, 37, 44, 45, 47, 140, 141, 142, 143, 257, 263, 264 }
}
