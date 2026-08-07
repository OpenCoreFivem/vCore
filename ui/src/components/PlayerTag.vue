<script setup>
import { computed } from 'vue'
import InfoCard from './InfoCard.vue'

const props = defineProps({
    playerId: { type: [Number, String], default: 102 },
    playerName: { type: String, default: 'Luckyz' },
    headtag: { type: String, default: 'Staff' },
    gangtag: { type: String, default: 'N/A' },
    aop: { type: String, default: 'Blaine County' },
    prios: {
        type: Array,
        default: () => [
            { label: 'Los Santos', value: 'Available', color: 'var(--vc-green)' },
            { label: 'Blaine County', value: 'Available', color: 'var(--vc-green)' }
        ]
    },
    showIdentity: { type: Boolean, default: true },
    align: { type: String, default: 'start' }
})

const identity = computed(() => [{ text: `${props.playerName || 'Player'} [${props.playerId}]`, color: 'var(--vc-accent-hi)' }])

const tags = computed(() => [
    { label: 'Headtag', value: props.headtag || 'N/A', color: 'var(--vc-accent-hi)' },
    { label: 'Gangtag', value: props.gangtag || 'N/A', color: 'var(--vc-green)' }
])

const aopCard = computed(() => (props.aop ? [{ label: 'AOP', value: props.aop, color: 'var(--vc-accent-hi)' }] : null))

const regions = computed(() => {
    if (!props.prios || !props.prios.length) return null
    return props.prios.map((p) => ({ label: p.label, value: p.value, color: p.color || 'var(--vc-green)' }))
})
</script>

<template>
    <div class="vc-ptag" :style="{ alignItems: align === 'end' ? 'flex-end' : 'flex-start' }">
        <InfoCard v-if="showIdentity" :items="identity" />
        <InfoCard :items="tags" />
        <InfoCard v-if="aopCard" :items="aopCard" />
        <InfoCard v-if="regions" :items="regions" />
    </div>
</template>

<style scoped>
.vc-ptag {
    display: flex;
    flex-direction: column;
    gap: 8px;
}
</style>
