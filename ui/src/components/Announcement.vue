<script setup>
import { ref, watch, onMounted, onBeforeUnmount } from 'vue'
import Logo from '../icons/Logo.vue'

const props = defineProps({
    message: { type: String, default: '' },
    title: { type: String, default: 'Server Announcement' },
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
    timer = setTimeout(() => { visible.value = false }, props.duration)
}

watch(() => props.token, show)
onMounted(show)
onBeforeUnmount(() => clearTimeout(timer))
</script>

<template>
    <Transition name="vc-announce">
        <section v-if="visible" class="vc-announce" role="status" aria-live="polite">
            <Logo :size="54" />
            <div class="vc-announce__body">
                <h2 class="vc-announce__title">{{ title }}</h2>
                <p class="vc-announce__text">{{ message }}</p>
            </div>
            <svg class="vc-announce__deco" width="120" height="90" viewBox="0 0 120 90" fill="none" aria-hidden="true">
                <path d="M120 8C96 20 92 44 104 62c8 12 4 24-8 30" stroke="rgba(255,255,255,0.16)" stroke-width="1.4" />
                <path d="M120 30C104 40 102 56 112 70" stroke="rgba(255,255,255,0.12)" stroke-width="1.4" />
            </svg>
        </section>
    </Transition>
</template>

<style scoped>
.vc-announce {
    position: fixed;
    top: 38px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 18px;
    width: 480px;
    padding: 18px 22px;
    background: linear-gradient(115deg, var(--vc-accent) 0%, var(--vc-accent-hi) 100%);
    border: var(--vc-stroke);
    border-radius: var(--vc-radius);
    box-shadow: var(--vc-shadow);
    overflow: hidden;
}

.vc-announce__body { display: flex; flex-direction: column; gap: 4px; z-index: 1; }
.vc-announce__title { font-size: 22px; font-weight: 700; letter-spacing: -0.01em; color: #ffffff; }
.vc-announce__text { font-size: 13.5px; font-weight: 500; line-height: 1.45; color: rgba(255, 255, 255, 0.82); }
.vc-announce__deco { position: absolute; right: 0; top: 0; pointer-events: none; }

.vc-announce-enter-active { transition: opacity 0.55s var(--vc-ease), transform 0.55s var(--vc-ease); }
.vc-announce-leave-active { transition: opacity 0.45s var(--vc-ease), transform 0.45s var(--vc-ease); }
.vc-announce-enter-from, .vc-announce-leave-to { opacity: 0; transform: translate(-50%, -16px); }
</style>
