<script setup>
import { computed } from 'vue'

const props = defineProps({
    modelValue: { type: Number, default: 50 },
    min: { type: Number, default: 0 },
    max: { type: Number, default: 100 },
    step: { type: Number, default: 1 },
    label: { type: String, default: '' }
})
const emit = defineEmits(['update:modelValue'])

const percent = computed(() => ((props.modelValue - props.min) / (props.max - props.min)) * 100)

function drag(event) {
    const rect = event.currentTarget.getBoundingClientRect()
    const apply = (e) => {
        const ratio = Math.min(1, Math.max(0, (e.clientX - rect.left) / rect.width))
        const raw = props.min + ratio * (props.max - props.min)
        const snapped = Math.round(raw / props.step) * props.step
        emit('update:modelValue', Math.min(props.max, Math.max(props.min, snapped)))
    }
    apply(event)
    const up = () => {
        window.removeEventListener('mousemove', apply)
        window.removeEventListener('mouseup', up)
    }
    window.addEventListener('mousemove', apply)
    window.addEventListener('mouseup', up)
}
</script>

<template>
    <div class="vc-slider">
        <div v-if="label" class="vc-slider__head">
            <span class="vc-slider__label">{{ label }}</span>
            <span class="vc-slider__value">{{ modelValue }}</span>
        </div>
        <div class="vc-slider__track" @mousedown="drag">
            <span class="vc-slider__fill" :style="{ width: percent + '%' }" />
            <span class="vc-slider__knob" :style="{ left: percent + '%' }" />
        </div>
    </div>
</template>

<style scoped>
.vc-slider { display: flex; flex-direction: column; gap: 10px; width: 100%; }
.vc-slider__head { display: flex; align-items: center; justify-content: space-between; }
.vc-slider__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-slider__value { font-size: 13px; font-weight: 700; color: var(--vc-accent-hi); }

.vc-slider__track { position: relative; height: 8px; border-radius: 999px; background: var(--vc-surface-2); border: var(--vc-stroke); cursor: pointer; }
.vc-slider__fill { position: absolute; left: 0; top: 0; bottom: 0; border-radius: 999px; background: var(--vc-accent); }
.vc-slider__knob { position: absolute; top: 50%; width: 16px; height: 16px; border-radius: 50%; background: #fff; border: 2px solid var(--vc-accent); transform: translate(-50%, -50%); box-shadow: 0 2px 6px rgba(0,0,0,.4); pointer-events: none; }
</style>
