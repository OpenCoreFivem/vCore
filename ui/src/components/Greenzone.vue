<script setup>
import Diamond from './Diamond.vue'

defineProps({
    label: { type: String, default: 'Greenzone' },
    color: { type: String, default: 'var(--vc-green)' },
    visible: { type: Boolean, default: true }
})
</script>

<template>
    <Transition name="vc-zone" appear>
        <div v-if="visible" class="vc-zone">
            <Diamond :color="color" :size="34" icon="zone" :icon-color="'rgba(0,0,0,0.55)'" />
            <span class="vc-zone__label">{{ label }}</span>
        </div>
    </Transition>
</template>

<style scoped>
.vc-zone {
    display: inline-flex;
    align-items: center;
    gap: 14px;
}

.vc-zone__label {
    font-size: 22px;
    font-weight: 700;
    letter-spacing: 0.01em;
    color: #ffffff;
    text-shadow: 0 2px 8px rgba(0, 0, 0, 0.6);
}

.vc-zone-enter-active {
    transition: opacity 0.4s var(--vc-ease), transform 0.4s var(--vc-ease);
}

.vc-zone-enter-from {
    opacity: 0;
    transform: translateX(-10px);
}
</style>
