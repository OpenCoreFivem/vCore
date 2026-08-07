<script setup>
import Logo from '../icons/Logo.vue'

defineProps({
    size: { type: Number, default: 46 },
    opacity: { type: Number, default: 0.7 }
})
</script>

<template>
    <div class="vc-watermark" :style="{ opacity }">
        <Logo :size="size" />
    </div>
</template>

<style scoped>
.vc-watermark {
    position: fixed;
    right: 26px;
    bottom: 22px;
    pointer-events: none;
    filter: drop-shadow(0 3px 10px rgba(0, 0, 0, 0.55));
}
</style>
