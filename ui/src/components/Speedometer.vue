<script setup>
import { computed } from 'vue'
import Icon from '../icons/Icon.vue'

const props = defineProps({
    speed: { type: Number, default: 42 },
    unit: { type: String, default: 'MPH' },
    max: { type: Number, default: 180 },
    segments: { type: Number, default: 22 },
    engine: { type: Boolean, default: true },
    belt: { type: Boolean, default: true },
    fuel: { type: Number, default: 68 }
})

const filled = computed(() => Math.min(props.segments, Math.round((props.speed / props.max) * props.segments)))

function segColor(index) {
    const ratio = index / props.segments
    if (ratio < 0.6) return 'var(--vc-green)'
    if (ratio < 0.82) return '#f5c542'
    return 'var(--vc-red)'
}

const lowFuel = computed(() => props.fuel <= 20)
</script>

<template>
    <div class="vc-speedo">
        <div class="vc-speedo__top">
            <div class="vc-speedo__num">
                <span class="vc-speedo__val">{{ Math.round(speed) }}</span>
                <span class="vc-speedo__unit">{{ unit }}</span>
            </div>
            <div class="vc-speedo__status">
                <Icon name="engine" :size="16" :stroke="1.9" :style="{ color: engine ? 'var(--vc-green)' : 'var(--vc-red)' }" />
                <Icon name="belt" :size="16" :stroke="1.9" :style="{ color: belt ? 'var(--vc-green)' : 'var(--vc-red)' }" />
                <Icon name="fuel" :size="16" :stroke="1.9" :style="{ color: lowFuel ? 'var(--vc-red)' : 'rgba(255,255,255,0.55)' }" />
            </div>
        </div>

        <div class="vc-speedo__bars">
            <span
                v-for="i in segments"
                :key="i"
                class="vc-speedo__bar"
                :style="{ background: i <= filled ? segColor(i - 1) : 'rgba(255,255,255,0.16)' }"
            />
        </div>
    </div>
</template>

<style scoped>
.vc-speedo { display: inline-flex; flex-direction: column; gap: 8px; min-width: 200px; }
.vc-speedo__top { display: flex; align-items: center; justify-content: space-between; gap: 16px; }
.vc-speedo__num { display: flex; align-items: baseline; gap: 6px; text-shadow: 0 2px 8px rgba(0, 0, 0, 0.75); }
.vc-speedo__val { font-size: 32px; font-weight: 700; letter-spacing: -0.02em; color: #ffffff; line-height: 1; }
.vc-speedo__unit { font-size: 13px; font-weight: 700; letter-spacing: 0.06em; color: var(--vc-text-dim); }

.vc-speedo__status { display: flex; align-items: center; gap: 10px; filter: drop-shadow(0 2px 6px rgba(0, 0, 0, 0.7)); }

.vc-speedo__bars { display: flex; align-items: flex-end; gap: 2px; filter: drop-shadow(0 2px 6px rgba(0, 0, 0, 0.6)); }
.vc-speedo__bar { flex: 1; height: 16px; border-radius: 2px; }
</style>
