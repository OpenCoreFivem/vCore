<script setup>
defineProps({
    header: { type: String, default: 'Are you sure?' },
    content: { type: String, default: '' },
    cancelText: { type: String, default: 'Cancel' },
    confirmText: { type: String, default: 'Confirm' },
    showCancel: { type: Boolean, default: true }
})
const emit = defineEmits(['confirm', 'cancel'])
</script>

<template>
    <div class="vc-alert-layer">
        <Transition name="vc-alert" appear>
            <section class="vc-alert" role="alertdialog" aria-modal="true">
                <h2 class="vc-alert__header">{{ header }}</h2>
                <p v-if="content" class="vc-alert__content">{{ content }}</p>
                <footer class="vc-alert__foot">
                    <button v-if="showCancel" class="vc-alert__btn vc-alert__btn--ghost" @click="emit('cancel')">{{ cancelText }}</button>
                    <button class="vc-alert__btn vc-alert__btn--accent" @click="emit('confirm')">{{ confirmText }}</button>
                </footer>
            </section>
        </Transition>
    </div>
</template>

<style scoped>
.vc-alert-layer { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; background: rgba(0, 0, 0, 0.45); }

.vc-alert {
    width: 360px;
    padding: 24px;
    border-radius: var(--vc-radius);
    border: var(--vc-stroke);
    background: linear-gradient(180deg, var(--vc-modal-top) 0%, var(--vc-modal-bottom) 55%);
    box-shadow: var(--vc-shadow);
}

.vc-alert__header { font-size: 17px; font-weight: 700; color: var(--vc-text); }
.vc-alert__content { margin-top: 10px; font-size: 13.5px; font-weight: 500; line-height: 1.5; color: var(--vc-text-dim); }

.vc-alert__foot { display: flex; gap: 10px; margin-top: 22px; }
.vc-alert__btn { flex: 1; height: 42px; border-radius: var(--vc-radius-sm); border: 2px solid transparent; font-family: var(--vc-font); font-size: 13px; font-weight: 700; color: var(--vc-text); cursor: pointer; }
.vc-alert__btn--ghost { background: transparent; border: var(--vc-stroke); color: var(--vc-text-dim); }
.vc-alert__btn--accent { background: var(--vc-accent); color: #fff; }
.vc-alert__btn:active { transform: translateY(1px); }

.vc-alert-enter-active { transition: opacity 0.35s var(--vc-ease), transform 0.35s var(--vc-ease); }
.vc-alert-enter-from { opacity: 0; transform: translateY(10px) scale(0.98); }
</style>
