<script setup>
import { computed, ref, watch } from 'vue'
import Gallery from './gallery/Gallery.vue'
import Hud from './components/Hud.vue'
import HudSettings from './components/HudSettings.vue'
import Announcement from './components/Announcement.vue'
import Watermark from './components/Watermark.vue'
import Notifications from './components/Notifications.vue'
import Modal from './components/Modal.vue'
import AlertDialog from './components/AlertDialog.vue'
import Scoreboard from './components/Scoreboard.vue'
import DeathScreen from './components/DeathScreen.vue'
import { state, fetchNui } from './nui/bus.js'

const showGallery = import.meta.env.DEV || (typeof location !== 'undefined' && location.search.includes('gallery'))

const hudProps = computed(() => {
    const d = state.hud.data
    return {
        speed: d.speed ?? 0,
        unit: d.unit || 'MPH',
        engine: d.engine ?? true,
        belt: d.belt ?? false,
        fuel: d.fuel ?? 100,
        street: d.street || '',
        headtag: d.headtag || 'N/A',
        gangtag: d.gangtag || 'N/A',
        inVehicle: d.inVehicle
    }
})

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
        <Hud v-bind="hudProps" :elements="state.hud.elements" />
        <Announcement
            :message="state.announcement.message"
            :title="state.announcement.title"
            :token="state.announcement.token"
        />
        <HudSettings v-if="state.hud.settingsOpen" />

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

        <Watermark />
    </template>
</template>
