<script setup>
import { computed } from 'vue'
import DeathEmblem from './DeathEmblem.vue'
import Icon from '../icons/Icon.vue'
import { fetchNui } from '../nui/bus.js'

const props = defineProps({
    respawning: { type: Boolean, default: false },
    canRespawn: { type: Boolean, default: false },
    remaining: { type: Number, default: 0 },
    locations: { type: Array, default: () => [] },
    distressKey: { type: String, default: 'G' },
    distressCooldown: { type: Number, default: 0 },
    status: { type: String, default: 'You have been critically wounded' }
})

const clock = computed(() => {
    const total = Math.max(0, Math.floor(props.remaining))
    const m = Math.floor(total / 60)
    const s = total % 60
    return `${m}:${String(s).padStart(2, '0')}`
})

function respawn(location) {
    fetchNui('death:respawn', { location })
}
</script>

<template>
    <div class="vc-death">
        <div class="vc-death__scrim" />

        <div class="vc-death__core">
            <div class="vc-death__emblem">
                <DeathEmblem :size="380" />
            </div>

            <h1 class="vc-death__title">You Are Dead</h1>
            <p class="vc-death__status">{{ status }}</p>

            <div v-if="respawning" class="vc-death__block">
                <span class="vc-death__respawning">Respawning<span class="vc-death__dots" /></span>
            </div>

            <div v-else-if="canRespawn" class="vc-death__block">
                <span class="vc-death__pick-label">Select a respawn location</span>
                <div class="vc-death__locations">
                    <button
                        v-for="loc in locations"
                        :key="loc"
                        class="vc-death__loc"
                        @click="respawn(loc)"
                    >
                        <Icon name="pin" :size="18" :stroke="1.8" />
                        <span>{{ loc }}</span>
                    </button>
                </div>
            </div>

            <div v-else class="vc-death__block">
                <span class="vc-death__timer-label">Respawn available in</span>
                <span class="vc-death__clock">{{ clock }}</span>
            </div>
        </div>

        <div v-if="!canRespawn && !respawning" class="vc-death__foot">
            <div class="vc-death__hint" :class="{ 'is-cool': distressCooldown > 0 }">
                <kbd>{{ distressKey }}</kbd>
                <span v-if="distressCooldown > 0">EMS notified ({{ distressCooldown }}s)</span>
                <span v-else>Call EMS</span>
            </div>
        </div>
    </div>
</template>

<style scoped>
.vc-death { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; font-family: var(--vc-font); overflow: hidden; }
.vc-death__scrim {
    position: absolute; inset: 0;
    background:
        radial-gradient(120% 90% at 50% 42%, rgba(40, 6, 6, 0.35) 0%, rgba(6, 6, 8, 0.86) 60%, rgba(3, 3, 4, 0.97) 100%);
    backdrop-filter: grayscale(0.7) brightness(0.65) blur(2px);
}

.vc-death__core { position: relative; display: flex; flex-direction: column; align-items: center; text-align: center; }
.vc-death__emblem { margin-bottom: -34px; filter: drop-shadow(0 0 40px rgba(255, 59, 59, 0.35)); }

.vc-death__title { font-size: 40px; font-weight: 800; letter-spacing: 0.14em; text-transform: uppercase; color: #fff; margin: 0; text-shadow: 0 0 30px rgba(255, 59, 59, 0.45); }
.vc-death__status { margin: 10px 0 0; font-size: 14px; font-weight: 500; letter-spacing: 0.03em; color: rgba(255, 255, 255, 0.55); }

.vc-death__block { margin-top: 30px; display: flex; flex-direction: column; align-items: center; gap: 14px; }
.vc-death__timer-label, .vc-death__pick-label { font-size: 11px; font-weight: 700; letter-spacing: 0.18em; text-transform: uppercase; color: rgba(255, 255, 255, 0.4); }
.vc-death__clock { font-size: 34px; font-weight: 800; letter-spacing: 0.08em; color: #fff; font-variant-numeric: tabular-nums; }
.vc-death__respawning { font-size: 20px; font-weight: 800; letter-spacing: 0.12em; text-transform: uppercase; color: #fff; }
.vc-death__dots { display: inline-block; width: 1.4em; text-align: left; }
.vc-death__dots::after { content: ''; animation: vc-death-dots 1.2s steps(4, end) infinite; }
@keyframes vc-death-dots { 0% { content: ''; } 25% { content: '.'; } 50% { content: '..'; } 75% { content: '...'; } }

.vc-death__locations { display: flex; align-items: center; justify-content: center; gap: 12px; flex-wrap: wrap; max-width: 620px; }
.vc-death__loc {
    display: inline-flex; align-items: center; gap: 10px;
    padding: 13px 22px; border-radius: 12px;
    border: 1px solid rgba(255, 255, 255, 0.12);
    background: rgba(16, 16, 20, 0.72);
    color: #fff; font-family: var(--vc-font); font-size: 14px; font-weight: 700;
    cursor: pointer; backdrop-filter: blur(10px);
    transition: border-color 0.15s var(--vc-ease), background 0.15s var(--vc-ease), transform 0.15s var(--vc-ease);
}
.vc-death__loc:hover { border-color: rgba(255, 59, 59, 0.7); background: rgba(255, 59, 59, 0.14); transform: translateY(-2px); }
.vc-death__loc :deep(svg) { color: var(--vc-red); }

.vc-death__foot { position: absolute; bottom: 46px; left: 0; right: 0; display: flex; align-items: center; justify-content: center; gap: 16px; }
.vc-death__hint { display: inline-flex; align-items: center; gap: 10px; padding: 9px 14px; border-radius: 10px; border: 1px solid rgba(255, 255, 255, 0.1); background: rgba(14, 14, 17, 0.7); font-size: 13px; font-weight: 600; color: rgba(255, 255, 255, 0.72); backdrop-filter: blur(10px); }
.vc-death__hint.is-cool { color: rgba(255, 255, 255, 0.4); }
.vc-death__hint kbd { display: inline-flex; align-items: center; justify-content: center; min-width: 24px; height: 24px; padding: 0 6px; border-radius: 6px; border: 1px solid rgba(255, 255, 255, 0.16); background: rgba(255, 255, 255, 0.06); font-family: var(--vc-font); font-size: 12px; font-weight: 800; color: #fff; }
</style>
