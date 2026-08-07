<script setup>
import { computed } from 'vue'
import InfoCard from './InfoCard.vue'

const props = defineProps({
    playerId: { type: [Number, String], default: 1 },
    headtag: { type: String, default: 'Staff' },
    gangtag: { type: String, default: 'N/A' },
    aop: { type: String, default: 'Blaine County' },
    losSantos: { type: String, default: 'Available' },
    blaineCounty: { type: String, default: 'Available' },
    align: { type: String, default: 'start' }
})

const identity = computed(() => [{ text: `Player [${props.playerId}]`, color: 'var(--vc-accent-hi)' }])

const tags = computed(() => [
    { label: 'Headtag', value: props.headtag || 'N/A', color: 'var(--vc-accent-hi)' },
    { label: 'Gangtag', value: props.gangtag || 'N/A', color: 'var(--vc-green)' }
])

const aopCard = computed(() => [{ label: 'AOP', value: props.aop || 'N/A', color: 'var(--vc-accent-hi)' }])

const regions = computed(() => [
    { label: 'Los Santos', value: props.losSantos, color: 'var(--vc-green)' },
    { label: 'Blaine County', value: props.blaineCounty, color: 'var(--vc-green)' }
])
</script>

<template>
    <div class="vc-ptag" :style="{ alignItems: align === 'end' ? 'flex-end' : 'flex-start' }">
        <InfoCard :items="identity" />
        <InfoCard :items="tags" />
        <InfoCard :items="aopCard" />
        <InfoCard :items="regions" />
    </div>
</template>

<style scoped>
.vc-ptag {
    display: flex;
    flex-direction: column;
    gap: 8px;
}
</style>
