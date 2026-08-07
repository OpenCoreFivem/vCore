<script setup>
import { ref, watch } from 'vue'
import Logo from '../icons/Logo.vue'
import Dropdown from './Dropdown.vue'
import Calendar from './Calendar.vue'
import ColorPicker from './ColorPicker.vue'
import Checkbox from './Checkbox.vue'
import Slider from './Slider.vue'
import Time from './Time.vue'

const props = defineProps({
    title: { type: String, default: '' },
    fields: { type: Array, default: () => [{ type: 'text', label: 'Callsign', placeholder: '' }] },
    confirmText: { type: String, default: 'Confirm' },
    cancelText: { type: String, default: 'Cancel' },
    backdrop: { type: Boolean, default: false },
    token: { type: Number, default: 0 }
})

const emit = defineEmits(['confirm', 'cancel'])
const values = ref({})

function init() {
    const next = {}
    for (const field of props.fields) {
        if (field.type === 'slider') next[field.label] = field.default ?? field.min ?? 0
        else if (field.type === 'checkbox') next[field.label] = field.default ?? false
        else if (field.type === 'multi-select') next[field.label] = field.default ?? []
        else next[field.label] = field.default ?? ''
    }
    values.value = next
}
init()
watch(() => props.token, init)

function set(label, value) {
    values.value[label] = value
}

function confirm() {
    emit('confirm', props.fields.map((field) => values.value[field.label]))
}
</script>

<template>
    <div class="vc-modal-layer" :class="{ 'vc-modal-layer--dim': backdrop }">
        <Transition name="vc-modal" appear>
            <section class="vc-modal" role="dialog" aria-modal="true">
                <header class="vc-modal__head">
                    <Logo :size="42" />
                    <h2 v-if="title" class="vc-modal__title">{{ title }}</h2>
                </header>

                <div class="vc-modal__body">
                    <template v-for="field in fields" :key="field.label">
                        <label v-if="field.type === 'text' || field.type === 'number' || field.type === 'input'" class="vc-field">
                            <span class="vc-field__label">{{ field.label }}</span>
                            <input v-model="values[field.label]" class="vc-field__input" :type="field.type === 'number' ? 'number' : 'text'" :placeholder="field.placeholder" :min="field.min" :max="field.max" />
                        </label>
                        <label v-else-if="field.type === 'textarea'" class="vc-field">
                            <span class="vc-field__label">{{ field.label }}</span>
                            <textarea v-model="values[field.label]" class="vc-field__input vc-field__textarea" :placeholder="field.placeholder" />
                        </label>
                        <Dropdown v-else-if="field.type === 'select' || field.type === 'multi-select'" :label="field.label" :options="field.options" :multiple="field.type === 'multi-select'" :model-value="values[field.label]" @update:model-value="v => set(field.label, v)" />
                        <Calendar v-else-if="field.type === 'date' || field.type === 'date-range'" :label="field.label" :range="field.type === 'date-range'" @update:model-value="v => set(field.label, v)" />
                        <Time v-else-if="field.type === 'time'" :label="field.label" @update:model-value="v => set(field.label, v)" />
                        <ColorPicker v-else-if="field.type === 'color'" :label="field.label" @update:model-value="v => set(field.label, v)" />
                        <Slider v-else-if="field.type === 'slider'" v-model="values[field.label]" :label="field.label" :min="field.min" :max="field.max" :step="field.step" />
                        <div v-else-if="field.type === 'checkbox'" class="vc-field vc-field--row">
                            <Checkbox v-model="values[field.label]" :label="field.label" />
                        </div>
                    </template>
                </div>

                <footer class="vc-modal__foot">
                    <button class="vc-btn vc-btn--ghost" @click="emit('cancel')">{{ cancelText }}</button>
                    <button class="vc-btn vc-btn--accent" @click="confirm">{{ confirmText }}</button>
                </footer>
            </section>
        </Transition>
    </div>
</template>

<style scoped>
.vc-modal-layer { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; }
.vc-modal-layer--dim { background: rgba(0, 0, 0, 0.5); }

.vc-modal {
    width: 320px;
    overflow: visible;
    padding: 22px;
    background: linear-gradient(180deg, var(--vc-modal-top) 0%, var(--vc-modal-bottom) 46%);
    border: var(--vc-stroke);
    border-radius: var(--vc-radius);
    box-shadow: var(--vc-shadow);
}

.vc-modal__head { display: flex; flex-direction: column; align-items: center; gap: 10px; padding-bottom: 20px; }
.vc-modal__title { font-size: 16px; font-weight: 700; color: var(--vc-text); }
.vc-modal__body { display: flex; flex-direction: column; gap: 16px; }

.vc-field { display: flex; flex-direction: column; gap: 8px; }
.vc-field--row { flex-direction: row; align-items: center; }
.vc-field__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-field__input {
    height: 40px; padding: 0 14px; border-radius: var(--vc-radius-sm);
    border: var(--vc-stroke); background: var(--vc-input); color: var(--vc-text);
    font-family: var(--vc-font); font-size: 14px; outline: none;
}
.vc-field__textarea { height: 84px; padding: 12px 14px; resize: none; line-height: 1.4; }
.vc-field__input:focus { border-color: var(--vc-accent-line); }

.vc-modal__foot { display: flex; gap: 10px; margin-top: 22px; }
.vc-btn { flex: 1; height: 40px; border-radius: var(--vc-radius-sm); border: 2px solid transparent; font-family: var(--vc-font); font-size: 13px; font-weight: 700; color: var(--vc-text); cursor: pointer; }
.vc-btn--ghost { background: transparent; border: var(--vc-stroke); color: var(--vc-text-dim); }
.vc-btn--accent { background: var(--vc-accent); }
.vc-btn:active { transform: translateY(1px); }

.vc-modal-enter-active { transition: opacity 0.4s var(--vc-ease), transform 0.4s var(--vc-ease); }
.vc-modal-enter-from { opacity: 0; transform: translateY(10px) scale(0.98); }
</style>
