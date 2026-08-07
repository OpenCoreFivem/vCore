<script setup>
import { theme } from '../nui/theme.js'

defineProps({
    size: { type: [Number, String], default: 40 }
})
</script>

<template>
    <img
        class="vc-logo"
        :src="theme.logo"
        :style="{ width: typeof size === 'number' ? size + 'px' : size }"
        alt=""
    />
</template>

<style scoped>
.vc-logo {
    display: block;
    height: auto;
    object-fit: contain;
    user-select: none;
    pointer-events: none;
}
</style>
