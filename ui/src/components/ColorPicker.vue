<script setup>
import { ref, computed, watch } from 'vue'
import { useOpenState } from '../composables/useOpenState.js'

defineProps({
    label: { type: String, default: 'Color' }
})
const emit = defineEmits(['update:modelValue'])

const { open } = useOpenState()
const hue = ref(250)
const sat = ref(0.72)
const val = ref(0.95)

function hsvToRgb(h, s, v) {
    const c = v * s
    const x = c * (1 - Math.abs(((h / 60) % 2) - 1))
    const m = v - c
    let r = 0, g = 0, b = 0
    if (h < 60) { r = c; g = x } else if (h < 120) { r = x; g = c }
    else if (h < 180) { g = c; b = x } else if (h < 240) { g = x; b = c }
    else if (h < 300) { r = x; b = c } else { r = c; b = x }
    return [Math.round((r + m) * 255), Math.round((g + m) * 255), Math.round((b + m) * 255)]
}

const hex = computed(() => {
    const [r, g, b] = hsvToRgb(hue.value, sat.value, val.value)
    return '#' + [r, g, b].map((n) => n.toString(16).padStart(2, '0')).join('').toUpperCase()
})

const hueColor = computed(() => `hsl(${hue.value}, 100%, 50%)`)

watch(hex, (value) => emit('update:modelValue', value), { immediate: true })

function drag(event, el, onMove) {
    const rect = el.getBoundingClientRect()
    const apply = (e) => {
        const x = Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width))
        const y = Math.min(1, Math.max(0, (e.clientY - rect.top) / rect.height))
        onMove(x, y)
    }
    apply(event)
    const up = () => {
        window.removeEventListener('mousemove', apply)
        window.removeEventListener('mouseup', up)
    }
    window.addEventListener('mousemove', apply)
    window.addEventListener('mouseup', up)
}

function onSquare(event) { drag(event, event.currentTarget, (x, y) => { sat.value = x; val.value = 1 - y }) }
function onHue(event) { drag(event, event.currentTarget, (x) => { hue.value = Math.round(x * 360) }) }
</script>

<template>
    <div class="vc-cp">
        <span v-if="label" class="vc-cp__label">{{ label }}</span>
        <button class="vc-cp__control" :class="{ 'is-open': open }" @click="open = !open">
            <span class="vc-cp__preview">
                <span class="vc-cp__chip" :style="{ background: hex }" />
                {{ hex }}
            </span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6" /></svg>
        </button>

        <Transition name="vc-pop">
            <div v-if="open" class="vc-cp__panel">
                <div class="vc-cp__square" :style="{ background: `linear-gradient(to top, #000, transparent), linear-gradient(to right, #fff, ${hueColor})` }" @mousedown="onSquare">
                    <span class="vc-cp__knob" :style="{ left: sat * 100 + '%', top: (1 - val) * 100 + '%', background: hex }" />
                </div>
                <div class="vc-cp__hue" @mousedown="onHue">
                    <span class="vc-cp__hue-knob" :style="{ left: (hue / 360) * 100 + '%' }" />
                </div>
                <div class="vc-cp__foot">
                    <span class="vc-cp__swatch" :style="{ background: hex }" />
                    <input class="vc-cp__hex" :value="hex" readonly />
                </div>
            </div>
        </Transition>
    </div>
</template>

<style scoped>
.vc-cp { position: relative; display: flex; flex-direction: column; gap: 8px; width: 260px; }
.vc-cp__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-cp__control { display: flex; align-items: center; justify-content: space-between; height: 42px; padding: 0 14px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text); font-family: var(--vc-font); font-size: 14px; font-weight: 700; cursor: pointer; }
.vc-cp__control.is-open { border-color: var(--vc-accent-line); }
.vc-cp__preview { display: inline-flex; align-items: center; gap: 10px; letter-spacing: 0.02em; }
.vc-cp__chip { width: 18px; height: 18px; border-radius: 5px; border: var(--vc-stroke); }
.vc-cp__panel { position: absolute; top: calc(100% + 6px); left: 0; z-index: 5; width: 240px; padding: 14px; border: var(--vc-stroke); border-radius: var(--vc-radius-sm); background: var(--vc-surface-2); box-shadow: var(--vc-shadow); display: flex; flex-direction: column; gap: 12px; backdrop-filter: blur(14px); }
.vc-cp__square { position: relative; height: 140px; border-radius: 8px; border: var(--vc-stroke); cursor: crosshair; }
.vc-cp__knob { position: absolute; width: 14px; height: 14px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 0 0 1px rgba(0,0,0,.5); transform: translate(-50%, -50%); pointer-events: none; }
.vc-cp__hue { position: relative; height: 14px; border-radius: 8px; cursor: pointer; background: linear-gradient(to right, #f00, #ff0, #0f0, #0ff, #00f, #f0f, #f00); }
.vc-cp__hue-knob { position: absolute; top: 50%; width: 14px; height: 14px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 0 0 1px rgba(0,0,0,.5); transform: translate(-50%, -50%); pointer-events: none; }
.vc-cp__foot { display: flex; align-items: center; gap: 10px; }
.vc-cp__swatch { width: 34px; height: 34px; border-radius: 8px; border: var(--vc-stroke); flex-shrink: 0; }
.vc-cp__hex { width: 96px; height: 34px; padding: 0 12px; border-radius: 8px; border: var(--vc-stroke); background: var(--vc-input); color: var(--vc-text); font-family: var(--vc-font); font-size: 13px; font-weight: 700; letter-spacing: 0.02em; outline: none; }
.vc-pop-enter-active { transition: opacity 0.25s var(--vc-ease), transform 0.25s var(--vc-ease); }
.vc-pop-enter-from { opacity: 0; transform: translateY(-6px); }
</style>
