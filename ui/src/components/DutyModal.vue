<script setup>
import { ref } from 'vue'
import Logo from '../icons/Logo.vue'
import Dropdown from './Dropdown.vue'

defineProps({
    departments: { type: Array, default: () => ['Police', 'Sheriff', 'EMS', 'Dispatch'] },
    token: { type: Number, default: 0 }
})

const emit = defineEmits(['onduty', 'offduty'])
const callsign = ref('')
</script>

<template>
    <div class="vc-duty-layer">
        <Transition name="vc-duty" appear>
            <section class="vc-duty" role="dialog" aria-modal="true">
                <header class="vc-duty__head">
                    <Logo :size="44" />
                    <h2 class="vc-duty__title">Go On Duty</h2>
                    <p class="vc-duty__sub">Select your department and callsign</p>
                </header>

                <div class="vc-duty__body">
                    <Dropdown label="Department" :options="departments" placeholder="Select department" />
                    <label class="vc-duty__field">
                        <span class="vc-duty__label">Callsign</span>
                        <input v-model="callsign" class="vc-duty__input" type="text" placeholder="1A-12" />
                    </label>
                </div>

                <footer class="vc-duty__foot">
                    <button class="vc-duty__btn vc-duty__btn--off" @click="emit('offduty')">Off Duty</button>
                    <button class="vc-duty__btn vc-duty__btn--on" @click="emit('onduty', { callsign })">On Duty</button>
                </footer>
            </section>
        </Transition>
    </div>
</template>

<style scoped>
.vc-duty-layer { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; }

.vc-duty {
    width: 320px;
    padding: 24px;
    background: linear-gradient(180deg, var(--vc-modal-top) 0%, var(--vc-modal-bottom) 46%);
    border: var(--vc-stroke);
    border-radius: var(--vc-radius);
    box-shadow: var(--vc-shadow);
}

.vc-duty__head { display: flex; flex-direction: column; align-items: center; gap: 8px; padding-bottom: 22px; }
.vc-duty__title { font-size: 18px; font-weight: 700; color: var(--vc-text); }
.vc-duty__sub { font-size: 12.5px; font-weight: 500; color: var(--vc-text-dim); }

.vc-duty__body { display: flex; flex-direction: column; gap: 16px; }
.vc-duty__field { display: flex; flex-direction: column; gap: 8px; }
.vc-duty__label { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-duty__input {
    height: 42px; padding: 0 14px; border-radius: var(--vc-radius-sm);
    border: var(--vc-stroke); background: var(--vc-input); color: var(--vc-text);
    font-family: var(--vc-font); font-size: 14px; outline: none;
}
.vc-duty__input:focus { border-color: var(--vc-accent-line); }

.vc-duty__foot { display: flex; gap: 10px; margin-top: 24px; }
.vc-duty__btn {
    flex: 1; height: 44px; border-radius: var(--vc-radius-sm);
    border: 2px solid transparent; font-family: var(--vc-font);
    font-size: 13.5px; font-weight: 700; cursor: pointer;
}
.vc-duty__btn--off { background: transparent; border: var(--vc-stroke); color: var(--vc-text-dim); }
.vc-duty__btn--on { background: var(--vc-accent); color: #fff; }
.vc-duty__btn:active { transform: translateY(1px); }

.vc-duty-enter-active { transition: opacity 0.4s var(--vc-ease), transform 0.4s var(--vc-ease); }
.vc-duty-enter-from { opacity: 0; transform: translateY(10px) scale(0.98); }
</style>
