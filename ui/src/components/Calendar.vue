<script setup>
import { ref, computed } from 'vue'
import { useOpenState } from '../composables/useOpenState.js'

const props = defineProps({
    label: { type: String, default: 'Date' },
    placeholder: { type: String, default: 'Select a date' },
    range: { type: Boolean, default: false }
})
const emit = defineEmits(['update:modelValue'])

const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December']
const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa']

const now = new Date()
const { open } = useOpenState()
const view = ref({ year: now.getFullYear(), month: now.getMonth() })
const start = ref(null)
const end = ref(null)

const grid = computed(() => {
    const first = new Date(view.value.year, view.value.month, 1).getDay()
    const days = new Date(view.value.year, view.value.month + 1, 0).getDate()
    const cells = []
    for (let i = 0; i < first; i++) cells.push(null)
    for (let d = 1; d <= days; d++) cells.push(d)
    return cells
})

const pad = (n) => String(n).padStart(2, '0')
const iso = (d) => d ? `${view.value.year}-${pad(view.value.month + 1)}-${pad(d)}` : null

const display = computed(() => {
    if (!start.value) return ''
    if (props.range) return end.value ? `${iso(start.value)} - ${iso(end.value)}` : iso(start.value)
    return iso(start.value)
})

function step(delta) {
    let m = view.value.month + delta
    let y = view.value.year
    if (m < 0) { m = 11; y-- }
    if (m > 11) { m = 0; y++ }
    view.value = { year: y, month: m }
}

function pick(d) {
    if (props.range) {
        if (!start.value || (start.value && end.value)) {
            start.value = d
            end.value = null
        } else if (d < start.value) {
            start.value = d
        } else {
            end.value = d
            emit('update:modelValue', { start: iso(start.value), end: iso(end.value) })
            open.value = false
        }
    } else {
        start.value = d
        emit('update:modelValue', iso(d))
        open.value = false
    }
}

function inRange(d) {
    return props.range && start.value && end.value && d > start.value && d < end.value
}
function isToday(d) {
    return d === now.getDate() && view.value.month === now.getMonth() && view.value.year === now.getFullYear()
}
</script>

<template>
    <div class="vc-cal">
        <span v-if="label" class="vc-cal__label">{{ label }}</span>
        <button class="vc-cal__control" :class="{ 'is-open': open }" @click="open = !open">
            <span :class="display ? 'vc-cal__value' : 'vc-cal__placeholder'">{{ display || placeholder }}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 6a1 1 0 0 1 1-1h14a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6Z" /><path d="M4 10h16" /><path d="M8 3v4" /><path d="M16 3v4" />
            </svg>
        </button>

        <Transition name="vc-pop">
            <div v-if="open" class="vc-cal__panel">
                <header class="vc-cal__head">
                    <button class="vc-cal__nav" @click="step(-1)"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m15 6-6 6 6 6" /></svg></button>
                    <span class="vc-cal__month">{{ months[view.month] }} {{ view.year }}</span>
                    <button class="vc-cal__nav" @click="step(1)"><svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m9 6 6 6-6 6" /></svg></button>
                </header>
                <div class="vc-cal__weekdays"><span v-for="w in weekdays" :key="w">{{ w }}</span></div>
                <div class="vc-cal__grid">
                    <template v-for="(d, index) in grid" :key="index">
                        <span v-if="d === null" class="vc-cal__pad" />
                        <button v-else class="vc-cal__day" :class="{ 'is-selected': d === start || d === end, 'is-range': inRange(d), 'is-today': isToday(d) }" @click="pick(d)">{{ d }}</button>
                    </template>
                </div>
            </div>
        </Transition>
    </div>
</template>

<style scoped>
.vc-cal { position: relative; display: flex; flex-direction: column; gap: 8px; width: 260px; }
.vc-cal__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-cal__control { display: flex; align-items: center; justify-content: space-between; height: 42px; padding: 0 14px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 14px; cursor: pointer; }
.vc-cal__control.is-open { border-color: var(--vc-accent-line); }
.vc-cal__value { color: var(--vc-text); font-weight: 500; }
.vc-cal__panel { position: absolute; top: calc(100% + 6px); left: 0; z-index: 5; width: 268px; padding: 14px; border: var(--vc-stroke); border-radius: var(--vc-radius-sm); background: var(--vc-surface-2); box-shadow: var(--vc-shadow); backdrop-filter: blur(14px); }
.vc-cal__head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 12px; }
.vc-cal__month { font-size: 14px; font-weight: 700; }
.vc-cal__nav { display: inline-flex; width: 28px; height: 28px; align-items: center; justify-content: center; border: var(--vc-stroke); border-radius: 8px; background: transparent; color: var(--vc-text-dim); cursor: pointer; }
.vc-cal__weekdays { display: grid; grid-template-columns: repeat(7, 1fr); margin-bottom: 6px; }
.vc-cal__weekdays span { text-align: center; font-size: 11px; font-weight: 700; color: var(--vc-text-faint); }
.vc-cal__grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 2px; }
.vc-cal__pad { aspect-ratio: 1; }
.vc-cal__day { aspect-ratio: 1; display: inline-flex; align-items: center; justify-content: center; border: none; border-radius: 8px; background: transparent; color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 13px; font-weight: 500; cursor: pointer; }
.vc-cal__day.is-today { color: var(--vc-text); border: var(--vc-stroke); }
.vc-cal__day.is-range { background: var(--vc-accent-soft); color: var(--vc-text); }
.vc-cal__day.is-selected { background: var(--vc-accent); color: #fff; }
.vc-pop-enter-active { transition: opacity 0.25s var(--vc-ease), transform 0.25s var(--vc-ease); }
.vc-pop-enter-from { opacity: 0; transform: translateY(-6px); }
</style>
