<script setup>
import { ref, watch, onMounted } from 'vue'
import Diamond from './Diamond.vue'

const props = defineProps({
    type: { type: String, default: 'info' },
    title: { type: String, default: 'Notification' },
    message: { type: String, default: '' },
    duration: { type: Number, default: 5000 },
    token: { type: Number, default: 0 }
})

const meta = {
    info: { color: 'var(--vc-accent)', icon: 'bell' },
    success: { color: 'var(--vc-green)', icon: 'zone' },
    error: { color: 'var(--vc-red)', icon: 'modal' },
    blue: { color: 'var(--vc-blue)', icon: 'pin' }
}

const items = ref([])
let seq = 0

function push(item) {
    const id = ++seq
    items.value.push({ id, ...item })
    setTimeout(() => {
        items.value = items.value.filter((entry) => entry.id !== id)
    }, item.duration || props.duration)
}

watch(() => props.token, () => {
    if (!props.message && !props.title) return
    push({ type: props.type, title: props.title, message: props.message })
})

onMounted(() => {
    if (props.message || props.title) {
        push({ type: props.type, title: props.title, message: props.message })
    }
})

defineExpose({ push })
</script>

<template>
    <div class="vc-notify">
        <TransitionGroup name="vc-notify-item">
            <article v-for="item in items" :key="item.id" class="vc-notify__item">
                <Diamond :color="(meta[item.type] || meta.info).color" :icon="(meta[item.type] || meta.info).icon" :size="30" />
                <div class="vc-notify__body">
                    <span class="vc-notify__title">{{ item.title }}</span>
                    <p v-if="item.message" class="vc-notify__text">{{ item.message }}</p>
                </div>
            </article>
        </TransitionGroup>
    </div>
</template>

<style scoped>
.vc-notify {
    position: fixed;
    right: 24px;
    top: 50%;
    transform: translateY(-50%);
    display: flex;
    flex-direction: column;
    gap: 10px;
    width: 300px;
    align-items: flex-end;
}

.vc-notify__item {
    display: flex;
    align-items: center;
    gap: 12px;
    width: 100%;
    padding: 12px 14px;
    background: var(--vc-surface);
    border: var(--vc-stroke);
    border-radius: var(--vc-radius-sm);
    box-shadow: var(--vc-shadow);
    backdrop-filter: blur(14px);
}

.vc-notify__body { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
.vc-notify__title { font-size: 13px; font-weight: 700; color: var(--vc-text); }
.vc-notify__text { font-size: 12.5px; font-weight: 500; line-height: 1.4; color: var(--vc-text-dim); }

.vc-notify-item-enter-active, .vc-notify-item-leave-active { transition: opacity 0.4s var(--vc-ease), transform 0.4s var(--vc-ease); }
.vc-notify-item-enter-from, .vc-notify-item-leave-to { opacity: 0; transform: translateX(24px); }
</style>
