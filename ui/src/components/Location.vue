<script setup>
import Diamond from './Diamond.vue'

defineProps({
    street: { type: String, default: 'St Alta St / Vespucci Blvd' },
    postal: { type: String, default: '7950' },
    zone: { type: String, default: 'W' }
})
</script>

<template>
    <div class="vc-loc">
        <div class="vc-loc__street">
            <span class="vc-loc__street-text">{{ street }}</span>
            <Diamond :color="'var(--vc-accent)'" :size="26" icon="pin" />
        </div>
        <span class="vc-loc__postal">
            <span class="vc-loc__zone">{{ zone }}</span>
            {{ postal }}
        </span>
    </div>
</template>

<style scoped>
.vc-loc { display: flex; flex-direction: column; gap: 10px; align-items: flex-start; }
.vc-loc__street { display: flex; align-items: center; gap: 12px; }
.vc-loc__street-text { font-size: 15px; font-weight: 700; color: #ffffff; text-shadow: 0 2px 8px rgba(0, 0, 0, 0.6); }
.vc-loc__postal {
    display: inline-flex; align-items: center; gap: 8px;
    padding: 6px 12px 6px 6px; border-radius: var(--vc-radius-sm);
    background: rgba(20, 22, 30, 0.85); border: var(--vc-stroke);
    font-size: 14px; font-weight: 700; color: #ffffff;
}
.vc-loc__zone {
    display: inline-flex; align-items: center; justify-content: center;
    min-width: 22px; height: 22px; padding: 0 5px; border-radius: 6px;
    background: var(--vc-accent); font-size: 12px; font-weight: 700;
}
</style>
