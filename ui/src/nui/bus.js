import { reactive } from 'vue'
import { applyAccent, setUnit, setLogo } from './theme.js'

export const state = reactive({
    announcement: { message: '', title: '', token: 0 },
    hud: {
        data: { inVehicle: false, headtag: 'N/A', gangtag: 'N/A' },
        elements: { peacetime: true, greenzone: true, location: true, postal: true, vitals: true, player: true, voice: false, speedo: true, watermark: true },
        positions: {},
        settingsOpen: false,
        moveMode: false
    },
    lib: {
        notify: { token: 0 },
        input: { token: 0, open: false, heading: '', rows: [], options: {} },
        alert: { token: 0, open: false }
    },
    scoreboard: { open: false, data: {} },
    death: {
        open: false,
        data: { respawning: false, canRespawn: false, remaining: 0, locations: [], distressKey: 'G', distressCooldown: 0, status: '' }
    }
})

const handlers = {
    announce(data) {
        state.announcement = {
            message: data.message || '',
            title: data.title || '',
            token: state.announcement.token + 1
        }
    },
    'hud:data'(data) {
        Object.assign(state.hud.data, data)
    },
    'hud:settings'(data) {
        if (data.elements) state.hud.elements = data.elements
        if (data.positions) state.hud.positions = data.positions
        if (data.accent) applyAccent(data.accent)
        if (data.unit) setUnit(data.unit)
    },
    'hud:openSettings'(data) {
        if (data.settings) {
            if (data.settings.elements) state.hud.elements = data.settings.elements
            if (data.settings.accent) applyAccent(data.settings.accent)
            if (data.settings.unit) setUnit(data.settings.unit)
        }
        state.hud.settingsOpen = true
    },
    config(data) {
        if (data.logo) setLogo(data.logo)
        if (data.accent) applyAccent(data.accent)
        if (data.unit) setUnit(data.unit)
    },
    'lib:notify'(data) {
        state.lib.notify = { ...data, token: state.lib.notify.token + 1 }
    },
    'lib:input'(data) {
        state.lib.input = { heading: data.heading || '', rows: data.rows || [], options: data.options || {}, token: state.lib.input.token + 1, open: true }
    },
    'lib:alert'(data) {
        state.lib.alert = { ...data, token: state.lib.alert.token + 1, open: true }
    },
    'scoreboard:open'() {
        state.scoreboard.open = true
    },
    'scoreboard:data'(data) {
        state.scoreboard.data = data.data || {}
    },
    'scoreboard:close'() {
        state.scoreboard.open = false
    },
    'death:open'(data) {
        Object.assign(state.death.data, { respawning: false, canRespawn: false, remaining: 0, locations: [], distressCooldown: 0 }, data.data || data)
        state.death.open = true
    },
    'death:state'(data) {
        Object.assign(state.death.data, data.data || data)
    },
    'death:close'() {
        state.death.open = false
        state.death.data.respawning = false
    }
}

window.addEventListener('message', (event) => {
    const data = event.data || {}
    const handler = handlers[data.action]
    if (handler) {
        handler(data)
    }
})

export function resourceName() {
    if (typeof window.GetParentResourceName === 'function') {
        return window.GetParentResourceName()
    }
    return 'vcore'
}

export async function fetchNui(endpoint, payload) {
    const response = await fetch(`https://${resourceName()}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload || {})
    })
    return response.json().catch(() => ({}))
}
