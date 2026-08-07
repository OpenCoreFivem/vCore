<script setup>
import Icon from '../icons/Icon.vue'

const props = defineProps({
    color: { type: String, default: 'var(--vc-accent)' },
    size: { type: Number, default: 34 },
    icon: { type: String, default: '' },
    iconColor: { type: String, default: '#ffffff' }
})
</script>

<template>
    <span class="vc-diamond" :style="{ width: size + 'px', height: size + 'px', background: color }">
        <span v-if="icon" class="vc-diamond__icon" :style="{ color: iconColor }">
            <Icon :name="icon" :size="Math.round(size * 0.5)" />
        </span>
    </span>
</template>

<style scoped>
.vc-diamond {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    border-radius: 7px;
    border: var(--vc-stroke);
    transform: rotate(45deg);
    flex-shrink: 0;
}

.vc-diamond__icon {
    display: inline-flex;
    transform: rotate(-45deg);
}
</style>
