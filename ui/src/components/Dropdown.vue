<script setup>
import { ref, computed } from 'vue'
import { useOpenState } from '../composables/useOpenState.js'
import Icon from '../icons/Icon.vue'

const props = defineProps({
    label: { type: String, default: 'Department' },
    placeholder: { type: String, default: 'Select an option' },
    options: { type: Array, default: () => ['Police', 'Sheriff', 'EMS', 'Dispatch'] },
    modelValue: { type: [String, Array], default: '' },
    multiple: { type: Boolean, default: false }
})
const emit = defineEmits(['update:modelValue'])

const { open } = useOpenState()

const optionValue = (option) => (typeof option === 'object' ? option.value : option)
const optionLabel = (option) => (typeof option === 'object' ? option.label : option)

const selectedArray = computed(() => (Array.isArray(props.modelValue) ? props.modelValue : []))

const display = computed(() => {
    if (props.multiple) {
        const count = selectedArray.value.length
        return count ? `${count} selected` : ''
    }
    return props.modelValue || ''
})

function isSelected(option) {
    const value = optionValue(option)
    return props.multiple ? selectedArray.value.includes(value) : props.modelValue === value
}

function choose(option) {
    const value = optionValue(option)
    if (props.multiple) {
        const next = selectedArray.value.slice()
        const index = next.indexOf(value)
        if (index >= 0) next.splice(index, 1)
        else next.push(value)
        emit('update:modelValue', next)
    } else {
        emit('update:modelValue', value)
        open.value = false
    }
}
</script>

<template>
    <div class="vc-dd">
        <span v-if="label" class="vc-dd__label">{{ label }}</span>
        <button class="vc-dd__control" :class="{ 'is-open': open }" @click="open = !open">
            <span :class="display ? 'vc-dd__value' : 'vc-dd__placeholder'">{{ display || placeholder }}</span>
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                <path d="m6 9 6 6 6-6" />
            </svg>
        </button>

        <Transition name="vc-dd-list">
            <ul v-if="open" class="vc-dd__list">
                <li v-for="option in options" :key="optionValue(option)">
                    <button class="vc-dd__option" :class="{ 'is-selected': isSelected(option) }" @click="choose(option)">
                        <span>{{ optionLabel(option) }}</span>
                        <Icon v-if="multiple && isSelected(option)" name="check" :size="15" :stroke="2.2" />
                    </button>
                </li>
            </ul>
        </Transition>
    </div>
</template>

<style scoped>
.vc-dd { position: relative; display: flex; flex-direction: column; gap: 8px; width: 260px; }
.vc-dd__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-dd__control { display: flex; align-items: center; justify-content: space-between; height: 42px; padding: 0 14px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 14px; cursor: pointer; }
.vc-dd__control.is-open { border-color: var(--vc-accent-line); }
.vc-dd__value { color: var(--vc-text); font-weight: 500; }
.vc-dd__list { position: absolute; top: calc(100% + 6px); left: 0; right: 0; z-index: 5; list-style: none; padding: 6px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); box-shadow: var(--vc-shadow); backdrop-filter: blur(14px); max-height: 220px; overflow-y: auto; scrollbar-width: none; }
.vc-dd__list::-webkit-scrollbar { display: none; }
.vc-dd__option { display: flex; align-items: center; justify-content: space-between; width: 100%; text-align: left; padding: 9px 12px; border: none; border-radius: 8px; background: transparent; color: var(--vc-text-dim); font-family: var(--vc-font); font-size: 13.5px; font-weight: 500; cursor: pointer; }
.vc-dd__option.is-selected { background: var(--vc-accent-soft); color: var(--vc-text); }
.vc-dd-list-enter-active { transition: opacity 0.25s var(--vc-ease), transform 0.25s var(--vc-ease); }
.vc-dd-list-enter-from { opacity: 0; transform: translateY(-6px); }
</style>
