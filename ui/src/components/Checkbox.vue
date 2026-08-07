<script setup>
import Icon from '../icons/Icon.vue'

defineProps({
    modelValue: { type: Boolean, default: false },
    label: { type: String, default: '' }
})
const emit = defineEmits(['update:modelValue'])
</script>

<template>
    <button
        class="vc-check"
        :class="{ 'is-on': modelValue }"
        role="checkbox"
        :aria-checked="modelValue"
        @click="emit('update:modelValue', !modelValue)"
    >
        <span class="vc-check__box">
            <Icon v-if="modelValue" name="check" :size="14" :stroke="2.4" />
        </span>
        <span v-if="label" class="vc-check__label">{{ label }}</span>
    </button>
</template>

<style scoped>
.vc-check {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    padding: 0;
    background: transparent;
    border: none;
    cursor: pointer;
    font-family: var(--vc-font);
}

.vc-check__box {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 22px;
    height: 22px;
    flex-shrink: 0;
    border-radius: 7px;
    border: var(--vc-stroke);
    background: var(--vc-surface-2);
    color: #ffffff;
    transition: background 0.15s var(--vc-ease), border-color 0.15s var(--vc-ease);
}

.vc-check.is-on .vc-check__box {
    background: var(--vc-accent);
    border-color: var(--vc-accent);
}

.vc-check__label { font-size: 13.5px; font-weight: 600; color: var(--vc-text); }
</style>
