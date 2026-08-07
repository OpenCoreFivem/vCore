<script setup>
const props = defineProps({
    modelValue: { type: Boolean, default: false }
})
const emit = defineEmits(['update:modelValue'])
</script>

<template>
    <button
        class="vc-toggle"
        :class="{ 'is-on': modelValue }"
        role="switch"
        :aria-checked="modelValue"
        @click="emit('update:modelValue', !modelValue)"
    >
        <span class="vc-toggle__knob" />
    </button>
</template>

<style scoped>
.vc-toggle {
    position: relative;
    width: 44px;
    height: 24px;
    flex-shrink: 0;
    padding: 0;
    border-radius: 999px;
    border: var(--vc-stroke);
    background: var(--vc-surface-2);
    cursor: pointer;
    transition: background 0.2s var(--vc-ease), border-color 0.2s var(--vc-ease);
}

.vc-toggle.is-on {
    background: var(--vc-accent);
    border-color: var(--vc-accent);
}

.vc-toggle__knob {
    position: absolute;
    top: 2px;
    left: 2px;
    width: 16px;
    height: 16px;
    border-radius: 50%;
    background: #ffffff;
    transition: transform 0.2s var(--vc-ease);
}

.vc-toggle.is-on .vc-toggle__knob {
    transform: translateX(20px);
}
</style>
