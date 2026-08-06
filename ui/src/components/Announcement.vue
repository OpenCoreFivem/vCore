<script setup>
import { ref, watch, onBeforeUnmount } from 'vue'
import Icon from '../icons/Icon.vue'

const props = defineProps({
    message: { type: String, default: '' },
    title: { type: String, default: '' },
    duration: { type: Number, default: 8000 },
    token: { type: Number, default: 0 }
})

const visible = ref(false)
const audio = new Audio(`${import.meta.env.BASE_URL}audio/announcement.mp3`)
audio.volume = 0.35
let timer = null

function show() {
    if (!props.message) return
    clearTimeout(timer)
    visible.value = false
    requestAnimationFrame(() => {
        visible.value = true
        audio.currentTime = 0
        audio.play().catch(() => {})
    })
    timer = setTimeout(() => {
        visible.value = false
    }, props.duration)
}

watch(() => props.token, show)

onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
    <Transition name="vc-announce">
        <section v-if="visible" class="vc-announce" role="status" aria-live="polite">
            <span class="vc-announce__badge">
                <Icon name="announcement" :size="18" />
            </span>
            <div class="vc-announce__body">
                <span v-if="title" class="vc-announce__title">{{ title }}</span>
                <p class="vc-announce__text">{{ message }}</p>
            </div>
            <Icon class="vc-announce__watermark" name="announcement" :size="34" />
        </section>
    </Transition>
</template>

<style scoped>
.vc-announce {
    position: fixed;
    top: 42px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 14px;
    max-width: 460px;
    padding: 14px 20px 14px 16px;
    background: var(--vc-surface);
    border: 2px solid var(--vc-border);
    border-radius: var(--vc-radius);
    box-shadow: var(--vc-shadow);
    backdrop-filter: blur(14px);
    overflow: hidden;
}

.vc-announce__badge {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 34px;
    height: 34px;
    flex-shrink: 0;
    border-radius: var(--vc-radius-sm);
    color: var(--vc-accent);
    background: rgba(245, 135, 63, 0.12);
    border: 1px solid rgba(245, 135, 63, 0.28);
}

.vc-announce__body {
    display: flex;
    flex-direction: column;
    gap: 2px;
    z-index: 1;
}

.vc-announce__title {
    font-size: 11px;
    font-weight: 700;
    letter-spacing: 0.09em;
    text-transform: uppercase;
    color: var(--vc-accent);
}

.vc-announce__text {
    font-size: 14px;
    font-weight: 500;
    line-height: 1.4;
    color: var(--vc-text);
}

.vc-announce__watermark {
    position: absolute;
    left: -6px;
    bottom: -8px;
    color: var(--vc-text-faint);
    opacity: 0.5;
    pointer-events: none;
}

.vc-announce-enter-active {
    transition: opacity 0.55s var(--vc-ease), transform 0.55s var(--vc-ease);
}

.vc-announce-leave-active {
    transition: opacity 0.45s var(--vc-ease), transform 0.45s var(--vc-ease);
}

.vc-announce-enter-from,
.vc-announce-leave-to {
    opacity: 0;
    transform: translate(-50%, -14px);
}
</style>
