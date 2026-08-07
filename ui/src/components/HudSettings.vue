<script setup>
import Logo from '../icons/Logo.vue'
import Icon from '../icons/Icon.vue'
import Toggle from './Toggle.vue'
import ColorPicker from './ColorPicker.vue'
import { applyAccent, setUnit, theme } from '../nui/theme.js'
import { state } from '../nui/bus.js'

const emit = defineEmits(['move', 'close'])

const options = [
    { key: 'player', label: 'Player Info', desc: 'Show your name, id, tags, and status.' },
    { key: 'location', label: 'Location', desc: 'Show the street name.' },
    { key: 'postal', label: 'Postal', desc: 'Show the zone and postal code.' },
    { key: 'vitals', label: 'Health & Armor', desc: 'Show the health and armor bars.' },
    { key: 'greenzone', label: 'Greenzone', desc: 'Show the safezone indicator.' },
    { key: 'peacetime', label: 'Peacetime', desc: 'Show the peacetime status.' },
    { key: 'voice', label: 'Voice', desc: 'Show the talking indicator.' },
    { key: 'speedo', label: 'Speedometer', desc: 'Show the vehicle speedometer.' },
    { key: 'watermark', label: 'Watermark', desc: 'Show the server watermark logo.' }
]

function toggle(key, value) {
    state.hud.elements[key] = value
}
</script>

<template>
    <div class="vc-hs-wrap">
        <section class="vc-hs">
            <header class="vc-hs__head">
                <Logo :size="32" />
                <div class="vc-hs__title">
                    <span class="vc-hs__name">HUD Settings</span>
                    <span class="vc-hs__sub">Customize your interface</span>
                </div>
                <button class="vc-hs__x" @click="emit('close')">
                    <Icon name="close" :size="18" :stroke="2" />
                </button>
            </header>

            <div class="vc-hs__accent">
                <ColorPicker label="Accent Color" :model-value="theme.accent" @update:model-value="applyAccent" />
            </div>

            <div class="vc-hs__units">
                <span class="vc-hs__label">Speed Units</span>
                <div class="vc-hs__seg">
                    <button :class="{ 'is-on': theme.unit === 'MPH' }" @click="setUnit('MPH')">MPH</button>
                    <button :class="{ 'is-on': theme.unit === 'KMH' }" @click="setUnit('KMH')">KM/H</button>
                </div>
            </div>

            <div class="vc-hs__list">
                <div v-for="option in options" :key="option.key" class="vc-hs__card">
                    <div class="vc-hs__text">
                        <span class="vc-hs__label">{{ option.label }}</span>
                        <span class="vc-hs__desc">{{ option.desc }}</span>
                    </div>
                    <Toggle :model-value="state.hud.elements[option.key]" @update:model-value="v => toggle(option.key, v)" />
                </div>
            </div>

            <button class="vc-hs__move" @click="emit('move')">
                <Icon name="move" :size="17" :stroke="1.8" />
                Enter Move Mode
            </button>
        </section>
    </div>
</template>

<style scoped>
.vc-hs-wrap { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; }
.vc-hs {
    display: flex;
    flex-direction: column;
    width: 340px;
    max-height: 82vh;
    padding: 20px;
    border-radius: var(--vc-radius);
    border: var(--vc-stroke);
    background: var(--vc-surface);
    box-shadow: var(--vc-shadow);
}

.vc-hs__head { display: flex; align-items: center; gap: 12px; padding-bottom: 18px; }
.vc-hs__title { display: flex; flex-direction: column; flex: 1; }
.vc-hs__name { font-size: 16px; font-weight: 700; color: var(--vc-text); }
.vc-hs__sub { font-size: 12px; font-weight: 500; color: var(--vc-text-dim); }
.vc-hs__x { display: inline-flex; align-items: center; justify-content: center; width: 34px; height: 34px; border-radius: 9px; border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text-dim); cursor: pointer; }

.vc-hs__accent { padding-bottom: 16px; }
.vc-hs__accent :deep(.vc-cp) { width: 100%; }

.vc-hs__units { display: flex; flex-direction: column; gap: 8px; padding-bottom: 16px; }
.vc-hs__seg { display: flex; gap: 6px; padding: 4px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); }
.vc-hs__seg button { flex: 1; height: 34px; border: none; border-radius: 8px; background: transparent; color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 13px; font-weight: 700; cursor: pointer; }
.vc-hs__seg button.is-on { background: var(--vc-accent); color: #fff; }

.vc-hs__list { display: flex; flex-direction: column; gap: 8px; overflow-y: auto; scrollbar-width: none; }
.vc-hs__list::-webkit-scrollbar { display: none; }

.vc-hs__card {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 12px 14px;
    border-radius: var(--vc-radius-sm);
    border: var(--vc-stroke);
    background: var(--vc-surface-2);
}

.vc-hs__text { display: flex; flex-direction: column; gap: 2px; }
.vc-hs__label { font-size: 13.5px; font-weight: 700; color: var(--vc-text); }
.vc-hs__desc { font-size: 11.5px; font-weight: 500; line-height: 1.35; color: var(--vc-text-dim); }

.vc-hs__move {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 9px;
    margin-top: 16px;
    height: 44px;
    border-radius: var(--vc-radius-sm);
    border: 2px solid transparent;
    background: var(--vc-accent);
    color: #ffffff;
    font-family: var(--vc-font);
    font-size: 13.5px;
    font-weight: 700;
    cursor: pointer;
}
.vc-hs__move:active { transform: translateY(1px); }
</style>
