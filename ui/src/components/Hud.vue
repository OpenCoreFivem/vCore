<script setup>
import Diamond from './Diamond.vue'
import PlayerTag from './PlayerTag.vue'
import Speedometer from './Speedometer.vue'
import { theme } from '../nui/theme.js'

const props = defineProps({
    speed: { type: Number, default: 42 },
    unit: { type: String, default: '' },
    engine: { type: Boolean, default: true },
    belt: { type: Boolean, default: true },
    fuel: { type: Number, default: 68 },
    inVehicle: { type: Boolean, default: true },
    street: { type: String, default: 'St Alta St / Vespucci Blvd' },
    postal: { type: String, default: '7950' },
    zone: { type: String, default: 'W' },
    zoneLabel: { type: String, default: 'Greenzone' },
    alert: { type: String, default: 'Peacetime 5m' },
    username: { type: String, default: 'luckyz' },
    headtag: { type: String, default: 'Staff' },
    gangtag: { type: String, default: 'N/A' },
    dept: { type: String, default: 'SAST' },
    callsign: { type: String, default: '1A-12' },
    elements: {
        type: Object,
        default: () => ({ player: true, location: true, greenzone: true, peacetime: true, voice: false, speedo: true })
    }
})
</script>

<template>
    <div class="vc-hud">
        <div class="vc-hud__mapcol">
            <div class="vc-hud__above">
                <div class="vc-hud__indicators">
                    <div v-if="elements.peacetime" class="vc-hud__ind">
                        <Diamond :color="'#f5a742'" :size="24" icon="alert" :icon-color="'rgba(0,0,0,0.6)'" />
                        <span class="vc-hud__label">{{ alert }}</span>
                    </div>
                    <div v-if="elements.greenzone" class="vc-hud__ind">
                        <Diamond :color="'var(--vc-green)'" :size="24" icon="zone" :icon-color="'rgba(0,0,0,0.55)'" />
                        <span class="vc-hud__label">{{ zoneLabel }}</span>
                    </div>
                </div>
                <div v-if="elements.location" class="vc-hud__location">
                    <span class="vc-hud__street-text">{{ street }}</span>
                    <Diamond :color="'var(--vc-accent)'" :size="24" icon="pin" />
                </div>
            </div>

            <div class="vc-hud__map">
                <span v-if="elements.location" class="vc-hud__postal">
                    <span class="vc-hud__zonecode">{{ zone }}</span>
                    {{ postal }}
                </span>
            </div>
        </div>

        <PlayerTag v-if="elements.player" :username="username" :headtag="headtag" :gangtag="gangtag" :dept="dept" :callsign="callsign" />
    </div>

    <div v-if="elements.speedo && inVehicle" class="vc-hud-speedo">
        <Speedometer :speed="speed" :unit="unit || theme.unit" :engine="engine" :belt="belt" :fuel="fuel" />
    </div>
</template>

<style scoped>
.vc-hud {
    position: fixed;
    left: 24px;
    bottom: 22px;
    display: flex;
    align-items: flex-end;
    gap: 16px;
}

.vc-hud-speedo { position: fixed; right: 30px; bottom: 26px; }

.vc-hud__mapcol { display: flex; flex-direction: column; gap: 8px; }

.vc-hud__above {
    display: flex;
    align-items: flex-end;
    justify-content: space-between;
    width: 460px;
    padding: 0 2px;
    min-height: 20px;
}

.vc-hud__indicators { display: flex; flex-direction: column; gap: 8px; }
.vc-hud__ind { display: inline-flex; align-items: center; gap: 10px; }
.vc-hud__label { font-size: 14px; font-weight: 700; color: #fff; text-shadow: 0 2px 8px rgba(0,0,0,.6); }

.vc-hud__location { display: inline-flex; align-items: center; gap: 10px; }
.vc-hud__street-text { font-size: 13px; font-weight: 700; color: #fff; text-shadow: 0 2px 8px rgba(0,0,0,.6); }

.vc-hud__map {
    position: relative;
    width: 460px;
    height: 240px;
    border-radius: var(--vc-radius-sm);
    border: var(--vc-stroke);
    background:
        linear-gradient(120deg, rgba(77,120,90,0.5), rgba(60,90,120,0.5)),
        repeating-linear-gradient(45deg, rgba(255,255,255,0.04) 0 2px, transparent 2px 24px),
        repeating-linear-gradient(-45deg, rgba(255,255,255,0.04) 0 2px, transparent 2px 32px),
        #191c21;
    box-shadow: var(--vc-shadow);
}

.vc-hud__postal {
    position: absolute; top: 8px; right: 8px;
    display: inline-flex; align-items: center; gap: 8px;
    padding: 5px 11px 5px 5px; border-radius: 9px;
    background: rgba(12, 13, 16, 0.9); border: var(--vc-stroke);
    font-size: 13px; font-weight: 700; color: #fff;
}

.vc-hud__zonecode {
    display: inline-flex; align-items: center; justify-content: center;
    min-width: 20px; height: 20px; padding: 0 5px; border-radius: 6px;
    background: var(--vc-accent); font-size: 11px; font-weight: 700;
}
</style>
