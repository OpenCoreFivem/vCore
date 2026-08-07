<script setup>
import { ref } from 'vue'
import Logo from '../icons/Logo.vue'
import Icon from '../icons/Icon.vue'
import Toggle from './Toggle.vue'
import ColorPicker from './ColorPicker.vue'
import MoveMode from './MoveMode.vue'
import { applyAccent, setUnit, theme } from '../nui/theme.js'

const moving = ref(false)

const options = ref([
    { key: 'player', label: 'Player Info', desc: 'Show the player identity cards.', on: true },
    { key: 'location', label: 'Location', desc: 'Show street name and postal code.', on: true },
    { key: 'greenzone', label: 'Greenzone', desc: 'Show the safezone indicator.', on: true },
    { key: 'peacetime', label: 'Peacetime', desc: 'Show the peacetime status.', on: true },
    { key: 'voice', label: 'Voice', desc: 'Show the talking indicator.', on: false },
    { key: 'speedo', label: 'Speedometer', desc: 'Show the vehicle speedometer.', on: true }
])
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
            </header>

            <div class="vc-hs__accent">
                <ColorPicker label="Accent Color" @update:model-value="applyAccent" />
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
                    <Toggle v-model="option.on" />
                </div>
            </div>

            <button class="vc-hs__move" @click="moving = true">
                <Icon name="move" :size="17" :stroke="1.8" />
                Enter Move Mode
            </button>
        </section>

        <MoveMode v-if="moving" @save="moving = false" @discard="moving = false" />
    </div>
</template>

<style scoped>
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
    backdrop-filter: blur(16px);
}

.vc-hs__head { display: flex; align-items: center; gap: 12px; padding-bottom: 18px; }
.vc-hs__title { display: flex; flex-direction: column; }
.vc-hs__name { font-size: 16px; font-weight: 700; color: var(--vc-text); }
.vc-hs__sub { font-size: 12px; font-weight: 500; color: var(--vc-text-dim); }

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
