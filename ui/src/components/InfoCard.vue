<script setup>
import Icon from '../icons/Icon.vue'

defineProps({
    items: {
        type: Array,
        default: () => [{ icon: 'user', label: 'Label', value: 'N/A', color: 'var(--vc-accent)' }]
    }
})
</script>

<template>
    <div class="vc-info">
        <template v-for="(item, index) in items" :key="index">
            <span v-if="index > 0" class="vc-info__divider">//</span>
            <span class="vc-info__item">
                <Icon v-if="item.icon" :name="item.icon" :size="16" :stroke="1.8" :style="{ color: item.color }" />
                <span v-if="item.text" class="vc-info__value" :style="{ color: item.color }">{{ item.text }}</span>
                <template v-else>
                    <span class="vc-info__label">{{ item.label }}:</span>
                    <span class="vc-info__value" :style="{ color: item.color }">{{ item.value }}</span>
                </template>
            </span>
        </template>
    </div>
</template>

<style scoped>
.vc-info {
    display: inline-flex;
    align-items: center;
    gap: 14px;
    padding: 11px 16px;
    border-radius: 12px;
    border: var(--vc-stroke);
    background: var(--vc-surface);
    backdrop-filter: blur(14px);
    box-shadow: var(--vc-shadow);
}

.vc-info__item { display: inline-flex; align-items: center; gap: 8px; font-size: 13px; font-weight: 700; white-space: nowrap; }
.vc-info__label { color: var(--vc-text); }
.vc-info__value { color: var(--vc-accent); }
.vc-info__divider { color: var(--vc-text-faint); font-size: 13px; font-weight: 700; }
</style>
