<script setup>
import { computed, onMounted, onUnmounted, ref, watch } from 'vue'
import Gallery from './gallery/Gallery.vue'
import Hud from './components/Hud.vue'
import HudSettings from './components/HudSettings.vue'
import Announcement from './components/Announcement.vue'
import Notifications from './components/Notifications.vue'
import Modal from './components/Modal.vue'
import AlertDialog from './components/AlertDialog.vue'
import Scoreboard from './components/Scoreboard.vue'
import DeathScreen from './components/DeathScreen.vue'
import { state, fetchNui } from './nui/bus.js'
import { theme } from './nui/theme.js'

const showGallery = import.meta.env.DEV || (typeof location !== 'undefined' && location.search.includes('gallery'))

const defaultPrios = [
    { label: 'Los Santos', value: 'Available', color: 'var(--vc-green)' },
    { label: 'Blaine County', value: 'Available', color: 'var(--vc-green)' }
]

const hudProps = computed(() => {
    const d = state.hud.data
    return {
        speed: d.speed ?? 0,
        unit: d.unit || '',
        engine: d.engine ?? false,
        belt: d.belt ?? false,
        fuel: d.fuel ?? 0,
        inVehicle: d.inVehicle ?? false,
        street: d.street || '',
        postal: d.postal || '',
        zone: d.zone || '',
        zoneLabel: d.zoneLabel || '',
        alert: d.alert || '',
        playerId: d.id ?? '',
        playerName: d.name || '',
        headtag: d.headtag || 'N/A',
        gangtag: d.gangtag || 'N/A',
        aop: d.aop || 'N/A',
        prios: (Array.isArray(d.prios) && d.prios.length) ? d.prios : defaultPrios,
        health: d.health ?? 0,
        armor: d.armor ?? 0,
        voiceActive: d.voice ?? false
    }
})

let snapshot = null

function persist() {
    fetchNui('hud:save', {
        elements: { ...state.hud.elements },
        positions: { ...state.hud.positions },
        accent: theme.accent,
        unit: theme.unit
    })
}

function enterMove() {
    snapshot = { elements: { ...state.hud.elements }, positions: { ...state.hud.positions } }
    state.hud.moveMode = true
}
function hudMove({ key, x, y }) {
    state.hud.positions = { ...state.hud.positions, [key]: { x, y } }
}
function resetHud() {
    state.hud.positions = {}
}
function saveHud() {
    state.hud.moveMode = false
    state.hud.settingsOpen = false
    snapshot = null
    persist()
}
function discardHud() {
    if (snapshot) {
        state.hud.elements = snapshot.elements
        state.hud.positions = snapshot.positions
        snapshot = null
    }
    state.hud.moveMode = false
    state.hud.settingsOpen = false
    fetchNui('hud:close', {})
}
function closeSettings() {
    state.hud.moveMode = false
    state.hud.settingsOpen = false
    snapshot = null
    persist()
}

function onKeydown(event) {
    if (event.key !== 'Escape') return
    if (state.hud.moveMode || state.hud.settingsOpen) {
        event.preventDefault()
        closeSettings()
    }
}
onMounted(() => window.addEventListener('keydown', onKeydown))
onUnmounted(() => window.removeEventListener('keydown', onKeydown))

const notifyRef = ref(null)
watch(() => state.lib.notify.token, () => {
    const n = state.lib.notify
    if (notifyRef.value && (n.title || n.message)) {
        notifyRef.value.push({ type: n.type, title: n.title, message: n.message, duration: n.duration })
    }
})

function inputConfirm(values) {
    state.lib.input.open = false
    fetchNui('lib:input:submit', { values })
}
function inputCancel() {
    state.lib.input.open = false
    fetchNui('lib:input:cancel', {})
}
function alertRespond(result) {
    state.lib.alert.open = false
    fetchNui('lib:alert:response', { result })
}
function closeScoreboard() {
    state.scoreboard.open = false
    fetchNui('scoreboard:close', {})
}
</script>

<template>
    <Gallery v-if="showGallery" />
    <template v-else>
        <Hud
            v-bind="hudProps"
            :elements="state.hud.elements"
            :positions="state.hud.positions"
            :move-mode="state.hud.moveMode"
            @move="hudMove"
            @save="saveHud"
            @discard="discardHud"
            @reset="resetHud"
        />
        <Announcement
            :message="state.announcement.message"
            :title="state.announcement.title"
            :token="state.announcement.token"
        />
        <HudSettings
            v-if="state.hud.settingsOpen && !state.hud.moveMode"
            @move="enterMove"
            @close="closeSettings"
        />

        <Notifications ref="notifyRef" />

        <Modal
            v-if="state.lib.input.open"
            :title="state.lib.input.heading"
            :fields="state.lib.input.rows"
            :token="state.lib.input.token"
            :backdrop="true"
            @confirm="inputConfirm"
            @cancel="inputCancel"
        />

        <AlertDialog
            v-if="state.lib.alert.open"
            :header="state.lib.alert.header"
            :content="state.lib.alert.content"
            :cancel-text="state.lib.alert.cancelText"
            :confirm-text="state.lib.alert.confirmText"
            :show-cancel="state.lib.alert.showCancel !== false"
            @confirm="alertRespond('confirm')"
            @cancel="alertRespond('cancel')"
        />

        <Scoreboard
            v-if="state.scoreboard.open"
            v-bind="state.scoreboard.data"
            @close="closeScoreboard"
        />

        <DeathScreen
            v-if="state.death.open"
            v-bind="state.death.data"
        />
    </template>
</template>
