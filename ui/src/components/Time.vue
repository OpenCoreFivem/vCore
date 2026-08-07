<script setup>
import { ref, computed } from 'vue'
import Icon from '../icons/Icon.vue'
import { useOpenState } from '../composables/useOpenState.js'

defineProps({
    label: { type: String, default: 'Time' },
    placeholder: { type: String, default: 'Select a time' }
})
const emit = defineEmits(['update:modelValue'])

const { open } = useOpenState()
const hour = ref(null)
const minute = ref(null)

const hours = Array.from({ length: 24 }, (_, i) => i)
const minutes = Array.from({ length: 12 }, (_, i) => i * 5)

const pad = (n) => String(n).padStart(2, '0')
const display = computed(() => (hour.value === null || minute.value === null) ? '' : `${pad(hour.value)}:${pad(minute.value)}`)

function pickHour(h) { hour.value = h }
function pickMinute(m) {
    minute.value = m
    if (hour.value !== null) {
        emit('update:modelValue', `${pad(hour.value)}:${pad(m)}`)
        open.value = false
    }
}
</script>

<template>
    <div class="vc-time">
        <span v-if="label" class="vc-time__label">{{ label }}</span>
        <button class="vc-time__control" :class="{ 'is-open': open }" @click="open = !open">
            <span :class="display ? 'vc-time__value' : 'vc-time__placeholder'">{{ display || placeholder }}</span>
            <Icon name="clock" :size="16" :stroke="1.7" />
        </button>

        <Transition name="vc-pop">
            <div v-if="open" class="vc-time__panel">
                <div class="vc-time__col">
                    <button v-for="h in hours" :key="'h' + h" class="vc-time__cell" :class="{ 'is-active': h === hour }" @click="pickHour(h)">{{ pad(h) }}</button>
                </div>
                <div class="vc-time__divider" />
                <div class="vc-time__col">
                    <button v-for="m in minutes" :key="'m' + m" class="vc-time__cell" :class="{ 'is-active': m === minute }" @click="pickMinute(m)">{{ pad(m) }}</button>
                </div>
            </div>
        </Transition>
    </div>
</template>

<style scoped>
.vc-time { position: relative; display: flex; flex-direction: column; gap: 8px; width: 260px; }
.vc-time__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-time__control { display: flex; align-items: center; justify-content: space-between; height: 42px; padding: 0 14px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 14px; cursor: pointer; }
.vc-time__control.is-open { border-color: var(--vc-accent-line); }
.vc-time__value { color: var(--vc-text); font-weight: 700; letter-spacing: 0.04em; }

.vc-time__panel { position: absolute; top: calc(100% + 6px); left: 0; z-index: 5; display: flex; width: 180px; padding: 8px; gap: 4px; border: var(--vc-stroke); border-radius: var(--vc-radius-sm); background: var(--vc-surface-2); box-shadow: var(--vc-shadow); backdrop-filter: blur(14px); }
.vc-time__col { display: flex; flex-direction: column; gap: 2px; flex: 1; max-height: 180px; overflow-y: auto; scrollbar-width: none; }
.vc-time__col::-webkit-scrollbar { display: none; }
.vc-time__divider { width: 1px; background: var(--vc-hairline); }
.vc-time__cell { padding: 8px 0; border: none; border-radius: 7px; background: transparent; color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 13px; font-weight: 700; text-align: center; cursor: pointer; }
.vc-time__cell.is-active { background: var(--vc-accent); color: #fff; }

.vc-pop-enter-active { transition: opacity 0.25s var(--vc-ease), transform 0.25s var(--vc-ease); }
.vc-pop-enter-from { opacity: 0; transform: translateY(-6px); }
</style>
